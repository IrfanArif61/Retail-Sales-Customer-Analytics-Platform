# Architecture Diagram

The following diagram shows the end-to-end data flow from raw CSV ingestion to Power BI dashboards.

```mermaid
flowchart TD
    A["📄 Raw CSV<br/>Online Retail II Dataset"] --> B["🐍 Python Ingestion<br/>Chunked Loading + Schema Validation"]
    B --> C["🗄️ PostgreSQL — Raw Layer<br/>raw.online_retail_ii"]
    C --> D["🔧 SQL Transformation<br/>Deduplication · Cancellation Removal<br/>Return Flagging · Revenue Calculation"]
    D --> E["⭐ Star Schema — Analytics Layer"]

    E --> F["📊 analytics.fact_order_lines<br/>Core Fact Table"]
    E --> G["📦 analytics.dim_products<br/>Product Dimension"]
    E --> H["👤 analytics.dim_customers<br/>Customer Dimension"]

    F --> I["📈 KPI Views — Semantic Layer"]
    I --> J["analytics.kpi_daily_sales"]
    I --> K["analytics.kpi_monthly_sales"]
    I --> L["analytics.kpi_country_sales"]

    J --> M["📊 Power BI Dashboards"]
    K --> M
    L --> M

    M --> N["Executive Overview"]
    M --> O["Revenue Trend & Returns"]
    M --> P["Customer Insights"]
    M --> Q["Product Performance"]
    M --> R["Geography Overview"]

    style A fill:#1a1a2e,stroke:#e94560,color:#fff
    style B fill:#1a1a2e,stroke:#0f3460,color:#fff
    style C fill:#16213e,stroke:#0f3460,color:#fff
    style D fill:#16213e,stroke:#0f3460,color:#fff
    style E fill:#0f3460,stroke:#e94560,color:#fff
    style F fill:#1a1a2e,stroke:#0f3460,color:#fff
    style G fill:#1a1a2e,stroke:#0f3460,color:#fff
    style H fill:#1a1a2e,stroke:#0f3460,color:#fff
    style I fill:#0f3460,stroke:#e94560,color:#fff
    style J fill:#1a1a2e,stroke:#0f3460,color:#fff
    style K fill:#1a1a2e,stroke:#0f3460,color:#fff
    style L fill:#1a1a2e,stroke:#0f3460,color:#fff
    style M fill:#e94560,stroke:#0f3460,color:#fff
    style N fill:#1a1a2e,stroke:#e94560,color:#fff
    style O fill:#1a1a2e,stroke:#e94560,color:#fff
    style P fill:#1a1a2e,stroke:#e94560,color:#fff
    style Q fill:#1a1a2e,stroke:#e94560,color:#fff
    style R fill:#1a1a2e,stroke:#e94560,color:#fff
```

## Layer Summary

| Layer | Purpose | Objects |
|---|---|---|
| **Raw** | Ingest and store raw transactional data | `raw.online_retail_ii` |
| **Analytics** | Clean, transform, and model into star schema | `fact_order_lines`, `dim_products`, `dim_customers` |
| **Semantic** | Pre-aggregated KPI views for BI | `kpi_daily_sales`, `kpi_monthly_sales`, `kpi_country_sales` |
| **Presentation** | Interactive dashboards | 5 Power BI pages |
