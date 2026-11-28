SET SEARCH_PATH TO retail_analytics;

CREATE TABLE row_transaction_data(
household_key INT,
basket_id BIGINT,
DAY INT,
product_id INT,
quantity INT,
sales_value NUMERIC,
store_id INT,
retail_disc NUMERIC,
trans_time TIME,
week_number INT,
coupon_disc NUMERIC,
coupon_match_disc NUMERIC
);

SELECT * FROM row_transaction_data;


