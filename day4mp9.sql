CREATE DATABASE food_ordering_db;
USE food_ordering_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    area VARCHAR(100)
);

CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    name VARCHAR(100),
    area VARCHAR(100)
);

CREATE TABLE dishes (
    dish_id INT PRIMARY KEY,
    name VARCHAR(100),
    restaurant_id INT,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    dish_id INT,
    order_type VARCHAR(20),
    order_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (dish_id) REFERENCES dishes(dish_id)
);

INSERT INTO customers VALUES
(1, 'Alice', 'North'),
(2, 'Bob', 'South'),
(3, 'Charlie', 'East'),
(4, 'Diana', 'North');

INSERT INTO restaurants VALUES
(1, 'Pizza Place', 'North'),
(2, 'Burger Joint', 'South'),
(3, 'Taco Spot', 'East');

INSERT INTO dishes VALUES
(101, 'Pizza', 1),
(102, 'Burger', 2),
(103, 'Taco', 3);

INSERT INTO orders VALUES
(1001, 1, 101, 'Delivery', '2025-08-01', 500.00),
(1002, 1, 101, 'Pickup', '2025-08-02', 500.00),
(1003, 2, 102, 'Delivery', '2025-08-01', 250.00),
(1004, 3, 103, 'Delivery', '2025-08-01', 300.00),
(1005, 4, 101, 'Delivery', '2025-08-02', 500.00),
(1006, 2, 102, 'Pickup', '2025-08-02', 250.00),
(1007, 1, 103, 'Delivery', '2025-08-01', 300.00);

SELECT 
    d.name AS dish_name,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS popularity_percent
FROM orders o
JOIN dishes d ON o.dish_id = d.dish_id
GROUP BY d.name;

SELECT 
    area_order_stats.area,
    area_order_stats.total_orders
FROM (
    SELECT c.area, COUNT(*) AS total_orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.area
) AS area_order_stats;

SELECT 
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS total_orders,
    CASE 
        WHEN COUNT(o.order_id) >= 4 THEN 'Frequent'
        WHEN COUNT(o.order_id) >= 2 THEN 'Occasional'
        ELSE 'New'
    END AS customer_segment
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;

SELECT 
    c1.customer_id,
    c1.name,
    c1.area,
    (
        SELECT MAX(total_amt)
        FROM (
            SELECT o2.customer_id, SUM(o2.amount) AS total_amt
            FROM orders o2
            JOIN customers c2 ON o2.customer_id = c2.customer_id
            WHERE c2.area = c1.area
            GROUP BY o2.customer_id
        ) AS area_totals
    ) AS max_order_in_area
FROM customers c1;

SELECT * FROM orders WHERE order_type = 'Delivery'
UNION ALL
SELECT * FROM orders WHERE order_type = 'Pickup';

SELECT 
    DATE(order_date) AS delivery_day,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE(order_date)
ORDER BY delivery_day;
