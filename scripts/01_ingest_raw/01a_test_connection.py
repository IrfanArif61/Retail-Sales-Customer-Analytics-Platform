import os
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

load_dotenv()

PG_URL = (
    f"postgresql+psycopg2://{os.getenv('PG_USER')}:{os.getenv('PG_PASSWORD')}"
    f"@{os.getenv('PG_HOST')}:{os.getenv('PG_PORT')}/{os.getenv('PG_DB')}"
)

engine = create_engine(PG_URL)

with engine.connect() as conn:
    print("DB connection OK:", conn.execute(text("SELECT 1")).scalar())
