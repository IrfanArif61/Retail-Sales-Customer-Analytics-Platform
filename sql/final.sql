CREATE SCHEMA IF NOT EXISTS raw;

DROP TABLE IF EXISTS raw.online_retail_ii;

CREATE TABLE raw.online_retail_ii (
  invoice_no     TEXT,
  stock_code     TEXT,
  description    TEXT,
  quantity       INTEGER,
  invoice_ts     TIMESTAMP,
  unit_price     NUMERIC(10, 2),
  customer_id    BIGINT,
  country        TEXT,
  _ingested_at   TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_raw_or_invoice_ts ON raw.online_retail_ii (invoice_ts);
CREATE INDEX IF NOT EXISTS idx_raw_or_customer  ON raw.online_retail_ii (customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_or_invoice   ON raw.online_retail_ii (invoice_no);


--Create analytics schema
CREATE SCHEMA IF NOT EXISTS analytics;
--Define cleaning rules
-- Rules we will apply in analytics:
-- 1) Remove cancellations (invoice_no LIKE 'C%')
-- 2) Remove invalid prices (unit_price <= 0)
-- 3) Keep returns but flag them (quantity < 0)
-- 4) Deduplicate (keep one row)

--------------------Build Fact---------------------
--  analytics.fact_order_lines (CORE FACT TABLE)
DROP TABLE IF EXISTS analytics.fact_order_lines;

CREATE TABLE analytics.fact_order_lines AS
WITH base AS (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_ts,
        unit_price,
        customer_id,
        country,
        (quantity < 0) AS is_return,
        (invoice_no LIKE 'C%') AS is_cancellation,
        (quantity::numeric * unit_price) AS line_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY
                invoice_no,
                stock_code,
                invoice_ts,
                unit_price,
                quantity,
                customer_id,
                country
            ORDER BY invoice_ts
        ) AS rn
    FROM raw.online_retail_ii
),
clean AS (
    SELECT *
    FROM base
    WHERE rn = 1
      AND unit_price > 0
)
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_ts,
    unit_price,
    customer_id,
    country,
    is_return,
    is_cancellation,
    line_revenue
FROM clean;

CREATE INDEX IF NOT EXISTS idx_fact_lines_invoice_ts ON analytics.fact_order_lines (invoice_ts);
CREATE INDEX IF NOT EXISTS idx_fact_lines_customer  ON analytics.fact_order_lines (customer_id);
CREATE INDEX IF NOT EXISTS idx_fact_lines_invoice   ON analytics.fact_order_lines (invoice_no);
CREATE INDEX IF NOT EXISTS idx_fact_lines_stock     ON analytics.fact_order_lines (stock_code);

-- Quick validation checks
SELECT COUNT(*) AS rows_fact
FROM analytics.fact_order_lines;
-- check that cancellations & invalid prices & returns/cancellations are gone
SELECT SUM(
        CASE
            WHEN invoice_no LIKE 'C%' THEN 1
            ELSE 0
        END
    ) AS cancellation_rows,
    SUM(
        CASE
            WHEN unit_price <= 0 THEN 1
            ELSE 0
        END
    ) AS non_positive_price_rows
FROM analytics.fact_order_lines;
SELECT SUM(
        CASE
            WHEN is_return THEN 1
            ELSE 0
        END
    ) AS return_rows
FROM analytics.fact_order_lines;

UPDATE analytics.fact_order_lines
SET stock_code = UPPER(TRIM(stock_code))
WHERE stock_code IS NOT NULL;

--------------------Build Dimensions---------------------
-- analytics.dim_products (Products)
DROP TABLE IF EXISTS analytics.dim_products;

CREATE TABLE analytics.dim_products AS
SELECT
  UPPER(TRIM(stock_code)) AS stock_code,
  MAX(NULLIF(TRIM(description), '')) AS product_name
FROM analytics.fact_order_lines
WHERE stock_code IS NOT NULL
GROUP BY 1;

ALTER TABLE analytics.dim_products
ADD CONSTRAINT pk_dim_products PRIMARY KEY (stock_code);

CREATE INDEX IF NOT EXISTS idx_dim_products_stock ON analytics.dim_products(stock_code);

SELECT UPPER(stock_code), COUNT(*)
FROM analytics.dim_products
GROUP BY 1
HAVING COUNT(*) > 1;


-- analytics.dim_customers (Customers)
DROP TABLE IF EXISTS analytics.dim_customers;
CREATE TABLE analytics.dim_customers AS
SELECT customer_id,
    MIN(invoice_ts) AS first_purchase_ts,
    MAX(invoice_ts) AS last_purchase_ts,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(line_revenue) AS lifetime_revenue
FROM analytics.fact_order_lines
WHERE customer_id IS NOT NULL
GROUP BY customer_id;
CREATE INDEX IF NOT EXISTS idx_dim_customers_id ON analytics.dim_customers(customer_id);
-------------------------Create KPI tables/views for BI-----------------------
DROP VIEW IF EXISTS analytics.kpi_daily_sales;

CREATE VIEW analytics.kpi_daily_sales AS
SELECT
    invoice_ts::date AS sales_date,
    COUNT(DISTINCT invoice_no) FILTER (WHERE is_cancellation = FALSE) AS orders,
    COUNT(DISTINCT customer_id) FILTER (WHERE customer_id IS NOT NULL AND is_cancellation = FALSE) AS customers,
    SUM(line_revenue) FILTER (WHERE is_cancellation = FALSE) AS net_revenue,
    SUM(line_revenue) FILTER (WHERE is_return = TRUE) AS returns_revenue
FROM analytics.fact_order_lines
GROUP BY 1;

-- Country KPI
DROP VIEW IF EXISTS analytics.kpi_country_sales;

CREATE VIEW analytics.kpi_country_sales AS
SELECT
    country,
    SUM(line_revenue) FILTER (WHERE is_cancellation = FALSE) AS net_revenue,
    COUNT(DISTINCT invoice_no) FILTER (WHERE is_cancellation = FALSE) AS orders
FROM analytics.fact_order_lines
GROUP BY 1;

---------------Metrics Validation--------------
-- Net revenue & orders
SELECT SUM(line_revenue) AS net_revenue,
    COUNT(DISTINCT invoice_no) AS orders
FROM analytics.fact_order_lines;
-- Returns impact
SELECT SUM(line_revenue) AS returns_revenue
FROM analytics.fact_order_lines
WHERE is_return = TRUE;
-- Active customers
SELECT COUNT(DISTINCT customer_id) AS active_customers
FROM analytics.fact_order_lines
WHERE customer_id IS NOT NULL;
-- AOV sanity check
SELECT ROUND(
        SUM(line_revenue) / COUNT(DISTINCT invoice_no),
        2
    ) AS aov
FROM analytics.fact_order_lines;



SELECT
  SUM(CASE WHEN is_return THEN 1 ELSE 0 END) AS return_rows,
  SUM(CASE WHEN is_cancellation THEN 1 ELSE 0 END) AS cancellation_rows
FROM analytics.fact_order_lines;


CREATE VIEW analytics.kpi_monthly_sales AS
SELECT
    DATE_TRUNC('month', sales_date) AS month,
    SUM(net_revenue) AS net_revenue,
    SUM(returns_revenue) AS returns_revenue
FROM analytics.kpi_daily_sales
GROUP BY 1
ORDER BY 1;
