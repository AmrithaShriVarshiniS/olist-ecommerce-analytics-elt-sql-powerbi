<img src="assets/readme/hero.svg" width="100%" alt="Olist E-Commerce Analytics Hero Banner">

---

## 📌 Project Overview

An end-to-end data engineering and business intelligence portfolio project analyzing **99,441 orders** from the **Olist Brazilian E-Commerce** marketplace (Sep 2016 – Aug 2018). The project covered the complete analytics lifecycle — from raw data ingestion and rigorous multi-stage validation in PostgreSQL, through relational schema design and query optimization, to interactive executive dashboard storytelling in Power BI.

> **Executive Summary:** Olist demonstrated strong revenue growth despite periodic fluctuations. Revenue was concentrated in three states and was largely driven by a relatively small number of sellers and product categories. The marketplace served both value-oriented and premium customers, while maintaining strong operational performance and high customer satisfaction. However, customer retention emerged as a key challenge, with 97% of customers making only a single purchase.

---

## 🛠️ Tech Stack

| Tool | Purpose |
|---|---|
| **PostgreSQL 18** | Database engine — ELT pipeline, data cleaning & validation, data modeling, query optimization & 30 business queries (SQL) |
| **Power BI Desktop** | Interactive dashboards, data visualization, calculated columns & KPI measures (DAX) |

---

## 📁 Repository Structure

```
olist-ecommerce-analytics-elt-sql-powerbi/
│
├── olist_dataset/                  # Raw CSV source files (9 datasets)
│   ├── olist_customers_dataset.csv
│   ├── olist_sellers_dataset.csv
│   ├── olist_products_dataset.csv
│   ├── olist_orders_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_geolocation_dataset.csv
│   └── product_category_name_translation.csv
│
├── olist_project.sql               # Full PostgreSQL script (ELT + Schema + 30 Queries)
├── Olist_project.pbix              # Power BI Dashboard (3 pages)
└── README.md
```

---

## ⚙️ Data Engineering & ELT Pipeline Workflow

The data pipeline followed an in-database **Extract → Load → Transform (ELT)** architecture with deep pre-cleaning validation and execution plan optimization:

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│   1. EXTRACT    │  ──►  │    2. LOAD      │  ──►  │  3. VALIDATE    │
│ Raw Kaggle CSVs │       │ Staging Tables  │       │ Pre-Cleaning    │
│  (9 Datasets)   │       │ (All TEXT Type) │       │ Loss & Regex    │
└─────────────────┘       └─────────────────┘       └────────┬────────┘
                                                             │
┌─────────────────┐       ┌─────────────────┐       ┌────────▼────────┐
│ 6. OPTIMIZATION │  ◄──  │ 5. DATA MODEL   │  ◄──  │  4. TRANSFORM   │
│ Indexing Strategy       │ Schema Design   │       │ Type Casting    │
│ EXPLAIN ANALYZE │       │ 7 PKs & 6 FKs   │       │ 9 Clean Tables  │
└────────┬────────┘       └─────────────────┘       └─────────────────┘
         │
         ▼
┌─────────────────┐       ┌────────────────────────┐
│ 7. INTEGRITY    │  ──►  │ 8. BUSINESS ANALYTICS  │
│ Pre-Analysis    │       │ 30 SQL Queries &       │
│ Cross-Join Test │       │ Power BI Storytelling  │
└─────────────────┘       └────────────────────────┘
```

### Engineering Rigor & Pipeline Highlights

* **Raw Staging & Ingestion:** 9 datasets were ingested into unconstrained `TEXT` staging tables using PostgreSQL `COPY` to prevent ingestion-time type failures.
* **Pre-Cleaning Validation:**
  * *Row-Loss Analysis:* Evaluated potential data loss across primary keys and critical business metrics to ensure complete data retention.
  * *Format Validation:* Validated date formats, numeric fields, and coordinate patterns using regex checks before transformation.
* **Transformation & Type Casting:** Staging data was cleaned and cast into 9 production tables (`_clean` suffix) with native `TIMESTAMP`, `INT`, and `NUMERIC` types.
* **Relational Schema Modeling:** Verified duplicate-free primary keys and confirmed zero orphan records across all relationships using `EXCEPT` queries before enforcing **7 Primary Keys** and **6 Foreign Keys**.
* **Query Optimization & `EXPLAIN ANALYZE`:**
  * Primary keys automatically generated B-Tree indexes; secondary indexes were created on high-frequency filters (`idx_order_status`, `idx_order_purchase_ts`).
  * **Execution Plan Study:** PostgreSQL actively used **Index Scans** for selective conditions (e.g., `order_status = 'canceled'`, timestamp ranges, and `LIMIT` queries), while intentionally applying **Sequential Scans (`Seq Scan`)** for low-selectivity/aggregation queries (`order_status = 'delivered'` spanning ~97% of rows) to minimize I/O cost.
* **Join Integrity Verification:** Cross-table join mappings were validated before analytical querying, revealing that 768 delivered orders had no associated review records without breaking referential integrity.

---

## 🗄️ Database Schema & Data Modeling

The underlying **PostgreSQL database** utilizes a normalized relational schema with primary and foreign key constraints enforcing referential integrity. In **Power BI**, the data is modeled as a **Star/Snowflake hybrid semantic model** with selective bidirectional cross-filtering context propagation:

```
[ category_translation ] (1)
           │
           ▼ (*)
[ products_clean       ] (1) ──┐
                               ▼ (*)
[ sellers_clean        ] (1) ──► [ order_items_clean ] (*) 
                                          │
                                          ▼ (1)
[ customers_clean      ] (1) ────► [   orders_clean    ] (Central Hub)
                                    │             │
                            (1) ──► │             │ ◄── (1)
                                    ▼ (*)         ▼ (*)
                           [ payments_clean ]  [ reviews_clean ]

────────────────────────────────────────────────────────────────────────
* Standalone Spatial Table: [ geolocation ] (Brazilian zip code & coordinate reference)
```

<img src="assets/readme/powerbi_model.png" width="100%" alt="Power BI Star and Snowflake Semantic Model View">

**Post-Cleaning Table Volume & Entity Roles:**

| Table | Records | Role in Architecture |
|---|---|---|
| `orders_clean` | 99,441 | Central Fact Table |
| `order_items_clean` | 112,650 | Line-Item Fact Table (Bridge) |
| `payments_clean` | 103,886 | Payment Transaction Fact Table |
| `reviews_clean` | 99,224 | Customer Review Fact Table |
| `customers_clean` | 99,441 | Dimension Table (Star branch) |
| `products_clean` | 32,951 | Normalized Dimension Table (Snowflake branch) |
| `sellers_clean` | 3,095 | Dimension Table (Snowflake branch) |

---

## 📊 Business Analysis — 30 SQL Queries

30 business questions were answered across 9 analytical categories:

| # | Category | Core Questions & Methodologies |
|---|---|---|
| 1 | **Revenue Analysis** | Total gross revenue, monthly trends, peak revenue periods, non-delivered order value, AOV |
| 2 | **Customer Analysis** | Unique customer reach, repeat vs. one-time buyer distribution, customer revenue concentration |
| 3 | **Order & Sales Analysis** | Fulfillment status breakdown, basket size (items/order), order value distribution (Anchor Method) |
| 4 | **Product Analysis** | Top revenue categories, category volume ranking, product-level sales frequency |
| 5 | **Seller Analysis** | Seller revenue ranking, volume distribution, average revenue per seller (skew analysis) |
| 6 | **Payment Analysis** | Payment method market share, AOV by payment method, installment behavior |
| 7 | **Review & Satisfaction** | Review score distribution, order value vs. rating correlation, seller rating distribution |
| 8 | **Delivery Analysis** | Average delivery duration, late delivery rate, delivery delay vs. review score impact |
| 9 | **Advanced / High Impact** | Month-over-Month (MoM) revenue growth rate (`LAG`), customer retention rate, Pareto analysis (top 20% products), revenue by state |

---

## 🔍 Key SQL Findings

### Revenue
- Gross revenue totalled **R$15.84M** across the available transaction period (Sep 2016–Aug 2018).
- Monthly revenue grew from ~R$127K in Jan 2017 to generally exceeding **R$1M/month** during 2018.
- **November 2017** recorded the highest monthly revenue at **~R$1.18M**.
- AOV was **R$160.58**; median order value was **R$105.29** — a right-skewed spending distribution.
- **R$423.8K** (~2.6% of gross value) was tied to non-delivered orders.
- **3 states (SP, RJ, MG)** accounted for **62% of total revenue**; São Paulo alone represented 37%.

### Customers
- Olist served **96,096 unique customers** across 27 Brazilian states.
- **97% of customers made only one purchase**, producing a **3.12% repeat customer retention rate**.
- No individual customer contributed more than **0.1% of total revenue** — indicating low customer dependency risk.

### Products & Sellers
- The top **10% of product categories** generated **50% of revenue and orders** (*Health & Beauty*, *Watches & Gifts*, *Bed & Bath* leading).
- The top **20% of products** (6,590 items) generated **73.57%** of delivered revenue.
- The top **4.44% of sellers with delivered-order activity** (132 of 2,970 sellers; 3,095 registered total) generated **~50% of delivered revenue**; the top **0.98% (29 sellers)** alone drove **~25%**.
- Seller order concentration closely mirrored seller revenue concentration — indicating significant supply-side concentration.

### Payments
- **Credit cards** accounted for **73.92%** of payment-method usage with the highest AOV at **R$166.12** and an average of **3.51 installments**.
- **Boleto** represented **19.04%** of payment-method usage.
- Together, credit card and boleto accounted for **~93%** of all payment usage.

### Customer Satisfaction
- **~75% of orders** received 4 or 5 stars; **57%** received 5-star ratings.
- **11.5% of orders** received 1-star ratings — a meaningful volume of negative experiences.
- **81% of active sellers** maintained average ratings of 4–5 stars.
- Higher-value orders did **not** correlate with higher review scores — orders rated 1–2 stars had higher AOVs (R$195, R$172) than 5-star orders (R$151), suggesting that higher-value orders may have been associated with similar or higher customer expectations.

### Operations
- **97%** of orders were successfully delivered.
- Average delivery duration was **11 days**; **91.89% of delivered orders** arrived on or before the estimated date.
- Late deliveries averaged a review score of **2.57** vs. **4.29** for on-time deliveries — a **40% decline**.

---

## 💡 Executive Insights & Strategic Business Analysis

The 30 SQL business queries were synthesized into **3 Core Strategic Pillars**:

### 1. 💰 How was revenue generated, and what factors drove it?
* **Marketplace Expansion & Stability:** Gross revenue reached **R$15.84M** across the available transaction period (Sep 2016–Aug 2018). Monthly revenue expanded from ~R$127K in Jan 2017 to generally exceeding **R$1M/month** during 2018, with November 2017 recording the highest monthly revenue at R$1.18M.
  * *Data Caveat:* Boundary months (Sep/Dec 2016) contained partial records; trailing records from September 2018 onwards were excluded from the analysis window.
* **AOV vs. Median Skew (Spending Distribution):** Mean AOV stood at **R$160.58**, but the median order value was substantially lower at **R$105.29** (right-skewed distribution). Demand clustered heavily in Core Low (R$51–100 with 30K orders) and Elite orders (R$200+ with 20K orders).
* **Customer Diversification:** No single customer accounted for more than **0.1% of total revenue** (highest single customer: R$13.7K), indicating low customer dependency risk.
* **Marketplace Concentration (Pareto Dynamics):**
  * **Sellers:** Top 4.44% of sellers with delivered-order activity (132 of 2,970 sellers; 3,095 registered total) generated **50% of delivered revenue**; the top 0.98% (29 sellers) alone drove 25%.
  * **Categories:** Top 10% of categories drove **50% of revenue and orders** (*Health & Beauty*, *Watches & Gifts*, *Bed & Bath* led).
  * **Products:** Top 20% of products (6,590 items) generated **73.57% of delivered revenue**.
* **Geographic Clustering:** **3 states (SP, RJ, MG) accounted for 62% of revenue** (São Paulo alone represented 37%).
* **Payment Dynamics:** Credit cards dominated (**74% share**, R$167 AOV) and were the sole method utilizing installments (**3.5 avg installments**).


### 2. 👥 How did customer satisfaction & loyalty perform?
* **High Overall Sentiment:** **~75% of orders received 4 or 5 stars** (57% rated 5 stars), and **81% of active sellers** maintained an average rating of 4–5 stars.
* **The Retention Challenge:** **97% of customers were one-time purchasers**, resulting in a **3.12% repeat customer retention rate** (avg 1.03 orders/customer).
* **The High-Value Order Paradox:** Higher-value orders did *not* receive higher review scores. Orders rated 1 and 2 stars had higher average order values (**R$195** and **R$172**) than 5-star orders (**R$151**), suggesting that higher-value orders may have been associated with similar or higher customer expectations.


### 3. 🚚 How efficiently did Olist's operations perform?
* **Fulfillment Performance:** **97% of orders** were successfully delivered, with non-delivered orders representing only **R$423.8K** (~2.6% of gross value).
* **On-Time Reliability:** Average delivery duration was **11 days**, with **91.89% of delivered orders arriving on or before the estimated date**.
* **Delivery Delay Impact:** Delivery delays showed a strong association with lower customer ratings:
  * **On-time / Early Deliveries:** Average Review Score = **4.29 / 5.0**
  * **Late Deliveries:** Average Review Score dropped to **2.57 / 5.0** (a 40% decline)

---

## 📈 Power BI Dashboard & DAX Modeling

The Power BI report (`Olist_project.pbix`) was structured into **3 interactive executive pages** styled with an executive dark theme, custom card containers, and data labels:

### 1. Revenue Growth & Market Overview
<img src="assets/screenshots/page1_revenue.png" width="100%" alt="Revenue Growth & Market Overview">

* **Executive KPIs:** Total Revenue (R$15.84M) · Total Orders (99K) · AOV (R$161) · Total Customers (96K) · Delivered Revenue (R$15.42M in delivered revenue — *97% Order Fulfillment Rate*)
* **Interactive Visuals:**
  * **Monthly Revenue Trend:** Line chart tracking revenue expansion from Jan 2017 to Aug 2018 with milestone data labels.
  * **Revenue Contribution by States:** Ranked horizontal bar chart highlighting geographic concentration (SP at 37.38%, RJ at 13.44%, MG at 11.72%).
  * **Customer Revenue Diversification:** Bar chart demonstrating long-tail customer distribution with no individual customer exceeding 0.1% of revenue.
  * **Payment Method Dynamics:** Structured matrix breaking down Order Count %, AOV, and Average Installments across payment channels.
  * **Time Intelligence Filter:** Interactive hierarchical Year/Month slicer.

### 2. Customer Satisfaction & Operational Performance
<img src="assets/screenshots/page2_customer.png" width="100%" alt="Customer Satisfaction & Operational Performance">

* **Executive KPIs:** Customer Retention Rate (3.12%) · On-Time Delivery Rate (91.89%) · Total Sellers (3K) · Avg Review Score (4.09)
* **Interactive Visuals:**
  * **Review Distribution by Orders:** 5-point rating volume distribution (57K 5-star orders vs. 11K 1-star orders).
  * **Seller Rating Distribution:** Count of active sellers grouped by their average review rating (1,572 sellers maintaining 4-star averages).
  * **Delivery Performance vs. Review Scores:** Clustered column chart demonstrating the direct operational impact of delivery delays (4.29 average rating for on-time/early deliveries vs. 2.57 for late deliveries — a 40% decline).

### 3. Partner & Product Category Concentration
<img src="assets/screenshots/page3_concentration.png" width="100%" alt="Partner & Product Category Concentration">

* **Executive KPIs:** Total Sellers (3K) · Total Product Categories (74) · Total Revenue (R$15.84M) · Total Orders (99K)
* **Interactive Visuals:**
  * **Product Revenue Concentration (Pareto Analysis):** Line and clustered column chart mapping the 80/20 distribution across English-translated product categories, with *Health & Beauty*, *Watches & Gifts*, and *Bed & Bath* leading the cumulative curve.
  * **Seller Revenue Concentration (50/50 Split):** Clustered bar visual illustrating supply-side concentration: the **Top 4.4% of sellers (132 sellers)** generated the same 50% revenue share as the **Remaining 95.6% of sellers (2,838 sellers)** combined.

### Core DAX Formulas

| Metric / Column | Type | Table | DAX Formula / Business Logic |
|---|---|---|---|
| **Fulfillment Status** | Calculated Column | `orders_clean` | `IF(order_status <> "delivered", "Pending", IF(delivered_date <= estimated_date, "On-Time / Early", "Late"))` |
| **Seller Avg Rating** | Calculated Column | `sellers_clean` | `ROUND(CALCULATE(AVERAGE(reviews_clean[review_score])), 0)` *(Enabled via bidirectional relationship)* |
| **Product Cumulative Revenue %** | Measure | `category_translation_clean` | Running total DAX using `ALLSELECTED(category_translation_clean[product_category_name_english])` and `FILTER` against `[Total Revenue]` |
| **Delivered Revenue** | Measure | `orders_clean` | `CALCULATE([Total Revenue], orders_clean[order_status] = "delivered")` |

---

## 🧰 Technical Skills Demonstrated

| Domain | Skills |
|---|---|
| **Data Engineering** | ELT pipeline design, PostgreSQL data ingestion (`COPY`), data cleaning, regex validation, data transformation, relational schema design, referential integrity validation |
| **SQL** | Multi-table JOINs, aggregations (`GROUP BY`, `HAVING`), subqueries, CTEs, window functions (`LAG`), date/time analysis, conditional logic (`CASE`), percentage calculations, Month-over-Month growth analysis, customer segmentation, Pareto analysis, `EXPLAIN ANALYZE` execution plan optimization |
| **Data Modeling** | Star/Snowflake hybrid schema design, Primary Key & Foreign Key enforcement, bridge table design, B-Tree indexing, sequential vs. index scan analysis |
| **Power BI & DAX** | Data modeling & bidirectional relationships, DAX measures (`ALLSELECTED`, `FILTER`, `DIVIDE`, `CALCULATE`), calculated columns, KPI cards, interactive slicers, trend analysis, geographic visualization, Pareto charts, business storytelling |

---

## 📂 Data Source

* **Dataset:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — Kaggle
* **Time Period:** September 2016 – August 2018
* **Scope:** 99,441 orders · 96,096 unique customers · 32,951 products · 3,095 sellers · 27 Brazilian states

---

## 🏁 Executive Conclusion

The Olist E-Commerce analysis demonstrated strong historical revenue growth and operational performance over the September 2016 – August 2018 period, while revealing significant opportunities in customer retention, supply-side concentration, and delivery reliability.

| Dimension | Finding |
|---|---|
| **Revenue** | Grew from ~R$127K/month (Jan 2017) to generally exceeding **R$1M/month** during 2018 — totalling **R$15.84M** |
| **Customer Base** | Highly diversified with low customer dependency risk, but **97% of customers never returned** — the most significant business risk identified |
| **Supply Concentration** | Top 4.44% of sellers with delivered-order activity (132 of 2,970) and top 10% of categories drove **50% of delivered revenue** — meaningful supply-side concentration |
| **Operations** | **97% order delivery fulfillment rate** (R$15.42M in delivered revenue) and **91.89% on-time delivery rate** — late deliveries strongly associated with a 40% decline in customer satisfaction scores |

This project demonstrated how an end-to-end analytics workflow — from raw data ingestion and ELT validation in PostgreSQL, through relational schema design and SQL-driven business intelligence, to interactive Power BI storytelling — can transform raw transactional data into validated data models and actionable business insights.
