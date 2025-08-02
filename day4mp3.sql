DROP DATABASE retail_db;
CREATE DATABASE retail_db;
USE retail_db;

CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    region VARCHAR(50)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    name VARCHAR(100),
    store_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    store_id INT,
    product_id INT,
    employee_id INT,
    quantity INT,
    total_amount DECIMAL(10,2),
    sale_date DATE,
    sale_channel VARCHAR(20),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO stores VALUES
(1, 'Store A', 'North'),
(2, 'Store B', 'South'),
(3, 'Store C', 'East');

INSERT INTO employees VALUES
(101, 'Alice', 1),
(102, 'Bob', 2),
(103, 'Charlie', 3),
(104, 'Diana', 1);

INSERT INTO products VALUES
(201, 'Laptop', 1200.00),
(202, 'Phone', 800.00),
(203, 'Headphones', 150.00),
(204, 'Keyboard', 50.00);

INSERT INTO sales VALUES
(1, 1, 201, 101, 2, 2400.00, '2025-06-10', 'Offline'),
(2, 2, 202, 102, 3, 2400.00, '2025-06-15', 'Offline'),
(3, 3, 203, 103, 5, 750.00, '2025-06-18', 'Online'),
(4, 1, 204, 104, 4, 200.00, '2025-07-01', 'Online'),
(5, 2, 201, 102, 1, 1200.00, '2025-07-05', 'Offline'),
(6, 3, 202, 103, 2, 1600.00, '2025-07-10', 'Offline'),
(7, 1, 203, 101, 3, 450.00, '2025-07-15', 'Offline');

SELECT 
    s.store_id,
    s.store_name,
    SUM(sa.total_amount) AS store_revenue,
    (
        SELECT SUM(total_amount)
        FROM sales
    ) AS total_revenue,
    ROUND(SUM(sa.total_amount) / (SELECT SUM(total_amount) FROM sales) * 100, 2) AS revenue_percentage
FROM stores s
JOIN sales sa ON s.store_id = sa.store_id
GROUP BY s.store_id, s.store_name;

SELECT e.employee_id, e.name, s.region, SUM(sa.total_amount) AS employee_total
FROM employees e
JOIN sales sa ON e.employee_id = sa.employee_id
JOIN stores s ON e.store_id = s.store_id
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e2
    JOIN sales sa2 ON e2.employee_id = sa2.employee_id
    JOIN stores s2 ON e2.store_id = s2.store_id
    WHERE s2.region = s.region
    GROUP BY e2.employee_id
    HAVING SUM(sa2.total_amount) > SUM(sa.total_amount)
)
GROUP BY e.employee_id, e.name, s.region;

SELECT * FROM (
    SELECT * FROM sales WHERE sale_channel = 'Online'
    UNION
    SELECT * FROM sales WHERE sale_channel = 'Offline'
) AS combined_sales;

SELECT 
    product_id,
    product_name,
    SUM(quantity) AS total_units_sold,
    CASE
        WHEN SUM(quantity) >= 5 THEN 'Top Seller'
        WHEN SUM(quantity) >= 3 THEN 'Medium'
        ELSE 'Low'
    END AS sales_category
FROM sales sa
JOIN products p ON sa.product_id = p.product_id
GROUP BY product_id, product_name;

SELECT 
    MONTH(sale_date) AS sale_month,
    YEAR(sale_date) AS sale_year,
    SUM(total_amount) AS monthly_sales
FROM sales
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY sale_year, sale_month;

SELECT 
    st.store_id,
    st.store_name,
    SUM(sa.total_amount) AS total_sales
FROM sales sa
JOIN stores st ON sa.store_id = st.store_id
GROUP BY st.store_id, st.store_name;
