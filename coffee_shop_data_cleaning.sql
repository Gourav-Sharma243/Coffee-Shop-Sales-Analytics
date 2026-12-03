-- ==========================================
-- COFFEE SHOP DATA CLEANING
-- ==========================================

-- Preview the data and column types.
SELECT *
FROM coffee_shop_sales
LIMIT 10;

DESCRIBE coffee_shop_sales;


-- ==========================================
-- 1. CONVERT TRANSACTION DATE TO DATE
-- ==========================================
-- Assumes all values use YYYY-MM-DD format.

ALTER TABLE coffee_shop_sales
MODIFY COLUMN transaction_date DATE;


-- ==========================================
-- 2. CONVERT TRANSACTION TIME TO TIME
-- ==========================================
-- Assumes all values use HH:MM:SS format.
-- No UPDATE is needed for values already in this format.

ALTER TABLE coffee_shop_sales
MODIFY COLUMN transaction_time TIME;


-- ==========================================
-- 3. CLEAN THE TRANSACTION ID COLUMN NAME
-- ==========================================
-- Remove the unwanted characters from the imported header.
-- Run only if this is the exact existing column name.

ALTER TABLE coffee_shop_sales
RENAME COLUMN `ï»¿transaction_id` TO `transaction_id`;


-- ==========================================
-- 4. CHECK THE UPDATED STRUCTURE
-- ==========================================

DESCRIBE coffee_shop_sales;