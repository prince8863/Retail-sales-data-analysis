CREATE DATABASE retail;

USE  retail;  

CREATE TABLE orders (
    order_id VARCHAR(12) PRIMARY KEY,
    customer_id VARCHAR(12) NOT NULL,
    order_date DATE NOT NULL,
    city VARCHAR(40),
    state VARCHAR(40),
    sales_channel VARCHAR(20),
    payment_method VARCHAR(30),
    order_status VARCHAR(15)
);

SELECT COUNT(*) FROM orders;

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id VARCHAR(12) NOT NULL,
    product_category VARCHAR(30),
    product_name VARCHAR(60),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_pct DECIMAL(5,2),
    unit_cost DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);

SELECT COUNT(*) FROM order_items;

DESCRIBE orders;
SELECT * FROM orders;
DESCRIBE order_items;

SELECT 
COUNT(*) AS total_rows ,
SUM(order_id IS NULL) AS null_order_id,
SUM(customer_id IS NULL) AS null_customer_id,
SUM(order_date IS NULL) AS null_order_date,
SUM(city IS NULL) AS null_city,
SUM(state IS NULL) AS null_state,
SUM(sales_channel IS NULL) AS null_sales_channel,
SUM(payment_method IS NULL) AS null_payment_method,
SUM(order_status IS NULL) AS null_order_status
FROM orders;

SELECT
    COUNT(*) AS total_rows,
    SUM(order_item_id IS NULL) AS null_item_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(product_category IS NULL) AS null_category,
    SUM(product_name IS NULL) AS null_product,
    SUM(quantity IS NULL) AS null_quantity,
    SUM(unit_price IS NULL) AS null_unit_price,
    SUM(discount_pct IS NULL) AS null_discount,
    SUM(unit_cost IS NULL) AS null_unit_cost
FROM order_items;

SELECT *
FROM order_items
WHERE
    quantity <= 0
    OR unit_price < 0
    OR unit_cost < 0
    OR discount_pct < 0
    OR discount_pct > 100;

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.city,
    oi.product_name,
    oi.quantity,
    oi.unit_price
FROM orders AS o
INNER JOIN order_items AS oi
    ON o.order_id = oi.order_id;
    
    
# Total number of orders placed

SELECT COUNT(*) AS total_orders
FROM orders;

# how may orders in each order_status 

SELECT 
order_status,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

# which sales channel gives highest order
SELECT 
sales_channel,
COUNT(*) AS total_orders
FROM orders
GROUP BY sales_channel
ORDER BY total_orders
LIMIT 1;

# how many orders from each payment method

SELECT 
payment_method,
COUNT(*) AS total_order
FROM orders
GROUP BY payment_method
ORDER BY total_order DESC;

#what is the net sale of every product category

SELECT 
oi.product_category,
ROUND(SUM(oi.quantity * oi.unit_price * (1-oi.discount_pct/100)),2) AS total_net_sales
FROM orders AS o
INNER JOIN order_items AS oi
ON o.order_id = oi.order_id
WHERE O.order_status = 'Delivered'
GROUP BY oi.product_category
ORDER BY total_net_sales DESC ;


# top 5 cities according to net sale 

SELECT 
o.city,
ROUND(SUM(oi.quantity * oi.unit_price * (1-oi.discount_pct/100)),2) AS total_net_sales
FROM orders AS o
INNER JOIN order_items AS oi
ON o.order_id = oi.order_id
WHERE O.order_status = 'Delivered'
GROUP BY o.city
ORDER BY total_net_sales DESC
LIMIT 5;

# Total net sale of every month

SELECT 
DATE_FORMAT(o.order_date , '%y-%m') AS sales_month ,
ROUND(SUM(oi.quantity * oi.unit_price * (1-oi.discount_pct/100)),2) AS total_net_Sales
FROM orders AS o
INNER JOIN order_items as oi 
ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY DATE_FORMAT(o.order_date, '%y-%m')
ORDER BY sales_month;

# top 5 salled products 

SELECT 
oi.product_name,
SUM(oi.quantity) AS total_quantity
FROM orders as o
INNER JOIN order_items as oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY oi.product_name
ORDER BY total_quantity DESC
LIMIT 5;

# what is total profit of each product category

SELECT
product_category,
ROUND(SUM(quantity * unit_price * (1 - discount_pct / 100)- quantity * unit_cost),2) AS total_profit
FROM order_items
GROUP BY product_category
ORDER BY total_profit DESC;

# How many orders have each customer placed / customer having order more than 2

SELECT
order_id,
SUM(quantity) AS total_quantity
FROM order_items
GROUP BY order_id
HAVING SUM(quantity) > 2;