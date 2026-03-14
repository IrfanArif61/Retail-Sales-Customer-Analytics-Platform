SELECT COUNT(*) AS total_rows
FROM raw.online_retail_ii;
SELECT MIN(invoice_ts) AS min_ts,
    MAX(invoice_ts) AS max_ts
FROM raw.online_retail_ii;