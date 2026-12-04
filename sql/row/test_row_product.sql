SET SEARCH_PATH TO row;

SELECT *
FROM row_product;

-- ========================
-- CHECKING FOR DUBLICATES
-- ========================


SELECT COUNT(*) AS dublicates
FROM(
SELECT COUNT(*)
FROM row_product
GROUP BY product_id,manufacturer,department,brand,commodity_desc,sub_commodity_desc,current_size_of_product
HAVING COUNT(*) > 1
)x


-- ===================================
-- CHECKING FOR NULLS
-- ===================================

WITH nulls_checking AS (
SELECT 
COUNT(*) AS total,
COUNT(*) FILTER(WHERE product_id IS NULL) AS product_id,
COUNT(*) FILTER(WHERE product_id IS NULL) AS manufacturer,
COUNT(*) FILTER(WHERE department IS NULL) AS department,
COUNT(*) FILTER(WHERE brand IS NULL) AS brand,
COUNT(*) FILTER(WHERE commodity_desc IS NULL) AS commodity_desc,
COUNT(*) FILTER(WHERE sub_commodity_desc IS NULL) AS sub_commodity_desc,
COUNT(*) FILTER(WHERE current_size_of_product IS NULL) AS current_size_of_product
FROM row_product
)
SELECT * FROM nulls_checking;


-- ==================================================================================
-- CHECKING product_id
-- ==================================================================================


SELECT DISTINCT product_id
FROM row_product;



SELECT DISTINCT product_id
FROM row_product 
WHERE product_id < 0 OR product_id IS NULL;



-- ============================================================================
-- CHECKING manufacturer
-- ============================================================================

SELECT DISTINCT manufacturer 
FROM row_product
ORDER BY 1 ASC;

SELECT manufacturer 
FROM row_product 
WHERE manufacturer < 0 OR manufacturer IS NULL;
-- ===============================================================================
-- CHECKING department
-- ===============================================================================

SELECT department
FROM row_product
ORDER BY 1 ASC;

SELECT DISTINCT *
FROM row_product 
WHERE department IS NULL OR TRIM(department) = '';

SELECT department,COUNT(*) AS missing_department_transactions
FROM row_transaction_data t
JOIN 
row_product p
	ON(t.product_id = p.product_id)
WHERE TRIM(department) = '' OR department IS NULL
GROUP BY department;

SELECT COUNT(*) AS total,
ROUND(100.0 * COUNT(*) FILTER (WHERE p.department IS NULL OR TRIM(department) = '')/ COUNT(*),2) AS missing_department_transactions_pcnt
FROM row_transaction_data t
JOIN
row_product p
	ON(p.product_id = t.product_id);


-- INVESTIGATE REQUIRED

-- ====================================================================================
-- CHECKING BRAND 
-- ====================================================================================

SELECT distinct brand 
FROM row_product;

-- ======================================================================================
-- CHECKING commodity_desc AND sub_commodity_desc
-- ======================================================================================

SELECT DISTINCT commodity_desc
FROM row_product
ORDER BY 1 ASC;


SELECT DISTINCT 
sub_commodity_desc
FROM row_product;

SELECT DISTINCT sub_commodity_desc
FROM row_product 
WHERE sub_commodity_desc ~ '[()]'
-- INVESTIGATE REQUIRED

SELECT * FROM 
row_product
ORDER BY department ASC;

-- sinc departmen is missing commodity_desc,sub_commidty_desc and current_size_of_product are also missing


--- =======================================================================================================
-- CHECKING sub_commodity_desc
-- ========================================================================================================

SELECT DISTINCT current_size_of_product
FROM row_product;


SELECT *
FROM row_product 
WHERE TRIM(current_size_of_product) = '' OR current_size_of_product IS NULL
ORDER BY department;


SELECT DISTINCT current_size_of_product
FROM row_product 
WHERE REGEXP_REPLACE(current_size_of_product,'[0-9]','','g') = ''; -- only numbers 

SELECT DISTINCT current_size_of_product
FROM row_product 
WHERE REGEXP_REPLACE(current_size_of_product,'[a-zA-Z]','','g') = ''; -- only letters


SELECT DISTINCT current_size_of_product
FROM  row_product 
WHERE current_size_of_product ~ '[0-9]' AND current_size_of_product ~ '[a-zA-Z]'; -- alphanumeric data


-- INVESTIGATE REQUIRED

-- =========================================================================================================








