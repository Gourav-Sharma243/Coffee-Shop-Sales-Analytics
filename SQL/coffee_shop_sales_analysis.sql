-- ==========================================
-- COFFEE SHOP SALES ANALYSIS
-- ==========================================
-- Selected month: May (5)
-- Previous month: April (4)
-- These queries assume the data covers one year.
-- April's percentage change is NULL because
-- only April and May are included.


-- ==========================================
-- 1. TOTAL SALES ANALYSIS
-- ==========================================

-- Total sales for May, displayed in thousands
SELECT
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 2),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5;


-- Compare April and May sales
-- Percentage change = (current - previous) / previous * 100
SELECT
    MONTH(transaction_date) AS month,
    ROUND(SUM(unit_price * transaction_qty), 2) AS total_sales,
    ROUND(
        (
            SUM(unit_price * transaction_qty)
            - LAG(SUM(unit_price * transaction_qty))
              OVER (ORDER BY MONTH(transaction_date))
        )
        / NULLIF(
            LAG(SUM(unit_price * transaction_qty))
            OVER (ORDER BY MONTH(transaction_date)),
            0
        ) * 100,
        2
    ) AS mom_change_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);


-- ==========================================
-- 2. TOTAL ORDER ANALYSIS
-- ==========================================

-- Total orders for May
-- Assumes each non-NULL transaction_id represents one order
SELECT
    COUNT(transaction_id) AS total_orders
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5;


-- Compare April and May orders
SELECT
    MONTH(transaction_date) AS month,
    COUNT(transaction_id) AS total_orders,
    ROUND(
        (
            COUNT(transaction_id)
            - LAG(COUNT(transaction_id))
              OVER (ORDER BY MONTH(transaction_date))
        )
        / NULLIF(
            LAG(COUNT(transaction_id))
            OVER (ORDER BY MONTH(transaction_date)),
            0
        ) * 100,
        2
    ) AS mom_change_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);


-- ==========================================
-- 3. TOTAL QUANTITY SOLD ANALYSIS
-- ==========================================

-- Total units sold in May
SELECT
    SUM(transaction_qty) AS total_quantity_sold
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5;


-- Compare April and May quantities sold
SELECT
    MONTH(transaction_date) AS month,
    SUM(transaction_qty) AS total_quantity_sold,
    ROUND(
        (
            SUM(transaction_qty)
            - LAG(SUM(transaction_qty))
              OVER (ORDER BY MONTH(transaction_date))
        )
        / NULLIF(
            LAG(SUM(transaction_qty))
            OVER (ORDER BY MONTH(transaction_date)),
            0
        ) * 100,
        2
    ) AS mom_change_percentage
FROM coffee_shop_sales
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);


-- ==========================================
-- CHART ANALYSIS
-- Assumes the dataset covers one year
-- ==========================================


-- ==========================================
-- 1. CALENDAR HEATMAP — SELECTED DATE
-- ==========================================
-- Display metrics for May 18, 2023.
-- For a full calendar heatmap, use the daily query below.

SELECT
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 1),
        'K'
    ) AS total_sales,
    CONCAT(
        ROUND(SUM(transaction_qty) / 1000, 1),
        'K'
    ) AS total_quantity_sold,
    CONCAT(
        ROUND(COUNT(transaction_id) / 1000, 1),
        'K'
    ) AS total_orders
FROM coffee_shop_sales
WHERE transaction_date = '2023-05-18';


-- ==========================================
-- 2. CALENDAR HEATMAP — DAILY TOTALS FOR MAY
-- ==========================================
-- Keep totals numeric so the chart can use them.

SELECT
    transaction_date,
    ROUND(SUM(unit_price * transaction_qty), 2) AS total_sales,
    SUM(transaction_qty) AS total_quantity_sold,
    COUNT(transaction_id) AS total_orders
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY transaction_date
ORDER BY transaction_date;


-- ==========================================
-- 3. WEEKDAY VS WEEKEND SALES — MAY
-- ==========================================
-- DAYOFWEEK(): Sunday = 1, Saturday = 7.

SELECT
    CASE
        WHEN DAYOFWEEK(transaction_date) IN (1, 7)
            THEN 'Weekends'
        ELSE 'Weekdays'
    END AS day_type,
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 1),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY day_type;

-- ==========================================
-- 4. SALES BY STORE LOCATION — MAY
-- ==========================================
-- Display each store's sales in thousands.
-- Sort from highest to lowest sales.

SELECT
    store_location,
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 2),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY store_location
ORDER BY SUM(unit_price * transaction_qty) DESC;

-- ==========================================
-- 5. AVERAGE DAILY SALES — MAY
-- ==========================================
-- Calculate daily totals, then average them.

SELECT
    CONCAT(ROUND(AVG(total_sales)/1000, 1),'K') AS average_daily_sales
FROM (
    SELECT
        SUM(transaction_qty * unit_price) AS total_sales
    FROM coffee_shop_sales
    WHERE MONTH(transaction_date) = 5
    GROUP BY transaction_date
) AS daily_sales;

-- ==========================================
-- 6. DAILY SALES TREND — MAY
-- ==========================================
-- Display sales for each day in thousands.

SELECT
    DAY(transaction_date) AS day_of_month,
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 1),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY DAY(transaction_date)
ORDER BY DAY(transaction_date);


-- ==========================================
-- DAILY SALES VS AVERAGE DAILY SALES — MAY
-- ==========================================
-- Assumes the dataset covers one year.
-- Average includes only dates with sales records.

-- Step 1: Calculate total sales for each day.
WITH daily_sales AS (
    SELECT
        DAY(transaction_date) AS dayofmonth,
        SUM(unit_price * transaction_qty) AS total_sales
    FROM coffee_shop_sales
    WHERE MONTH(transaction_date) = 5
    GROUP BY DAY(transaction_date)
),

-- Step 2: Add the average daily sales to each row.
-- OVER () calculates the average across all daily totals
-- while keeping a separate row for each day.
sales_data AS (
    SELECT
        *,
        AVG(total_sales) OVER () AS avg_sales
    FROM daily_sales
)

-- Step 3: Compare each day's sales with the daily average.
SELECT
    dayofmonth,
    CASE
        WHEN total_sales > avg_sales THEN 'Above Average'
        WHEN total_sales < avg_sales THEN 'Below Average'
        ELSE 'Equal to Average'
    END AS sales_status,
    ROUND(total_sales, 2) AS total_sales
FROM sales_data
ORDER BY dayofmonth;

-- ==========================================
-- 7. SALES BY PRODUCT CATEGORY — MAY
-- ==========================================
-- Rank categories by total sales, highest first.

SELECT
    product_category,
    CONCAT(
        ROUND(SUM(transaction_qty * unit_price) / 1000, 2),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY product_category
ORDER BY SUM(transaction_qty * unit_price) DESC;


-- ==========================================
-- 8. TOP 10 PRODUCT TYPES BY SALES — MAY
-- ==========================================

SELECT
    product_type,
    CONCAT(
        ROUND(SUM(transaction_qty * unit_price) / 1000, 2),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY product_type
ORDER BY SUM(transaction_qty * unit_price) DESC
LIMIT 10;


-- ==========================================
-- 9. TOP 10 COFFEE PRODUCT TYPES — MAY
-- ==========================================
-- Include only products in the Coffee category.

SELECT
    product_type,
    CONCAT(
        ROUND(SUM(transaction_qty * unit_price) / 1000, 2),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
  AND product_category = 'Coffee'
GROUP BY product_type
ORDER BY SUM(transaction_qty * unit_price) DESC
LIMIT 10;


-- ==========================================
-- 10. SALES BY SELECTED DAY AND HOUR — MAY
-- ==========================================
-- Combine all Mondays in May, from 08:00 to 08:59.
-- DAYOFWEEK(): Sunday = 1, Monday = 2, ..., Saturday = 7.
-- HOUR(): 0–23.

SELECT
    CONCAT(
        ROUND(SUM(transaction_qty * unit_price) / 1000, 1),
        'K'
    ) AS total_sales,
    SUM(transaction_qty) AS total_quantity_sold,
    COUNT(transaction_id) AS total_orders
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
  AND DAYOFWEEK(transaction_date) = 2
  AND HOUR(transaction_time) = 8;
  
  
-- ==========================================
-- 12. SALES BY HOUR — MAY
-- ==========================================
-- Combine sales for each hour across all days in May.
-- Hours use the 24-hour clock: 0–23.

SELECT
    HOUR(transaction_time) AS hour_of_day,
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 1),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY HOUR(transaction_time)
ORDER BY hour_of_day;


-- ==========================================
-- 13. SALES BY DAY OF WEEK — MAY
-- ==========================================
-- Combine sales for each weekday across May.
-- Sort from Sunday to Saturday.

SELECT
    DAYNAME(transaction_date) AS day_of_week,
    CONCAT(
        ROUND(SUM(unit_price * transaction_qty) / 1000, 1),
        'K'
    ) AS total_sales
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY
    DAYOFWEEK(transaction_date),
    DAYNAME(transaction_date)
ORDER BY DAYOFWEEK(transaction_date);