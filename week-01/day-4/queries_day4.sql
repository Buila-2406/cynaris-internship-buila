-- Week 1 Day 4: SQL Subqueries & CTEs (WITH Clause)
-- Practice Project: ML Pipeline with MLflow
-- Datasets: Superstore (fact_sales, dim_products, dim_regions) & NSE 500 (nse500)
-- Database: data/practice_project.db (SQLite 3.39+)

-- ==========================================================
-- Q1: Non-Correlated Subquery — Superstore orders above overall average order value
-- ==========================================================
SELECT
    order_id,
    region,
    order_date_iso,
    ROUND(order_total, 2) AS order_total
FROM (
    SELECT order_id, region, MIN(order_date_iso) AS order_date_iso, SUM(sales) AS order_total
    FROM fact_sales
    GROUP BY order_id, region
) AS o
WHERE o.order_total > (
    SELECT AVG(order_total)
    FROM (
        SELECT SUM(sales) AS order_total
        FROM fact_sales
        GROUP BY order_id
    )
)
ORDER BY order_total DESC
LIMIT 20;

-- ==========================================================
-- Q2: Non-Correlated Subquery — NSE 500 companies above average market cap
-- ==========================================================
SELECT symbol, company_name, industry, market_cap_cr, roe_pct
FROM nse500
WHERE market_cap_cr > (SELECT AVG(market_cap_cr) FROM nse500)
ORDER BY market_cap_cr DESC
LIMIT 15;

-- ==========================================================
-- Q3: Correlated Subquery — Top-selling product per region
-- ==========================================================
SELECT
    rp.region,
    rp.product_id,
    rp.product_name,
    ROUND(rp.product_sales, 2) AS top_product_sales
FROM (
    SELECT
        f.region,
        p.product_id,
        p.product_name,
        SUM(f.sales) AS product_sales
    FROM fact_sales AS f
    INNER JOIN dim_products AS p ON f.product_id = p.product_id
    GROUP BY f.region, p.product_id, p.product_name
) AS rp
WHERE rp.product_sales = (
    SELECT MAX(rp2.product_sales)
    FROM (
        SELECT
            f2.region,
            f2.product_id,
            SUM(f2.sales) AS product_sales
        FROM fact_sales AS f2
        GROUP BY f2.region, f2.product_id
    ) AS rp2
    WHERE rp2.region = rp.region
)
ORDER BY top_product_sales DESC;

-- ==========================================================
-- Q4: Nested Subquery Rewritten as a CTE (WITH Clause)
-- Above-average order values using clean CTE syntax
-- ==========================================================
WITH order_totals AS (
    SELECT
        order_id,
        region,
        MIN(order_date_iso) AS order_date_iso,
        SUM(sales) AS order_total,
        SUM(profit) AS order_profit
    FROM fact_sales
    GROUP BY order_id, region
)
SELECT
    order_id,
    region,
    order_date_iso,
    ROUND(order_total, 2) AS order_total,
    ROUND(order_profit, 2) AS order_profit
FROM order_totals
WHERE order_total > (SELECT AVG(order_total) FROM order_totals)
ORDER BY order_total DESC
LIMIT 20;

-- ==========================================================
-- Q5: Chained CTEs (2+ CTEs) — Running total by month & YTD share
-- ==========================================================
WITH monthly_sales AS (
    SELECT
        order_year,
        order_month,
        SUM(sales) AS revenue,
        SUM(profit) AS profit
    FROM fact_sales
    GROUP BY order_year, order_month
),
running_totals AS (
    SELECT
        order_year,
        order_month,
        revenue,
        profit,
        SUM(revenue) OVER (PARTITION BY order_year ORDER BY order_month) AS ytd_revenue,
        SUM(revenue) OVER (ORDER BY order_month) AS cumulative_all_time_revenue
    FROM monthly_sales
)
SELECT
    order_year,
    order_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(profit, 2) AS profit,
    ROUND(ytd_revenue, 2) AS ytd_revenue,
    ROUND(cumulative_all_time_revenue, 2) AS cumulative_all_time_revenue
FROM running_totals
ORDER BY order_month;

-- ==========================================================
-- Q6: CTE — Year-over-Year (YoY) Revenue Comparison
-- (Exported to yoy_revenue_comparison.csv)
-- ==========================================================
WITH yearly_kpis AS (
    SELECT
        order_year,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS active_customers,
        SUM(sales) AS total_revenue,
        SUM(profit) AS total_profit
    FROM fact_sales
    GROUP BY order_year
),
yoy AS (
    SELECT
        order_year,
        total_orders,
        active_customers,
        total_revenue,
        total_profit,
        LAG(total_revenue) OVER (ORDER BY order_year) AS prev_year_revenue
    FROM yearly_kpis
)
SELECT
    order_year,
    total_orders,
    active_customers,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(prev_year_revenue, 2) AS prev_year_revenue,
    ROUND((total_revenue - prev_year_revenue) * 100.0 / NULLIF(prev_year_revenue, 0), 2) AS yoy_growth_pct,
    ROUND(total_profit, 2) AS total_profit
FROM yoy
ORDER BY order_year;

-- ==========================================================
-- Q7: Window Function — RANK() by region revenue & top sub-categories
-- ==========================================================
WITH subcat_region AS (
    SELECT
        f.region,
        p.category,
        p.sub_category,
        SUM(f.sales) AS revenue,
        SUM(f.profit) AS profit
    FROM fact_sales AS f
    INNER JOIN dim_products AS p ON f.product_id = p.product_id
    GROUP BY f.region, p.category, p.sub_category
),
ranked AS (
    SELECT
        region,
        category,
        sub_category,
        revenue,
        profit,
        RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS revenue_rank
    FROM subcat_region
)
SELECT
    region,
    revenue_rank,
    category,
    sub_category,
    ROUND(revenue, 2) AS revenue,
    ROUND(profit, 2) AS profit
FROM ranked
WHERE revenue_rank <= 5
ORDER BY region, revenue_rank;
