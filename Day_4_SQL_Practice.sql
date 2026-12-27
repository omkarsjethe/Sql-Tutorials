-- Day 4 | Sorting and ties | MySQL 8+
-- Read-only course lab. Use the database from Days 1 to 3.
-- If absent, run SQL_60_Days_Setup.sql once in a fresh practice environment.
-- Run one statement at a time. Record your predictions before the solutions.
USE sql_omkar_lab;

-- Warm-up | Cross out cancelled rows and predict the top three.
SELECT order_id, category, total, state FROM orders
WHERE order_id <= 9 ORDER BY order_id;

-- 1    EASY     /     3 MIN
-- Which direction puts the largest amount first? Write a query for the three most expensive placed orders. Name the first ID.
-- Write your SQL below.


-- 2    BASIC     /     4 MIN
-- Select the three cheapest placed orders. Keep the smaller ID first for ties. Write the three IDs and the sum of their order values.
-- Write your SQL below.


-- 3    MEDIUM     /     5 MIN
-- Orders 4, 9 and 14 each show INR 1,250. Which comes first and which is excluded? Reverse only the ID direction on the full table. Predict the new first ID.
-- Write your SQL below.


-- 4    STRETCH     /     8 MIN
-- Return positions 6 through 10 of the highest-value list. Explain why OFFSET 6 is wrong, then prove that the first two pages have no repeated IDs.
-- Write your SQL below.


-- 5    HARD     /     10 MIN
-- The manager wants all placed orders tied at the fifth-highest row’s value, plus any larger orders. Does LIMIT 5 meet that request? Find the cutoff and compare both lists by count and total value.
-- Write your SQL below.


-- Lab A | Check source counts and order values.
SELECT state, COUNT(*) AS orders_n, SUM(total) AS value_inr
FROM orders GROUP BY state ORDER BY state;

-- Lab B | Page 1
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 5;

-- Lab C | Page 2
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 5 OFFSET 5;

-- Lab D | Control list. Compare the sequence with pages 1 and 2.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 10;

-- Lab E | Reverse the final sort key only. Predict the IDs.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id DESC LIMIT 5;

-- Lab F | Reverse order, page 2.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id DESC LIMIT 5 OFFSET 5;

-- Lab G | Continue after the last pair on page 1.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
  AND (total < 1250 OR (total = 1250 AND order_id > 29))
ORDER BY total DESC, order_id ASC LIMIT 5;

-- Lab H | FinTech. Rerun with paid_at DESC and compare IDs.
SELECT payment_id, customer_id, amount, paid_at FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI', 'CARD')
ORDER BY amount DESC, paid_at ASC, payment_id ASC
LIMIT 3;

-- Lab I | Highest model scores.
SELECT customer_id, prob FROM scores
WHERE scored_on = '2026-04-01'
ORDER BY prob DESC, customer_id ASC LIMIT 3;

-- Extra | Longest recorded clinic waits.
SELECT visit_id, wait_min FROM visits
WHERE wait_min IS NOT NULL
ORDER BY wait_min DESC, visit_id ASC LIMIT 3;


-- ================ SOLUTIONS AND CHECKS ===================

-- Q1 | 4, 9, 19
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 3;

-- Q2 | 5, 10, 15. Combined INR 750.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total ASC, order_id ASC LIMIT 3;

-- Q3 | 14 is cancelled. In the full DESC ID version, 89 wins.
SELECT order_id, total, state FROM orders WHERE order_id IN (4, 9, 14) ORDER BY order_id;

-- Q4 | 34, 39, 44, 54, 59
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 5 OFFSET 5;

-- Q5 | Fifth row is ID 29 at INR 1250.
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 1 OFFSET 4;

-- Q5 | Static data only. Use the cutoff you just found.
SELECT order_id, total FROM orders
WHERE state = 'PLACED' AND total >= 1250
ORDER BY total DESC, order_id ASC;

-- Q5 | Dynamic cutoff with all ties. Expect 15 rows.
SELECT order_id, total, place_num
FROM (
  SELECT order_id, total, RANK() OVER (ORDER BY total DESC) AS place_num
  FROM orders WHERE state = 'PLACED'
) AS ranked_orders
WHERE place_num <= 5
ORDER BY total DESC, order_id ASC;

-- Control | Count the rows at each amount.
SELECT total, COUNT(*) AS orders_n FROM orders
WHERE state = 'PLACED'
GROUP BY total ORDER BY total DESC;

-- Control | 10 rows, 10 IDs, INR 12500.
SELECT COUNT(*) AS rows_n, COUNT(DISTINCT order_id) AS unique_ids,
       SUM(total) AS value_inr
FROM (
  SELECT order_id, total FROM orders WHERE state = 'PLACED'
  ORDER BY total DESC, order_id ASC LIMIT 10
) AS first_ten;

-- FinTech | 325, 315, 291
SELECT payment_id, customer_id, amount, paid_at FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI', 'CARD')
ORDER BY amount DESC, paid_at DESC, payment_id ASC
LIMIT 3;

