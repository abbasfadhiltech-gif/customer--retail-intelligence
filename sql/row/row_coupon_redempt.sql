SET SEARCH_PATH TO retail_analytics;

CREATE TABLE row_coupon_redempt(
household_key INT,
day INT,
copoun_utc BIGINT,
compaign INT
);

SELECT * FROM row_coupon_redempt;