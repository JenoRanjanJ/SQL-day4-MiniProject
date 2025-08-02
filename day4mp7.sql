CREATE DATABASE course_analytics_db;
USE course_analytics_db;

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    batch VARCHAR(20)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    title VARCHAR(100)
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enroll_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

CREATE TABLE completion (
    completion_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    completion_date DATE,
    score INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students VALUES 
(1, 'Alice', '2024-A'),
(2, 'Bob', '2024-B'),
(3, 'Charlie', '2024-A'),
(4, 'David', '2024-B');

INSERT INTO courses VALUES 
(101, 'SQL'),
(102, 'Python'),
(103, 'Java');

INSERT INTO enrollments VALUES
(1, 1, 101, '2024-01-01'),
(2, 2, 102, '2024-01-02'),
(3, 3, 101, '2024-01-03'),
(4, 1, 102, '2024-01-04'),
(5, 4, 101, '2024-01-05'),
(6, 4, 102, '2024-01-06');

INSERT INTO completion VALUES
(1, 1, 101, '2024-02-01', 88),
(2, 2, 102, '2024-03-01', 92),
(3, 3, 101, '2024-03-10', 55),
(4, 1, 102, '2024-04-01', 78),
(5, 4, 101, '2024-02-15', 40),
(6, 4, 102, '2024-04-15', 82);

-- Subquery in FROM: Completion rate per course
SELECT 
    c.course_id,
    c.title,
    COUNT(e.enrollment_id) AS total_enrolled,
    IFNULL(comp.completed_count, 0) AS total_completed,
    ROUND(IFNULL(comp.completed_count / COUNT(e.enrollment_id), 0) * 100, 2) AS completion_rate
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
LEFT JOIN (
    SELECT course_id, COUNT(*) AS completed_count
    FROM completion
    GROUP BY course_id
) comp ON c.course_id = comp.course_id
GROUP BY c.course_id, c.title, comp.completed_count;

-- INTERSECT: Students who completed both SQL and Python
SELECT student_id FROM completion WHERE course_id = 101
INTERSECT
SELECT student_id FROM completion WHERE course_id = 102;

-- UNION: All students from two batches
SELECT * FROM students WHERE batch = '2024-A'
UNION
SELECT * FROM students WHERE batch = '2024-B';

-- CASE: Grade classification based on score
SELECT 
    s.name,
    c.title AS course,
    comp.score,
    CASE 
        WHEN comp.score >= 85 THEN 'A'
        WHEN comp.score >= 70 THEN 'B'
        WHEN comp.score >= 50 THEN 'C'
        ELSE 'F'
    END AS grade
FROM completion comp
JOIN students s ON comp.student_id = s.student_id
JOIN courses c ON comp.course_id = c.course_id;

-- Correlated subquery: Top student in each course
SELECT c.course_id, c.title, s.name, comp.score
FROM completion comp
JOIN students s ON comp.student_id = s.student_id
JOIN courses c ON comp.course_id = c.course_id
WHERE comp.score = (
    SELECT MAX(c2.score)
    FROM completion c2
    WHERE c2.course_id = comp.course_id
);

-- DATE functions: Monthly completion trends
SELECT 
    YEAR(completion_date) AS year,
    MONTH(completion_date) AS month,
    COUNT(*) AS completions
FROM completion
GROUP BY YEAR(completion_date), MONTH(completion_date)
ORDER BY year, month;
