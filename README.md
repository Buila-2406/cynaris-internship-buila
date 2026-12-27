# Cynaris Internship — Buila A

**Role:** Data Analyst Intern (12-Week Programme)  
**Practice Project:** **ML Pipeline with MLflow**  
**Datasets Used:**
- `data/practice_nse500_companies_synthetic.csv` — NSE 500 synthetic companies dataset (500 rows, 11 columns) provided by Cynaris Solutions
- `data/superstore.csv` — Sample Superstore Sales dataset (public mirror of Kaggle `vivek468/superstore-dataset-final`, split into `superstore_orders.csv` [9,994 rows], `superstore_people.csv` [4 rows], and `superstore_returns.csv` [296 distinct returned orders])
- `data/practice_project.db` — SQLite database containing both datasets and normalized star-schema tables (`nse500`, `superstore_orders`, `superstore_people`, `superstore_returns`, `superstore_returns_raw`, `fact_sales`, `dim_customers`, `dim_products`, `dim_regions`)

> **Note:** The separate **Client Project (`TradeSight Export Analytics`)** is maintained independently and submitted on the Cynaris Client Project page.

## Weekly Progress

| Week | Focus Area | Status |
|------|------------|--------|
| [Week 01](week-01/) | Data Foundations & SQL + Pandas Basics (Days 1–5) | Completed |

## Setup & Reproduction
```bash
# Build SQLite database & clean split CSVs
python build_db.py

# Run & verify all Week 1 SQL queries (Days 1–4), exports & screenshots
python run_week1_sql.py
```
