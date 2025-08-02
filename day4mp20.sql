DROP DATABASE IF EXISTS hotel_db;
CREATE DATABASE hotel_db;
USE hotel_db;

CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_type VARCHAR(20),  -- 'E', 'D', 'S'
    price_per_night DECIMAL(10,2)
);

CREATE TABLE guests (
    guest_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    status VARCHAR(20),  -- 'Completed' or 'Upcoming'
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

INSERT INTO rooms VALUES
(1, 'E', 1000),
(2, 'D', 2000),
(3, 'S', 3000);

INSERT INTO guests VALUES
(1, 'John Doe', 'john@example.com'),
(2, 'Jane Smith', 'jane@example.com'),
(3, 'Bob Brown', 'bob@example.com');

INSERT INTO bookings VALUES
(1, 1, 1, '2025-07-01', '2025-07-03', 'Completed'),
(2, 1, 2, '2025-08-10', '2025-08-15', 'Upcoming'),
(3, 2, 3, '2025-07-05', '2025-07-07', 'Completed'),
(4, 3, 2, '2025-08-01', '2025-08-03', 'Upcoming');

INSERT INTO payments VALUES
(1, 1, 2000, '2025-07-03'),
(2, 2, 10000, '2025-08-15'),
(3, 3, 6000, '2025-07-07');

-- Subquery in SELECT to show total bill per guest
SELECT g.name, (
    SELECT SUM(p.amount)
    FROM payments p
    JOIN bookings b ON p.booking_id = b.booking_id
    WHERE b.guest_id = g.guest_id
) AS total_bill
FROM guests g;

-- CASE to label room types
SELECT room_id,
    CASE
        WHEN room_type = 'E' THEN 'Economy'
        WHEN room_type = 'D' THEN 'Deluxe'
        WHEN room_type = 'S' THEN 'Suite'
    END AS room_category,
    price_per_night
FROM rooms;

-- UNION: Completed and Upcoming bookings
SELECT * FROM bookings WHERE status = 'Completed'
UNION
SELECT * FROM bookings WHERE status = 'Upcoming';

-- Correlated subquery: Most frequent guest per room type
SELECT g.name, r.room_type
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN rooms r ON b.room_id = r.room_id
WHERE g.guest_id = (
    SELECT guest_id FROM bookings b2
    JOIN rooms r2 ON b2.room_id = r2.room_id
    WHERE r2.room_type = r.room_type
    GROUP BY guest_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

-- Revenue per room type
SELECT
    CASE
        WHEN r.room_type = 'E' THEN 'Economy'
        WHEN r.room_type = 'D' THEN 'Deluxe'
        WHEN r.room_type = 'S' THEN 'Suite'
    END AS room_category,
    SUM(p.amount) AS total_revenue
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN rooms r ON b.room_id = r.room_id
GROUP BY r.room_type;

-- Date filtering for check-in/check-out in August 2025
SELECT * FROM bookings
WHERE MONTH(check_in) = 8 AND YEAR(check_in) = 2025
   OR MONTH(check_out) = 8 AND YEAR(check_out) = 2025;
