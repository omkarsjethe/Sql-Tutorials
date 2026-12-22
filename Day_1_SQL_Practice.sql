-- Day 1 | SQL for AI and Data Science | MySQL 8+
-- Run SQL_60_Days_Setup.sql once first. If your course database already
-- contains the eight tables, skip setup. Change USE if you chose a different name.
-- Run the USE statement, then select one query at a time in your editor.
-- This file only inspects and reads data. The answer section is at the end.
USE sql_omkar_lab;

-- Page 9 | Check the active database and inspect the table.
SELECT DATABASE() AS active_database;
SHOW TABLES;
DESCRIBE payments;

-- Check the full population. Expect 365 attempts.
SELECT COUNT(*) AS all_attempts
FROM payments;

-- Page 3 | Read the six payment attempts.
SELECT payment_id, customer_id, paid_at, channel, amount, status
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- Page 4 | Look up the four people. Match their IDs to payments by hand.
SELECT customer_id, first_name, city
FROM customers
WHERE customer_id <= 4
ORDER BY customer_id;

-- Page 5 | Rename the amount column for display.
SELECT payment_id, customer_id, amount AS amount_inr
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- Page 7 | Retail. How many orders are included?
SELECT order_id, customer_id, total
FROM orders
WHERE order_id <= 4 AND state = 'PLACED'
ORDER BY order_id;

-- Page 7 | Healthcare. Which visits exceed 20 minutes?
SELECT visit_id, patient_id, wait_min
FROM visits
WHERE visit_id <= 6 AND wait_min > 20
ORDER BY visit_id;

-- Page 8 | Stop here and try each question. Use only payment IDs 1 through 6.
-- Q1 | 3 min | Which column uniquely identifies one payment attempt?
-- Write your query below.

-- Q2 | 4 min | Show customer_id and amount in payment ID order.

-- Q3 | 5 min | Show successful attempts with IDs, customers and amounts.

-- Q4 | 8 min | Count distinct customers with at least one success.

-- Q5 | 10 min | Find all payments tied for the largest successful UPI amount.


-- Page 10 | Check the status of both of Rahul's attempts.
SELECT payment_id, status, amount
FROM payments
WHERE payment_id <= 6 AND customer_id = 2
ORDER BY payment_id;

-- Page 10 | Try changing the upper bound to 5, then 4, in your Q3 query.
-- Keep the original query to compare. Explain the change before scrolling.
-- ---------------------------------------------------------------------
-- SOLUTIONS | Compare with pages 11 to 13 after attempting the exercises.
-- ---------------------------------------------------------------------

-- Q1 | payment_id is the primary key. Confirm with DESCRIBE above.
SELECT payment_id
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- Q2 | Six rows, two columns.
SELECT customer_id, amount
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- Q3 | Payment IDs 1, 3, 4 and 5.
SELECT payment_id, customer_id, amount
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS'
ORDER BY payment_id;

-- Q4 | List customer IDs 1, 3 and 4.
SELECT DISTINCT customer_id
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS'
ORDER BY customer_id;

-- Q4 | Count the three payers.
SELECT COUNT(DISTINCT customer_id) AS paying_customers
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS';

-- Q5 | Sort successful UPI payments and inspect both leaders.
SELECT payment_id, amount
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS' AND channel = 'UPI'
ORDER BY amount DESC, payment_id;

-- Q5 | Return all tied leaders using a subquery.
SELECT payment_id, amount
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS' AND channel = 'UPI'
  AND amount = (
    SELECT MAX(amount) FROM payments
    WHERE payment_id <= 6
      AND status = 'SUCCESS' AND channel = 'UPI'
  )
ORDER BY payment_id;

-- Page 13 | Check the four successes, three payers and INR 17,700.
SELECT COUNT(*) AS success_count,
       COUNT(DISTINCT customer_id) AS paying_customers,
       SUM(amount) AS successful_value
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS';

-- Page 13 | Check UPI value of INR 11,200.
SELECT SUM(amount) AS upi_value
FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS' AND channel = 'UPI';
