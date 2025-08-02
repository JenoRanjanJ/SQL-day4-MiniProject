DROP DATABASE IF EXISTS job_portal_db;
CREATE DATABASE job_portal_db;
USE job_portal_db;

CREATE TABLE companies (
    company_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE jobs (
    job_id INT PRIMARY KEY,
    title VARCHAR(100),
    type VARCHAR(20),  -- 'Full-time' or 'Internship'
    company_id INT,
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE applications (
    application_id INT PRIMARY KEY,
    applicant_id INT,
    job_id INT,
    status VARCHAR(20),
    applied_date DATE,
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);

INSERT INTO companies VALUES
(1, 'TechCorp'),
(2, 'BizSolutions'),
(3, 'InnoSoft');

INSERT INTO jobs VALUES
(1, 'Software Engineer', 'Full-time', 1),
(2, 'Marketing Intern', 'Internship', 2),
(3, 'Data Analyst', 'Full-time', 3),
(4, 'Product Manager Intern', 'Internship', 1);

INSERT INTO applicants VALUES
(1, 'Alice', 'alice@example.com'),
(2, 'Bob', 'bob@example.com'),
(3, 'Charlie', 'charlie@example.com'),
(4, 'Diana', 'diana@example.com');

INSERT INTO applications VALUES
(1, 1, 1, 'Shortlisted', '2025-07-01'),
(2, 1, 2, 'In Review', '2025-07-02'),
(3, 1, 3, 'Rejected', '2025-07-05'),
(4, 1, 4, 'In Review', '2025-07-10'),
(5, 2, 1, 'In Review', '2025-07-03'),
(6, 3, 2, 'Rejected', '2025-07-08'),
(7, 3, 3, 'Shortlisted', '2025-07-10'),
(8, 4, 4, 'In Review', '2025-07-11');

-- Jobs applied by applicants with more than 3 applications
SELECT * FROM jobs
WHERE job_id IN (
    SELECT job_id FROM applications
    WHERE applicant_id IN (
        SELECT applicant_id FROM applications
        GROUP BY applicant_id
        HAVING COUNT(*) > 3
    )
);

-- Application status label using CASE
SELECT application_id, applicant_id, job_id,
    CASE
        WHEN status = 'Shortlisted' THEN 'Shortlisted'
        WHEN status = 'Rejected' THEN 'Rejected'
        ELSE 'In Review'
    END AS status_label
FROM applications;

-- Applications count per job
SELECT j.title, COUNT(a.application_id) AS application_count
FROM applications a
JOIN jobs j ON a.job_id = j.job_id
GROUP BY j.title;

-- UNION full-time and internship roles
SELECT * FROM jobs WHERE type = 'Full-time'
UNION
SELECT * FROM jobs WHERE type = 'Internship';

-- Most applied job per applicant
SELECT a1.applicant_id, j.title
FROM applications a1
JOIN jobs j ON a1.job_id = j.job_id
WHERE job_id = (
    SELECT job_id FROM applications a2
    WHERE a2.applicant_id = a1.applicant_id
    GROUP BY job_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

-- Applications submitted in last 30 days
SELECT * FROM applications
WHERE applied_date >= CURDATE() - INTERVAL 30 DAY;
