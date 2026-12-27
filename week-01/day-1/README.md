# Week 1, Day 1: SQL Fundamentals (`SELECT`, `FROM`, `WHERE`)

**Practice Project Task:** Set Up SQL Environment & Connect to NSE 500 / Superstore Datasets

## Objective
Load both Practice Project datasets (`nse500` and `superstore_orders`) into SQLite (`data/practice_project.db`), verify row counts match the source files, and run 10 filtering queries covering core SQL operators.

## Verified Row Counts
- `nse500`: **500 rows** (11 columns, 0 nulls)
- `superstore_orders`: **9,994 rows** (21+ normalized columns, 11 real NULL `postal_code` rows)

## Files
- `queries_day1.sql` — Row-count verification query + 10 SQL queries (`SELECT *`, column projection, `>=`, `AND`, `OR`, `NOT`, `LIKE`, `IN`, `BETWEEN`, `IS NULL`)
- `q10_null_postal_orders.csv` — Exported result of Q10 (all 11 orders with missing `postal_code`)
- `screenshots/output.png` — Verified SQLite table row counts & query output preview

## Output
![Day 1 Output](screenshots/output.png)
