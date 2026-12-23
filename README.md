# Olist E-Commerce Analytics: SQL, Power BI, Python & Statistics

[Русская версия → readme\_ru.md](https://www.google.com/search?q=readme_ru.md)

## Executive Summary (30-Second Read)
- **Delivery & Ratings:** Late deliveries are associated with a **1.73-point drop** in average review score (**4.29** on-time vs. **2.57** late; **46.2%** vs. **6.6%** 1-star reviews; **Cohen's d = 1.21**, `p < 0.001`, `n = 95,560` reviewed orders).
- **Retention:** Only **3.00%** of unique customers placed repeat orders (`2,801 / 93,358`), though late cohorts are right-censored by the August 2018 cutoff.
- **Revenue & Freight:** **BRL 15.37M** gross revenue across **96,203** delivered orders (2017–2018), **AOV = 159.78 BRL**; top-10 categories drive **62.38%** of revenue, and freight eats **16.5%–19.1%** of order value in 4 top categories.



## Business Problem
Analyze real marketplace data (2016–2018) to identify **where Olist loses revenue, customer satisfaction, and repeat purchases**, and turn findings into concrete operational recommendations.

## Project Stack & Scope
This portfolio project covers **4 core analytics workflows** on a single relational SQLite database (`olist.db`):
1. **SQL Analysis (`analysis.sql`)** — 6 business queries using `JOIN` / `LEFT JOIN`, `CTE (WITH)`, `COALESCE`, `CASE WHEN`, `HAVING`, date parsing (`STRFTIME`, `JULIANDAY`), and window functions (`LAG`, `RANK`, `ROW_NUMBER` deduplication, `SUM() OVER()` ABC share).
2. **Power BI Executive Dashboard (`olist_dashboard.pbix`)** — interactive 1-page dashboard with 5 DAX measures (`Total Revenue`, `Total Orders`, `AOV`, `Avg Review Score`, `Late Delivery %`), dropdown slicers, chronological MoM trend, Top-10 categories, and late-delivery breakdown by state.
3. **Python EDA (`olist_eda_and_stats.ipynb`)** — data quality checks, delivery time & review distributions, and freight-share analysis across Top-10 categories (`pandas`, `numpy`, `matplotlib`, `seaborn`).
4. **Cohort Retention & Hypothesis Testing (`olist_eda_and_stats.ipynb`)** — monthly customer retention heatmap and statistical hypothesis testing (`scipy.stats`: Mann–Whitney U, Welch's t-test, 95% bootstrap CI, Cohen's d).

## Data Source & License
- **Dataset:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — anonymized commercial data (~100,000 orders, 9 CSV tables: `orders`, `order_items`, `order_payments`, `order_reviews`, `customers`, `products`, `sellers`, `geolocation`, `product_category_name_translation`).
- **License:** `CC BY-NC-SA 4.0` (non-commercial, attribution required). Raw CSV files and `olist.db` are **excluded** from this repository via `.gitignore`.
- **Portfolio note:** This is an independent educational portfolio project using a public Kaggle dataset (not client work).

## Metric Definitions (Glossary)
- **Delivered order:** order with `order_status = 'delivered'` and non-null `order_delivered_customer_date` and `order_estimated_delivery_date`.
- **Late delivery:** `order_delivered_customer_date > order_estimated_delivery_date`.
- **Gross Revenue:** `SUM(price + freight_value)` in BRL (product price plus shipping fee; no COGS/margin data available).
- **AOV (Average Order Value):** Gross Revenue divided by `COUNT(DISTINCT order_id)` (**includes shipping**).
- **Repeat Buyer Rate:** share of `customer_unique_id` values with more than 1 delivered order.
- **Cohort Retention:** share of customers from a given first-purchase month who placed another order in Month *N* (`M1`–`M6`).

## Key Findings

### 1. Late deliveries are associated with much lower ratings (statistically significant, large effect)


Out of **96,203** delivered orders (2017–2018), **95,560** have a customer review (the remaining **643** orders had no review; overall late rate across all 96,203 orders is **8.13%**, or **~7,821** orders, of which **7,658** received a review).

- **On-time orders** (`n = 87,902` with review): mean **4.29**, median **5.0**; **62.5%** receive 5★ and only **6.6%** receive 1★.
- **Late orders** (`n = 7,658` with review): mean **2.57**, median **2.0**; **46.2%** receive 1★ (**7× higher** than on-time orders) and only **22.2%** receive 5★.
- **Hypothesis test (`α = 0.05`, `n = 95,560` reviewed orders):**
  - Mean difference (On-time − Late): **1.73 points** (95% bootstrap CI: **`[1.67, 1.79]`**).
  - **Cohen's d = 1.21** (large effect size; threshold `≥ 0.8`). Note: with large samples, `p`-values are almost always tiny, so effect size matters most.
  - **Mann–Whitney U = 523,011,010**, **`p < 0.001`** (`Welch's t = 89.42`, `p < 0.001`) → reject H₀.

### 2. Late-delivery rate (%) and late-order volume occur in different states
- Highest **late rate (%)** — Northeast states: **AL** (23.93%, 24.5 avg days), **MA** (19.67%, 21.6 days), **PI** (15.97%, 19.5 days), **CE** (15.32%, 21.3 days).
- Highest **absolute volume** — major markets: **SP** (2,387 late orders at 5.89%, 8.8 avg days) and **RJ** (1,664 late orders at 13.47%, 15.3 avg days). Together **SP + RJ** account for **4,051** late deliveries.
- Across all **96,203** delivered orders (2017+), median delivery time is **10.2 days**, mean is **12.54 days**, and 90th percentile is **23.1 days**.



### 3. Revenue growth was driven by order volume; AOV stayed flat
- Consistent operational data starts in **January 2017** (750 orders, BRL `127,482.37`).
- Peak occurs in **November 2017** (Black Friday): 7,289 orders, BRL `1,153,364.20` (**+53.5% MoM** vs. October).
- Across 2017–2018 delivered orders (`n = 96,203`), gross revenue totals **BRL 15.37M** with **AOV = 159.78 BRL** (median `105.28` BRL).

### 4. Categories with high freight share among Top-10 revenue drivers


- Top-10 categories generate **62.38%** of total revenue; top 3 (`health_beauty`, `watches_gifts`, `bed_bath_table`) account for **25.3%**.
- Shipping accounts for **16.5%–19.1%** of total order value in `furniture_decor` (**19.1%**), `housewares` (**18.8%**), `garden_tools` (**17.0%**), and `bed_bath_table` (**16.5%**), versus **7.8%** in `watches_gifts`. *(Product weight/dimensions were not tested here and are noted in Next Steps.)*

### 5. Low customer retention (3.00% repeat buyers; right-censored)


- Only **2,801** of **93,358** unique customers (`customer_unique_id`) placed more than one order (**3.00%** repeat rate).
- Month-1 cohort retention peaks at **0.72%** (`2017-10` cohort), dropping to **0.09%–0.45%** by Months 3–6.
- Average interval between repeat orders is **79.2 days**.

### 6. Top-10 sellers: 12.93% of revenue (9 of 10 in SP)
- Out of `3,095` sellers in the dataset, the **top 10 sellers** (**0.34%**) generate **12.93%** of total marketplace revenue — moderate concentration for a long-tail marketplace.
- **9 of the top 10** sellers are located in **SP**; #4 (`53243585`) operates from **BA** (348 orders, `230,797.02`).

## Business Recommendations
1. **Prioritize logistics SLAs in SP and RJ** to achieve the largest absolute reduction in late deliveries and 1★ reviews.
2. **Test win-back CRM triggers as a hypothesis:** given the **79.2-day mean** repeat interval, A/B test email/promo reminders around **45–60 days** post-delivery (after checking the median and distribution of intervals first).
3. **Review shipping terms for high-freight categories** (`furniture_decor`, `housewares`, `garden_tools`, `bed_bath_table`), where shipping consumes 16.5%–19.1% of order value.

## Limitations
- **Observational data (correlation ≠ causation):** late deliveries are strongly associated with lower review scores, though unmeasured factors (product defects, seller responsiveness, specific categories) may also contribute.
- **Right-censoring in retention:** the dataset ends in **August 2018**, so newer customer cohorts had a shorter observation window; the **3.00%** repeat buyer rate is therefore understated by construction.
- **Review vs. delivered sample sizes:** order/delivery KPIs cover `n = 96,203` delivered orders (2017+), whereas review comparisons cover only reviewed orders (`n = 95,560`).
- **2016 data is incomplete** (`2016-09`: 1 order, `2016-11`: missing, `2016-12`: 1 order), so trend and statistical analyses start from `2017-01`.
- **Granularity note:** Power BI displays **4.21 / 2.55** (item-level `olist_bi_mart.csv`), while SQL and Python report **4.29 / 2.57** (order-level aggregation).
- **No margin / COGS data:** all monetary values are in BRL and reflect gross revenue (`price + freight_value`).

## How to Reproduce
1. Download the 9 CSV files from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and place them inside `data/`.
2. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Build the SQLite database: `python build_db.py` (creates `olist.db`).
4. Run SQL queries in `analysis.sql` (VS Code SQLite extension or DBeaver).
5. Export the flat BI table: `python export_bi_mart.py` (creates `olist_bi_mart.csv`), then open `olist_dashboard.pbix` in Power BI Desktop.
6. Run `olist_eda_and_stats.ipynb` (`Run All`) to regenerate the 4 charts in `images/` and statistical test outputs.

## Repository Structure
- `build_db.py` — loads 9 raw CSV files into SQLite (`olist.db`)
- `analysis.sql` — 6 annotated SQL queries (English comments)
- `export_bi_mart.py` — builds the flat BI dataset (`olist_bi_mart.csv`)
- `olist_dashboard.pbix` — interactive Power BI Desktop dashboard
- `olist_eda_and_stats.ipynb` — Python EDA, cohort retention heatmap & hypothesis testing
- `requirements.txt` — Python package dependencies
- `dashboard.png` & `images/` — exported dashboard and analytical charts
- `README.md` — English case study (main)
- `readme_ru.md` — Russian version

## Next Steps
- Test the relationship between product weight/dimensions (`product_weight_g`, length/width/height) and freight share.
- Analyze repeat-order interval distribution (median & percentiles) before designing CRM trigger timing.
- Explore review text comments to separate delivery complaints from product-quality issues.
