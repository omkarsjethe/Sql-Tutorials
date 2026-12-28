-- DAY 6 | MySQL 8+ | Data quality and NULL
-- Open the course schema. Load SQL_60_Days_Setup.sql only if it is absent.
-- Run one labelled block at a time. All tests are SELECTs, including C5/C6.
-- C5 and C6 create test rows inside WITH clauses only. No tables are edited.
USE sql_omkar_lab;

-- Five questions. Try each one before scrolling to the worked lab.
-- 1    EASY     /     3 MIN
-- Count all profiles, recorded incomes and missing incomes in one query. Explain whether a known zero belongs in the recorded count.

-- 2    BASIC     /     4 MIN
-- List the cities with at least one missing income. Return each city once. Then identify the customers who account for the result.

-- 3    MEDIUM     /     5 MIN
-- Calculate income missingness across all customers and within Pune. Give both denominators. Why would averaging the city percentages give a different result?

-- 4    STRETCH     /     8 MIN
-- Find payments with a missing customer, a missing or early timestamp, an invalid amount, or a missing or unrecognized status or channel. Explain how you would test a query that finds no exceptions.

-- 5    HARD     /     10 MIN
-- A colleague proposes keeping only one row for each amount. Quantify the effect on the INR 5,000 attempts. Write a stronger duplicate screen and name one field needed before deciding what to remove.


-- A1 | Source rows for Pune
SELECT customer_id, first_name, income
FROM customers WHERE city = 'Pune' ORDER BY customer_id;

-- A2 | Four customers with no recorded income
SELECT customer_id, first_name, city FROM customers
WHERE income IS NULL ORDER BY customer_id;

-- A3 | City profile. Compare coverage as well as the mean.
SELECT city, COUNT(*) AS n, COUNT(income) AS known_n,
       ROUND(100.0 * (COUNT(*) - COUNT(income)) / COUNT(*), 2)
         AS missing_pct, AVG(income) AS mean_known
FROM customers GROUP BY city ORDER BY city;

-- A4 | Try a second run with Mumbai.
SELECT SUM(income) AS known_sum, AVG(income) AS known_mean,
       AVG(COALESCE(income, 0)) AS zero_filled_mean
FROM customers WHERE city = 'Pune';

-- B1 | Missing waits. Nine rows.
SELECT visit_id, clinic, wait_min FROM visits
WHERE wait_min IS NULL ORDER BY visit_id;

-- B2 | Inspect edge cases including visits 8 and 55.
SELECT visit_id, wait_min, wait_min <> 10 AS differs,
       wait_min > 30 AS over_30, wait_min IS NULL AS absent
FROM visits WHERE visit_id IN (8,20,25,28,55) ORDER BY visit_id;

-- B3 | A combined review queue of 40 visits.
SELECT visit_id, clinic, wait_min FROM visits
WHERE wait_min > 30 OR wait_min IS NULL
ORDER BY visit_id;

-- B4 | COALESCE for display only.
SELECT visit_id, wait_min, COALESCE(wait_min,-1) AS display_min
FROM visits WHERE visit_id IN (8,20,55) ORDER BY visit_id;

-- B5 | Compare two averages.
SELECT COUNT(*) AS visits_n, COUNT(wait_min) AS known_n,
       SUM(wait_min) AS minutes_n, ROUND(AVG(wait_min),2) AS mean_known,
       ROUND(AVG(COALESCE(wait_min,0)),2) AS mean_filled
FROM visits;

-- C1 | Original data. Review counts and date coverage.
SELECT MIN(paid_at) AS first_seen, MAX(paid_at) AS last_seen,
       COUNT(*) AS attempts, COUNT(DISTINCT payment_id) AS unique_ids,
       COUNT(DISTINCT DATE(paid_at)) AS days_seen
FROM payments;

-- C2 | Payment exceptions. Empty on the original course data.
SELECT p.payment_id, p.customer_id, p.status, p.amount
FROM payments p LEFT JOIN customers c
  ON c.customer_id = p.customer_id
WHERE c.customer_id IS NULL OR c.joined_on IS NULL
   OR p.paid_at IS NULL OR p.paid_at < c.joined_on
   OR p.amount IS NULL OR p.amount <= 0
   OR p.status IS NULL
   OR p.status NOT IN ('SUCCESS','FAILED','PENDING')
   OR p.channel IS NULL OR p.channel NOT IN ('UPI','CARD','NET')
ORDER BY p.payment_id;

-- C3 | Repeated combinations. Empty on the original course data.
SELECT customer_id, paid_at, channel, amount, COUNT(*) AS copies
FROM payments
GROUP BY customer_id, paid_at, channel, amount
HAVING COUNT(*) > 1;

-- C4 | Status mix among 44 attempts.
SELECT status, COUNT(*) AS attempts, SUM(amount) AS attempted_inr
FROM payments WHERE amount = 5000
GROUP BY status ORDER BY status;

-- C5 | Simulation. Three affected rows generate four failed checks.
WITH test_rows AS (
  SELECT 901 AS test_id, 1 AS customer_id, 500 AS amount,
         'SUCCESS' AS status, '2026-01-01' AS paid_on
  UNION ALL SELECT 902, 999, 500, 'SUCCESS', '2026-01-01'
  UNION ALL SELECT 903, 1, 0, NULL, '2026-01-01'
  UNION ALL SELECT 904, 1, 500, 'SUCCESS', '2025-01-01'
)
SELECT x.test_id, c.customer_id IS NULL AS orphan,
  (x.amount IS NULL OR x.amount <= 0) AS bad_amount,
  (x.status IS NULL OR x.status NOT IN ('SUCCESS','FAILED','PENDING'))
    AS bad_status,
  CASE WHEN x.paid_on < c.joined_on THEN 1 ELSE 0 END AS early
FROM test_rows x LEFT JOIN customers c ON c.customer_id=x.customer_id
ORDER BY x.test_id;

-- C6 | Simulation. Row 9003 is a copy of 3 with a new ID.
WITH batch AS (
  SELECT payment_id, customer_id, paid_at, channel, amount
  FROM payments WHERE payment_id IN (3,4)
  UNION ALL
  SELECT 9003, customer_id, paid_at, channel, amount
  FROM payments WHERE payment_id=3
)
SELECT customer_id, paid_at, channel, amount, COUNT(*) AS copies
FROM batch GROUP BY customer_id, paid_at, channel, amount
HAVING COUNT(*) > 1;

-- D1 | Separate queue reasons and reconcile the full table.
SELECT CASE WHEN wait_min IS NULL THEN 'Missing'
            WHEN wait_min > 30 THEN 'Long'
            ELSE 'Within threshold' END AS reason, COUNT(*) AS n
FROM visits GROUP BY reason ORDER BY reason;

-- D2 | Review the nine missing observations by clinic.
SELECT clinic, COUNT(*) AS n, COUNT(wait_min) AS recorded,
       COUNT(*) - COUNT(wait_min) AS missing_n
FROM visits GROUP BY clinic ORDER BY clinic;

-- D3 | Model preparation. Preserve the original field and flag.
SELECT customer_id, income,
       CASE WHEN income IS NULL THEN 1 ELSE 0 END AS income_missing
FROM customers WHERE city = 'Pune' ORDER BY customer_id;

-- ========= WORKED ANSWERS =========

-- Q1 | 24 total, 20 recorded, 4 missing
SELECT COUNT(*) AS profiles, COUNT(income) AS recorded,
       COUNT(*) - COUNT(income) AS missing_n
FROM customers;

-- Q2 | Pune
SELECT DISTINCT city FROM customers
WHERE income IS NULL ORDER BY city;

-- Q3 | Overall 16.67 percent
SELECT ROUND(100.0 * (COUNT(*) - COUNT(income))
             / NULLIF(COUNT(*), 0), 2) AS missing_pct
FROM customers;

-- Q3 | Pune 50 percent
SELECT ROUND(100.0 * (COUNT(*) - COUNT(income))
             / NULLIF(COUNT(*), 0), 2) AS missing_pct
FROM customers WHERE city='Pune';

-- Q4 | Original data, zero exceptions. Check C5 for positive controls.
SELECT p.payment_id, p.customer_id, p.status, p.amount
FROM payments p LEFT JOIN customers c
  ON c.customer_id = p.customer_id
WHERE c.customer_id IS NULL OR c.joined_on IS NULL
   OR p.paid_at IS NULL OR p.paid_at < c.joined_on
   OR p.amount IS NULL OR p.amount <= 0
   OR p.status IS NULL
   OR p.status NOT IN ('SUCCESS','FAILED','PENDING')
   OR p.channel IS NULL OR p.channel NOT IN ('UPI','CARD','NET')
ORDER BY p.payment_id;

-- Q5 | 44 attempts, 18 customers. 220000 INR attempted, 5000 distinct.
SELECT COUNT(*) AS attempts, COUNT(DISTINCT customer_id) AS people,
       SUM(amount) AS attempted_inr, SUM(DISTINCT amount) AS unique_inr
FROM payments WHERE amount = 5000;

-- Q5 | Stronger screen. Different amounts alone cannot identify events.
SELECT customer_id, paid_at, channel, amount, COUNT(*) AS copies
FROM payments
GROUP BY customer_id, paid_at, channel, amount
HAVING COUNT(*) > 1;
