import sqlite3
import pandas as pd

query = """
WITH latest_reviews AS (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC
        ) AS rn
    FROM order_reviews
)
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,
    s.seller_state,
    DATE(o.order_purchase_timestamp) AS order_date,
    STRFTIME('%Y-%m', o.order_purchase_timestamp) AS order_month,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    oi.price,
    oi.freight_value,
    ROUND(oi.price + oi.freight_value, 2) AS total_revenue,
    ROUND(JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp), 1) AS delivery_days,
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
        ELSE 'On time'
    END AS delivery_status,
    lr.review_score
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
JOIN order_items AS oi ON o.order_id = oi.order_id
JOIN products AS p ON oi.product_id = p.product_id
JOIN sellers AS s ON oi.seller_id = s.seller_id
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
LEFT JOIN latest_reviews AS lr
    ON o.order_id = lr.order_id AND lr.rn = 1
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND STRFTIME('%Y-%m', o.order_purchase_timestamp) >= '2017-01';
"""

conn = sqlite3.connect("olist.db")
df = pd.read_sql_query(query, conn)
conn.close()

df.to_csv("olist_bi_mart.csv", index=False)
print(f"Готово! Витрина olist_bi_mart.csv сохранена: {len(df):,} строк, {len(df.columns)} колонок.")