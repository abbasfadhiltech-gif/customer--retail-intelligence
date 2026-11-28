
SET SEARCH_PATH TO row;

-- ============================================================
-- 1. CHECKING FOR DUPLICATES
-- ============================================================

SELECT *
FROM (
    SELECT *,
        COUNT(*) OVER (
            PARTITION BY
                household_key,
                basket_id,
                day,
                product_id,
                quantity,
                sales_value,
                store_id,
                retail_disc,
                trans_time,
                week_number,
                coupon_disc,
                coupon_match_disc
        ) AS cnt
    FROM row_transaction_data
) x
WHERE cnt > 1;


-- ============================================================
-- 2. CHECKING FOR NULLS
-- ============================================================

WITH nulls_checking AS (
    SELECT
        COUNT(*) AS total,
        COUNT(*) - COUNT(household_key) AS household_key,
        COUNT(*) - COUNT(basket_id) AS basket_id,
        COUNT(*) - COUNT(day) AS day,
        COUNT(*) - COUNT(product_id) AS product_id,
        COUNT(*) - COUNT(quantity) AS quantity,
        COUNT(*) - COUNT(sales_value) AS sales_value,
        COUNT(*) - COUNT(store_id) AS store_id,
        COUNT(*) - COUNT(retail_disc) AS retail_disc,
        COUNT(*) - COUNT(trans_time) AS trans_time,
        COUNT(*) - COUNT(week_number) AS week_number,
        COUNT(*) - COUNT(coupon_disc) AS coupon_disc,
        COUNT(*) - COUNT(coupon_match_disc) AS coupon_match_disc
    FROM row_transaction_data
)

SELECT *
FROM nulls_Checking;


-- ============================================================
-- 3. CHECKING SALES_VALUE
-- ============================================================

SELECT
    MAX(sales_value) AS max_value,
    MIN(sales_value) AS min_value
FROM row_transaction_data;


-- Checking Sales_value's Outliers Using The Median Absolute Deviation

WITH median AS (
    SELECT
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY sales_value ASC) AS median
    FROM row_transaction_data
),

deviation AS (
    SELECT
        r.*,
        median,
        ABS(sales_value - median) AS deviation
    FROM median m, row_transaction_data r
),

mad AS (
    SELECT
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY deviation ASC) AS mad
    FROM deviation
),
score AS 
(
    SELECT
        d.*,
        m.mad,
        ((d.deviation / NULLIF(m.mad, 0))) * 0.6745 AS score
    FROM deviation d, mad m
),
outlier_status AS(

SELECT *,
    CASE
        WHEN sales_value IS NULL THEN 'missing value'
        WHEN mad = 0 THEN 'cannot determine'
        WHEN score > 3.5 THEN 'outlier'
        ELSE 'normal'
    END AS outlier_status
	FROM score
),
pcnt AS(
SELECT 
	COUNT(*) AS total,
	ROUND(100.0 * COUNT(*) FILTER (WHERE outlier_status = 'normal') / COUNT(*),2) AS normal_pcnt,
	ROUND(100.0 * COUNT(*) FILTER (WHERE outlier_status = 'outlier')/ COUNT(*),2) AS outlier_pcnt,
	ROUND(100.0 * COUNT(*) FILTER (WHERE outlier_status = 'missing value')/COUNT(*),2) AS missing_value_pcnt,
	ROUND(100.0 * COUNT(*) FILTER (WHERE outlier_status = 'cannot determine')/COUNT(*),2) AS cannot_determine_pcnt
FROM outlier_status
)

SELECT * FROM pcnt;


-- INVESTIGATE REQUIRED
-- ============================================================
-- 4. CHECKING QUANTITY
-- ============================================================

SELECT
    MAX(quantity) AS max_quantity,
    MIN(quantity) AS min_quantity,
    AVG(quantity) AS avg_quantity
FROM row_transaction_data;

WITH quantity AS(
SELECT 
	quantity,
	COUNT(*) AS quantity_cnt,
	SUM(sales_value) AS sales_value
FROM row_transaction_data
GROUP BY quantity
)
,
zero_quantity AS (
SELECT 	quantity,sales_value 
FROM
row_transaction_data
WHERE quantity = 0 AND sales_value > 0
ORDER BY sales_value DESC
),
pcnt AS(
SELECT
	COUNT(*) AS total,
	ROUND((100.0 * COUNT(*) FILTER (WHERE quantity = 0 AND sales_value > 0 )) / COUNT(*),5) AS pcnt
FROM row_transaction_data
)

SELECT * FROM pcnt;




-- quantity = 0 but sales value > 0 so -> flag

SELECT *
FROM row_transaction_data
WHERE basket_id IN (
    SELECT basket_id
    FROM row_transaction_data
    WHERE quantity = 0
        AND sales_value > 0
);

-- INVESTIGATE REQUIRED
-- ============================================================
-- 5. CHECKING DAY
-- ============================================================

SELECT
    MAX(day) AS max_day,
    MIN(day) AS min_day
FROM row_transaction_data;


-- ============================================================
-- 6. CHECKING HOUSEHOLD_KEY
-- ============================================================

SELECT
    MAX(household_key) AS max_household_key,
    MIN(household_key) AS min_household_key
FROM row_transaction_data;


-- ============================================================
-- 7. CHECKING BASKET_ID
-- ============================================================

SELECT
    MAX(basket_id) AS max_basket_id,
    MIN(basket_id) AS min_basket_id
FROM row_transaction_data;


-- ============================================================
-- 8. CHECKING PRODUCT_ID
-- ============================================================

SELECT
    MAX(product_id) AS max_product_id,
    MIN(product_id) AS min_product_id
FROM row_transaction_data;


-- ============================================================
-- 9. CHECKING STORE_ID
-- ============================================================

SELECT
    MAX(store_id) AS max_store_id,
    MIN(store_id) AS min_stor_id
FROM row_transaction_data;


-- ============================================================
-- 10. CHECKING RETAIL_DISC
-- ============================================================

SELECT
    MAX(retail_disc) AS max_retail_disc,
    MIN(retail_disc) AS min_retail_disc,
    AVG(retail_disc) AS avg_retail_disc
FROM row_transaction_data;

-- positive values for retail_disc which is wrong

SELECT *
FROM row_transaction_data
WHERE retail_disc > 0;

-- IVESTIGATE REQUIRED


-- ===========================================================
-- CHECKING TRANS_TIME
-- ===========================================================
SELECT 
	MAX(trans_time) AS max_trans_time,
	MIN(trans_time) AS min_trans_time
FROM row_transaction_data;
-- ============================================================
-- 11. CHECKING WEEK_NUMBER
-- ============================================================

SELECT
    MAX(week_number) AS mx_week_number,
    MIN(week_number) AS min_week_number
FROM row_transaction_data;


-- ============================================================
-- 12. CHECKING COUPON_DISC
-- ============================================================

SELECT
    MAX(coupon_disc) AS max_coupon_disc,
    MIN(coupon_disc) AS min_disc,
    AVG(coupon_disc) AS avg_coupon_disc
FROM row_transaction_data;


-- ============================================================
-- 13. CHECKING COUPON_MATCH_DISC
-- ============================================================

SELECT
    MAX(coupon_match_disc) AS max_coupon_match_disc,
    MIN(coupon_match_disc) AS min_coupon_match_disc,
    AVG(coupon_match_disc) avg_coupon_match_disc
FROM row_transaction_data;
