# Business Metrics & Analytical Logic

This document explains the core business metrics used across the dashboards and how they are calculated.

The goal is to demonstrate understanding of analytical logic — not just visualization.

---

## 1. Net Revenue

### Definition

Net Revenue represents total sales value after accounting for product quantities and unit price. Returns are included as negative values.

### Logic

```
Line Revenue = quantity × unit_price
```

```
Net Revenue = SUM(line_revenue)
```

Returns are captured as negative quantities in the dataset, which automatically reduce net revenue.

### Business Meaning

Net Revenue shows the true financial performance of the business after cancellations and returned orders.

---

## 2. Returns Revenue

### Definition

Revenue lost due to returned or cancelled orders.

### Logic

```
Returns Revenue = SUM(line_revenue WHERE quantity < 0)
```

### Business Meaning

This quantifies revenue leakage and helps evaluate return behavior impact.

---

## 3. Return Rate (%)

### Definition

Percentage of revenue lost due to returns.

### Logic

```
Return Rate % =
DIVIDE(
    ABS(Returns Revenue),
    Net Revenue
)
```

### Business Meaning

Indicates operational efficiency and product satisfaction.
High return rate may signal product issues, logistics problems, or customer dissatisfaction.

---

## 4. Active Customers

### Definition

Number of unique customers who made at least one purchase in the selected period.

### Logic

```
Active Customers = DISTINCTCOUNT(customer_id)
```

### Business Meaning

Measures customer engagement and demand health.

---

## 5. Average Revenue per Customer (ARPC)

### Definition

Average revenue generated per active customer.

### Logic

```
ARPC =
DIVIDE(
    Net Revenue,
    Active Customers
)
```

### Business Meaning

Indicates customer value and monetization strength.

---

## 6. Average Orders per Customer

### Definition

Average number of orders placed by each customer.

### Logic

```
Avg Orders per Customer =
DIVIDE(
    Total Orders,
    Active Customers
)
```

### Business Meaning

Shows purchasing frequency and repeat behavior.

---

## 7. Year-over-Year (YoY) Growth %

### Definition

Percentage growth in revenue compared to the previous year.

### Logic

```
YoY Growth % =
DIVIDE(
    Net Revenue - Net Revenue (Previous Year),
    Net Revenue (Previous Year)
)
```

### Business Meaning

Measures business expansion and trend sustainability.

---

## 8. Top 10 Customer Revenue Share %

### Definition

Percentage of total revenue contributed by the top 10 customers.

### Logic

```
Top 10 Revenue Share % =
DIVIDE(
    Revenue from Top 10 Customers,
    Total Revenue
)
```

### Business Meaning

Indicates revenue concentration risk.
High concentration means dependency on a small customer base.

---

## 9. Top 10 Product Revenue Share %

### Definition

Percentage of total revenue contributed by the top 10 products.

### Logic

```
Top 10 Product Share % =
DIVIDE(
    Revenue from Top 10 Products,
    Total Product Revenue
)
```

### Business Meaning

Helps identify core product drivers and dependency concentration.

## 10. Pareto Analysis (80/20 Rule)

### Definition

Pareto analysis evaluates whether a small percentage of products generate the majority of revenue.

### Logic

1. Rank products by revenue (descending)
2. Compute cumulative revenue
3. Calculate cumulative revenue percentage

Cumulative % =
DIVIDE(
Cumulative Product Revenue,
Total Product Revenue
)

### Business Meaning

Identifies whether ~20% of products generate ~80% of revenue.
Supports strategic inventory and marketing decisions.

# Analytical Model Design Notes

- Star schema implemented (Fact + Dimensions)
- Revenue calculated at line level
- Returns handled through negative quantities
- Aggregations created using daily and monthly views
- Power BI measures follow consistent naming conventions

This project demonstrates:

• Revenue modeling
• Customer analytics
• Product concentration analysis
• Return impact assessment
• Time-series growth logic
• Executive KPI reporting
