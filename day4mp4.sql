CREATE DATABASE movie_booking_db;
USE movie_booking_db;

CREATE TABLE movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(100),
    duration INT
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE theatres (
    theatre_id INT PRIMARY KEY,
    name VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    customer_id INT,
    movie_id INT,
    theatre_id INT,
    booking_time TIME,
    booking_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
);

INSERT INTO movies VALUES
(1, 'Avengers', 180),
(2, 'Batman', 150),
(3, 'Inception', 160),
(4, 'Interstellar', 170);

INSERT INTO customers VALUES
(101, 'Alice'),
(102, 'Bob'),
(103, 'Charlie'),
(104, 'Diana');

INSERT INTO theatres VALUES
(1, 'PVR Cinemas', 'Delhi'),
(2, 'INOX', 'Mumbai');

INSERT INTO bookings VALUES
(1, 101, 1, 1, '10:30:00', '2025-07-05'),
(2, 102, 2, 1, '14:00:00', '2025-07-06'),
(3, 101, 2, 1, '18:30:00', '2025-07-07'),
(4, 103, 1, 2, '11:00:00', '2025-07-08'),
(5, 104, 3, 2, '15:30:00', '2025-07-09'),
(6, 102, 1, 2, '20:00:00', '2025-07-12'),
(7, 101, 4, 1, '09:00:00', '2025-07-13'),
(8, 104, 2, 1, '13:00:00', '2025-07-14');

SELECT 
    movie_id, 
    title 
FROM movies 
WHERE movie_id IN (
    SELECT movie_id 
    FROM bookings 
    GROUP BY movie_id 
    HAVING COUNT(*) > (
        SELECT AVG(bc) 
        FROM (
            SELECT movie_id, COUNT(*) AS bc 
            FROM bookings 
            GROUP BY movie_id
        ) AS avg_counts
    )
);

SELECT 
    b.booking_id,
    c.name AS customer_name,
    m.title AS movie_title,
    b.booking_time,
    b.booking_date
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN movies m ON b.movie_id = m.movie_id;

SELECT 
    booking_id,
    booking_time,
    CASE
        WHEN HOUR(booking_time) < 12 THEN 'Morning'
        WHEN HOUR(booking_time) < 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS booking_period
FROM bookings;

SELECT customer_id FROM bookings WHERE movie_id = (
    SELECT movie_id FROM movies WHERE title = 'Avengers'
)
INTERSECT
SELECT customer_id FROM bookings WHERE movie_id = (
    SELECT movie_id FROM movies WHERE title = 'Batman'
);

SELECT * FROM bookings 
WHERE DAYOFWEEK(booking_date) IN (1, 7)
UNION ALL
SELECT * FROM bookings 
WHERE DAYOFWEEK(booking_date) BETWEEN 2 AND 6;

SELECT c.customer_id, c.name, t.theatre_id, t.name AS theatre_name, COUNT(*) AS total_bookings
FROM customers c
JOIN bookings b ON c.customer_id = b.customer_id
JOIN theatres t ON b.theatre_id = t.theatre_id
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c2
    JOIN bookings b2 ON c2.customer_id = b2.customer_id
    WHERE b2.theatre_id = t.theatre_id
    GROUP BY c2.customer_id
    HAVING COUNT(*) > (
        SELECT COUNT(*) 
        FROM bookings b3 
        WHERE b3.customer_id = c.customer_id AND b3.theatre_id = t.theatre_id
    )
)
GROUP BY c.customer_id, c.name, t.theatre_id, t.name;
