DROP DATABASE IF EXISTS warehouse_db;
CREATE DATABASE warehouse_db;
USE warehouse_db;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    reorder_level INT,
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    movement_speed VARCHAR(20),
    expiry_date DATE,
    stock_type VARCHAR(20),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    order_date DATE,
    delivery_date DATE,
    expected_date DATE,
    is_fulfilled BOOLEAN,
    supplier_id INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

INSERT INTO suppliers VALUES
(1, 'Supplier A'),
(2, 'Supplier B'),
(3, 'Supplier C');

INSERT INTO products VALUES
(1, 'Product X', 'Electronics', 20, 1),
(2, 'Product Y', 'Clothing', 50, 2),
(3, 'Product Z', 'Food', 30, 3);

INSERT INTO inventory VALUES
(1, 1, 15, 'Fast', '2025-09-10', 'Online'),
(2, 2, 60, 'Medium', '2026-01-15', 'Offline'),
(3, 3, 25, 'Slow', '2025-08-20', 'Online');

INSERT INTO orders VALUES
(1, 1, 10, '2025-07-01', '2025-07-05', '2025-07-04', 1, 1),
(2, 2, 20, '2025-07-03', '2025-07-10', '2025-07-07', 1, 2),
(3, 3, 15, '2025-07-05', '2025-07-12', '2025-07-08', 1, 3),
(4, 3, 5, '2025-07-10', '2025-07-18', '2025-07-12', 1, 3);

SELECT * FROM products
WHERE product_id IN (
  SELECT product_id FROM inventory WHERE quantity < (
    SELECT reorder_level FROM products WHERE products.product_id = inventory.product_id
  )
);

SELECT product_id, name,
CASE
  WHEN movement_speed = 'Fast' THEN 'Fast Moving'
  WHEN movement_speed = 'Medium' THEN 'Medium Moving'
  ELSE 'Slow Moving'
END AS category_type
FROM products p
JOIN inventory i ON p.product_id = i.product_id;

SELECT supplier_id, name FROM suppliers s
WHERE supplier_id = (
  SELECT supplier_id FROM orders o
  WHERE o.supplier_id = s.supplier_id
  GROUP BY supplier_id
  ORDER BY AVG(DATEDIFF(delivery_date, expected_date)) ASC
  LIMIT 1
);

SELECT s.name, 
  COUNT(CASE WHEN o.is_fulfilled = 1 THEN 1 END) * 100.0 / COUNT(*) AS fulfillment_rate
FROM orders o
JOIN suppliers s ON o.supplier_id = s.supplier_id
GROUP BY s.name;

SELECT * FROM inventory WHERE stock_type = 'Online'
UNION ALL
SELECT * FROM inventory WHERE stock_type = 'Offline';

SELECT * FROM inventory
WHERE expiry_date <= CURDATE() + INTERVAL 30 DAY;
