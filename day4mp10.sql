DROP DATABASE real_estate_db;
CREATE DATABASE real_estate_db;
USE real_estate_db;

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE properties (
    property_id INT PRIMARY KEY,
    agent_id INT,
    client_id INT,
    type VARCHAR(50),
    listing_date DATE,
    sale_date DATE,
    price DECIMAL(12, 2),
    status VARCHAR(20),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id),
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);

INSERT INTO agents VALUES
(1, 'Alice', 'New York'),
(2, 'Bob', 'Chicago'),
(3, 'Charlie', 'Los Angeles');

INSERT INTO clients VALUES
(1, 'John'),
(2, 'Jane'),
(3, 'Alex'),
(4, 'Emma');

INSERT INTO properties VALUES
(101, 1, 1, 'House', '2025-05-01', '2025-05-10', 500000, 'Sold'),
(102, 1, 2, 'Apartment', '2025-06-01', NULL, 300000, 'Listed'),
(103, 2, 3, 'Office', '2025-05-15', '2025-05-20', 800000, 'Sold'),
(104, 2, 1, 'Retail', '2025-07-01', NULL, 900000, 'Listed'),
(105, 3, 4, 'Villa', '2025-04-01', '2025-06-01', 1200000, 'Sold');

SELECT agent_id, name
FROM agents
WHERE agent_id IN (
    SELECT agent_id
    FROM properties
    WHERE status = 'Sold'
    GROUP BY agent_id
    HAVING SUM(price) > (
        SELECT AVG(total_sales)
        FROM (
            SELECT agent_id, SUM(price) AS total_sales
            FROM properties
            WHERE status = 'Sold'
            GROUP BY agent_id
        ) AS avg_sales
    )
);

SELECT 
    property_id,
    type,
    CASE 
        WHEN type IN ('House', 'Apartment', 'Villa') THEN 'Residential'
        ELSE 'Commercial'
    END AS category
FROM properties;

SELECT * FROM properties WHERE status = 'Sold'
UNION ALL
SELECT * FROM properties WHERE status = 'Listed';

SELECT 
    agent_id,
    price AS highest_sale
FROM properties p1
WHERE price = (
    SELECT MAX(price)
    FROM properties p2
    WHERE p2.agent_id = p1.agent_id AND p2.status = 'Sold'
);

SELECT 
    a.agent_id,
    a.name,
    a.city,
    SUM(p.price) AS total_sales
FROM agents a
JOIN properties p ON a.agent_id = p.agent_id
WHERE p.status = 'Sold'
GROUP BY a.agent_id, a.name, a.city;

SELECT 
    property_id,
    DATEDIFF(sale_date, listing_date) AS days_on_market
FROM properties
WHERE status = 'Sold';
