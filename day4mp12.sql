DROP DATABASE IF EXISTS gym_db;
CREATE DATABASE gym_db;
USE gym_db;

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    name VARCHAR(100),
    join_date DATE,
    membership_end DATE,
    fitness_goal_completed BOOLEAN
);

CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE sessions (
    session_id INT PRIMARY KEY,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    member_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

INSERT INTO members VALUES
(1, 'Alice', '2024-01-10', '2025-01-09', TRUE),
(2, 'Bob', '2024-06-01', '2024-08-31', FALSE),
(3, 'Charlie', '2023-09-15', '2025-03-15', TRUE),
(4, 'Diana', '2024-07-01', '2024-08-15', FALSE);

INSERT INTO trainers VALUES
(1, 'Trainer Mike'),
(2, 'Trainer Zoe');

INSERT INTO sessions VALUES
(1, 1, 1, '2025-01-15'),
(2, 1, 1, '2025-01-20'),
(3, 2, 2, '2024-06-15'),
(4, 3, 2, '2025-03-01'),
(5, 3, 2, '2025-03-10'),
(6, 3, 2, '2025-03-20'),
(7, 4, 1, '2024-07-05');

INSERT INTO payments VALUES
(1, 1, 500.00, '2024-01-10'),
(2, 2, 300.00, '2024-06-01'),
(3, 3, 700.00, '2023-09-15'),
(4, 4, 250.00, '2024-07-01');

SELECT 
    member_id,
    name,
    (
        SELECT COUNT(*) / COUNT(DISTINCT member_id)
        FROM sessions
    ) AS avg_sessions
FROM members;

SELECT 
    member_id,
    name,
    CASE 
        WHEN fitness_goal_completed = 1 THEN 'Achieved'
        ELSE 'Not Achieved'
    END AS goal_status
FROM members;

SELECT 
    t.trainer_id,
    t.name AS trainer_name,
    m.member_id,
    m.name AS most_active_member
FROM trainers t
JOIN members m ON m.member_id = (
    SELECT s.member_id
    FROM sessions s
    WHERE s.trainer_id = t.trainer_id
    GROUP BY s.member_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

SELECT 
    t.trainer_id,
    t.name AS trainer_name,
    COUNT(s.session_id) AS total_sessions
FROM trainers t
JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id, t.name;

SELECT member_id, name, 'Expired' AS status
FROM members
WHERE membership_end < CURDATE()
UNION ALL
SELECT member_id, name, 'Active' AS status
FROM members
WHERE membership_end >= CURDATE();

SELECT *
FROM members
WHERE MONTH(membership_end) = MONTH(CURDATE()) AND YEAR(membership_end) = YEAR(CURDATE());
