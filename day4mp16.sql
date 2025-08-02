DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    name VARCHAR(100),
    policy_type VARCHAR(50)
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    client_id INT,
    agent_id INT,
    claim_amount DECIMAL(10,2),
    status VARCHAR(20),
    filed_date DATE,
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    claim_id INT,
    amount_paid DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

INSERT INTO clients VALUES
(1, 'Alice', 'Health'),
(2, 'Bob', 'Vehicle'),
(3, 'Charlie', 'Home');

INSERT INTO agents VALUES
(1, 'Agent Smith'),
(2, 'Agent Jane');

INSERT INTO claims VALUES
(1, 1, 1, 10000, 'Approved', '2025-07-01'),
(2, 1, 1, 15000, 'Pending', '2025-07-15'),
(3, 2, 2, 20000, 'Rejected', '2025-06-20'),
(4, 2, 2, 18000, 'Approved', '2025-05-25'),
(5, 3, 1, 25000, 'Approved', '2025-07-28');

INSERT INTO payments VALUES
(1, 1, 10000, '2025-07-10'),
(2, 4, 18000, '2025-06-01'),
(3, 5, 25000, '2025-07-30');

SELECT policy_type, AVG(claim_amount) AS avg_claim
FROM clients c
JOIN claims cl ON c.client_id = cl.client_id
GROUP BY policy_type;

SELECT claim_id, client_id, claim_amount,
CASE 
  WHEN status = 'Approved' THEN 'Approved'
  WHEN status = 'Pending' THEN 'Pending'
  ELSE 'Rejected'
END AS claim_status
FROM claims;

SELECT * FROM claims
WHERE filed_date < '2025-01-01'
UNION ALL
SELECT * FROM claims
WHERE filed_date >= '2025-01-01';

SELECT client_id, claim_id, claim_amount
FROM claims c1
WHERE claim_amount = (
  SELECT MAX(claim_amount)
  FROM claims c2
  WHERE c2.client_id = c1.client_id
);

SELECT a.agent_id, a.name, AVG(c.claim_amount) AS avg_claims
FROM agents a
JOIN claims c ON a.agent_id = c.agent_id
GROUP BY a.agent_id;

SELECT * FROM claims
WHERE QUARTER(filed_date) = QUARTER(CURDATE()) AND YEAR(filed_date) = YEAR(CURDATE());
