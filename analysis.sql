-- Запрос 1: Помесячная динамика выручки, заказов, среднего чека (AOV) и MoM-роста
-- Важно: берём только доставленные заказы (delivered),
-- и считаем уникальные заказы через COUNT(DISTINCT),
-- так как в одном заказе может быть несколько товаров (строк в order_items).

WITH monthly_sales AS (
    SELECT
        STRFTIME('%Y-%m', o.order_purchase_timestamp) AS order_month,
        COUNT(DISTINCT o.order_id)                    AS orders_count,
        ROUND(SUM(oi.price + oi.freight_value), 2)    AS revenue,
        ROUND(
            SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id),
            2
        )                                             AS avg_order_value
    FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY order_month
)
SELECT
    order_month,
    orders_count,
    revenue,
    avg_order_value,
    LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY order_month)) * 100.0
        / LAG(revenue) OVER (ORDER BY order_month),
        1
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY order_month;
-- Запрос 2: Топ-10 товарных категорий по выручке + доля и накопительный итог (ABC-анализ)
WITH category_sales AS (
    SELECT
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
        COUNT(DISTINCT o.order_id)                                                    AS orders_count,
        ROUND(SUM(oi.price), 2)                                                       AS product_revenue,
        ROUND(SUM(oi.price + oi.freight_value), 2)                                    AS total_revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    JOIN products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation AS t
        ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
),
ranked AS (
    SELECT
        category,
        orders_count,
        product_revenue,
        total_revenue,
        ROUND(total_revenue * 100.0 / SUM(total_revenue) OVER (), 2) AS share_pct,
        ROUND(
            SUM(total_revenue) OVER (ORDER BY total_revenue DESC) * 100.0
            / SUM(total_revenue) OVER (),
            2
        ) AS cumulative_share_pct
    FROM category_sales
)
SELECT *
FROM ranked
ORDER BY total_revenue DESC
LIMIT 10;
-- Запрос 3: Сроки доставки и доля опозданий по штатам (от 300 заказов)
-- JULIANDAY() переводит текстовую дату в число дней для точного вычитания в SQLite.
SELECT
    c.customer_state                                                       AS state,
    COUNT(DISTINCT o.order_id)                                             AS orders_count,
    ROUND(AVG(
        JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp)
    ), 1)                                                                  AS avg_delivery_days,
    SUM(CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
        ELSE 0
    END)                                                                   AS late_orders,
    ROUND(
        SUM(CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
            ELSE 0
        END) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    )                                                                      AS late_rate_pct
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
HAVING orders_count >= 300
ORDER BY late_rate_pct DESC;
-- Запрос 4: Как опоздание доставки влияет на оценку клиента (review_score)
-- Берём последний отзыв на заказ через ROW_NUMBER(), чтобы не дублировать заказы.
WITH latest_reviews AS (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC
        ) AS rn
    FROM order_reviews
),
delivery_review AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
            ELSE 'On time'
        END AS delivery_status,
        lr.review_score
    FROM orders AS o
    JOIN latest_reviews AS lr
        ON o.order_id = lr.order_id
       AND lr.rn = 1
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(*)                                                                  AS orders_count,
    ROUND(AVG(review_score), 2)                                               AS avg_review_score,
    ROUND(SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS bad_review_pct,
    ROUND(SUM(CASE WHEN review_score = 5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2)  AS five_star_pct
FROM delivery_review
GROUP BY delivery_status;
-- Запрос 5: Доля повторных покупателей и средний интервал между покупками
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        COUNT(*) OVER (PARTITION BY c.customer_unique_id) AS total_orders,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS prev_order_date
    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
customer_summary AS (
    SELECT
        customer_unique_id,
        MAX(total_orders) AS orders_per_customer
    FROM customer_orders
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*)                                                                  AS unique_customers,
    SUM(CASE WHEN orders_per_customer > 1 THEN 1 ELSE 0 END)                  AS repeat_customers,
    ROUND(
        SUM(CASE WHEN orders_per_customer > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    )                                                                         AS repeat_rate_pct,
    ROUND((
        SELECT AVG(JULIANDAY(order_purchase_timestamp) - JULIANDAY(prev_order_date))
        FROM customer_orders
        WHERE prev_order_date IS NOT NULL
    ), 1)                                                                     AS avg_days_between_orders
FROM customer_summary;
-- Запрос 6: Топ-10 продавцов по выручке и проверка концентрации (принцип Парето)
WITH seller_sales AS (
    SELECT
        s.seller_id,
        s.seller_state,
        COUNT(DISTINCT o.order_id)                 AS orders_count,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON o.order_id = oi.order_id
    JOIN sellers AS s
        ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id, s.seller_state
),
ranked_sellers AS (
    SELECT
        seller_id,
        seller_state,
        orders_count,
        total_revenue,
        RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
        COUNT(*) OVER ()                          AS total_sellers,
        ROUND(
            SUM(total_revenue) OVER (ORDER BY total_revenue DESC) * 100.0
            / SUM(total_revenue) OVER (),
            2
        ) AS cumulative_share_pct
    FROM seller_sales
)
SELECT
    revenue_rank,
    SUBSTR(seller_id, 1, 8) AS seller_short_id,
    seller_state,
    orders_count,
    total_revenue,
    cumulative_share_pct,
    ROUND(revenue_rank * 100.0 / total_sellers, 2) AS top_sellers_pct
FROM ranked_sellers
WHERE revenue_rank <= 10
ORDER BY revenue_rank;