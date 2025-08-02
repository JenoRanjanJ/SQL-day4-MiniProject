CREATE DATABASE ecommerce_db;
USE ecommerce_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    join_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE reviews (
    review_id INT PRIMARY KEY,
    customer_id INT,
    review_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO customers VALUES
(1, 'Alice', '2023-02-15'),
(2, 'Bob', '2024-05-10'),
(3, 'Charlie', '2022-08-20'),
(4, 'Diana', '2025-01-05');

INSERT INTO products VALUES
(101, 'Laptop', 1200.00),
(102, 'Mouse', 25.50),
(103, 'Keyboard', 55.00),
(104, 'Monitor', 300.00);

INSERT INTO orders VALUES
(1001, 1, '2025-01-10'),
(1002, 2, '2025-02-20'),
(1003, 1, '2025-03-05'),
(1004, 3, '2024-11-15'),
(1005, 4, '2025-07-01');

INSERT INTO order_items VALUES
(1, 1001, 101, 1),
(2, 1001, 102, 2),
(3, 1002, 104, 1),
(4, 1003, 103, 1),
(5, 1003, 102, 1),
(6, 1004, 102, 2),
(7, 1005, 101, 1),
(8, 1005, 102, 1);

INSERT INTO reviews VALUES
(201, 1, '2025-01-12'),
(202, 2, '2025-02-25'),
(203, 3, '2024-11-20');

SELECT 
    c.customer_id,
    c.name,
    (
        SELECT AVG(o_total)
        FROM (
            SELECT o.order_id, SUM(oi.quantity * p.price) AS o_total
            FROM orders o
            JOIN order_items oi ON o.order_id = oi.order_id
            JOIN products p ON oi.product_id = p.product_id
            WHERE o.customer_id = c.customer_id
            GROUP BY o.order_id
        ) AS order_totals
    ) AS avg_order_value
FROM customers c;

SELECT 
    p.name AS product_name,
    revenue.total_revenue
FROM (
    SELECT 
        product_id, 
        SUM(quantity * price) AS total_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY product_id
) AS revenue
JOIN products p ON revenue.product_id = p.product_id;

SELECT DISTINCT o.customer_id
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id, o.customer_id
HAVING SUM(oi.quantity * p.price) > (
    SELECT AVG(total)
    FROM (
        SELECT o2.order_id, SUM(oi2.quantity * p2.price) AS total
        FROM orders o2
        JOIN order_items oi2 ON o2.order_id = oi2.order_id
        JOIN products p2 ON oi2.product_id = p2.product_id
        WHERE o2.customer_id = o.customer_id
        GROUP BY o2.order_id
    ) AS avg_orders
);

SELECT customer_id, name, 'Old Customer' AS status
FROM customers
WHERE join_date < '2024-01-01'
UNION
SELECT customer_id, name, 'New Customer' AS status
FROM customers
WHERE join_date >= '2024-01-01';

SELECT customer_id FROM orders
INTERSECT
SELECT customer_id FROM reviews;

SELECT 
    c.customer_id,
    c.name,
    SUM(oi.quantity * p.price) AS total_spent,
    CASE 
        WHEN SUM(oi.quantity * p.price) >= 1000 THEN 'High Spender'
        WHEN SUM(oi.quantity * p.price) >= 500 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spending_category
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.name;

SELECT * 
FROM orders 
WHERE YEAR(order_date) = YEAR(CURDATE());
