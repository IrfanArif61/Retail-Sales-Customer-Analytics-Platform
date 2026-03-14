# End-to-End Retail Sales Analytics Platform

An end-to-end retail analytics project built with **Python, PostgreSQL, and Power BI** to analyze sales performance, customer behavior, product trends, and geographic revenue distribution across **1M+ e-commerce transactions**.

This project simulates how retail analysts and business intelligence teams monitor:
- revenue trends and seasonality
- returns impact on profitability
- customer concentration and lifetime value
- product performance and Pareto (80/20) distribution
- geographic revenue breakdown

---

## Project Overview

The platform ingests raw transactional data from the **Online Retail II dataset**, loads it into a PostgreSQL data warehouse, transforms it through a star schema, and delivers interactive dashboards in Power BI.

### Key Capabilities
- Chunked CSV ingestion pipeline with schema validation
- SQL-based warehouse with fact and dimension tables
- Data quality checks — deduplication, cancellation removal, return flagging
- Analytical KPI views for BI consumption
- 5-page Power BI dashboard suite for executive reporting

---

## Tech Stack

- **Python** — data ingestion, validation, exploratory analysis
- **PostgreSQL / Neon** — raw warehouse, analytics layer, KPI views
- **SQL** — star schema design, transformations, KPI calculations
- **Power BI** — interactive dashboards and DAX measures
- **VS Code** — development environment
- **Git** — version control

---

## Architecture

![Project Structure](screenshots/Project-Structure.png)

```
Raw CSV (Online Retail II)
      ↓
Python Ingestion (chunked loading + schema validation)
      ↓
PostgreSQL — Raw Layer
  - raw.online_retail_ii
      ↓
SQL Transformation Layer
  - deduplication
  - cancellation removal
  - return flagging
  - line revenue calculation
      ↓
PostgreSQL — Analytics Layer (Star Schema)
  - analytics.fact_order_lines
  - analytics.dim_products
  - analytics.dim_customers
      ↓
PostgreSQL — KPI Views
  - analytics.kpi_daily_sales
  - analytics.kpi_monthly_sales
  - analytics.kpi_country_sales
      ↓
Power BI Dashboards
```

---

## Data Model

![Star Schema Data Model](screenshots/data_model.png)

### Fact Table

`analytics.fact_order_lines` — core transactional fact table

| Column | Description |
|---|---|
| `invoice_no` | Invoice identifier |
| `stock_code` | Product stock code |
| `description` | Product description |
| `quantity` | Quantity ordered (negative = return) |
| `invoice_ts` | Invoice timestamp |
| `unit_price` | Unit price |
| `customer_id` | Customer identifier |
| `country` | Country of sale |
| `is_return` | Return flag |
| `is_cancellation` | Cancellation flag |
| `line_revenue` | Line-level revenue (quantity × unit_price) |

### Dimension Tables

`analytics.dim_products`

| Column | Description |
|---|---|
| `stock_code` | Product stock code (PK) |
| `product_name` | Cleaned product name |

`analytics.dim_customers`

| Column | Description |
|---|---|
| `customer_id` | Customer identifier |
| `first_purchase_ts` | First purchase timestamp |
| `last_purchase_ts` | Last purchase timestamp |
| `total_orders` | Lifetime order count |
| `lifetime_revenue` | Lifetime revenue |

### KPI Views (Semantic Layer)

* `analytics.kpi_daily_sales` — daily orders, customers, net revenue, returns
* `analytics.kpi_monthly_sales` — monthly net revenue and returns
* `analytics.kpi_country_sales` — revenue and orders by country

---

## Business Metrics Implemented

### Revenue Metrics
* Net Revenue
* Returns Revenue
* Return Rate (%)
* Net Revenue After Returns
* Average Order Value (AOV)
* Year-over-Year (YoY) Growth

### Customer Metrics
* Active Customers
* Average Revenue per Customer (ARPC)
* Average Orders per Customer
* Top 10 Customer Revenue Share (%)

### Product Metrics
* Top Products by Net Revenue
* Top Product Revenue Share (%)
* Pareto (80/20) Cumulative Revenue Analysis

### Geographic Metrics
* Revenue by Country
* UK Revenue Percentage
* UK vs Rest of World Split

> See [`metrics.md`](metrics.md) for detailed metric definitions, DAX logic, and business interpretations.

---

## Dashboard Pages

### 1. Executive Overview

![Executive Overview Dashboard](screenshots/executive.png)

High-level business snapshot with:

* **Net Revenue** — £19.01M
* **Total Orders** — 48K
* **Active Customers** — 5,940
* **Average Order Value** — £393.10
* **Returns Impact** — -£1.46M
* **Returns Rate** — 7.69%
* Net Revenue Trend (Monthly)
* Revenue by Country (Top Markets)
* Revenue Split — UK vs Rest of World (85% / 15%)
* Country Filter for drill-down analysis

---

### 2. Revenue Trend & Returns

![Revenue Trend & Returns Dashboard](screenshots/revenue_returns.png)

Revenue stability and return impact analysis with:

* **Returns Revenue** — -£1.26M
* **Return Rate** — 7.7%
* **Net Revenue After Returns** — £17.55M
* Revenue vs Returns Impact (Monthly) — dual-axis trend chart
* Date range filtering (Dec 2009 — Dec 2011)

This page isolates revenue leakage from returns and highlights how return patterns evolve over time.

---

### 3. Customer Insights

![Customer Insights Dashboard](screenshots/customer_insights.png)

Customer concentration and purchasing behavior analysis:

* **Active Customers** — 5,878
* **Avg Revenue per Customer** — £3.20K
* **Avg Orders per Customer** — 8.14
* **Top 10 Revenue Share** — 16.04% of total revenue
* Top 10 Customers by Lifetime Revenue — bar chart

This analysis reveals revenue concentration risk — 16% of revenue comes from just 10 customers.

---

### 4. Product Performance

![Product Performance Dashboard](screenshots/product_performance.png)

Product revenue drivers and concentration analysis:

* **Net Revenue** — £19M
* **Total Orders** — 48K
* **Products Sold** — 4,760 unique SKUs
* **Top Product Share** — 1.65%
* Top 5 Products by Net Revenue — bar chart
* Top 10 vs Others Revenue Share — donut chart (Top 10: 9%, Others: 91%)
* Products Detail — table with revenue, orders, avg unit price
* **Pareto Analysis** — cumulative revenue share (Top 20 products)

The results demonstrate a classic Pareto distribution across a fragmented product portfolio.

---

### 5. Geography Overview

![Geography Overview Dashboard](screenshots/geography.png)

Geographic revenue distribution analysis:

* **Total Countries** — 43
* **Total Revenue** — £19.01M
* **UK Revenue** — £17.41M
* **UK Revenue %** — 85.03%
* Revenue by Country — horizontal bar chart
* Country Performance Breakdown — detailed table with net revenue and orders

The analysis confirms heavy reliance on the UK market, with EIRE, Netherlands, Germany, and France as secondary markets.

---

## Project Structure

```
end-to-end-retail/
│
├── data/
│   ├── raw/                # raw CSV dataset (Online Retail II)
│   ├── clean/              # cleaned intermediate data
│   └── analytics/          # analytics-ready exports
│
├── scripts/
│   ├── 01_ingest_raw/      # Python ingestion pipeline
│   │   ├── 01a_test_connection.py
│   │   ├── 01b_truncate_table.py
│   │   └── 01c_load_chunks.py
│   └── 02_light_eda.py     # exploratory data analysis
│
├── sql/
│   ├── 00_create_raw.sql           # raw schema + table creation
│   ├── 01_quality_checks.sql       # data quality validation
│   ├── 02_build_analytics.sql      # star schema + KPI views
│   └── final.sql                   # consolidated build script
│
├── screenshots/            # Power BI dashboard screenshots
├── docs/                   # architecture diagram, data dictionary
│
├── README.md
├── metrics.md              # business metric definitions & logic
├── requirements.txt
└── .gitignore
```

---

## How to Run

### 1. Clone the repository

```bash
git clone <your-repo-link>
cd end-to-end-retail
```

### 2. Create and activate virtual environment

```bash
python -m venv .venv
.venv\Scripts\activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables

Create a `.env` file in the project root:

```env
PG_HOST=your_host
PG_PORT=5432
PG_DB=retail_analytics_db
PG_USER=your_user
PG_PASSWORD=your_password
```

### 5. Build database objects

Run the SQL scripts in order in pgAdmin or your PostgreSQL client:

1. `sql/00_create_raw.sql` — create raw schema and table
2. `sql/01_quality_checks.sql` — validate raw data

### 6. Run the ingestion pipeline

```bash
python scripts/01_ingest_raw/01a_test_connection.py
python scripts/01_ingest_raw/01c_load_chunks.py
```

### 7. Build the analytics layer

Run in pgAdmin:

3. `sql/02_build_analytics.sql` — build star schema, KPI views, and validation checks

> Alternatively, run `sql/final.sql` for a single consolidated build.

### 8. Open the Power BI dashboard

Connect Power BI to the PostgreSQL KPI views and explore the 5 dashboard pages.

---

## Key Outcomes

* Built a complete retail analytics pipeline from raw CSV ingestion to executive BI dashboards
* Processed **1,000,000+ transactional records** across 43 countries
* Designed a **star schema** with fact and dimension tables optimized for analytical queries
* Implemented **10+ business KPIs** including revenue, returns, customer lifetime value, and Pareto analysis
* Built a **5-page Power BI dashboard** covering executive overview, revenue trends, customer insights, product performance, and geographic analysis
* Applied a layered architecture: raw → analytics → KPI views → Power BI

---

## Example CV Bullet

Built an end-to-end **Retail Sales Analytics Platform** using **Python, PostgreSQL, and Power BI** to analyze **1M+ e-commerce transactions** across 43 countries; designed a **star schema warehouse** with automated ingestion pipeline and implemented **revenue, returns, customer lifetime value, and Pareto analytics** across a 5-page executive dashboard suite.

---

## Future Improvements

* Add **RFM segmentation** (Recency, Frequency, Monetary) for customer classification
* Implement **cohort analysis** to track customer retention over time
* Build **demand forecasting** using time-series models
* Add **basket analysis** (market basket / association rules) for cross-sell insights
* Automate the pipeline with **scheduled refresh** (e.g., Airflow or cron)
* Deploy the database and dashboard to a **cloud environment**
* Add a **Revenue Trend & Returns** deep-dive with moving averages and anomaly detection

---

## Author

**Irfan Arif**
MSc FinTech & Trading | BSCS
Focused on data analytics, business intelligence, and end-to-end data pipelines
