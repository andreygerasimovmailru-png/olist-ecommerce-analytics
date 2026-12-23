# Olist E-Commerce SQL Analysis: Revenue, Logistics & Customer Retention
<img src="dashboard.png" alt="Olist Power BI Dashboard" width="100%">

## Business Problem
Identify **where the Olist marketplace loses revenue, customer satisfaction, and repeat purchases** using real transactional data from 2016–2018.

## Data Source
- **Dataset:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — anonymized commercial data covering ~100,000 orders.
- **Database:** 9 CSV files loaded into SQLite (`olist.db`) via `build_db.py`:
  - `orders` (99,441 rows)
  - `order_items` (112,650 rows)
  - `order_payments` (103,886 rows)
  - `order_reviews` (99,224 rows)
  - `customers` (99,441 rows)
  - `products` (32,951 rows)
  - `sellers` (3,095 rows)
  - `geolocation` (1,000,163 rows)
  - `product_category_name_translation` (71 rows)

## Tools & SQL Techniques
- **SQLite** (queries executed in VS Code) + **Python (`pandas`, `sqlite3`)** for database setup.
- **SQL skills demonstrated:** `JOIN` / `LEFT JOIN`, `CTE (WITH)`, `COALESCE`, `CASE WHEN`, `HAVING`, date parsing (`STRFTIME`, `JULIANDAY`), and window functions (`LAG`, `RANK`, `ROW_NUMBER` for review deduplication, and `SUM() OVER()` for revenue share and cumulative ABC analysis).

## Key Findings

1. **Late deliveries severely damage customer ratings.**
   - **On-time orders** (88,163): average review score **4.29**, negative reviews (1–2★) **9.22%**, 5-star reviews **62.44%**.
   - **Late orders** (7,661): average review score drops to **2.57** (**−1.72 pts**), negative reviews jump nearly **5.9×** to **54.07%**, and 5-star reviews fall to **22.23%**.

2. **Highest late-delivery rates (%) and largest late-order volumes occur in different states.**
   - Worst by **late rate (%)** — Northeast states: **AL** (23.93%, 24.5 avg days), **MA** (19.67%, 21.6 days), **PI** (15.97%, 19.5 days), **CE** (15.32%, 21.3 days).
   - Largest by **absolute volume** — major markets: **SP** (2,387 late orders despite a 5.89% rate and 8.8 avg days) and **RJ** (1,664 late orders at 13.47% and 15.3 avg days). Together, **SP + RJ** account for **4,051** late deliveries.
   - Best on-time performance: **PR** (5.00%) and **MG** (5.61%).

3. **Revenue growth was driven by order volume, not higher order value.**
   - Consistent order flow starts in **January 2017** (750 orders, BRL `127,482.37`).
   - Peak occurs in **November 2017** (Black Friday): 7,289 orders, BRL `1,153,364.20` (**+53.5% MoM** vs. October), followed by a seasonal pullback to `843,078.29` in December.
   - Average order value (AOV) remained steady between **146 and 170 BRL** across 2017.

4. **Revenue is concentrated in the top 10 categories, with high shipping shares in bulky goods.**
   - Top 10 categories generate **62.38%** of total revenue; top 3 (`health_beauty`, `watches_gifts`, `bed_bath_table`) account for **25.3%**.
   - `bed_bath_table` leads by order count (9,272), but trails `health_beauty` (8,647 orders, `1,412,089.53`) and `watches_gifts` (5,495 orders, `1,264,333.12`) in total revenue due to higher AOV.
   - Shipping accounts for ~**19%** of total order value in `furniture_decor`, compared to under **8%** in `watches_gifts`.

5. **Critically low repeat purchase rate.**
   - Only **2,801** of **93,358** unique customers (`customer_unique_id`) placed more than one order (**3.0%**).
   - Average interval between repeat orders is **79.2 days**.

6. **High seller and geographic concentration.**
   - Just **10 sellers** (**0.34%** of the seller base) generate **12.93%** of total marketplace revenue.
   - **9 of the top 10** sellers are located in **SP**; only #4 (`53243585`) operates from **BA** (348 orders, `230,797.02`).

## Business Recommendations
1. **Prioritize logistics improvements in SP and RJ** to achieve the largest absolute reduction in late deliveries and 1–2★ reviews.
2. **Launch retention campaigns** (e.g., email/promo win-back triggers) **45–60 days post-delivery** to lift repeat purchase rate above 3%.
3. **Renegotiate shipping terms for bulky categories** (`furniture_decor`, `bed_bath_table`), where freight consumes 16–19% of order value.
4. **Diversify the seller base** in top categories to reduce dependency on the top 10 SP-based sellers.

## Limitations
- Revenue and delivery metrics cover `delivered` orders only.
- **2016 data is incomplete** (`2016-09`: 1 order, `2016-11`: missing, `2016-12`: 1 order), so MoM trends should be evaluated starting in 2017.
- All monetary values are in BRL; cost of goods sold (COGS) and margins are unavailable, so financial analysis focuses on gross revenue (`price + freight_value`).

## Repository Structure
- `build_db.py` — loads the 9 CSV files into SQLite (`olist.db`)
- `analysis.sql` — 6 annotated SQL queries
- `README.md` — English project overview, findings, and recommendations

## Next Steps
- **Project 2:** Interactive BI dashboard (Power BI / Tableau / Looker Studio) built on this dataset.
- **Projects 3–4:** Python EDA, cohort retention analysis, and statistical hypothesis testing (late delivery impact on review scores).
- **Project 5:** Automated weekly KPI reporting from SQLite to Telegram via Python.
