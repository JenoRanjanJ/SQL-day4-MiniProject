CREATE DATABASE wallet_monitor_db;
USE wallet_monitor_db;

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    user_id INT,
    wallet_type VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE transactions (
    txn_id INT PRIMARY KEY,
    account_id INT,
    txn_type VARCHAR(20),
    amount DECIMAL(10,2),
    txn_date DATE,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

INSERT INTO users VALUES 
(1, 'Alice', 'Delhi'),
(2, 'Bob', 'Mumbai'),
(3, 'Charlie', 'Chennai'),
(4, 'David', 'Delhi');

INSERT INTO accounts VALUES 
(101, 1, 'PayFast'),
(102, 2, 'PayFast'),
(103, 3, 'QuickPay'),
(104, 4, 'PayFast'),
(105, 2, 'QuickPay'),
(106, 1, 'QuickPay');

INSERT INTO transactions VALUES 
(1, 101, 'Credit', 500.00, '2025-08-01'),
(2, 102, 'Debit', 200.00, '2025-08-02'),
(3, 103, 'Refund', 150.00, '2025-08-01'),
(4, 104, 'Credit', 1000.00, '2025-08-01'),
(5, 105, 'Debit', 300.00, '2025-07-28'),
(6, 106, 'Credit', 700.00, '2025-08-01');

SELECT 
    u.user_id,
    u.name,
    ROUND(AVG(t.amount),2) AS avg_transaction
FROM users u
JOIN accounts a ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY u.user_id, u.name;

SELECT 
    u.city,
    SUM(t.amount) AS total_transaction
FROM users u
JOIN accounts a ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY u.city;

SELECT 
    txn_id,
    txn_type,
    amount,
    txn_date,
    CASE 
        WHEN txn_type = 'Credit' THEN 'Credit'
        WHEN txn_type = 'Debit' THEN 'Debit'
        ELSE 'Refund'
    END AS type_label
FROM transactions;

SELECT user_id FROM accounts WHERE wallet_type = 'PayFast'
UNION
SELECT user_id FROM accounts WHERE wallet_type = 'QuickPay';

SELECT user_id FROM accounts WHERE wallet_type = 'PayFast'
INTERSECT
SELECT user_id FROM accounts WHERE wallet_type = 'QuickPay';

SELECT * FROM transactions
WHERE YEARWEEK(txn_date, 1) = YEARWEEK(CURDATE(), 1);

SELECT * FROM transactions
WHERE YEAR(txn_date) = YEAR(CURDATE())
AND MONTH(txn_date) = MONTH(CURDATE());
