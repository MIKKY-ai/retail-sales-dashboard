-- Initial cleaning of the Superstore dataset
-- Loaded the raw CSV into a staging table first, then cleaned into the analytics table.

-- ───────────────────────────────────────────
-- 1. Create staging table (raw load)
-- ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS staging_orders (
    row_id          INT,
    order_id        VARCHAR(20),
    order_date      VARCHAR(20),    -- loaded as text initially, dates were inconsistent
    ship_date       VARCHAR(20),
    ship_mode       VARCHAR(50),
    customer_id     VARCHAR(20),
    customer_name   VARCHAR(100),
    segment         VARCHAR(50),
    country         VARCHAR(50),
    city            VARCHAR(50),
    state           VARCHAR(50),
    postal_code     VARCHAR(20),
    region          VARCHAR(20),
    product_id      VARCHAR(50),
    category        VARCHAR(50),
    sub_category    VARCHAR(50),
    product_name    TEXT,
    sales           NUMERIC(12,4),
    quantity        INT,
    discount        NUMERIC(5,4),
    profit          NUMERIC(12,4)
);

-- ───────────────────────────────────────────
-- 2. Clean version with proper types
-- ───────────────────────────────────────────
DROP TABLE IF EXISTS orders;

CREATE TABLE orders AS
SELECT
    row_id,
    order_id,
    TO_DATE(order_date, 'DD/MM/YYYY')      AS order_date,
    TO_DATE(ship_date,  'DD/MM/YYYY')      AS ship_date,
    ship_mode,
    customer_id,
    TRIM(customer_name)                    AS customer_name,
    segment,
    region,
    state,
    city,
    product_id,
    category,
    sub_category,
    TRIM(product_name)                     AS product_name,
    sales,
    quantity,
    discount,
    profit,
    -- derived columns I use a lot
    EXTRACT(YEAR  FROM TO_DATE(order_date, 'DD/MM/YYYY'))::INT  AS order_year,
    EXTRACT(MONTH FROM TO_DATE(order_date, 'DD/MM/YYYY'))::INT  AS order_month,
    CASE
        WHEN profit < 0 THEN 'Loss'
        WHEN profit = 0 THEN 'Break-even'
        ELSE 'Profit'
    END                                    AS profit_status
FROM staging_orders
WHERE order_id IS NOT NULL;

-- ───────────────────────────────────────────
-- 3. Sanity checks
-- ───────────────────────────────────────────
-- row count should match source
SELECT COUNT(*) AS total_rows FROM orders;

-- date range
SELECT MIN(order_date) AS earliest, MAX(order_date) AS latest FROM orders;

-- nulls?
SELECT
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END)    AS null_sales,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END)   AS null_profit,
    SUM(CASE WHEN region IS NULL THEN 1 ELSE 0 END)   AS null_region
FROM orders;

-- weird discounts (should be 0 - 0.8)
SELECT MIN(discount), MAX(discount) FROM orders;

-- ───────────────────────────────────────────
-- 4. Useful indexes for Power BI extracts
-- ───────────────────────────────────────────
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_orders_region     ON orders(region);
CREATE INDEX idx_orders_category   ON orders(category);
CREATE INDEX idx_orders_customer   ON orders(customer_id);
