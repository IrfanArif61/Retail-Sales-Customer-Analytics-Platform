import os
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

load_dotenv()

CSV_PATH = os.path.join("data", "raw", "online_retail_II.csv")

PG_URL = (
    f"postgresql+psycopg2://{os.getenv('PG_USER')}:{os.getenv('PG_PASSWORD')}"
    f"@{os.getenv('PG_HOST')}:{os.getenv('PG_PORT')}/{os.getenv('PG_DB')}"
)

engine = create_engine(PG_URL)

required = {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"}

chunk_size = 50_000
total_rows = 0

for i, chunk in enumerate(pd.read_csv(CSV_PATH, chunksize=chunk_size)):
    if i == 0:
        missing = required - set(chunk.columns)
        if missing:
            raise ValueError(f"Missing columns in CSV: {missing}")
        print("✅ CSV schema OK")

    chunk = chunk.rename(columns={
        "Invoice": "invoice_no",
        "StockCode": "stock_code",
        "Description": "description",
        "Quantity": "quantity",
        "InvoiceDate": "invoice_ts",
        "Price": "unit_price",
        "Customer ID": "customer_id",
        "Country": "country",
    })

    for c in ["invoice_no", "stock_code", "description", "country"]:
        chunk[c] = chunk[c].astype("string").str.strip()

    chunk["invoice_ts"] = pd.to_datetime(chunk["invoice_ts"], errors="coerce")
    chunk["customer_id"] = pd.to_numeric(chunk["customer_id"], errors="coerce").astype("Int64")
    chunk["quantity"] = pd.to_numeric(chunk["quantity"], errors="coerce").astype("Int64")
    chunk["unit_price"] = pd.to_numeric(chunk["unit_price"], errors="coerce")

    chunk.to_sql(
        name="online_retail_ii",
        schema="raw",
        con=engine,
        if_exists="append",
        index=False,
        method="multi",
        chunksize=10_000,
    )

    total_rows += len(chunk)
    print(f" Chunk {i+1} loaded | rows so far: {total_rows:,}")

print(f"\n Done. Total rows loaded: {total_rows:,}")
