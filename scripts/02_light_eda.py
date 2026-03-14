import os
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

load_dotenv()

PG_URL = (
    f"postgresql+psycopg2://{os.getenv('PG_USER')}:{os.getenv('PG_PASSWORD')}"
    f"@{os.getenv('PG_HOST')}:{os.getenv('PG_PORT')}/{os.getenv('PG_DB')}"
)

engine = create_engine(PG_URL)

# Pull a small sample for EDA 
query = """
SELECT *
FROM raw.online_retail_ii
LIMIT 100_000;
"""

df = pd.read_sql(query, engine)

print("Rows loaded:", len(df))
print(df.head())
print(df.info())


missing = df.isna().sum().sort_values(ascending=False)
print("\nMissing values (top):\n", missing.head(10))

print("\nMissing % (top):\n", (missing / len(df) * 100).round(2).head(10))

# 2C) Date range validation
print("\nInvoice date range:")
print(df["invoice_ts"].min(), "→", df["invoice_ts"].max())

# 2D) Quantity & price sanity checks
print("\nQuantity stats:")
print(df["quantity"].describe())

print("\nUnit price stats:")
print(df["unit_price"].describe())

print("\nNegative quantity rows (returns/refunds):", (df["quantity"] < 0).sum())
print("Zero or negative unit_price rows:", (df["unit_price"] <= 0).sum())

# 2E) Cancellation invoices check
print("\nInvoices starting with 'C' (cancellations):", df["invoice_no"].str.startswith("C").sum())

