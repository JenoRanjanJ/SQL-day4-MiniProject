DROP DATABASE IF EXISTS shopping_db;
CREATE DATABASE shopping_db;
USE shopping_db;

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE carts (
    cart_id INT PRIMARY KEY,
    user_id INT,
    product_id INT,
    added_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT,
    product_id INT,
    order_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO users VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

INSERT INTO products VALUES
(1, 'Phone', 'Electronics', 50000),
(2, 'Shoes', 'Fashion', 2000),
(3, 'Book', 'Education', 500);

INSERT INTO carts VALUES
(1, 1, 1, '2025-07-20', 'Abandoned'),
(2, 1, 2, '2025-07-22', 'Completed'),
(3, 1, 1, '2025-07-24', 'Abandoned'),
(4, 1, 3, '2025-07-25', 'Abandoned'),
(5, 1, 2, '2025-07-26', 'Abandoned'),
(6, 2, 1, '2025-07-20', 'Completed'),
(7, 2, 2, '2025-07-22', 'Completed'),
(8, 3, 3, '2025-07-21', 'Abandoned');

INSERT INTO orders VALUES
(1, 1, 2, '2025-07-22'),
(2, 2, 1, '2025-07-20'),
(3, 2, 2, '2025-07-22');

SELECT user_id FROM carts 
WHERE status = 'Abandoned'
GROUP BY user_id
HAVING COUNT(*) > 3;

SELECT 
    cart_id,
    user_id,
    product_id,
    status,
    CASE 
        WHEN status = 'Completed' THEN 'Completed'
        ELSE 'Abandoned'
    END AS cart_status_label
FROM carts;

SELECT user_id, product_id, added_date FROM carts
UNION
SELECT user_id, product_id, order_date FROM orders;

SELECT 
    c1.user_id,
    c1.product_id,
    p.name,
    COUNT(*) AS abandon_count
FROM carts c1
JOIN products p ON c1.product_id = p.product_id
WHERE c1.status = 'Abandoned'
AND c1.product_id = (
    SELECT c2.product_id
    FROM carts c2
    WHERE c2.user_id = c1.user_id AND c2.status = 'Abandoned'
    GROUP BY c2.product_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
GROUP BY c1.user_id, c1.product_id;

SELECT * FROM carts
WHERE status = 'Abandoned'
AND added_date >= CURDATE() - INTERVAL 7 DAY;

SELECT 
    u.user_id,
    u.name,
    COUNT(DISTINCT c.cart_id) AS total_carts,
    SUM(CASE WHEN c.status = 'Completed' THEN 1 ELSE 0 END) AS completed_carts,
    ROUND(SUM(CASE WHEN c.status = 'Completed' THEN 1 ELSE 0 END)/COUNT(DISTINCT c.cart_id)*100, 2) AS conversion_rate
FROM users u
LEFT JOIN carts c ON u.user_id = c.user_id
GROUP BY u.user_id;
