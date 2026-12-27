-- Week 1 Day 1: SQL Fundamentals (SELECT, FROM, WHERE)
-- Practice Project: ML Pipeline with MLflow
-- Datasets: NSE 500 Synthetic (nse500) & Superstore Sales (superstore_orders)
-- Database: data/practice_project.db (SQLite 3.39+)

-- ==========================================================
-- Project Task: Verify Both Datasets Loaded & Row Counts
-- ==========================================================
SELECT 'nse500' AS table_name, COUNT(*) AS row_count FROM nse500
UNION ALL
SELECT 'superstore_orders' AS table_name, COUNT(*) AS row_count FROM superstore_orders;

-- ==========================================================
-- Q1: Preview NSE 500 table (SELECT *)
-- ==========================================================
SELECT * FROM nse500 LIMIT 10;

-- ==========================================================
-- Q2: Preview Superstore Orders table (SELECT *)
-- ==========================================================
SELECT * FROM superstore_orders LIMIT 10;

-- ==========================================================
-- Q3: Selected columns from NSE 500 (symbol, company, industry, market cap, PE)
-- ==========================================================
SELECT symbol, company_name, industry, market_cap_cr, pe_ratio
FROM nse500
ORDER BY market_cap_cr DESC
LIMIT 15;

-- ==========================================================
-- Q4: Comparison operator (>=) — High-value Superstore orders
-- ==========================================================
SELECT order_id, order_date_iso, region, category, sales, profit
FROM superstore_orders
WHERE sales >= 5000
ORDER BY sales DESC;

-- ==========================================================
-- Q5: AND operator — Profitable IT companies with strong ROE
-- ==========================================================
SELECT symbol, company_name, market_cap_cr, pe_ratio, roe_pct
FROM nse500
WHERE industry = 'IT' AND roe_pct >= 15
ORDER BY roe_pct DESC;

-- ==========================================================
-- Q6: OR operator — Superstore orders in West or East with high quantity
-- ==========================================================
SELECT order_id, region, state, product_name, quantity, sales
FROM superstore_orders
WHERE (region = 'West' OR region = 'East') AND quantity >= 12
ORDER BY quantity DESC, sales DESC
LIMIT 20;

-- ==========================================================
-- Q7: NOT operator — NSE 500 companies outside Banking & Finance
-- ==========================================================
SELECT symbol, company_name, industry, debt_to_equity, roe_pct
FROM nse500
WHERE NOT industry = 'Banking'
ORDER BY debt_to_equity ASC
LIMIT 15;

-- ==========================================================
-- Q8: LIKE operator — Superstore Chair products
-- ==========================================================
SELECT product_id, category, sub_category, product_name, sales, profit
FROM superstore_orders
WHERE product_name LIKE '%Chair%'
ORDER BY sales DESC
LIMIT 15;

-- ==========================================================
-- Q9: IN & BETWEEN operators — Tech/Furniture orders in Q4 2018
-- ==========================================================
SELECT order_id, order_date_iso, region, category, sales, discount, profit
FROM superstore_orders
WHERE category IN ('Technology', 'Furniture')
  AND order_date_iso BETWEEN '2018-10-01' AND '2018-12-31'
ORDER BY order_date_iso DESC
LIMIT 25;

-- ==========================================================
-- Q10: IS NULL operator — Superstore orders with missing Postal Code
-- (Exported to q10_null_postal_orders.csv)
-- ==========================================================
SELECT row_id, order_id, order_date_iso, customer_name, city, state, postal_code, region, sales, profit
FROM superstore_orders
WHERE postal_code IS NULL
ORDER BY order_date_iso;
