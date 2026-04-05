DROP DATABASE IF EXISTS superstore;
CREATE DATABASE superstore;
USE superstore;

CREATE TABLE orders (
    row_id INT,
    order_id VARCHAR(20),
    order_date VARCHAR(20),
    ship_date VARCHAR(20),
    ship_mode VARCHAR(30),
    customer_id VARCHAR(20),
    customer_name VARCHAR(50),
    segment VARCHAR(20),
    country VARCHAR(30),
    city VARCHAR(30),
    state VARCHAR(30),
    postal_code VARCHAR(10),
    region VARCHAR(15),
    product_id VARCHAR(25),
    category VARCHAR(20),
    sub_category VARCHAR(20),
    product_name VARCHAR(200),
    sales DECIMAL(10,2),
    quantity INT,
    discount DECIMAL(4,2),
    profit DECIMAL(10,2)
);

CREATE TABLE people (
    person VARCHAR(50),
    region VARCHAR(15)
);

CREATE TABLE returns (
    returned VARCHAR(5),
    order_id VARCHAR(20)
);

SELECT COUNT(*) FROM orders;   
SELECT COUNT(*) FROM people;   
SELECT COUNT(*) FROM returns;  

-- Monthly Revenue Trend
SELECT 
    LEFT(order_date, 7) AS month,
    ROUND(SUM(sales), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY LEFT(order_date, 7)
ORDER BY month;

-- Sales by Region with Manager Name (JOIN)
SELECT 
    o.region,
    p.person AS regional_manager,
    ROUND(SUM(o.sales), 2) AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN people p ON o.region = p.region
GROUP BY o.region, p.person
ORDER BY total_sales DESC;

-- Top 10 Products by Revenue
SELECT 
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS units_sold
FROM orders
GROUP BY product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;

-- Customer Segment Performance
SELECT 
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS avg_order_value
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;

-- Return Rate by Category (JOIN)
SELECT 
    o.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    ROUND(COUNT(DISTINCT r.order_id) * 100.0 / 
    COUNT(DISTINCT o.order_id), 2) AS return_rate_pct
FROM orders o
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY o.category
ORDER BY return_rate_pct DESC;

-- Window Function: Sales Rank by State
SELECT 
    state,
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_in_region
FROM orders
GROUP BY state, region
ORDER BY region, rank_in_region;

