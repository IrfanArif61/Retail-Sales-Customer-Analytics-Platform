# Data Dictionary

This document describes all tables and views in the retail analytics data warehouse.

---

## Raw Layer

### `raw.online_retail_ii`

Raw ingestion table — loaded directly from the Online Retail II CSV via Python chunked ingestion.

| Column | Type | Description |
|---|---|---|
| `invoice_no` | TEXT | Invoice number (prefixed with 'C' for cancellations) |
| `stock_code` | TEXT | Product stock code |
| `description` | TEXT | Product description |
| `quantity` | INTEGER | Quantity ordered (negative values indicate returns) |
| `invoice_ts` | TIMESTAMP | Date and time of the transaction |
| `unit_price` | NUMERIC(10,2) | Unit price in GBP |
| `customer_id` | BIGINT | Customer identifier (nullable — guest orders) |
| `country` | TEXT | Country of the customer |
| `_ingested_at` | TIMESTAMP | Ingestion timestamp (auto-generated) |

**Indexes:** `invoice_ts`, `customer_id`, `invoice_no`

---

## Analytics Layer — Fact Table

### `analytics.fact_order_lines`

Core analytical fact table built from `raw.online_retail_ii` with cleaning rules applied:

1. Cancellations removed (`invoice_no LIKE 'C%'` flagged)
2. Invalid prices removed (`unit_price <= 0`)
3. Returns flagged (`quantity < 0`)
4. Duplicates removed (ROW_NUMBER deduplication)

| Column | Type | Description |
|---|---|---|
| `invoice_no` | TEXT | Invoice number |
| `stock_code` | TEXT | Product stock code (uppercased, trimmed) |
| `description` | TEXT | Product description |
| `quantity` | INTEGER | Quantity ordered |
| `invoice_ts` | TIMESTAMP | Transaction timestamp |
| `unit_price` | NUMERIC(10,2) | Unit price in GBP |
| `customer_id` | BIGINT | Customer identifier |
| `country` | TEXT | Country of sale |
| `is_return` | BOOLEAN | TRUE if quantity < 0 |
| `is_cancellation` | BOOLEAN | TRUE if invoice starts with 'C' |
| `line_revenue` | NUMERIC | Calculated: quantity × unit_price |

**Indexes:** `invoice_ts`, `customer_id`, `invoice_no`, `stock_code`

---

## Analytics Layer — Dimension Tables

### `analytics.dim_products`

Product dimension — one row per unique stock code.

| Column | Type | Description |
|---|---|---|
| `stock_code` | TEXT (PK) | Product stock code (uppercased, trimmed) |
| `product_name` | TEXT | Cleaned product name (MAX of non-empty descriptions) |

**Primary Key:** `stock_code`

---

### `analytics.dim_customers`

Customer dimension — aggregated customer-level metrics.

| Column | Type | Description |
|---|---|---|
| `customer_id` | BIGINT | Customer identifier |
| `first_purchase_ts` | TIMESTAMP | Date of first purchase |
| `last_purchase_ts` | TIMESTAMP | Date of most recent purchase |
| `total_orders` | INTEGER | Lifetime distinct order count |
| `lifetime_revenue` | NUMERIC | Lifetime total revenue |

---

## KPI Views (Semantic Layer)

### `analytics.kpi_daily_sales`

Daily aggregated KPI view for Power BI consumption.

| Column | Type | Description |
|---|---|---|
| `sales_date` | DATE | Transaction date |
| `orders` | INTEGER | Distinct order count (excluding cancellations) |
| `customers` | INTEGER | Distinct active customers (excluding cancellations) |
| `net_revenue` | NUMERIC | Net revenue (excluding cancellations) |
| `returns_revenue` | NUMERIC | Revenue from return transactions |

---

### `analytics.kpi_monthly_sales`

Monthly aggregated KPI view — built on top of `kpi_daily_sales`.

| Column | Type | Description |
|---|---|---|
| `month` | DATE | First day of the month |
| `net_revenue` | NUMERIC | Total net revenue for the month |
| `returns_revenue` | NUMERIC | Total returns revenue for the month |

---

### `analytics.kpi_country_sales`

Country-level KPI view for geographic analysis.

| Column | Type | Description |
|---|---|---|
| `country` | TEXT | Country name |
| `net_revenue` | NUMERIC | Net revenue (excluding cancellations) |
| `orders` | INTEGER | Distinct order count (excluding cancellations) |
