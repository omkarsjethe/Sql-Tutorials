-- Day 3 | MySQL 8+ | WHERE, AND, OR, NOT, IN and BETWEEN
-- Read-only. Run SQL_60_Days_Setup.sql once if the course schema is absent.
-- Change USE only if you selected a different schema. Run a block at a time.
USE sql_omkar_lab;
SELECT COUNT(*) AS attempts FROM payments;

-- Start with the six-row sample.
SELECT payment_id, customer_id, channel, amount, status
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- 1    EASY     /     3 MIN
-- Choose the operator for amounts of INR 5,000 or more. Write the WHERE condition and identify the rows that disappear if you change it to strictly above INR 5,000.
-- Write your SQL below.


-- 2    BASIC     /     4 MIN
-- List only failed attempts. Explain why filtering out SUCCESS would also include at least one row that does not belong.
-- Write your SQL below.


-- 3    MEDIUM     /     5 MIN
-- Write a filter for either UPI or NET banking, regardless of status. Express it with IN and again with OR. Explain why both versions should return the same IDs.
-- Write your SQL below.


-- 4    STRETCH     /     8 MIN
-- Evaluate status = 'SUCCESS' AND channel = 'UPI' OR channel = 'CARD'. Which sample row is wrongly included? Add parentheses to show how SQL actually groups this expression.
-- Write your SQL below.


-- 5    HARD     /     10 MIN
-- Without using IN, find successful UPI or card payments. Then add the requirement of at least INR 5,000 for both channels. Explain how you would catch a branch that bypasses the amount rule.
-- Write your SQL below.


-- LAB A | Intentionally flawed. Check payments 2 and 103.
SELECT payment_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS' AND channel = 'UPI' OR channel = 'CARD'
ORDER BY payment_id;

-- LAB B | Corrected grouping. Compare both ID lists.
SELECT payment_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS' AND (channel = 'UPI' OR channel = 'CARD')
ORDER BY payment_id;

-- LAB C | Equivalent IN condition.
SELECT payment_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI', 'CARD')
ORDER BY payment_id;

-- LAB D | Identify the extra card attempts.
SELECT payment_id, channel, amount, status FROM payments
WHERE channel = 'CARD' AND status IN ('FAILED', 'PENDING')
ORDER BY payment_id;

-- LAB E | First five review candidates. Remove LIMIT for the full report.
SELECT payment_id, customer_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS'
  AND channel IN ('UPI', 'CARD')
  AND amount >= 5000
ORDER BY payment_id LIMIT 5;

-- LAB F | Intentionally flawed retail example. Correct it before continuing.
SELECT order_id, category, state, total FROM orders
WHERE state = 'PLACED' AND category = 'Books' OR category = 'Tech'
ORDER BY order_id;

-- NOT and pending status
SELECT payment_id, status FROM payments
WHERE payment_id <= 6 AND NOT (status = 'FAILED')
ORDER BY payment_id;

-- Include missing clinic waits explicitly.
SELECT visit_id, wait_min FROM visits
WHERE wait_min > 30 OR wait_min IS NULL
ORDER BY visit_id;

-- Both tests return NULL.
SELECT 5 IN (2, NULL) AS test_a, 5 NOT IN (2, NULL) AS test_b;

-- January 2026. Expect 96 attempts.
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-01-01' AND paid_at < '2026-02-01'
ORDER BY paid_at, payment_id;

-- A closed amount range. Expect 37 qualifying rows.
SELECT payment_id, customer_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS'
  AND channel IN ('UPI', 'CARD')
  AND amount BETWEEN 5000 AND 6500
ORDER BY payment_id;


-- ==========================================================
-- SOLUTIONS | Compare after completing your own queries.
-- ==========================================================

-- Q1 | 99 rows
SELECT payment_id, amount FROM payments
WHERE amount >= 5000 ORDER BY payment_id;

-- Q2 | 86 rows
SELECT payment_id, customer_id, amount, status
FROM payments WHERE status = 'FAILED'
ORDER BY payment_id;

-- Q3 | 272 rows
SELECT payment_id, channel, status FROM payments
WHERE channel IN ('UPI', 'NET')
ORDER BY payment_id;

-- Q4 | Actual grouping of the flawed query. 206 rows.
SELECT payment_id, channel, amount, status
FROM payments
WHERE (status = 'SUCCESS' AND channel = 'UPI') OR channel = 'CARD'
ORDER BY payment_id;

-- Q5a | 175 rows
SELECT payment_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS' AND (channel = 'UPI' OR channel = 'CARD')
ORDER BY payment_id;

-- Q5b | 48 rows
SELECT payment_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS' AND (channel = 'UPI' OR channel = 'CARD')
  AND amount >= 5000
ORDER BY payment_id;

-- Q5b | Same rule with IN
SELECT payment_id, customer_id, channel, amount, status
FROM payments
WHERE status = 'SUCCESS'
  AND channel IN ('UPI', 'CARD')
  AND amount >= 5000
ORDER BY payment_id;

-- Checks | 18 CARD, 30 UPI
SELECT channel, COUNT(*) AS attempts, SUM(amount) AS value_inr
FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI', 'CARD')
  AND amount >= 5000
GROUP BY channel ORDER BY channel;

-- Checks | 48 attempts, 19 payers, INR 320500
SELECT COUNT(*) AS attempts, COUNT(DISTINCT customer_id) AS payers,
       SUM(amount) AS value_inr
FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI', 'CARD')
  AND amount >= 5000;

-- Retail | 53 placed orders
SELECT order_id, category, state, total FROM orders
WHERE state = 'PLACED' AND category IN ('Books', 'Tech')
ORDER BY order_id;

