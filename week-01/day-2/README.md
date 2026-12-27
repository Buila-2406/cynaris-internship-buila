# Week 1, Day 2: SQL Joins — Combining Business Dimensions

**Practice Project Task:** Write JOIN Queries to Combine Business Dimensions

## Objective
Join `fact_sales` with `dim_products`, `dim_customers`, `dim_regions`, and `superstore_returns`, demonstrate all 4 JOIN types, diagnose and fix join fan-out duplicates, and write a self-join on `nse500`.

## Files
- `queries_day2.sql`:
  - `Q1` — `INNER JOIN` (+ `LEFT JOIN` returns) combining sales, product, customer, and region dimensions
  - `Q2` — Join cardinality check confirming **zero fan-out** (`9,994` rows before & after)
  - `Q3` — `LEFT JOIN` across all regions with regional managers
  - `Q4` — `RIGHT JOIN` showing all returned order IDs matched to orders
  - `Q5` — `FULL OUTER JOIN` comparing 2017 vs. 2018 customers (retained, churned, new)
  - `Q6` — Fan-out bug demonstration using raw `superstore_returns_raw` (800 duplicate records)
  - `Q7` — Fan-out fix by aggregating returns per `order_id` before joining
  - `Q8` — Self-join pairing top `nse500` IT companies by market cap difference
- `joined_sales_dimensions.csv` — Clean joined sales dataset ready for dashboard use
- `screenshots/output.png` — Verified join cardinality, regional summary & fan-out fix output

## Output
![Day 2 Output](screenshots/output.png)
