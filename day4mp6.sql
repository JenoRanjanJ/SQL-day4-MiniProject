DROP database loan_db;
CREATE DATABASE loan_db;
USE loan_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE loan_types (
    type_id INT PRIMARY KEY,
    type_name VARCHAR(50)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    type_id INT,
    amount DECIMAL(10,2),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (type_id) REFERENCES loan_types(type_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    loan_id INT,
    payment_date DATE,
    amount_paid DECIMAL(10,2),
    due_date DATE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

INSERT INTO customers VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

INSERT INTO loan_types VALUES
(101, 'Home Loan'),
(102, 'Car Loan'),
(103, 'Personal Loan');

INSERT INTO loans VALUES
(1001, 1, 101, 500000.00, '2024-01-01', '2034-01-01', 'active'),
(1002, 2, 102, 300000.00, '2024-03-01', '2029-03-01', 'closed'),
(1003, 3, 103, 100000.00, '2025-01-01', '2026-01-01', 'active');

INSERT INTO payments VALUES
(201, 1001, '2025-01-01', 25000.00, '2025-01-01'),
(202, 1001, '2025-02-01', 25000.00, '2025-02-01'),
(203, 1002, '2024-04-01', 50000.00, '2024-04-01'),
(204, 1002, '2024-05-01', 50000.00, '2024-05-01'),
(205, 1002, '2024-06-01', 200000.00, '2024-06-01'),
(206, 1003, '2025-02-01', 10000.00, '2025-01-15');

-- Subquery in SELECT: Outstanding balance for each loan
SELECT 
    l.loan_id,
    c.name AS customer_name,
    l.amount AS total_loan_amount,
    (
        SELECT SUM(p.amount_paid)
        FROM payments p
        WHERE p.loan_id = l.loan_id
    ) AS total_paid,
    l.amount - (
        SELECT IFNULL(SUM(p.amount_paid), 0)
        FROM payments p
        WHERE p.loan_id = l.loan_id
    ) AS outstanding_balance
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id;

-- JOIN + GROUP BY: Total repayments per loan type
SELECT 
    lt.type_name,
    SUM(p.amount_paid) AS total_repaid
FROM payments p
JOIN loans l ON p.loan_id = l.loan_id
JOIN loan_types lt ON l.type_id = lt.type_id
GROUP BY lt.type_name;

-- CASE: Loan status
SELECT 
    l.loan_id,
    l.amount,
    SUM(p.amount_paid) AS total_paid,
    CASE 
        WHEN SUM(p.amount_paid) >= l.amount THEN 'Closed'
        WHEN SUM(p.amount_paid) >= l.amount * 0.5 THEN 'On Track'
        ELSE 'Delayed'
    END AS payment_status
FROM loans l
LEFT JOIN payments p ON l.loan_id = p.loan_id
GROUP BY l.loan_id, l.amount;

-- UNION ALL: Active and closed loans
SELECT * FROM loans WHERE status = 'active'
UNION ALL
SELECT * FROM loans WHERE status = 'closed';

-- Correlated subquery: Customers whose payments exceed their own average
SELECT DISTINCT p.loan_id, c.name AS customer_name
FROM payments p
JOIN loans l ON p.loan_id = l.loan_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE p.amount_paid > (
    SELECT AVG(p2.amount_paid)
    FROM payments p2
    WHERE p2.loan_id = p.loan_id
);

-- DATEDIFF: Delay in payments
SELECT 
    payment_id,
    loan_id,
    payment_date,
    due_date,
    DATEDIFF(payment_date, due_date) AS delay_days
FROM payments
WHERE payment_date > due_date;
