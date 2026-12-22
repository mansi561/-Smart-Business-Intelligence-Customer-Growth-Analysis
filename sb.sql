# Smart Business Intelligence & Customer Growth Analysis


CREATE DATABASE smart_business_db;
USE smart_business_db;
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    registration_date DATE
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    status VARCHAR(30),
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id)
);
CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    cost DECIMAL(10,2)
);
CREATE TABLE Order_Details (
    detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    selling_price DECIMAL(10,2),
    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES Products(product_id)
);
CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    payment_amount DECIMAL(10,2),
    payment_status VARCHAR(30),
    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id)
);
INSERT INTO Customers VALUES
(1, 'Rahul', 'Indore', '2025-01-10'),
(2, 'Amit', 'Bhopal', '2025-02-15'),
(3, 'Priya', 'Delhi', '2025-03-12'),
(4, 'Neha', 'Indore', '2025-04-20'),
(5, 'Rohit', 'Mumbai', '2025-05-10'),
(6, 'Anjali', 'Bhopal', '2025-06-05'),
(7, 'Vikas', 'Delhi', '2025-07-12'),
(8, 'Pooja', 'Mumbai', '2025-08-15'),
(9, 'Karan', 'Indore', '2025-09-01'),
(10, 'Sneha', 'Bhopal', '2025-10-10');
INSERT INTO Orders VALUES
(101, 1, '2025-11-01', 'Delivered'),
(102, 2, '2025-11-02', 'Delivered'),
(103, 3, '2025-11-03', 'Cancelled'),
(104, 1, '2025-11-05', 'Delivered'),
(105, 4, '2025-11-06', 'Delivered'),
(106, 5, '2025-11-08', 'Delivered'),
(107, 6, '2025-11-10', 'Pending'),
(108, 7, '2025-11-12', 'Delivered'),
(109, 8, '2025-11-15', 'Delivered'),
(110, 9, '2025-11-20', 'Delivered');
INSERT INTO Products VALUES
(1, 'Laptop', 'Electronics', 50000, 40000),
(2, 'Mobile', 'Electronics', 20000, 15000),
(3, 'Shoes', 'Fashion', 3000, 1800),
(4, 'Watch', 'Accessories', 5000, 2500),
(5, 'Headphones', 'Electronics', 2000, 1200);
INSERT INTO Order_Details VALUES
(1, 101, 1, 1, 48000),
(2, 102, 2, 2, 19000),
(3, 103, 3, 1, 2800),
(4, 104, 5, 2, 1800),
(5, 105, 3, 2, 2900),
(6, 106, 4, 1, 4800),
(7, 107, 2, 1, 19000),
(8, 108, 1, 1, 49000),
(9, 109, 5, 3, 1800),
(10, 110, 3, 1, 3000);
INSERT INTO Payments VALUES
(1, 101, 48000, 'Paid'),
(2, 102, 38000, 'Paid'),
(3, 103, 2800, 'Refunded'),
(4, 104, 3600, 'Paid'),
(5, 105, 5800, 'Paid'),
(6, 106, 4800, 'Paid'),
(7, 107, 19000, 'Pending'),
(8, 108, 49000, 'Paid'),
(9, 109, 5400, 'Paid'),
(10, 110, 3000, 'Paid');
#Query 1: Total Revenue
SELECT
    SUM(payment_amount) AS total_revenue
FROM Payments
WHERE payment_status = 'Paid';
#City Wise Revenue
SELECT
    c.city,
    SUM(p.payment_amount) AS revenue
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.status = 'Delivered'
AND p.payment_status = 'Paid'
GROUP BY c.city
ORDER BY revenue DESC;
#Top 5 Customers
SELECT
    c.customer_name,
    SUM(p.payment_amount) AS total_spending
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spending DESC
LIMIT 5;
#Product Wise Profit
SELECT
    p.product_name,
    SUM(od.quantity *
    (od.selling_price - p.cost)) AS total_profit
FROM Products p
JOIN Order_Details od
    ON p.product_id = od.product_id
JOIN Orders o
    ON od.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_id, p.product_name
ORDER BY total_profit DESC;
#Repeat Customers
SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1;
#Monthly Revenue Analysis
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(p.payment_amount) AS monthly_revenue
FROM Orders o
JOIN Payments p
    ON o.order_id = p.order_id
WHERE o.status = 'Delivered'
AND p.payment_status = 'Paid'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;
#Cancelled Orders Percentage
SELECT
    COUNT(CASE
        WHEN status = 'Cancelled' THEN 1
    END) * 100.0 / COUNT(*) AS cancellation_percentage
FROM Orders;
#Customer Segmentation
SELECT
    c.customer_name,
    SUM(p.payment_amount) AS spending,
    CASE
        WHEN SUM(p.payment_amount) >= 50000
            THEN 'Premium'
        WHEN SUM(p.payment_amount) >= 20000
            THEN 'Gold'
        ELSE 'Regular'
    END AS customer_category
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
JOIN Payments p
    ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
GROUP BY c.customer_id, c.customer_name;
##Advanced SQL Queries
WITH customer_revenue AS (
    SELECT
        c.city,
        c.customer_name,
        SUM(p.payment_amount) AS revenue
    FROM Customers c
    JOIN Orders o
        ON c.customer_id = o.customer_id
    JOIN Payments p
        ON o.order_id = p.order_id
    WHERE p.payment_status = 'Paid'
    AND o.status = 'Delivered'
    GROUP BY c.city, c.customer_id,
             c.customer_name
),
ranked_customers AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY revenue DESC
        ) AS customer_rank
    FROM customer_revenue
)
SELECT *
FROM ranked_customers
WHERE customer_rank = 1;
# coustomers 30 days no order
SELECT
    c.customer_id,
    c.customer_name
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.customer_id = c.customer_id
    AND o.order_date >=
        DATE_SUB('2025-11-30', INTERVAL 30 DAY)
    AND o.order_date <= '2025-11-30'
);