# Olist E-Commerce End-to-End Analytics: SQL, Power BI, Python EDA, Statistics & Automation

![Olist Power BI Executive Dashboard](dashboard.png)






## Business Problem
Identify **where the Olist marketplace loses revenue, customer satisfaction, and repeat purchases** — and build an automated weekly KPI reporting pipeline — using real transactional data from 2016–2018.

## Project Stack & Scope
This end-to-end portfolio case combines **5 core analytics workflows** on a single relational database (`olist.db`):
1. **SQL Analysis (`analysis.sql`)** — 6 business queries using `JOIN` / `LEFT JOIN`, `CTE (WITH)`, `COALESCE`, `CASE WHEN`, `HAVING`, date parsing (`STRFTIME`, `JULIANDAY`), and window functions (`LAG`, `RANK`, `ROW_NUMBER` deduplication, `SUM() OVER()` ABC share).
2. **Power BI Executive Dashboard (`olist_dashboard.pbix`)** — interactive 1-page dashboard with 5 DAX measures (`Total Revenue`, `Total Orders`, `AOV`, `Avg Review Score`, `Late Delivery %`), dynamic dropdown slicers, chronological MoM trend, Top-10 categories, and late-delivery breakdown by state.
3. **Python EDA (`olist_eda_and_stats.ipynb`)** — data quality checks, delivery time & review distributions, and shipping-cost burden across Top-10 categories (`pandas`, `numpy`, `matplotlib`, `seaborn`).
4. **Cohort Retention & Hypothesis Testing (`olist_eda_and_stats.ipynb`)** — monthly customer retention heatmap and formal hypothesis testing (`scipy.stats`: Mann–Whitney U, Welch's t-test, 95% bootstrap CI, Cohen's d).

## Data Source
- **Dataset:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — anonymized commercial data covering ~100,000 orders across 9 relational CSV tables (`orders`, `order_items`, `order_payments`, `order_reviews`, `customers`, `products`, `sellers`, `geolocation`, `product_category_name_translation`), loaded into SQLite via `build_db.py`.

## Key Findings

### 1. Late deliveries severely damage ratings (statistically proven, large effect)

![Review Score Distribution On-Time vs Late](images/review_score_distribution.png)





- **On-time orders** (`n = 87,902`, 2017+): mean review score **4.29**, median **5.0**; **62.5%** receive 5★ and only **6.6%** receive 1★.
- **Late orders** (`n = 7,658`, 2017+): mean review score drops to **2.57**, median **2.0**; **46.2%** receive 1★ (**7× higher** than on-time orders!) and only **22.2%** receive 5★.
- **Hypothesis test (`α = 0.05`):**
  - Mean difference (On-time − Late): **1.73 points** (95% bootstrap CI: **`[1.67, 1.79]`**).
  - **Cohen's d = 1.21** (large effect size; threshold `≥ 0.8`).
  - **Mann–Whitney U = 523,011,010**, **`p < 0.001`** (`Welch's t = 89.42`, `p < 0.001`) → reject H₀.

### 2. Late-delivery rate (%) and late-order volume occur in different states

![Distribution of Actual Delivery Time](images/delivery_days_distribution.png)



- Highest **late rate (%)** — Northeast states: **AL** (23.93%, 24.5 avg days), **MA** (19.67%, 21.6 days), **PI** (15.97%, 19.5 days), **CE** (15.32%, 21.3 days).
- Highest **absolute volume** — major markets: **SP** (2,387 late orders at 5.89%, 8.8 avg days) and **RJ** (1,664 late orders at 13.47%, 15.3 avg days). Together **SP + RJ** account for **4,051** late deliveries.
- Across all 96,203 delivered orders (2017+), median delivery time is **10.2 days** and 90th percentile is **23.1 days** (overall late rate: **8.13%**).



### 3. Revenue growth was driven by order volume; AOV stayed flat
- Consistent operational data starts in **January 2017** (750 orders, BRL `127,482.37`).
- Peak occurs in **November 2017** (Black Friday): 7,289 orders, BRL `1,153,364.20` (**+53.5% MoM** vs. October).
- Across 2017–2018 delivered orders (`n = 96,203`), gross revenue totals **BRL 15.37M** with a steady **AOV of 159.78 BRL** (median `105.28` BRL).

### 4. High shipping-cost share in bulky top categories

![Freight Share of Top-10 Revenue Categories](images/freight_share_top10.png)





- Top 10 categories generate **62.38%** of total revenue; top 3 (`health_beauty`, `watches_gifts`, `bed_bath_table`) account for **25.3%**.
- Shipping consumes **16.5%–19.1%** of total order value in `furniture_decor` (**19.1%**), `housewares` (**18.8%**), `garden_tools` (**17.0%**), and `bed_bath_table` (**16.5%**), versus only **7.8%** in `watches_gifts`.

### 5. Critically low customer retention (3.00% repeat buyers)

![Monthly Customer Retention Heatmap](images/cohort_retention_heatmap.png)





- Only **2,801** of **93,358** unique customers (`customer_unique_id`) placed more than one order (**3.00%** repeat rate).
- Month-1 cohort retention peaks at **0.72%** (`2017-10` cohort), dropping to **0.09%–0.45%** by Months 3–6.
- Average interval between repeat orders is **79.2 days**.

### 6. High seller concentration in São Paulo (SP)
- Just **10 sellers** (**0.34%** of the seller base) generate **12.93%** of total marketplace revenue.
- **9 of the top 10** sellers are located in **SP**; only #4 (`53243585`) operates from **BA** (348 orders, `230,797.02`).

## Business Recommendations
1. **Prioritize logistics SLAs in SP and RJ** to achieve the largest absolute reduction in late deliveries and 1★ reviews.
2. **Launch win-back CRM campaigns** (email/promo triggers) **45–60 days post-delivery** to lift repeat buyer rate above 3%.
3. **Renegotiate shipping terms for bulky categories** (`furniture_decor`, `housewares`, `garden_tools`, `bed_bath_table`), where freight eats 16.5%–19.1% of order value.
4. **Diversify the seller base** in key categories to reduce dependency on the top 10 SP-based sellers.

## Limitations
- Revenue and delivery metrics cover `delivered` orders only; **2016 data is incomplete** (`2016-09`: 1 order, `2016-11`: missing, `2016-12`: 1 order), so trend and statistical analyses focus on `2017-01`–`2018-08`.
- Observational data: late delivery strongly predicts lower ratings, though unmeasured confounders (product defects, seller responsiveness) may also contribute.
- All monetary values are in BRL; COGS and margins are unavailable, so financial metrics reflect gross revenue (`price + freight_value`).

## Repository Structure
- `build_db.py` — loads 9 raw CSV files into SQLite (`olist.db`)
- `analysis.sql` — 6 annotated SQL queries covering revenue, categories, logistics, reviews, retention, and sellers
- `export_bi_mart.py` — builds the clean denormalized BI table (`olist_bi_mart.csv`)
- `olist_dashboard.pbix` — interactive Power BI Desktop dashboard
- `olist_eda_and_stats.ipynb` — Python EDA, cohort retention heatmap & hypothesis testing notebook
- `README.md` — full English case study (Russian version available in `readme_ru.md`)
