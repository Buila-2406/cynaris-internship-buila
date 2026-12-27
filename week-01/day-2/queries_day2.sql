-- Week 1 Day 2: SQL Joins — Combining Business Dimensions
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore normalized star-schema (fact_sales, dim_products, dim_customers, dim_regions, superstore_returns_raw, superstore_returns) & NSE 500 (nse500)
-- Database: data/practice_project.db (SQLite 3.39+)

-- ==========================================================
-- Q1: INNER JOIN — Combine fact_sales with product & region dimensions
-- (Exported sample/full result to joined_sales_dimensions.csv)
-- ==========================================================
SELECT
    f.row_id,
    f.order_id,
    f.order_date_iso,
    f.order_month,
    r.region,
    r.region_manager,
    p.product_id,
    p.category,
    p.sub_category,
    p.product_name,
    c.customer_name,
    c.segment,
    f.sales,
    f.quantity,
    f.discount,
    f.profit,
    CASE WHEN ret.order_id IS NOT NULL THEN 1 ELSE 0 END AS is_returned
FROM fact_sales AS f
INNER JOIN dim_products AS p ON f.product_id = p.product_id
INNER JOIN dim_regions AS r ON f.region = r.region
INNER JOIN dim_customers AS c ON f.customer_id = c.customer_id
LEFT JOIN superstore_returns AS ret ON f.order_id = ret.order_id
ORDER BY f.order_date_iso, f.row_id;

-- ==========================================================
-- Q2: Cardinality Verification — Confirm NO fan-out after dimension joins
-- ==========================================================
SELECT
    (SELECT COUNT(*) FROM fact_sales) AS fact_rows,
    (SELECT COUNT(*)
     FROM fact_sales AS f
     INNER JOIN dim_products AS p ON f.product_id = p.product_id
     INNER JOIN dim_regions AS r ON f.region = r.region
     INNER JOIN dim_customers AS c ON f.customer_id = c.customer_id
     LEFT JOIN superstore_returns AS ret ON f.order_id = ret.order_id) AS joined_rows;

-- ==========================================================
-- Q3: LEFT JOIN — Include all regions (with manager) & aggregate sales
-- ==========================================================
SELECT
    r.region,
    r.region_manager,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(COALESCE(SUM(f.sales), 0), 2) AS total_sales,
    ROUND(COALESCE(SUM(f.profit), 0), 2) AS total_profit
FROM dim_regions AS r
LEFT JOIN fact_sales AS f ON r.region = f.region
GROUP BY r.region, r.region_manager
ORDER BY total_sales DESC;

-- ==========================================================
-- Q4: RIGHT JOIN — Show all returned order IDs matched to their customer region
-- ==========================================================
SELECT
    ret.order_id AS returned_order_id,
    ret.returned,
    o.region,
    o.order_date_iso,
    o.customer_name
FROM (
    SELECT DISTINCT order_id, region, order_date_iso, customer_name
    FROM superstore_orders
) AS o
RIGHT JOIN superstore_returns AS ret ON o.order_id = ret.order_id
ORDER BY o.order_date_iso DESC
LIMIT 20;

-- ==========================================================
-- Q5: FULL OUTER JOIN — Customers active in 2017 vs. 2018 (retained, churned, new)
-- ==========================================================
WITH c2017 AS (
    SELECT DISTINCT customer_id FROM fact_sales WHERE order_year = 2017
),
c2018 AS (
    SELECT DISTINCT customer_id FROM fact_sales WHERE order_year = 2018
)
SELECT
    COALESCE(a.customer_id, b.customer_id) AS customer_id,
    CASE
        WHEN a.customer_id IS NOT NULL AND b.customer_id IS NOT NULL THEN 'Retained (2017 & 2018)'
        WHEN a.customer_id IS NOT NULL AND b.customer_id IS NULL THEN 'Churned after 2017'
        ELSE 'New in 2018'
    END AS customer_status
FROM c2017 AS a
FULL OUTER JOIN c2018 AS b ON a.customer_id = b.customer_id
LIMIT 25;

-- ==========================================================
-- Q6: Fan-Out / Duplicate Row Problem — Joining raw returns (800 rows) duplicates sales lines!
-- ==========================================================
SELECT
    (SELECT COUNT(*) FROM fact_sales) AS original_fact_rows,
    (SELECT COUNT(*)
     FROM fact_sales AS f
     LEFT JOIN superstore_returns_raw AS rr ON f.order_id = rr.order_id) AS fanned_out_rows,
    (SELECT ROUND(SUM(f.sales), 2) FROM fact_sales AS f) AS true_total_sales,
    (SELECT ROUND(SUM(f.sales), 2)
     FROM fact_sales AS f
     LEFT JOIN superstore_returns_raw AS rr ON f.order_id = rr.order_id) AS inflated_total_sales;

-- ==========================================================
-- Q7: Fix for Fan-Out — Deduplicate / aggregate returns per order_id BEFORE joining
-- ==========================================================
SELECT
    COUNT(*) AS clean_joined_rows,
    ROUND(SUM(f.sales), 2) AS clean_total_sales,
    SUM(CASE WHEN r.order_id IS NOT NULL THEN 1 ELSE 0 END) AS returned_line_items
FROM fact_sales AS f
LEFT JOIN (
    SELECT order_id, COUNT(*) AS raw_return_records
    FROM superstore_returns_raw
    GROUP BY order_id
) AS r ON f.order_id = r.order_id;

-- ==========================================================
-- Q8: Self-Join — Pairs of top NSE 500 IT companies in the same industry
-- ==========================================================
SELECT
    a.company_name AS company_1,
    b.company_name AS company_2,
    a.industry,
    a.market_cap_cr AS cap_1_cr,
    b.market_cap_cr AS cap_2_cr,
    ROUND(ABS(a.market_cap_cr - b.market_cap_cr), 2) AS cap_diff_cr
FROM nse500 AS a
INNER JOIN nse500 AS b
    ON a.industry = b.industry
   AND a.symbol < b.symbol
WHERE a.industry = 'IT'
  AND a.market_cap_cr >= 45000
  AND b.market_cap_cr >= 45000
ORDER BY cap_diff_cr ASC
LIMIT 15;
