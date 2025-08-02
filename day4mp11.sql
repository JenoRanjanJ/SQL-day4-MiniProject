DROP database library_db;
CREATE DATABASE library_db;
USE library_db;

CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(100),
    genre VARCHAR(50)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    book_id INT,
    member_id INT,
    loan_date DATE,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    loan_id INT,
    return_date DATE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

INSERT INTO books VALUES
(1, 'Book A', 'Fiction'),
(2, 'Book B', 'Non-Fiction'),
(3, 'Book C', 'Fiction'),
(4, 'Book D', 'Science');

INSERT INTO members VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

INSERT INTO loans VALUES
(1, 1, 1, '2025-07-01'),
(2, 2, 1, '2025-07-15'),
(3, 3, 2, '2025-07-20'),
(4, 2, 2, '2025-07-25'),
(5, 4, 3, '2025-06-01');

INSERT INTO returns VALUES
(1, 1, '2025-07-10'),
(2, 2, '2025-07-20'),
(3, 3, '2025-07-25');

SELECT 
    book_id, 
    title 
FROM books 
WHERE book_id IN (
    SELECT book_id 
    FROM loans 
    GROUP BY book_id 
    HAVING COUNT(*) > (
        SELECT AVG(loan_count) 
        FROM (
            SELECT book_id, COUNT(*) AS loan_count 
            FROM loans 
            GROUP BY book_id
        ) AS avg_loans
    )
);

SELECT 
    member_id, 
    name, 
    CASE 
        WHEN borrow_count >= 5 THEN 'Frequent'
        WHEN borrow_count BETWEEN 2 AND 4 THEN 'Moderate'
        ELSE 'Rare'
    END AS member_type
FROM (
    SELECT 
        m.member_id, 
        m.name, 
        COUNT(l.loan_id) AS borrow_count
    FROM members m
    LEFT JOIN loans l ON m.member_id = l.member_id
    GROUP BY m.member_id, m.name
) AS member_stats;

SELECT 
    b.genre, 
    COUNT(*) AS borrow_count
FROM loans l
JOIN books b ON l.book_id = b.book_id
GROUP BY b.genre;

SELECT member_id, name FROM members WHERE member_id IN (
    SELECT DISTINCT member_id FROM loans
)
UNION
SELECT member_id, name FROM members WHERE member_id NOT IN (
    SELECT DISTINCT member_id FROM loans
);

SELECT member_id FROM loans l1
JOIN books b1 ON l1.book_id = b1.book_id
WHERE b1.genre = 'Fiction'
INTERSECT
SELECT member_id FROM loans l2
JOIN books b2 ON l2.book_id = b2.book_id
WHERE b2.genre = 'Non-Fiction';

SELECT 
    loan_id, 
    book_id, 
    member_id, 
    loan_date
FROM loans
WHERE loan_date >= CURDATE() - INTERVAL 90 DAY;
