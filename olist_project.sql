CREATE DATABASE olist_project;

-- CREATE EMPTY RAW TABLES:

CREATE TABLE customers_raw (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);

CREATE TABLE sellers_raw (
    seller_id TEXT,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);

CREATE TABLE products_raw (
    product_id TEXT,
    product_category_name TEXT,
    product_name_length TEXT,
    product_description_length TEXT,
    product_photos_qty TEXT,
    product_weight_g TEXT,
    product_length_cm TEXT,
    product_height_cm TEXT,
    product_width_cm TEXT
);

CREATE TABLE orders_raw (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
);

CREATE TABLE order_items_raw (
    order_id TEXT,
    order_item_id TEXT,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TEXT,
    price TEXT,
    freight_value TEXT
);

CREATE TABLE payments_raw (
    order_id TEXT,
    payment_sequential TEXT,
    payment_type TEXT,
    payment_installments TEXT,
    payment_value TEXT
);

CREATE TABLE reviews_raw (
    review_id TEXT,
    order_id TEXT,
    review_score TEXT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT
);

CREATE TABLE geolocation_raw (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat TEXT,
    geolocation_lng TEXT,
    geolocation_city TEXT,
    geolocation_state TEXT
);

CREATE TABLE category_translation_raw (
    product_category_name TEXT,
    product_category_name_english TEXT
);

-- LOAD DATA INTO RAW TABLES:

COPY customers_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_customers_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY sellers_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_sellers_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY products_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_products_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY orders_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_orders_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY order_items_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_order_items_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY payments_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_order_payments_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY reviews_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_order_reviews_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY geolocation_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\olist_geolocation_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY category_translation_raw
FROM 'C:\Users\Public\data science\SQL\Kaggle projects\olist_dataset\product_category_name_translation.csv'
DELIMITER ','
CSV HEADER;

-- Row-loss checks (VALIDATION) before cleaning

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL OR customer_id = '') AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE customer_id IS NULL OR customer_id = '') / COUNT(*),
        2
    ) AS pct_rows_lost
FROM customers_raw;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE seller_id IS NULL OR seller_id = '') AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE seller_id IS NULL OR seller_id = '') / COUNT(*),
        2
    ) AS pct_rows_lost
FROM sellers_raw;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE product_id IS NULL OR product_id = '') AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE product_id IS NULL OR product_id = '') / COUNT(*),
        2
    ) AS pct_rows_lost
FROM products_raw;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL OR order_id = '') AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_id IS NULL OR order_id = '') / COUNT(*),
        2
    ) AS pct_rows_lost
FROM orders_raw;

-- Order_items: loss due to PK columns only

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR order_id = ''
           OR order_item_id IS NULL OR order_item_id = ''
    ) AS rows_lost_pk,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_id IS NULL OR order_id = ''
               OR order_item_id IS NULL OR order_item_id = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_pk
FROM order_items_raw;

-- Order_items: extra loss due to critical analysis columns

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE price IS NULL OR price = ''
           OR freight_value IS NULL OR freight_value = ''
    ) AS rows_lost_critical_cols,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE price IS NULL OR price = ''
               OR freight_value IS NULL OR freight_value = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_critical_cols
FROM order_items_raw;

-- Order_items: Check combined loss
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR order_id = ''
           OR order_item_id IS NULL OR order_item_id = ''
           OR price IS NULL OR price = ''
           OR freight_value IS NULL OR freight_value = ''
    ) AS rows_lost_total,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_id IS NULL OR order_id = ''
               OR order_item_id IS NULL OR order_item_id = ''
               OR price IS NULL OR price = ''
               OR freight_value IS NULL OR freight_value = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_total
FROM order_items_raw;

-- Payments - loss due to PK columns only:
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR order_id = ''
           OR payment_sequential IS NULL OR payment_sequential = ''
    ) AS rows_lost_pk,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_id IS NULL OR order_id = ''
               OR payment_sequential IS NULL OR payment_sequential = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_pk
FROM payments_raw;

-- payments: extra loss due to critical analysis columns

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE payment_value IS NULL OR payment_value = ''
           OR payment_installments IS NULL OR payment_installments = ''
    ) AS rows_lost_critical_cols,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE payment_value IS NULL OR payment_value = ''
               OR payment_installments IS NULL OR payment_installments = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_critical_cols
FROM payments_raw;

-- Payments: Check combined loss

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR order_id = ''
           OR payment_sequential IS NULL OR payment_sequential = ''
           OR payment_value IS NULL OR payment_value = ''
           OR payment_installments IS NULL OR payment_installments = ''
    ) AS rows_lost_total,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_id IS NULL OR order_id = ''
               OR payment_sequential IS NULL OR payment_sequential = ''
               OR payment_value IS NULL OR payment_value = ''
               OR payment_installments IS NULL OR payment_installments = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost_total
FROM payments_raw;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE review_id IS NULL OR review_id = ''
           OR order_id IS NULL OR order_id = ''
    ) AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_id IS NULL OR review_id = ''
               OR order_id IS NULL OR order_id = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost
FROM reviews_raw;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE geolocation_zip_code_prefix IS NULL OR geolocation_zip_code_prefix = ''
    ) AS rows_lost,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE geolocation_zip_code_prefix IS NULL OR geolocation_zip_code_prefix = ''
        ) / COUNT(*),
        2
    ) AS pct_rows_lost
FROM geolocation_raw;
-- Loss of rows calculation shows, 0 loss for all tables due to PK and CAC null removal.


-- Data Validation queries: to check data quality first

SELECT COUNT(*) 
FROM orders_raw
WHERE order_purchase_timestamp IS NOT NULL
  AND order_purchase_timestamp <> ''
  AND order_purchase_timestamp !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*) 
FROM orders_raw
WHERE order_approved_at IS NOT NULL
  AND order_approved_at <> ''
  AND order_approved_at !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*) 
FROM orders_raw
WHERE order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date <> ''
  AND order_delivered_carrier_date !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*) 
FROM orders_raw
WHERE order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date <> ''
  AND order_delivered_customer_date !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*) 
FROM orders_raw
WHERE order_estimated_delivery_date IS NOT NULL
  AND order_estimated_delivery_date <> ''
  AND order_estimated_delivery_date !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';



SELECT COUNT(*)
FROM order_items_raw
WHERE order_item_id IS NOT NULL
  AND order_item_id <> ''
  AND order_item_id !~ '^[0-9]+$';

SELECT COUNT(*)
FROM order_items_raw
WHERE shipping_limit_date IS NOT NULL
  AND shipping_limit_date <> ''
  AND shipping_limit_date !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*)
FROM order_items_raw
WHERE price IS NOT NULL
  AND price <> ''
  AND price !~ '^[0-9]+(\.[0-9]+)?$';

SELECT COUNT(*)
FROM order_items_raw
WHERE freight_value IS NOT NULL
  AND freight_value <> ''
  AND freight_value !~ '^[0-9]+(\.[0-9]+)?$';



SELECT COUNT(*)
FROM payments_raw
WHERE payment_sequential IS NOT NULL
  AND payment_sequential <> ''
  AND payment_sequential !~ '^[0-9]+$';

SELECT COUNT(*)
FROM payments_raw
WHERE payment_installments IS NOT NULL
  AND payment_installments <> ''
  AND payment_installments !~ '^[0-9]+$';

SELECT COUNT(*)
FROM payments_raw
WHERE payment_value IS NOT NULL
  AND payment_value <> ''
  AND payment_value !~ '^[0-9]+(\.[0-9]+)?$';
  
  
  
SELECT COUNT(*)
FROM reviews_raw
WHERE review_score IS NOT NULL
  AND review_score <> ''
  AND review_score !~ '^[0-9]+$';

SELECT COUNT(*)
FROM reviews_raw
WHERE review_creation_date IS NOT NULL
  AND review_creation_date <> ''
  AND review_creation_date !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';

SELECT COUNT(*)
FROM reviews_raw
WHERE review_answer_timestamp IS NOT NULL
  AND review_answer_timestamp <> ''
  AND review_answer_timestamp !~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$';  




SELECT COUNT(*)
FROM products_raw
WHERE product_name_length IS NOT NULL
  AND product_name_length <> ''
  AND product_name_length !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_description_length IS NOT NULL
  AND product_description_length <> ''
  AND product_description_length !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_photos_qty IS NOT NULL
  AND product_photos_qty <> ''
  AND product_photos_qty !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_weight_g IS NOT NULL
  AND product_weight_g <> ''
  AND product_weight_g !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_length_cm IS NOT NULL
  AND product_length_cm <> ''
  AND product_length_cm !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_height_cm IS NOT NULL
  AND product_height_cm <> ''
  AND product_height_cm !~ '^[0-9]+$';

SELECT COUNT(*)
FROM products_raw
WHERE product_width_cm IS NOT NULL
  AND product_width_cm <> ''
  AND product_width_cm !~ '^[0-9]+$';
  
  
  
  
  
SELECT COUNT(*)
FROM geolocation_raw
WHERE geolocation_lat IS NOT NULL
  AND geolocation_lat <> ''
  AND geolocation_lat !~ '^-?[0-9]+(\.[0-9]+)?$';

SELECT COUNT(*)
FROM geolocation_raw
WHERE geolocation_lng IS NOT NULL
  AND geolocation_lng <> ''
  AND geolocation_lng !~ '^-?[0-9]+(\.[0-9]+)?$';  

-- Data Validation shows, all columns have expected default regexp pattern.
-- Note: Since all absolute values are 0, percentage isn't calculted. But its a good practice to calculate percentage alongside.


-- TRANSFORM DATA

CREATE TABLE customers_clean AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM customers_raw
WHERE customer_id IS NOT NULL
  AND customer_id <> '';
  
CREATE TABLE sellers_clean AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM sellers_raw
WHERE seller_id IS NOT NULL
  AND seller_id <> '';

CREATE TABLE products_clean AS
SELECT
    product_id,
    product_category_name,
    product_name_length::INT AS product_name_length,
    product_description_length::INT AS product_description_length,
    product_photos_qty::INT AS product_photos_qty,
    product_weight_g::INT AS product_weight_g,
    product_length_cm::INT AS product_length_cm,
    product_height_cm::INT AS product_height_cm,
    product_width_cm::INT AS product_width_cm
FROM products_raw
WHERE product_id IS NOT NULL
  AND product_id <> '';
  
  
CREATE TABLE orders_clean AS
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp::TIMESTAMP AS order_purchase_timestamp,
    order_approved_at::TIMESTAMP AS order_approved_at,
    order_delivered_carrier_date::TIMESTAMP AS order_delivered_carrier_date,
    order_delivered_customer_date::TIMESTAMP AS order_delivered_customer_date,
    order_estimated_delivery_date::TIMESTAMP AS order_estimated_delivery_date
FROM orders_raw
WHERE order_id IS NOT NULL
  AND order_id <> '';


CREATE TABLE order_items_clean AS
SELECT
    order_id,
    order_item_id::INT AS order_item_id,
    product_id,
    seller_id,
    shipping_limit_date::TIMESTAMP AS shipping_limit_date,
    price::NUMERIC AS price,
    freight_value::NUMERIC AS freight_value
FROM order_items_raw
WHERE order_id IS NOT NULL
  AND order_id <> ''
  AND order_item_id IS NOT NULL
  AND order_item_id <> ''
  AND price IS NOT NULL
  AND price <> ''
  AND freight_value IS NOT NULL
  AND freight_value <> '';
  

CREATE TABLE payments_clean AS
SELECT
    order_id,
    payment_sequential::INT AS payment_sequential,
    payment_type,
    payment_installments::INT AS payment_installments,
    payment_value::NUMERIC AS payment_value
FROM payments_raw
WHERE order_id IS NOT NULL
  AND order_id <> ''
  AND payment_sequential IS NOT NULL
  AND payment_sequential <> ''
  AND payment_installments IS NOT NULL
  AND payment_installments <> ''
  AND payment_value IS NOT NULL
  AND payment_value <> '';
  
  
CREATE TABLE reviews_clean AS
SELECT
    review_id,
    order_id,
    review_score::INT AS review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date::TIMESTAMP AS review_creation_date,
    review_answer_timestamp::TIMESTAMP AS review_answer_timestamp
FROM reviews_raw
WHERE review_id IS NOT NULL
  AND review_id <> ''
  AND order_id IS NOT NULL
  AND order_id <> ''; 
  
CREATE TABLE category_translation_clean AS
SELECT *
FROM category_translation_raw;

CREATE TABLE geolocation_clean AS
SELECT
    geolocation_zip_code_prefix,
    geolocation_lat::NUMERIC AS geolocation_lat,
    geolocation_lng::NUMERIC AS geolocation_lng,
    geolocation_city,
    geolocation_state
FROM geolocation_raw
WHERE geolocation_zip_code_prefix IS NOT NULL
  AND geolocation_zip_code_prefix <> '';

-- Duplicate checks before adding PK(s): Identifying PKs

SELECT customer_id, COUNT(*)
FROM customers_clean
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT seller_id, COUNT(*)
FROM sellers_clean
GROUP BY seller_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*)
FROM products_clean
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*)
FROM orders_clean
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id, COUNT(*)
FROM order_items_clean
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT order_id, payment_sequential, COUNT(*)
FROM payments_clean
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT review_id, order_id, COUNT(*)
FROM reviews_clean
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;


-- Identifying FOREIGN KEYS and checking for orphan rows:

select * from orders_clean;
-- customers_clean (parent) - orders_clean (child) : customer_id 
SELECT customer_id
FROM orders_clean
EXCEPT
SELECT customer_id
FROM customers_clean;
-- 0 orphan rows returned

select * from order_items_clean;
-- order_items_clean - orders_clean : order_id
-- order_items_clean - products_clean : product_id
-- order_items_clean - sellers_clean : seller_id
SELECT order_id
FROM order_items_clean
EXCEPT
SELECT order_id
FROM orders_clean;
-- 0 orphan rows returned
SELECT product_id
FROM order_items_clean
EXCEPT
SELECT product_id
FROM products_clean;
-- 0 orphan rows returned
SELECT seller_id
FROM order_items_clean
EXCEPT
SELECT seller_id
FROM sellers_clean;
-- 0 orphan rows returned

select * from payments_clean;
-- payments_clean - orders_clean : order_id
-- here payment is child and order is parent.
SELECT order_id
FROM payments_clean
EXCEPT
SELECT order_id
FROM orders_clean;
-- 0 orphan rows returned

-- select * from reviews_clean;
-- reviews_clean - orders_clean : order_id FK
-- review child - order parent
SELECT order_id
FROM reviews_clean
EXCEPT
SELECT order_id
FROM orders_clean;
-- 0 orphan rows returned

select * from customers_clean;
-- no FK: parent table

select * from products_clean;
-- parent table - no FK - only PK

select * from sellers_clean;
-- parent table - no FK - only PK

select * from category_translation_clean;
-- reference / lookup table; FK optional, not needed

select * from geolocation_clean;
-- standalone table. no FK to be derived

-- there are only 6 FKs to be created



-- DATA MODELLING
-- SCHEMA DESIGN: PRIMARY KEYS & FOREIGN KEYS

-- PRIMARY KEYS
ALTER TABLE customers_clean ADD PRIMARY KEY (customer_id);

ALTER TABLE sellers_clean ADD PRIMARY KEY (seller_id);

ALTER TABLE products_clean ADD PRIMARY KEY (product_id);

ALTER TABLE orders_clean ADD PRIMARY KEY (order_id);

ALTER TABLE reviews_clean ADD PRIMARY KEY (review_id, order_id);

ALTER TABLE order_items_clean 
ADD PRIMARY KEY (order_id, order_item_id);

ALTER TABLE payments_clean 
ADD PRIMARY KEY (order_id, payment_sequential);

-- FOREIGN KEYS
ALTER TABLE orders_clean
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers_clean(customer_id);

ALTER TABLE order_items_clean
ADD CONSTRAINT fk_order_items_orders
FOREIGN KEY (order_id)
REFERENCES orders_clean(order_id);

ALTER TABLE order_items_clean
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES products_clean(product_id);

ALTER TABLE order_items_clean
ADD CONSTRAINT fk_order_items_sellers
FOREIGN KEY (seller_id)
REFERENCES sellers_clean(seller_id);

ALTER TABLE payments_clean
ADD CONSTRAINT fk_payment_order
FOREIGN KEY (order_id)
REFERENCES orders_clean(order_id);

ALTER TABLE reviews_clean
ADD CONSTRAINT fk_review_order
FOREIGN KEY (order_id)
REFERENCES orders_clean(order_id);

-- PERFORMANCE OPTIMIZATION: INDEXING

-- primary keys automatically created indexes
-- additional indexes are created on frequently filtered columns
CREATE INDEX idx_order_status ON orders_clean(order_status);
CREATE INDEX idx_order_purchase_ts ON orders_clean(order_purchase_timestamp);

-- EXPLAIN ANALYZE is used to study execution plans and understand PostgreSQL optimization behavior.
explain analyze
select *
from orders_clean
where order_status = 'delivered';
-- Seq Scan is used

explain analyze
select *
from orders_clean
where order_status = 'canceled';
-- Index Scan is used

explain analyze
select *
from orders_clean
order by order_purchase_timestamp desc
limit 10;
-- Index scanning is used

explain analyze
select order_purchase_timestamp, round(price + freight_value, 2) as revenue
from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id
where order_purchase_timestamp >= '2017-07-01'
and order_purchase_timestamp < '2017-08-01';
-- Index Scan is used

explain analyze
select DATE_TRUNC('month', order_purchase_timestamp) as month, round(sum(price + freight_value), 2) as revenue
from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id
where order_status = 'delivered'
group by 1;
-- Seq Scan is used

-- PostgreSQL used index scans on selective filters such as canceled orders and timestamp range conditions.
-- PostgreSQL still preferred sequential scans for aggregation-heavy or large-table operations such as delivered orders, 
-- where reading large portions of the table was more efficient.

-- VALIDATING FINAL DATA BEFORE RUNNING ANALYSIS
SELECT COUNT(*) FROM customers_clean;
-- 99441
SELECT COUNT(*) FROM orders_clean;
-- 99441
SELECT COUNT(*) FROM order_items_clean;
-- 112650
SELECT COUNT(*) FROM payments_clean;
-- 103886
SELECT COUNT(*) FROM reviews_clean;
-- 99224
SELECT COUNT(*) FROM products_clean;
-- 32951
SELECT COUNT(*) FROM sellers_clean;
-- 3095

select count(*) from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id;
-- 112650

select count(*) from orders_clean as o
join customers_clean as c
on o.customer_id = c.customer_id;
-- 99441

select count(*) from order_items_clean as oi
join products_clean as p
on oi.product_id = p.product_id;
-- 112650

select count(*) from sellers_clean as s
join order_items_clean as oi
on s.seller_id = oi.seller_id;
-- 112650

select count(*) from payments_clean as p
join order_items_clean as oi
on p.order_id = oi.order_id;
-- 117601

select count(*) from orders_clean as o
join reviews_clean as r
on o.order_id = r.order_id;
-- 99224

select count(*) from orders_clean as o
left join reviews_clean as r
on o.order_id = r.order_id
where r.order_id is null;
-- 768 orders do not have any review


-- BASIC METRIC: Total Orders
select count(*) from orders_clean;
-- Total Orders is 99441 



-- REVENUE ANALYSIS

-- Q1. What is the total revenue generated?
select sum(price + freight_value) as revenue from order_items_clean;
-- Observation: The platform generated approximately R$15.84M in gross revenue during the available transaction period (Sep 2016–Aug 2018).

-- Q2. How does revenue trend over time (monthly)?
select DATE_TRUNC('month', order_purchase_timestamp) as month, round(sum(price + freight_value), 2) as revenue
from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id
group by 1
order by 1;
-- Observation:
-- Revenue increased substantially over the period covered by the dataset. After relatively low and volatile revenue in late 2016, monthly revenue crossed six figures in January 2017 and generally continued to grow throughout 2017 and 2018. The highest monthly revenue occurred in November 2017 (R$1.18M), followed by strong performance in early 2018.
-- Interpretation:
-- Monthly revenue grew from ~R$127K in Jan 2017 to consistently above R$1M in 2018, indicating strong marketplace growth. Revenue spikes in November 2017 and early 2018 indicate periods of exceptionally high demand. From March 2018 to August 2018, monthly revenue remained relatively stable between R$1.0M and R$1.16M, suggesting the business may have entered a more mature growth phase.
-- Business Insight:
-- The company appears to have entered a more stable revenue phase by 2018, consistently generating more than R$1 million in monthly revenue. Understanding the drivers behind high-performing months could help management replicate successful strategies and improve future revenue growth.
-- Caveat:
-- September 2016, December 2016, and September 2018 contain unusually low revenue and are likely partial months or incomplete data periods. These months should be excluded when performing trend analysis, forecasting, or growth-rate calculations.


-- Q3. Which months generate the highest revenue?
select DATE_TRUNC('month', order_purchase_timestamp) as month, round(sum(price + freight_value), 2) as revenue
from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id
where order_status = 'delivered'
group by 1
order by 2 desc;
-- Observation:
-- November 2017 generated the highest monthly revenue (R$1.18M). Several months in 2018 also recorded revenue above R$1M, with April 2018, May 2018, March 2018, and January 2018 being among the strongest-performing months.
-- Interpretation:
-- The highest-revenue months are concentrated in late 2017 and early 2018, indicating that the marketplace experienced its strongest sales period during this phase. The fact that multiple consecutive months exceeded R$1M indicates that the business achieved a sustained high-revenue period rather than relying on a single exceptional month.
-- Business Insight:
-- Analyzing the factors behind the exceptional performance in November 2017 and the strong first half of 2018 could help identify successful promotional campaigns, seasonal demand patterns, or operational improvements that can be replicated in future periods.

-- Q3a. How much revenue is tied to non-delivered orders?
select round(sum(price + freight_value), 2) as non_delivered_order_value
from order_items_clean as oi
join orders_clean as o
on oi.order_id = o.order_id
where order_status != 'delivered';
-- Observation:
-- Approximately R$423.8K of order value is tied to non-delivered orders, including orders in approved, canceled, invoiced, processing, shipped, and unavailable statuses.
-- Business Insight:
-- Order fulfillment appears highly effective, with only a small proportion of order value tied to non-delivered orders. Reducing cancellations and delivery failures could further improve revenue realization.


-- Q4. What is the average order value (AOV)?
-- Method 1:
-- AvgOrderValue: total revenue / total number of orders
select round(sum(price + freight_value)/ count(distinct order_id), 2) as AvgOrderValue
from order_items_clean;
-- Average order value is R$.160.58
-- Method 2:
select round(avg(order_value), 2) from (
select sum(price + freight_value) as order_value
from order_items_clean
group by order_id);
-- Observation: 
-- Average order value is R$.160.58
-- Interpretation:
-- Although AOV is R$160.58, the median order value is substantially lower (~R$105 from Q.11), indicating that typical customer spending is below the average and that a small number of high-value orders increase the mean.
-- Business Insight:
-- Since the median order value is lower than the mean, increasing spending among typical customers may have a larger impact than relying on a smaller number of high-value orders. Strategies such as product bundling, cross-selling, upselling, and minimum-order incentives could increase typical order value and overall revenue.
-- Caveat:
-- AOV alone does not represent the spending behaviour of a typical customer because it is sensitive to extreme high-value orders. Median and percentile values should also be considered.


-- 2. Customer Analysis
-- Q5. How many unique customers are there?
select count(distinct customer_unique_id) from customers_clean;
-- Observation: The platform served 96,096 unique customers during the analysis period.

-- Q6. How many repeat vs one-time customers?
select count(*) filter (where customer_types = 'one_time_customers') as one_time_customers,
count(*) filter (where customer_types = 'repeat_customers') as repeat_customers from 
(select c.customer_unique_id, case when count(*) > 1 then 'repeat_customers'
else 'one_time_customers' end as customer_types from orders_clean as o
join customers_clean as c
on o.customer_id = c.customer_id
where order_status = 'delivered'
group by 1) as  a;
-- Observation:
-- one_time_customers: 90557
-- repeat_customers: 2801
-- Approximately 97% of customers placed a single order, while only 3% placed multiple orders.
-- Interpretation:
-- Customer purchases are predominantly one-time transactions, indicating limited repeat purchasing behavior. 
-- Business Insight: Improving customer retention may present a larger growth opportunity than customer acquisition alone.
-- Caveat: A low repeat-customer rate may reflect either weak customer retention or rapid acquisition of new customers. 


-- Q7. What is the average number of orders per customer?
select round(avg(orderPerCustomer), 2) as avgNoOfOrders from(
select c.customer_unique_id, count(o.order_id) as orderPerCustomer
from orders_clean as o
join customers_clean as c
on o.customer_id = c.customer_id
where order_status = 'delivered'
group by c.customer_unique_id
) as a;
-- Observation: The average customer placed 1.03 orders during the analysis period.
-- Interpretation: This aligns with Q6, indicating that most customers purchased only once.

-- Q8. Which customers generate the highest revenue?
select c.customer_unique_id, sum(oi.price+ oi.freight_value) as revenue,
round((sum(oi.price+ oi.freight_value)*100)/sum(sum(oi.price+ oi.freight_value)) over(), 2) as percent_contribution
from customers_clean as c
join orders_clean as o
on c.customer_id = o.customer_id
join order_items_clean as oi
on oi.order_id = o.order_id
where order_status = 'delivered'
group by c.customer_unique_id
order by revenue desc
limit 10;
-- Observation: 
-- The highest-spending customer generated R$13.7K in revenue, while no individual customer contributed more than 0.1% of total revenue.
-- Interpretation:
-- Revenue is well diversified across the customer base rather than concentrated among a few high-value customers.
-- Business Insight:
-- A diversified revenue base reduces dependency on individual customers and improves revenue stability.


-- 3. Order & Sales Analysis
-- Q9. How many orders are delivered, canceled, etc.?
select  order_status, count(order_id) as order_count, 
round((count(order_id)*100)/sum(count(order_id)) over(), 2) as order_pct
from orders_clean
group by order_status
order by order_pct desc;
-- Observation: Approximately 97% of orders were successfully delivered, while cancellations and other non-completed statuses each account for less than 1% of total orders.
-- Interpretation: The platform demonstrates strong order fulfillment performance with relatively low cancellation and failure rates.

-- Q10. What is the average number of items per order?
select round(avg(items_count_per_order), 2) as avg_items_per_order
from (select count(order_item_id) as items_count_per_order
      from order_items_clean
      group by order_id) as a;
-- Observation: Average number of items per order is 1.14
-- Interpretation: Most orders contain a single item, indicating limited multi-item purchasing behavior.
-- Business Insight: Increasing basket size through product bundles, cross-selling, or complementary product recommendations could improve revenue per order and operational efficiency.

-- Q11. What is the distribution of order values?
-- Baseline Metrics: Order-Level Summary Statistics
select min(order_value) as floor, 
       percentile_cont(0.25) within group(order by order_value) as lower_quartile,
	   percentile_cont(0.5) within group(order by order_value) as median,
	   avg(order_value) as mean,	  
	   percentile_cont(0.75) within group(order by order_value) as upper_quartile,
	   max(order_value) as ceiling,
	   mode() within group (order by order_value) as mode
	   from
	   (
select order_id, sum(price+freight_value) as order_value
from order_items_clean
group by order_id
order by order_value desc)as a;
-- min value:     9.59
-- 0.25     :    61.98
-- mode     :    77.57
-- median   :   105.29
-- mean     :   160.58
-- 0.75     :   176.87
-- max value: 13664.08
-- median is lesser than mean : so the data skewed to the right.

-- Anchor Method is used for distribution analysis
-- threshold 1 - ~0.25  : R$ 50
-- threshold 2 - ~median: R$ 100 
-- threshold 3 - ~mean  : R$ 150
-- threshold 4 - ~0.75  : R$ 200

select category, count(order_value) as order_value_count from (
select order_id, sum(price+freight_value) as order_value, 
case when sum(price+freight_value) <= 50 then '1.Budget_customers (50 and below)'
	 when sum(price+freight_value) <= 100 then '2.core_low (51-100)'
	 when sum(price+freight_value) <= 150 then '3.core_high (101-150)'
	 when sum(price+freight_value) <= 200 then '4.premium_customers (151-200)'
	 else '5.elite_customers (201 and above)' end as category
from order_items_clean
group by order_id) as a
group by category
order by 2 desc;
-- Observation: The largest segment consists of Core Low orders (R$51–100) with 30,050 orders, followed by Elite orders (R$200+) with 20,093 orders. Together, these segments contribute to more than 50% of order counts. 
-- Interpretation: Demand is concentrated at two distinct spending levels: a large group of moderate-spending customers and a substantial group of high-spending customers. This suggests the marketplace serves both value-oriented and premium purchasing behaviors.
-- Business Insight: Targeted pricing, promotions, and product positioning for both the mid-value (R$51–100) and high-value (R$200+) segments could further increase revenue.

-- 4. Product Analysis
-- Q12. Which products generate the most revenue?
select product_category_name_english, sum(price+freight_value) as revenue,
round(sum(price+freight_value)*100/sum(sum(price+freight_value)) over(), 2) as pct_revenue
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
join products_clean as p
on p.product_id= oi.product_id
join category_translation_clean as ct
on p.product_category_name = ct.product_category_name
where order_status = 'delivered'
group by product_category_name_english
order by revenue desc;
-- Observation: 
-- Out of 71 products in total, "health_beauty" (R$ 1412089.53), "watches_gifts"( R$ 1264333.12) & "bed_bath_table"( R$ 1225209.26) contribute to 25% of revenue.
-- The next 25% is contributed by "sports_leisure" (R$ 1118256.91), "computers_accessories" (R$ 1032723.77), "furniture_decor" (R$ 880329.92), "housewares" (R$ 758392.25) i.e. along with the top 3 performers they contribute to 50%.
-- 64 other products contribute to rest of the 50% of revenue.
-- Interpretation:
-- A relatively small number of product categories (10%) drive a disproportionately large share of revenue (50%).
-- Business Insight:
-- Maintaining the performance of these high-revenue categories while improving lower-performing categories could maximize overall revenue.


-- Q13. Which product categories are most popular?
select product_category_name_english, count(oi.order_id) as order_count,
round(count(oi.order_id) * 100.0 / sum(count(oi.order_id)) over (), 2) as pct_order_count
from products_clean as p
join order_items_clean as oi
on p.product_id= oi.product_id
join category_translation_clean as ct
on p.product_category_name = ct.product_category_name
join orders_clean o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by product_category_name_english
order by order_count desc;

-- Observation:
-- "bed_bath_table" (10953), "health_beauty" (9465) & "sports_leisure" (8431) contribute to more than 25% of orders and along with "furniture_decor" (8160), "computers_accessories" (7644), "housewares" (6795), "watches_gifts" (5859) contribute to 50% of orders.
-- i.e. 10% of product categories contribute to 50% of orders.
-- 64 other products contribute to rest of the 50% of orders.
-- In comparison with Q12,
-- health_beauty & bed_bath_table are in first quartile contributors of both orders & revenue, but watches_gifts generate higher revenue in spite of comparatively lower order counts. contrastingly sports_leisure contributes to lesser revenue compared to higher order counts.
-- But overall the same product categories are in the top 2 quartiles of both Popularity & Revenue contribution i.e. "bed_bath_table", "health_beauty", "sports_leisure", "furniture_decor", "computers_accessories", "housewares" & "watches_gifts" although the popularity and revenue are not perfectly aligned.

-- Interpretation: Customer demand is concentrated in a relatively small number of product categories.i.e. 10% of product categories contribute to 50% of orders.
-- Business Insight: Maintaining the popularity of these leading categories while improving demand for lower-performing categories could increase overall sales.

-- Q14. Which products are most frequently ordered?
select product_id, count(order_item_id) as order_count
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by product_id
order by order_count desc;

-- Observation: Out of 32,216 products sold, only 56 products were ordered more than 100 times, and only 13 products exceeded 200 orders. The most frequently ordered product was purchased 520 times.
-- Interpretation: Order frequency is widely distributed across products, with only a small proportion being purchased frequently.
-- Business Insight: It is evident that disproportionate frequency of orders exists among products. Different strategies should be developed for high- and low-frequency products rather than applying a single approach across all products.


-- 5. Seller Analysis
-- Q15. Which sellers generate the highest revenue?
select *, sum(revenue) over(order by revenue desc) as cumulative_revenue,
	round(sum(revenue) over(order by revenue desc)*100/sum(revenue) over(), 2) pct_rev_cum_sum
from(
select seller_id, sum(price + freight_value) as revenue
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by seller_id ) as a;

-- Observation: total sellers are 2970 (for delivered orders only); top 29 sellers (0.98% of sellers) contribute to 25% of revenue generation i.e. R$ 3.87M & top 132 sellers (4.44% of sellers) contribute to 50% of revenue generation i.e. R$ 7.70M. 2838 sellers (95.56% of sellers) contribute to remaining 50% of the revenue generated.
-- Interpretation: Revenue is highly concentrated among a small proportion of sellers. i.e less than 5% of sellers drive 50% of revenue generation of which less than 1% of sellers generate 25% of revenue.
-- Business Insight: High revenue generating sellers must be frequently monitored & seen to that they are satisfied with the platform since their loss would highly impact the platforms revenue generation. Simultaneously, care must be taken to increase the revenue generation of other sellers so that the risk of loss of high performing sellers could be reduced by diversifying the revenue generated by sellers.

-- Q16. Which sellers sell the most items?
select *, round(sum(order_count) over(order by order_count desc ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)*100/sum(order_count) over(), 2) as pct_order_count_cum_sum
from (select oi.seller_id, count(order_item_id) as order_count
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by oi.seller_id) as a;
-- Observation: Top 13 sellers sell 1000 – 2000 items & they contribute to around 17% of orders.
-- 27 sellers i.e. 0.91% of sellers sell 25% of the orders
-- 129 sellers i.e. 4.34% of sellers sell 50% of the orders
-- Interpretation:
-- disproportionate contribution of orders by sellers i.e less than 5% of sellers contribute to 50% of orders of which less than 1% of sellers contribute to 25% of orders.
-- This proportion is similar to the contribution to revenue generation by the sellers.
-- So the concentration of order volume closely mirrors the concentration of revenue.
-- Business Insight: same as Q15


-- Q17. What is the average revenue per seller?
select sum(revenue)/count(seller_id) avg_rev_per_seller
from (
select seller_id, sum(price + freight_value) as revenue
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by seller_id) as a;

-- Observation: average revenue generated per seller is R$. 5191.84
-- Caveat: since the presence of high performing sellers as seen above would result in a right skewed figure, median & mode is expected to be below mean. So R$. 5191.84 is not expected to typical contribution by sellers since high performing outliers increase the contribution per seller up.
-- Business Insight: same as Q.15&16

-- 6. Payment Analysis
-- Q18. What are the most used payment methods?
select payment_type, count(order_id), round(count(order_id)*100/sum(count(order_id)) over(),2) as pct_contribution
from payments_clean
group by payment_type
order by count(order_id) desc;
-- Note: This counts payment method usage, not unique orders. If one order uses both credit card and voucher, both methods are counted because both were actually used.

-- Observation: of the 5 payment categories, "credit_card", "boleto", "voucher", "debit_card" & "not_defined"
-- credit card & boleto approximately contributes to 74% & 19% of payments respectively & they account for 93% of payments. voucher & debit cards approxly contribute to 6% & 1% respectively. not_defined category is negligible.
-- Interpretation: Customers overwhelmingly prefer credit cards (74%) and boleto (19%) for payment, which together account for 93% of all payment transactions.
-- Business Insight: credit payments are to be facilities are to be focused more in terms of increasing user comfort & promotions could be done on credit card payments.


-- Q19. Do certain payment types have higher order values?
-- (Do customers who use certain payment methods spend more money per order?)
with temp as (
select order_id, sum(price + freight_value) as order_value
from order_items_clean group by order_id)
select p.payment_type, round(avg(t.order_value)) as avg_order_value
from payments_clean as p
join temp as t on t.order_id = p.order_id
group by p.payment_type
order by avg_order_value desc;
-- Observation: Average order value is highest for credit card payments (R$ 167), followed by boleto (R$ 145), debit card (R$ 141), and voucher payments (R$ 139).
-- Interpretation: Payment method has only a modest association with average order value, with credit card users spending slightly more on average.
-- Business Insight: Promoting credit card offers or EMI options may encourage higher spending.


-- Q20. What is the average number of installments?
select payment_type, round(avg(payment_installments), 2) as avg_installments 
from payments_clean 
group by payment_type 
order by avg(payment_installments) desc;
-- Observation: only credit card payments have an average of ~3.5 installments per transaction, all other payment types have an average of 1 installment indicating they are used for single payment transactions.
-- Interpretation: Customers generally prefer paying in full, except for credit card purchases where installment payments are common.

-- 7. Review & Satisfaction Analysis
-- Q21. What is the distribution of review scores?
select review_score, count(order_id) as no_of_orders,
round(count(order_id)*100/sum(count(order_id)) over(), 2) as pct_of_orders
from reviews_clean
group by review_score
order by no_of_orders desc;
-- Observation: 57% of orders have 5 score followed by 19% having 4 score, both accounting for around 75% of review scores. 3 score account 8% & 1,2 account for the rest with 1 score having highest pct contribution i.e. 11.5% & finally 2 score accounting for 3%.
-- Interpretation: most orders have given positive reviews i.e. 4 & 5. overall customer satisfaction is on the positive side. 1 review score orders account for 11.5% of orders i.e. 11424 orders, so looking into these orders would be crucial to improving customer satisfaction. 
-- Business Insight: maintaining high ratings while reducing negative reviews would make the platform more reliable & expand the customer base.

-- Q22. Do higher-value orders receive better reviews?
with temp as (select oi.order_id, sum(price+freight_value) as order_value 
from order_items_clean as oi 
group by oi.order_id)
, temp2 as (
	select order_id, round(avg(review_score),0) as review_score from reviews_clean
	group by order_id
)
select review_score, round(avg(order_value),2) as avg_order_value
from temp2 as t2
join temp as t
on t2.order_id = t.order_id
group by review_score
order by avg_order_value desc;
-- Observation: orders with lowest review scores 1 & 2 are having comparatively high avg order values i.e. R$195 & R$172 respectively. But higher review scores of 3,4 & 5 have similar avg order values ranging between 151 to 157 Brazilian Dollars.
-- Interpretation: So higher-value orders do not receive better reviews.
-- Business Insight: This shows High-value orders should receive additional attention to ensure customer expectations are met.
-- Caveat: Since this query finding is based on order values having particular a review score, these values are susceptible to be influenced by outliers.

-- Q23. What is the average review score per seller?
with temp as (
select seller_id, round(avg(r.review_score)) as avg_review_score
from order_items_clean as o
inner join reviews_clean as r 
on r.order_id = o.order_id
group by seller_id order by avg_review_score desc)
select avg_review_score, count(*) as no_of_sellers from temp group by avg_review_score order by no_of_sellers desc;

-- note: 
-- total sellers: 3,090
-- Observation:
-- Most of the sellers have positive reviews. 
-- ~1500 sellers have an average review_score of 4 stars.
-- ~1000 sellers have 5 star review_scores.
-- relatively fewer sellers (~600) have lower ratings (1-3 stars).

-- Interpretation: 
-- 81% of sellers have 4 & 5 ratings
-- Seller ratings are generally high across the platform.
-- Business Insight: Investigate consistently low-rated sellers to improve customer satisfaction.

-- 8. Delivery Analysis
-- Q24. What is the average delivery time?
select * from order_items_clean;
select avg(order_delivered_customer_date - order_approved_at)
as avg_delivery_time
from orders_clean
where order_status = 'delivered';
-- Observation: The average delivery time is 11 days
-- Interpretation: Delivery performance appears reasonably efficient.
-- Business Insight: Reducing delivery time further may improve customer satisfaction and repeat purchases.

-- Q25. How many orders are delivered late?
-- delivered date vs estimated date
select count(*) as late_deliveries, round(count(*)*100.0/(select count(*)from orders_clean where order_status = 'delivered'), 2)
as pct_late_deliveries
from orders_clean
where order_status = 'delivered' and
order_delivered_customer_date > order_estimated_delivery_date;
-- Observation: Approximately 7,826 delivered orders were delivered later than the estimated delivery date, accounting for nearly 8% of all delivered orders.
-- Interpretation: This indicates that the majority of deliveries (around 92%) were completed on or before the expected date, reflecting relatively strong delivery performance overall.

-- Q26. Does delivery delay affect review scores?
select
case when order_delivered_customer_date > order_estimated_delivery_date then 'late_delivery'
     else 'on_time_delivery' end as delivery_type,
round(avg(r.review_score), 2) as avg_review_score
from orders_clean as o
left join reviews_clean as r
on o.order_id = r.order_id
where order_status = 'delivered'
group by delivery_type;
-- Observation & Interpretation:
-- late_delivery clearly affects review score with average review score for late deliveries being ~2.5 whereas the average review score for orders delivered on time is ~4
-- Business Insight: Reducing delivery delays is likely to improve customer satisfaction.

-- 9. Advanced/high impact questions
-- Q27. Monthly revenue growth rate
with temp as (select date_trunc('month', order_purchase_timestamp) as month, sum(price + freight_value) as revenue
from orders_clean as o
join order_items_clean as oi
on o.order_id = oi.order_id
where order_status = 'delivered'
group by date_trunc('month', order_purchase_timestamp)),
temp2 as (select generate_series(date '2016-09-01', date '2018-08-01', interval '1 month') as month)
, temp3 as (select t2.month, t.revenue, lag(t.revenue) over(order by t2.month) as lag_revenue 
from temp2 as t2 left join temp as t on t.month = t2.month)
select *, round((revenue - lag_revenue)*100/lag_revenue, 2) as growth_rate from temp3;
-- Observation: Monthly revenue growth fluctuates considerably, with both positive and negative growth months.
-- Interpretation: Despite short-term fluctuations, the overall growth trend is upward, indicating healthy but volatile business growth with temporary corrections rather than sustained declines.
-- Business Insight: The business is expanding successfully. Management should investigate the drivers of both high-growth and negative-growth months to sustain long-term growth and reduce volatility.

-- Q28. Customer retention rate
select round(sum (case when no_of_orders > 1 then 1 else 0 end) * 100.0 / count(customer_unique_id), 2) as customer_retention_rate from(
select customer_unique_id, count(*) as no_of_orders 
from orders_clean as o join customers_clean as c on o.customer_id = c.customer_id
where order_status = 'delivered' group by customer_unique_id order by no_of_orders desc) as a;
-- Observation & Interpretation: Repeat customer rate is 3%, indicating that the platform has a very high share of one-time customers and limited repeat purchasing behaviour.
-- Business Insight: Customer retention programs could increase repeat purchases and lifetime value.

-- Q29. Top 20% products contribution (Pareto analysis)
select count(*) from products_clean;
-- total no. of products: 32951
select count(*)*20/100 from products_clean;
-- 20% of total no. of products: 6590
with temp as (select *, round(sum(pct_revenue) over(order by revenue desc), 2) as cum_pct_revenue,
row_number() over(order by revenue desc) as rn
from(
select product_id, sum(price+freight_value) as revenue,
sum(price+freight_value)*100/sum(sum(price+freight_value)) over() as pct_revenue
from order_items_clean as oi
join orders_clean o
on oi.order_id = o.order_id
where order_status = 'delivered'
group by product_id
order by revenue desc) as a)

select * from temp where rn = 6590;
-- Observation:
-- total no. of products: 32951
-- 20% of total no. of products: 6590
-- The top 20% of products contribute approximately 73.57% of total delivered revenue. 
-- Interpretation: This indicates a strong Pareto-like pattern, where a relatively small share of products drives the majority of revenue.
-- Business Insight: Focus on sustaining the performance of top product categories while developing strategies to improve sales of lower-performing categories.

-- Q30. Revenue by state
select customer_state, round(sum(oi.price + oi.freight_value), 2) as revenue,
round(sum(oi.price + oi.freight_value) * 100.0/sum(sum(oi.price + oi.freight_value)) over (),2) as pct_revenue
from orders_clean o
join customers_clean c on o.customer_id = c.customer_id
join order_items_clean oi on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_state
order by revenue desc;

-- Observation: 3 states SP, RJ & MG contribute to around 62% of revenue with 37%, 13% & 12% respectively. rest of the 24 states each contribute to around 5% or less.
-- Interpretation: Revenue is geographically concentrated in three states.
-- Business Insight: Business strategy could be different for the 2 category of states. In states with strong presence, retaining & expanding is needed while in other states the reason for not having higher revenue generation is to be studied & acted accordingly.
