-- Aggregations / views I built for the Power BI report
-- Most of these became sources for visuals on the dashboard.

-- ───────────────────────────────────────────
-- KPI summary by year
-- ───────────────────────────────────────────
CREATE OR REPLACE VIEW vw_kpi_yearly AS
SELECT
    order_year,
    COUNT(DISTINCT order_id)                             AS total_orders,
    COUNT(DISTINCT customer_id)                          AS unique_customers,
    ROUND(SUM(sales)::NUMERIC, 2)                        AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)                       AS total_profit,
    ROUND(AVG(sales)::NUMERIC, 2)                        AS avg_order_value,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0))::NUMERIC, 4) AS profit_margin
FROM orders
GROUP BY order_year
ORDER BY order_year;


-- ───────────────────────────────────────────
-- Top 10 products by sales
-- ───────────────────────────────────────────
CREATE OR REPLACE VIEW vw_top_products AS
SELECT
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
    SUM(quantity)                   AS units_sold
FROM orders
GROUP BY product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;


-- ───────────────────────────────────────────
-- Region performance
-- ───────────────────────────────────────────
CREATE OR REPLACE VIEW vw_region_performance AS
SELECT
    region,
    COUNT(DISTINCT order_id)                             AS orders,
    ROUND(SUM(sales)::NUMERIC, 2)                        AS sales,
    ROUND(SUM(profit)::NUMERIC, 2)                       AS profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales), 0))::NUMERIC, 4) AS margin
FROM orders
GROUP BY region
ORDER BY sales DESC;


-- ───────────────────────────────────────────
-- Discount impact on profit
-- This was the chart that surprised me - clear negative slope past 30%
-- ───────────────────────────────────────────
CREATE OR REPLACE VIEW vw_discount_impact AS
SELECT
    CASE
        WHEN discount = 0           THEN 'No discount'
        WHEN discount <= 0.10       THEN '1-10%'
        WHEN discount <= 0.20       THEN '11-20%'
        WHEN discount <= 0.30       THEN '21-30%'
        WHEN discount <= 0.50       THEN '31-50%'
        ELSE '>50%'
    END                                                  AS discount_band,
    COUNT(*)                                             AS order_lines,
    ROUND(SUM(sales)::NUMERIC, 2)                        AS sales,
    ROUND(SUM(profit)::NUMERIC, 2)                       AS profit,
    ROUND(AVG(profit)::NUMERIC, 2)                       AS avg_profit_per_line
FROM orders
GROUP BY discount_band
ORDER BY MIN(discount);


-- ───────────────────────────────────────────
-- Customer Pareto (which % of customers drive 80% of sales?)
-- ───────────────────────────────────────────
WITH customer_sales AS (
    SELECT customer_id, SUM(sales) AS sales
    FROM orders
    GROUP BY customer_id
),
ranked AS (
    SELECT
        customer_id,
        sales,
        SUM(sales) OVER (ORDER BY sales DESC) AS cum_sales,
        SUM(sales) OVER ()                    AS total_sales
    FROM customer_sales
)
SELECT
    COUNT(*) FILTER (WHERE cum_sales <= total_sales * 0.8) AS top_customers_for_80pct,
    COUNT(*)                                               AS all_customers
FROM ranked;
