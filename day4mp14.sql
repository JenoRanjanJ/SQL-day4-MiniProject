DROP DATABASE IF EXISTS event_db;
CREATE DATABASE event_db;
USE event_db;

CREATE TABLE events (
    event_id INT PRIMARY KEY,
    name VARCHAR(100),
    event_date DATE,
    type VARCHAR(20),
    total_capacity INT
);

CREATE TABLE attendees (
    attendee_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE registrations (
    registration_id INT PRIMARY KEY,
    event_id INT,
    attendee_id INT,
    attended BOOLEAN,
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);

CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY,
    event_id INT,
    attendee_id INT,
    rating INT,
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);

INSERT INTO events VALUES
(1, 'Tech Summit', '2025-08-05', 'online', 200),
(2, 'Startup Pitch', '2025-08-20', 'offline', 100),
(3, 'AI Workshop', '2025-07-15', 'offline', 50);

INSERT INTO attendees VALUES
(1, 'Alice', 'Delhi'),
(2, 'Bob', 'Mumbai'),
(3, 'Charlie', 'Chennai'),
(4, 'Diana', 'Kolkata');

INSERT INTO registrations VALUES
(1, 1, 1, TRUE),
(2, 1, 2, TRUE),
(3, 2, 3, TRUE),
(4, 2, 4, FALSE),
(5, 3, 1, TRUE),
(6, 3, 3, TRUE);

INSERT INTO feedback VALUES
(1, 1, 1, 4),
(2, 1, 2, 5),
(3, 2, 3, 3),
(4, 3, 1, 5),
(5, 3, 3, 4);

SELECT 
    e.event_id,
    e.name,
    (SELECT AVG(rating) FROM feedback f WHERE f.event_id = e.event_id) AS avg_rating
FROM events e;

SELECT 
    e.event_id,
    e.name,
    COUNT(r.registration_id) AS registrations,
    e.total_capacity,
    CASE 
        WHEN COUNT(r.registration_id)*100/e.total_capacity > 80 THEN 'High Turnout'
        WHEN COUNT(r.registration_id)*100/e.total_capacity > 40 THEN 'Medium Turnout'
        ELSE 'Low Turnout'
    END AS turnout_category
FROM events e
LEFT JOIN registrations r ON e.event_id = r.event_id
GROUP BY e.event_id;

SELECT * FROM events WHERE type = 'online'
UNION ALL
SELECT * FROM events WHERE type = 'offline';

SELECT 
    r1.event_id,
    r1.attendee_id,
    a.name
FROM registrations r1
JOIN attendees a ON r1.attendee_id = a.attendee_id
WHERE r1.attended = TRUE
AND r1.attendee_id = (
    SELECT r2.attendee_id
    FROM registrations r2
    WHERE r2.event_id = r1.event_id AND r2.attended = TRUE
    GROUP BY r2.attendee_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

SELECT 
    e.event_id,
    e.name,
    COUNT(r.attended) AS total_attendance
FROM events e
JOIN registrations r ON e.event_id = r.event_id
WHERE r.attended = TRUE
GROUP BY e.event_id;

SELECT * FROM events WHERE event_date >= CURDATE();
