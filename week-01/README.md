# Week 01 — Data Foundations, SQL & Pandas Basics

**Practice Project:** ML Pipeline with MLflow  
**Datasets:** NSE 500 Synthetic (`nse500`, 500 rows) & Superstore Sales (`superstore_orders`, 9,994 rows; `superstore_people`, 4 rows; `superstore_returns`, 296 distinct returned orders)

| Day | Topic | Branch | Key Deliverables |
|-----|-------|--------|------------------|
| [Day 1](day-1/) | SQL Fundamentals (`SELECT`, `FROM`, `WHERE`) | `feature/week-1-day-1` | `queries_day1.sql` (row-count verification + 10 queries), `q10_null_postal_orders.csv`, `screenshots/output.png` |
| [Day 2](day-2/) | SQL Joins — Combining Business Dimensions | `feature/week-1-day-2` | `queries_day2.sql` (4 JOIN types, cardinality check, fan-out bug & fix, self-join), `joined_sales_dimensions.csv`, `screenshots/output.png` |
| [Day 3](day-3/) | SQL Aggregations (`GROUP BY`, `HAVING`, Window Functions) | `feature/week-1-day-3` | `queries_day3.sql` (8 aggregate queries, `HAVING`, MoM growth & `SUM() OVER()`), `monthly_revenue_summary.csv`, `screenshots/output.png` |
| [Day 4](day-4/) | SQL Subqueries & CTEs (`WITH` Clause) | `feature/week-1-day-4` | `queries_day4.sql` (non-correlated & correlated subqueries, chained CTEs, YoY comparison, `RANK()`), `yoy_revenue_comparison.csv`, `screenshots/output.png` |
| [Day 5](day-5/) | Python for Data — Pandas Baseline Analysis | `feature/week-1-day-5` | `analysis_day5.ipynb` (executed EDA notebook with plots), `cleaned_superstore_orders.csv`, `cleaned_nse500.csv`, `region_kpi_summary.csv`, `screenshots/eda_distributions.png` |
