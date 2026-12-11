/* ============================================================
   KPI SUMMARY
   ============================================================ */
SELECT
    COUNT_BIG(*) AS lines,
    SUM(CAST(f.quantity AS BIGINT)) AS units,
    SUM(f.sales_amount) AS net,
    SUM(f.gross_amount) AS gross,
    COUNT(DISTINCT f.customer_sk) AS customers,
    COUNT(DISTINCT f.product_sk) AS products,
    COUNT(DISTINCT f.store_sk) AS stores
FROM dw.fact_sales f;
GO

/* ============================================================
   REVENUE BY YEAR
   ============================================================ */
SELECT
    d.year AS [year],
    SUM(f.sales_amount) AS revenue,
    SUM(f.gross_amount) AS gross,
    SUM(CAST(f.quantity AS BIGINT)) AS units,
    COUNT_BIG(*) AS lines
FROM dw.fact_sales f
JOIN dw.dim_date d
    ON d.date_key = f.order_date_key
GROUP BY d.year
ORDER BY d.year;
GO

/* ============================================================
   REVENUE BY MONTH
   ============================================================ */
SELECT
    d.year_month AS ym,
    SUM(f.sales_amount) AS revenue
FROM dw.fact_sales f
JOIN dw.dim_date d
    ON d.date_key = f.order_date_key
GROUP BY d.year_month
ORDER BY d.year_month;
GO

/* ============================================================
   REVENUE BY PRODUCT CATEGORY
   ============================================================ */
SELECT
    p.category,
    SUM(f.sales_amount) AS revenue,
    SUM(CAST(f.quantity AS BIGINT)) AS units
FROM dw.fact_sales f
JOIN dw.dim_product p
    ON p.product_sk = f.product_sk
GROUP BY p.category
ORDER BY revenue DESC;
GO

/* ============================================================
   TOP 10 PRODUCTS
   ============================================================ */
SELECT TOP 10
    p.product_sku AS sku,
    p.product_name AS name,
    p.category,
    SUM(f.sales_amount) AS revenue,
    SUM(CAST(f.quantity AS BIGINT)) AS units
FROM dw.fact_sales f
JOIN dw.dim_product p
    ON p.product_sk = f.product_sk
GROUP BY
    p.product_sku,
    p.product_name,
    p.category
ORDER BY revenue DESC;
GO

/* ============================================================
   SALES CHANNEL PERFORMANCE
   ============================================================ */
SELECT
    f.sales_channel AS channel,
    SUM(f.sales_amount) AS revenue,
    COUNT_BIG(*) AS lines
FROM dw.fact_sales f
GROUP BY f.sales_channel
ORDER BY revenue DESC;
GO

/* ============================================================
   PAYMENT METHOD PERFORMANCE
   ============================================================ */
SELECT
    f.payment_method AS method,
    SUM(f.sales_amount) AS revenue,
    COUNT_BIG(*) AS lines
FROM dw.fact_sales f
GROUP BY f.payment_method
ORDER BY revenue DESC;
GO

/* ============================================================
   TOP 10 STATES BY STORE REVENUE
   ============================================================ */
SELECT TOP 10
    s.state_code AS state,
    SUM(f.sales_amount) AS revenue
FROM dw.fact_sales f
JOIN dw.dim_store s
    ON s.store_sk = f.store_sk
GROUP BY s.state_code
ORDER BY revenue DESC;
GO

/* ============================================================
   REVENUE BY STORE TYPE
   ============================================================ */
SELECT
    s.store_type,
    SUM(f.sales_amount) AS revenue
FROM dw.fact_sales f
JOIN dw.dim_store s
    ON s.store_sk = f.store_sk
GROUP BY s.store_type
ORDER BY revenue DESC;
GO

/* ============================================================
   CUSTOMER TYPE ANALYSIS
   ============================================================ */
SELECT
    c.customer_type,
    SUM(f.sales_amount) AS revenue,
    COUNT(DISTINCT f.customer_sk) AS customers,
    COUNT_BIG(*) AS lines
FROM dw.fact_sales f
JOIN dw.dim_customer c
    ON c.customer_sk = f.customer_sk
GROUP BY c.customer_type
ORDER BY revenue DESC;
GO

/* ============================================================
   CUSTOMER AGE BAND ANALYSIS
   ============================================================ */
SELECT
    c.age_band,
    SUM(f.sales_amount) AS revenue,
    COUNT(DISTINCT f.customer_sk) AS customers
FROM dw.fact_sales f
JOIN dw.dim_customer c
    ON c.customer_sk = f.customer_sk
GROUP BY c.age_band
ORDER BY revenue DESC;
GO

/* ============================================================
   TOP 10 CUSTOMER STATES
   ============================================================ */
SELECT TOP 10
    c.
