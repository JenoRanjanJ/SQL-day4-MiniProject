SHOW DATABASES;
DROP DATABASE university_db;
CREATE DATABASE university_db;
USE university_db;


CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    enrollment_date DATE,
    course_level VARCHAR(50)
);

CREATE TABLE subjects (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(100)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100)
);

CREATE TABLE results (
    result_id INT PRIMARY KEY,
    student_id INT,
    subject_id INT,
    exam_type VARCHAR(20),
    score DECIMAL(5,2),
    exam_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

INSERT INTO students VALUES
(1, 'Alice', '2024-08-01', 'Undergraduate'),
(2, 'Bob', '2023-07-15', 'Postgraduate'),
(3, 'Charlie', '2024-02-10', 'Undergraduate'),
(4, 'Diana', '2022-06-12', 'Postgraduate');

INSERT INTO subjects VALUES
(101, 'Mathematics'),
(102, 'Physics'),
(103, 'Chemistry');

INSERT INTO courses VALUES
(1, 'BSc Computer Science'),
(2, 'MSc Physics');

INSERT INTO results VALUES
(1, 1, 101, 'Midterm', 78.5, '2025-03-01'),
(2, 1, 101, 'Final', 85.0, '2025-05-15'),
(3, 2, 101, 'Midterm', 65.0, '2025-03-01'),
(4, 2, 101, 'Final', 70.0, '2025-05-15'),
(5, 3, 102, 'Midterm', 88.0, '2025-03-01'),
(6, 3, 102, 'Final', 92.0, '2025-05-15'),
(7, 4, 103, 'Midterm', 55.0, '2025-03-01'),
(8, 4, 103, 'Final', 60.0, '2025-05-15');

SELECT *
FROM students
WHERE student_id IN (
    SELECT student_id
    FROM results
    WHERE subject_id = 101
    GROUP BY student_id
    HAVING AVG(score) > (
        SELECT AVG(score)
        FROM results
        WHERE subject_id = 101
    )
);

SELECT subject_id, subject_name, avg_scores.avg_score
FROM (
    SELECT subject_id, AVG(score) AS avg_score
    FROM results
    GROUP BY subject_id
) AS avg_scores
JOIN subjects ON avg_scores.subject_id = subjects.subject_id;

SELECT * FROM (
    SELECT student_id, subject_id, score, 'Midterm' AS exam_type
    FROM results
    WHERE exam_type = 'Midterm'
    UNION ALL
    SELECT student_id, subject_id, score, 'Final' AS exam_type
    FROM results
    WHERE exam_type = 'Final'
) AS combined_results;

SELECT student_id, subject_id, score,
    CASE
        WHEN score >= 90 THEN 'A'
        WHEN score >= 80 THEN 'B'
        WHEN score >= 70 THEN 'C'
        WHEN score >= 60 THEN 'D'
        ELSE 'F'
    END AS grade
FROM results;

SELECT 
    s.course_level,
    COUNT(r.result_id) AS total_results,
    AVG(r.score) AS avg_score
FROM students s
JOIN results r ON s.student_id = r.student_id
JOIN subjects sub ON r.subject_id = sub.subject_id
GROUP BY s.course_level;

SELECT * FROM students
WHERE enrollment_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
