"""Build clean SQLite DB (data/practice_project.db) and split CSVs from NSE 500 + Superstore."""
from pathlib import Path
import sqlite3
import pandas as pd

ROOT = Path(__file__).parent
DATA_DIR = ROOT / "data"
DB_PATH = DATA_DIR / "practice_project.db"

# 1. NSE 500 synthetic dataset (official Cynaris Practice Project download)
nse_df = pd.read_csv(DATA_DIR / "practice_nse500_companies_synthetic.csv")

# 2. Superstore raw CSV (contains Orders + appended People + Returns sections)
raw_ss = pd.read_csv(DATA_DIR / "superstore.csv", encoding="utf-8")

person_hdr = raw_ss.index[raw_ss["Row ID"] == "Person"][0]
returned_hdr = raw_ss.index[raw_ss["Row ID"] == "Returned"][0]

# Extract Orders (rows before 'Person' header)
orders = raw_ss.iloc[:person_hdr].copy()
orders.columns = [c.strip().lower().replace(" ", "_").replace("-", "_") for c in orders.columns]
orders["row_id"] = pd.to_numeric(orders["row_id"]).astype(int)
orders["postal_code"] = pd.to_numeric(orders["postal_code"], errors="coerce")  # preserves 11 real NULLs
orders["order_date_iso"] = pd.to_datetime(orders["order_date"], format="%m/%d/%Y").dt.strftime("%Y-%m-%d")
orders["ship_date_iso"] = pd.to_datetime(orders["ship_date"], format="%m/%d/%Y").dt.strftime("%Y-%m-%d")
orders["order_year"] = pd.to_datetime(orders["order_date"], format="%m/%d/%Y").dt.year
orders["order_month"] = pd.to_datetime(orders["order_date"], format="%m/%d/%Y").dt.strftime("%Y-%m")

# Extract People (regional managers)
people = raw_ss.iloc[person_hdr + 1 : returned_hdr, [0, 1]].copy()
people.columns = ["region_manager", "region"]
people = people.dropna().reset_index(drop=True)

# Extract Returns (real returned Order IDs; deduplicated for clean joins, raw preserved too)
returns_raw = raw_ss.iloc[returned_hdr + 1 :, [0, 1]].copy()
returns_raw.columns = ["returned", "order_id"]
returns_raw = returns_raw.dropna().reset_index(drop=True)
returns_unique = returns_raw.drop_duplicates(subset=["order_id"]).reset_index(drop=True)

# Save clean split CSVs
orders.to_csv(DATA_DIR / "superstore_orders.csv", index=False)
people.to_csv(DATA_DIR / "superstore_people.csv", index=False)
returns_unique.to_csv(DATA_DIR / "superstore_returns.csv", index=False)

# Normalized star-schema tables for clean JOINs (Day 2-4)
fact_sales = orders[[
    "row_id", "order_id", "order_date_iso", "ship_date_iso", "order_year", "order_month",
    "ship_mode", "customer_id", "product_id", "region", "sales", "quantity", "discount", "profit"
]].copy()

dim_customers = (
    orders[["customer_id", "customer_name", "segment", "country", "city", "state", "postal_code", "region"]]
    .drop_duplicates(subset=["customer_id"])
    .reset_index(drop=True)
)
dim_products = (
    orders[["product_id", "product_name", "category", "sub_category"]]
    .drop_duplicates(subset=["product_id"])
    .reset_index(drop=True)
)
dim_regions = people.copy()

# Rebuild SQLite DB
if DB_PATH.exists():
    DB_PATH.unlink()

conn = sqlite3.connect(DB_PATH)
nse_df.to_sql("nse500", conn, index=False, if_exists="replace")
orders.to_sql("superstore_orders", conn, index=False, if_exists="replace")
people.to_sql("superstore_people", conn, index=False, if_exists="replace")
returns_raw.to_sql("superstore_returns_raw", conn, index=False, if_exists="replace")
returns_unique.to_sql("superstore_returns", conn, index=False, if_exists="replace")
fact_sales.to_sql("fact_sales", conn, index=False, if_exists="replace")
dim_customers.to_sql("dim_customers", conn, index=False, if_exists="replace")
dim_products.to_sql("dim_products", conn, index=False, if_exists="replace")
dim_regions.to_sql("dim_regions", conn, index=False, if_exists="replace")

print("=== SQLITE TABLE ROW COUNTS ===")
for tbl in [
    "nse500", "superstore_orders", "superstore_people",
    "superstore_returns_raw", "superstore_returns",
    "fact_sales", "dim_customers", "dim_products", "dim_regions"
]:
    cnt = conn.execute(f"SELECT COUNT(*) FROM {tbl}").fetchone()[0]
    print(f"  {tbl}: {cnt}")

# Verify real null counts & date range
null_postal = conn.execute("SELECT COUNT(*) FROM superstore_orders WHERE postal_code IS NULL").fetchone()[0]
dmin, dmax = conn.execute("SELECT MIN(order_date_iso), MAX(order_date_iso) FROM superstore_orders").fetchone()
print(f"\nSuperstore orders date range: {dmin} to {dmax}")
print(f"Orders with NULL postal_code: {null_postal}")
print(f"Returns raw rows: {len(returns_raw)} | Distinct returned order_ids: {len(returns_unique)}")
conn.close()
print(f"\nDatabase written to: {DB_PATH}")
