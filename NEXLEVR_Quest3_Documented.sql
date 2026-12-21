-- NEXLEVR Quest 3: Retail Store Business Analysis
-- MySQL | Simulated data | Currency: INR
-- Setup below is intended for a fresh database only. Do not rerun setup on an
-- existing database: CREATE and INSERT statements may fail with duplicate keys.
-- For an existing database, run only the SELECT queries in the analysis section.
-- Revenue = quantity * unit_price for Completed orders only.
-- Churn is an inactivity proxy as of 2026-06-30, not a confirmed departure.

-- SECTION 1: DATABASE AND SAMPLE DATA
CREATE DATABASE nexlevr_store;

USE nexlevr_store;

USE nexlevr_store;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);
SHOW TABLES;
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);
SHOW TABLES;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(30),
    FOREIGN KEY (customer_id) 
        REFERENCES customers(customer_id)
);
SHOW TABLES;

CREATE TABLE order_details (
    detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
SHOW TABLES;

INSERT INTO customers
(customer_id, customer_name, city, signup_date)
VALUES
(1, 'Rahul Sharma', 'Hyderabad', '2026-01-05'),
(2, 'Priya Reddy', 'Bengaluru', '2026-01-10'),
(3, 'Arjun Kumar', 'Chennai', '2026-01-15'),
(4, 'Sneha Rao', 'Hyderabad', '2026-02-01'),
(5, 'Vikram Singh', 'Mumbai', '2026-02-10'),
(6, 'Ananya Gupta', 'Delhi', '2026-02-15'),
(7, 'Rohit Verma', 'Pune', '2026-03-01'),
(8, 'Kavya Reddy', 'Hyderabad', '2026-03-05'),
(9, 'Aditya Rao', 'Bengaluru', '2026-03-10'),
(10, 'Divya Sharma', 'Chennai', '2026-03-15');

SELECT * FROM customers;

INSERT INTO products
(product_id, product_name, category, price)
VALUES
(1, 'Laptop', 'Electronics', 55000.00),
(2, 'Smartphone', 'Electronics', 25000.00),
(3, 'Wireless Mouse', 'Accessories', 800.00),
(4, 'Keyboard', 'Accessories', 1500.00),
(5, 'Office Chair', 'Furniture', 6500.00),
(6, 'Study Table', 'Furniture', 4500.00),
(7, 'Headphones', 'Electronics', 2500.00),
(8, 'Notebook', 'Stationery', 150.00),
(9, 'Pen Set', 'Stationery', 100.00),
(10, 'USB Cable', 'Accessories', 350.00);

SELECT * FROM products;

INSERT INTO orders
(order_id, customer_id, order_date, order_status)
VALUES
(101, 1, '2026-01-10', 'Completed'),
(102, 2, '2026-01-20', 'Completed'),
(103, 3, '2026-01-25', 'Completed'),
(104, 1, '2026-02-05', 'Completed'),
(105, 4, '2026-02-10', 'Completed'),
(106, 5, '2026-02-18', 'Cancelled'),
(107, 2, '2026-03-05', 'Completed'),
(108, 6, '2026-03-12', 'Completed'),
(109, 7, '2026-03-20', 'Completed'),
(110, 1, '2026-04-02', 'Completed'),
(111, 4, '2026-04-10', 'Completed'),
(112, 8, '2026-04-15', 'Completed'),
(113, 2, '2026-05-05', 'Completed'),
(114, 9, '2026-05-12', 'Pending'),
(115, 1, '2026-06-01', 'Completed');

SELECT * FROM orders;

INSERT INTO order_details
(detail_id, order_id, product_id, quantity, unit_price)
VALUES
(1, 101, 1, 1, 55000.00),
(2, 101, 3, 2, 800.00),
(3, 102, 2, 1, 25000.00),
(4, 103, 4, 2, 1500.00),
(5, 103, 8, 5, 150.00),
(6, 104, 7, 2, 2500.00),
(7, 105, 5, 1, 6500.00),
(8, 106, 1, 1, 55000.00),
(9, 107, 2, 1, 25000.00),
(10, 108, 6, 2, 4500.00),
(11, 109, 9, 10, 100.00),
(12, 110, 1, 1, 55000.00),
(13, 110, 4, 1, 1500.00),
(14, 111, 5, 2, 6500.00),
(15, 112, 3, 3, 800.00),
(16, 113, 7, 2, 2500.00),
(17, 114, 2, 1, 25000.00),
(18, 115, 1, 1, 55000.00),
(19, 115, 10, 2, 350.00);

SELECT * FROM order_details;

-- SECTION 2: BUSINESS ANALYSIS QUERIES

-- Query 1: Total store revenue
-- Business question: Total store revenue?
-- Explanation: Sum quantity times unit price for completed orders only.
-- Expected insight: 264450.00 INR; excludes pending and cancelled orders.
SELECT 
    ROUND(SUM(od.quantity * od.unit_price), 2) AS total_revenue
FROM order_details od
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'Completed';

-- Query 2: Monthly revenue
-- Business question: Monthly revenue?
-- Explanation: Group completed sales by year and month.
-- Expected insight: January leads with 85350 INR; May has 5000 INR.
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    ROUND(SUM(od.quantity * od.unit_price), 2)
        AS monthly_revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
WHERE o.order_status = 'Completed'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

-- Query 3: Top five customers
-- Business question: Top five customers?
-- Explanation: Rank customers by completed purchase value.
-- Expected insight: Rahul Sharma leads with 173800 INR.
SELECT
    c.customer_id,
    c.customer_name,
    ROUND(SUM(od.quantity * od.unit_price), 2)
        AS total_spent
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_details od
    ON o.order_id = od.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 5;

-- Query 4: Top five products by revenue
-- Business question: Top five products by revenue?
-- Explanation: Rank products by completed sales value.
-- Expected insight: Laptop leads with 165000 INR.
SELECT
    p.product_name,
    ROUND(SUM(od.quantity * od.unit_price), 2)
        AS product_revenue
FROM products p
JOIN order_details od ON p.product_id = od.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY product_revenue DESC, p.product_id
LIMIT 5;

-- Query 5: Revenue by category
-- Business question: Revenue by category?
-- Explanation: Group completed sales by product category.
-- Expected insight: Electronics leads with 225000 INR.
SELECT
    p.category,
    ROUND(SUM(od.quantity * od.unit_price), 2)
        AS category_revenue
FROM products p
JOIN order_details od ON p.product_id = od.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Query 6: Monthly order count
-- Business question: Monthly order count?
-- Explanation: Count completed orders by month, without counting individual items.
-- Expected insight: January, March and April each have 3 completed orders.
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'Completed'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- Query 7: Average order value
-- Business question: Average order value?
-- Explanation: Divide completed revenue by the number of distinct completed orders.
-- Expected insight: 264450 / 13 = 20342.31 INR.
SELECT
    ROUND(
        SUM(od.quantity * od.unit_price) /
        COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
WHERE o.order_status = 'Completed';

-- Query 8: Customers without orders
-- Business question: Customers without orders?
-- Explanation: Find registered customers with no order of any status.
-- Expected insight: Divya Sharma has no orders.
SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Query 9: Customer churn risk
-- Business question: Customer churn risk?
-- Explanation: Find customers whose last completed purchase was more than 90 days before the reporting date.
-- Expected insight: As of 2026-06-30, Arjun Kumar (156 days) is inactive. This is a risk proxy, not confirmed churn; customers without completed orders are excluded.
SELECT
    c.customer_id,
    c.customer_name,
    MAX(o.order_date) AS last_purchase,
    DATEDIFF('2026-06-30', MAX(o.order_date))
        AS days_inactive
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
HAVING days_inactive > 90
ORDER BY days_inactive DESC;

-- Query 10: Best-selling products by units
-- Business question: Best-selling products by units?
-- Explanation: Rank products by total quantity in completed orders.
-- Expected insight: Pen Set leads with 10 units; ties are broken by product ID.
SELECT
    p.product_name,
    SUM(od.quantity) AS units_sold
FROM products p
JOIN order_details od ON p.product_id = od.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC, p.product_id
LIMIT 5;

