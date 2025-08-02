DROP DATABASE IF EXISTS ride_sharing_db;
CREATE DATABASE ride_sharing_db;
USE ride_sharing_db;

CREATE TABLE drivers (
    driver_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE rides (
    ride_id INT PRIMARY KEY,
    driver_id INT,
    rider_id INT,
    start_time DATETIME,
    end_time DATETIME,
    status VARCHAR(20),
    type VARCHAR(20),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    ride_id INT,
    amount DECIMAL(10,2),
    payment_time DATETIME,
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id)
);

INSERT INTO drivers VALUES
(1, 'Driver A', 'New York'),
(2, 'Driver B', 'Los Angeles'),
(3, 'Driver C', 'Chicago');

INSERT INTO riders VALUES
(1, 'Rider X', 'New York'),
(2, 'Rider Y', 'Los Angeles'),
(3, 'Rider Z', 'Chicago');

INSERT INTO rides VALUES
(1, 1, 1, '2025-08-01 08:00:00', '2025-08-01 08:30:00', 'Completed', 'Economy'),
(2, 1, 2, '2025-08-01 09:00:00', '2025-08-01 09:20:00', 'Cancelled', 'Shared'),
(3, 2, 2, '2025-08-01 18:00:00', '2025-08-01 18:50:00', 'Completed', 'Premium'),
(4, 3, 3, '2025-08-01 07:15:00', '2025-08-01 07:45:00', 'Completed', 'Economy'),
(5, 2, 2, '2025-08-01 10:00:00', '2025-08-01 10:25:00', 'Completed', 'Shared');

INSERT INTO payments VALUES
(1, 1, 20.00, '2025-08-01 08:35:00'),
(2, 3, 45.00, '2025-08-01 18:55:00'),
(3, 4, 25.00, '2025-08-01 07:50:00'),
(4, 5, 15.00, '2025-08-01 10:30:00');

SELECT driver_id, AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)) AS avg_duration
FROM rides
GROUP BY driver_id;

SELECT r1.rider_id, r1.city, COUNT(*) AS ride_count
FROM riders r1
JOIN rides r2 ON r1.rider_id = r2.rider_id
WHERE r2.rider_id = (
  SELECT r3.rider_id
  FROM rides r3
  WHERE r3.city = r1.city
  GROUP BY r3.rider_id
  ORDER BY COUNT(*) DESC
  LIMIT 1
)
GROUP BY r1.rider_id;

SELECT ride_id, type,
CASE 
  WHEN type = 'Shared' THEN 'Shared'
  WHEN type = 'Premium' THEN 'Premium'
  ELSE 'Economy'
END AS ride_class
FROM rides;

SELECT * FROM rides WHERE status = 'Completed'
UNION
SELECT * FROM rides WHERE status = 'Cancelled';

SELECT d.city, SUM(p.amount) AS total_earnings
FROM rides r
JOIN drivers d ON r.driver_id = d.driver_id
JOIN payments p ON r.ride_id = p.ride_id
GROUP BY d.city;

SELECT * FROM rides
WHERE TIME(start_time) BETWEEN '07:00:00' AND '09:00:00'
   OR TIME(start_time) BETWEEN '17:00:00' AND '19:00:00';
