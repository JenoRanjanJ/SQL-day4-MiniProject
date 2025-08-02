SHOW DATABASES;
drop database hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    name VARCHAR(100),
    admission_date DATE,
    discharge_date DATE,
    patient_type VARCHAR(20)
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    name VARCHAR(100),
    department VARCHAR(100)
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE treatments (
    treatment_id INT PRIMARY KEY,
    patient_id INT,
    treatment_date DATE,
    bill_amount DECIMAL(10,2),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

INSERT INTO patients VALUES
(1, 'Alice', '2025-06-01', '2025-06-10', 'inpatient'),
(2, 'Bob', '2025-06-15', '2025-06-18', 'outpatient'),
(3, 'Charlie', '2025-06-20', '2025-07-01', 'inpatient'),
(4, 'Diana', '2025-07-01', NULL, 'outpatient'),
(5, 'Evan', '2025-07-10', NULL, 'inpatient');

INSERT INTO doctors VALUES
(101, 'Dr. Smith', 'Cardiology'),
(102, 'Dr. Johnson', 'Neurology'),
(103, 'Dr. Lee', 'Orthopedics');

INSERT INTO appointments VALUES
(201, 1, 101, '2025-06-02'),
(202, 2, 102, '2025-06-15'),
(203, 3, 101, '2025-06-21'),
(204, 4, 103, '2025-07-02'),
(205, 5, 102, '2025-07-11'),
(206, 1, 101, '2025-06-04');

INSERT INTO treatments VALUES
(301, 1, '2025-06-03', 500.00),
(302, 1, '2025-06-05', 800.00),
(303, 2, '2025-06-15', 300.00),
(304, 3, '2025-06-22', 700.00),
(305, 3, '2025-06-23', 400.00),
(306, 3, '2025-06-24', 600.00),
(307, 3, '2025-06-25', 500.00),
(308, 5, '2025-07-11', 1000.00);

SELECT d.doctor_id, d.name AS doctor_name, COUNT(DISTINCT a.patient_id) AS total_patients
FROM (
    SELECT doctor_id, patient_id
    FROM appointments
    GROUP BY doctor_id, patient_id
) AS doc_patients
JOIN doctors d ON doc_patients.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.name;

SELECT DISTINCT patient_id
FROM treatments
WHERE patient_id IN (
    SELECT patient_id
    FROM treatments
    GROUP BY patient_id
    HAVING COUNT(*) > 3
);

SELECT 
    p.patient_id,
    p.name,
    COUNT(t.treatment_id) AS treatment_count,
    SUM(t.bill_amount) AS total_bill,
    CASE 
        WHEN COUNT(t.treatment_id) > 3 OR SUM(t.bill_amount) > 2000 THEN 'Critical'
        ELSE 'Stable'
    END AS status
FROM patients p
JOIN treatments t ON p.patient_id = t.patient_id
GROUP BY p.patient_id, p.name;

SELECT 
    d.department,
    p.patient_id,
    p.name,
    DATEDIFF(p.discharge_date, p.admission_date) AS stay_length
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE DATEDIFF(p.discharge_date, p.admission_date) = (
    SELECT MAX(DATEDIFF(p2.discharge_date, p2.admission_date))
    FROM patients p2
    JOIN appointments a2 ON p2.patient_id = a2.patient_id
    JOIN doctors d2 ON a2.doctor_id = d2.doctor_id
    WHERE d2.department = d.department
);

SELECT p.patient_id, p.name, t.treatment_date
FROM patients p
JOIN treatments t ON p.patient_id = t.patient_id
WHERE t.treatment_date >= CURDATE() - INTERVAL 30 DAY;

SELECT * FROM patients WHERE patient_type = 'inpatient'
UNION
SELECT * FROM patients WHERE patient_type = 'outpatient';
