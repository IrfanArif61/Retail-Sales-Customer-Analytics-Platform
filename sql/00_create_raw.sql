-- =========================================
-- Create raw schema and raw ingestion table
-- Project: End-to-End Retail Analytics
-- =========================================
CREATE SCHEMA IF NOT EXISTS raw;
DROP TABLE IF EXISTS raw.online_retail_ii;
CREATE TABLE raw.online_retail_ii (
    invoice_no TEXT,
    stock_code TEXT,
    description TEXT,
    quantity INTEGER,
    invoice_ts TIMESTAMP,
    unit_price NUMERIC(10, 2),
    customer_id BIGINT,
    country TEXT,
    _ingested_at TIMESTAMP DEFAULT NOW()
);
-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_raw_or_invoice_ts ON raw.online_retail_ii (invoice_ts);
CREATE INDEX IF NOT EXISTS idx_raw_or_customer ON raw.online_retail_ii (customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_or_invoice ON raw.online_retail_ii (invoice_no);