# Retail Sales & Customer Performance Analysis

> **Business question:** *Where is our revenue concentrated, where are we losing it, and where is the growth risk — so leadership knows where to act first?*

Acting as a data analyst for an online retailer ("the business"), I analysed **1M+ transactions across 43 countries (Dec 2009 – Dec 2011)** to give the leadership, commercial and customer teams a clear picture of revenue performance, returns leakage, customer concentration and product mix — and where to focus next.

*(Data: the public Online Retail II dataset, used as a representative stand-in for a real retailer's transactional data.)*

---

## Executive summary

The business generated **£19.0M in net revenue** from **48K orders** and **~5,900 active customers** — but that revenue is **fragile in three ways**, and each points to a clear action:

- **Returns are quietly costing ~£1.46M a year (a 7.69% return rate)** — the single biggest, most addressable leak in the P&L.
- **Revenue is dangerously concentrated:** the **top 10 customers alone drive 16%** of all revenue, and the **UK accounts for 85%** of sales across 43 countries — so the business is one or two lost accounts (or one soft UK quarter) away from a serious dip.
- **The product range is long-tail and fragmented:** **4,760 SKUs**, with the single best product only **1.65%** of revenue — so growth has to come from the *mix*, not one hero product.

**The headline recommendation:** prioritise a returns-reduction programme on the highest-return categories (the fastest £ win), put retention/【key-account protection around the top customers, and treat UK over-reliance as a strategic risk to diversify — not a strength.

---

## Northstar metrics

![Executive overview dashboard](screenshots/executive.png)

| Metric | Value | Why it matters |
|---|---|---|
| Net revenue | £19.0M | Overall scale of the business |
| Total orders | 48K | Demand volume |
| Active customers | ~5,900 | Customer base size |
| Average order value | £393 | Basket economics |
| Return rate | 7.69% (−£1.46M) | Direct profit leakage |
| Top-10 customer revenue share | 16% | Concentration / churn risk |
| UK share of sales | 85% | Geographic concentration risk |

---

## Insights deep-dive

Organised by the dimensions that matter to the business: **returns, customers, geography, and product mix.**

### 1. Returns are the biggest fixable leak — 7.69%, ~£1.46M
![Revenue vs returns](screenshots/revenue_returns.png)

Net revenue after returns lands at **£17.55M**, meaning returns strip **~£1.46M** off the top line at a **7.69% return rate**. Because this is recurring and tied to specific products/categories, it's the most *actionable* lever in the analysis — a few points of return-rate reduction flows straight to profit.

### 2. Revenue is concentrated in very few customers — top 10 = 16%
![Customer concentration](screenshots/customer_insights.png)

With ~5,900 active customers and **£3.2K average revenue per customer** over **~8 orders each**, the business looks healthy on average — but the **top 10 customers account for 16% of all revenue**. Losing even two or three of those accounts would create a visible revenue hole, so these relationships are a retention priority, not a given.

### 3. Demand is heavily UK-dependent
![Geography](screenshots/geography.png)

The **UK is 85% of revenue (£17.4M of £19.0M)** across 43 countries, with EIRE, Netherlands, Germany and France as distant secondary markets — a clear geographic concentration risk.

### 4. The product range is long-tail — no single hero SKU
![Product performance](screenshots/product_performance.png)

A classic **Pareto pattern** holds across the catalogue: **4,760 SKUs**, with the single best product accounting for just **1.65%** of revenue and the top 10 products together only ~9%. No one product carries the business, so growth depends on managing the *mix* and the cumulative Pareto leaders rather than betting on a single line.

---

## Recommendations (tied to the numbers)

1. **Launch a returns-reduction programme on the worst-offending categories.** Returns cost ~£1.46M/yr (7.69%); even cutting that to ~5% recovers roughly £500K of margin — the fastest, highest-confidence win.
2. **Protect and grow the top-10 accounts** (16% of revenue) with dedicated account management, and build a mid-tier customer-development plan to reduce dependence on so few names.
3. **Treat 85% UK reliance as a diversification target,** not a strength — prioritise the strongest secondary markets (EIRE, Netherlands, Germany) for targeted growth investment.
4. **Manage the long tail deliberately** — with the top product at only 1.65%, focus merchandising and stock decisions on the cumulative Pareto leaders rather than chasing a single hero SKU.

---

## How the analysis was built *(technical appendix)*

<details>
<summary>Pipeline, data model, and tools (click to expand)</summary>

Built with **Python, PostgreSQL and Power BI**. Raw transactional CSVs were ingested via a chunked Python pipeline with schema validation, loaded into a PostgreSQL warehouse, then transformed through a **star schema** (`fact_order_lines` + `dim_products`, `dim_customers`) with data-quality steps (deduplication, cancellation removal, return flagging). Analytical **KPI views** (daily/monthly/country sales) feed a **5-page Power BI dashboard**.

- **Code & SQL:** see `/scripts`, `/sql`
- **Metric definitions & DAX logic:** see [`metrics.md`](metrics.md)
- **Run instructions:** see [`SETUP.md`](SETUP.md)
- **Data model & architecture diagrams:** see `/docs`

*Scope note: built as a portfolio analysis on a public dataset; the "business" framing is illustrative.*
</details>

---

**Irfan Arif** — Data Analyst · MSc FinTech, BSc Computer Science
[LinkedIn](https://linkedin.com/in/irfanarif7) · [GitHub](https://github.com/IrfanArif61)
