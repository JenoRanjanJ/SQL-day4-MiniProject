DROP DATABASE IF EXISTS saas_db;
CREATE DATABASE saas_db;
USE saas_db;

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100),
    signup_date DATE,
    status VARCHAR(20)
);

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    name VARCHAR(50),
    type VARCHAR(20), 
    price DECIMAL(10,2)
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_id INT,
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    user_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users VALUES
(1, 'Alice', '2023-01-15', 'active'),
(2, 'Bob', '2024-03-10', 'inactive'),
(3, 'Charlie', '2023-11-01', 'trial'),
(4, 'Diana', '2022-12-20', 'active');

INSERT INTO plans VALUES
(1, 'Basic', 'Free', 0.00),
(2, 'Pro', 'Paid', 49.99),
(3, 'Enterprise', 'Paid', 199.99);

INSERT INTO subscriptions VALUES
(1, 1, 2, '2024-01-01', '2024-12-31'),
(2, 2, 1, '2024-03-10', '2024-06-10'),
(3, 3, 2, '2024-04-01', '2024-10-01'),
(4, 4, 3, '2023-01-01', '2025-01-01');

INSERT INTO payments VALUES
(1, 1, 49.99, '2024-01-01'),
(2, 3, 49.99, '2024-04-01'),
(3, 4, 199.99, '2023-01-01'),
(4, 4, 199.99, '2024-01-01');

SELECT p.plan_id, p.name, avg_pay.avg_revenue
FROM plans p
JOIN (
    SELECT plan_id, AVG(amount) AS avg_revenue
    FROM subscriptions s
    JOIN payments pay ON s.user_id = pay.user_id
    GROUP BY plan_id
) AS avg_pay ON p.plan_id = avg_pay.plan_id;

SELECT user_id, name,
CASE 
    WHEN status = 'active' THEN 'Active'
    WHEN status = 'inactive' THEN 'Inactive'
    ELSE 'Trial'
END AS user_activity
FROM users;

SELECT user_id, name, 'Paid' AS tier
FROM users
WHERE user_id IN (SELECT user_id FROM subscriptions WHERE plan_id IN (2,3))
UNION
SELECT user_id, name, 'Free' AS tier
FROM users
WHERE user_id IN (SELECT user_id FROM subscriptions WHERE plan_id = 1);

SELECT 
    MONTH(p.payment_date) AS month,
    YEAR(p.payment_date) AS year,
    SUM(p.amount) AS monthly_revenue
FROM payments p
GROUP BY YEAR(p.payment_date), MONTH(p.payment_date)
ORDER BY year, month;

SELECT 
    u.user_id,
    u.name,
    s.start_date,
    s.end_date
FROM users u
JOIN subscriptions s ON u.user_id = s.user_id
WHERE s.start_date = (
    SELECT MIN(s2.start_date)
    FROM subscriptions s2
    WHERE s2.user_id = u.user_id
);

SELECT * 
FROM subscriptions
WHERE DATEDIFF(end_date, CURDATE()) BETWEEN 0 AND 7;
