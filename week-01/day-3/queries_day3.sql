-- Week 1 Day 3: SQL Aggregations — GROUP BY, HAVING & Window Functions
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore (fact_sales, dim_products, dim_regions) & NSE 500 (nse500)
-- Database: data/practice_project.db (SQLite 3.39+)

-- ==========================================================
-- Q1: Overall KPI summary (COUNT, SUM, AVG, MIN, MAX)
-- ==========================================================
SELECT
    COUNT(*) AS line_items,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(AVG(sales), 2) AS avg_line_sales,
    ROUND(MIN(sales), 2) AS min_line_sales,
    ROUND(MAX(sales), 2) AS max_line_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales;

-- ==========================================================
-- Q2: Project Task — Total revenue, quantity & profit by region
-- ==========================================================
SELECT
    r.region,
    r.region_manager,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.quantity) AS total_quantity,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS profit_margin_pct
FROM fact_sales AS f
INNER JOIN dim_regions AS r ON f.region = r.region
GROUP BY r.region, r.region_manager
ORDER BY total_revenue DESC;

-- ==========================================================
-- Q3: Revenue & profit by product category and sub-category
-- ==========================================================
SELECT
    p.category,
    p.sub_category,
    COUNT(*) AS line_items,
    SUM(f.quantity) AS total_qty,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    ROUND(AVG(f.discount) * 100.0, 2) AS avg_discount_pct,
    ROUND(SUM(f.profit), 2) AS total_profit
FROM fact_sales AS f
INNER JOIN dim_products AS p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY p.category, total_revenue DESC;

-- ==========================================================
-- Q4: Project Task — Top 10 products by sales quantity
-- ==========================================================
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(f.quantity) AS total_qty_sold,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit
FROM fact_sales AS f
INNER JOIN dim_products AS p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_qty_sold DESC, total_revenue DESC
LIMIT 10;

-- ==========================================================
-- Q5: HAVING — Filter low-revenue sub-categories (< $100,000 total revenue)
-- ==========================================================
SELECT
    p.category,
    p.sub_category,
    COUNT(*) AS line_items,
    ROUND(SUM(f.sales), 2) AS total_revenue,
    ROUND(SUM(f.profit), 2) AS total_profit
FROM fact_sales AS f
INNER JOIN dim_products AS p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
HAVING SUM(f.sales) < 100000
ORDER BY total_revenue ASC;

-- ==========================================================
-- Q6: HAVING — High-volume states with negative average profit
-- ==========================================================
SELECT
    o.state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(o.sales), 2) AS total_revenue,
    ROUND(AVG(o.profit), 2) AS avg_profit_per_line,
    ROUND(SUM(o.profit), 2) AS total_profit
FROM superstore_orders AS o
GROUP BY o.state
HAVING COUNT(DISTINCT o.order_id) >= 50 AND SUM(o.profit) < 0
ORDER BY total_profit ASC;

-- ==========================================================
-- Q7: Monthly sales summary by region (grouped by month)
-- ==========================================================
SELECT
    order_month,
    region,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS monthly_revenue,
    ROUND(SUM(profit), 2) AS monthly_profit
FROM fact_sales
GROUP BY order_month, region
ORDER BY order_month, region;

-- ==========================================================
-- Q8: NSE 500 Industry Aggregates (COUNT, SUM, AVG, MIN, MAX)
-- ==========================================================
SELECT
    industry,
    COUNT(*) AS company_count,
    ROUND(SUM(market_cap_cr), 2) AS total_market_cap_cr,
    ROUND(AVG(pe_ratio), 2) AS avg_pe_ratio,
    ROUND(AVG(roe_pct), 2) AS avg_roe_pct,
    ROUND(MIN(last_price_inr), 2) AS min_price_inr,
    ROUND(MAX(last_price_inr), 2) AS max_price_inr
FROM nse500
GROUP BY industry
HAVING COUNT(*) >= 30
ORDER BY total_market_cap_cr DESC;

-- ==========================================================
-- Q9: Window Function (SUM OVER) & MoM Revenue Growth
-- (Exported to monthly_revenue_summary.csv)
-- ==========================================================
SELECT
    order_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(LAG(monthly_revenue) OVER (ORDER BY order_month), 2) AS prev_month_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_month)) * 100.0
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_month), 0),
        2
    ) AS mom_growth_pct,
    ROUND(SUM(monthly_revenue) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_revenue
FROM (
    SELECT order_month, SUM(sales) AS monthly_revenue
    FROM fact_sales
    GROUP BY order_month
) AS m
ORDER BY order_month;
