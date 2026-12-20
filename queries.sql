-- EventHive | Assignment 3 | Required report queries

-- Query 1: Complete booking history, including cancellations.
SELECT b.id AS booking_id,
       u.name AS attendee_name,
       e.id AS event_id,
       e.title AS event_title,
       b.tickets_booked,
       b.total_price,
       b.status
FROM bookings AS b
INNER JOIN users AS u ON u.id = b.attendee_id
INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;

-- Query 2: Events with no booking rows of any status.
SELECT e.id AS event_id, e.title, e.category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3: Tech events with seats available at/after the fixed Dhaka cutoff.
SELECT e.id AS event_id, e.title, e.available_seats, e.price
FROM events AS e
WHERE e.category = 'tech'
  AND e.available_seats > 0
  AND e.starts_at >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY e.starts_at ASC, e.id ASC;

-- Query 4: Revenue and ticket totals from confirmed bookings only.
SELECT e.id AS event_id,
       e.title,
       COUNT(b.id) AS confirmed_bookings,
       SUM(b.tickets_booked) AS tickets_sold,
       SUM(b.total_price)::NUMERIC(12,2) AS revenue
FROM events AS e
INNER JOIN bookings AS b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;
