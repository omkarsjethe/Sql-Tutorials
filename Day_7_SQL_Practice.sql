-- DAY 7 | MySQL 8+ | Statistical EDA and a customer text exercise
-- Run the original SQL_60_Days_Setup.sql once if the course schema is absent.
-- All statements after USE are read-only. Highlight one block at a time.
USE sql_omkar_lab;

-- First, attempt these five questions.
-- 1    EASY     /     3 MIN
-- Find the minimum, maximum and range of the attempt amounts in one query. Which statistic would change if a new amount of INR 20,000 appeared?

-- 2    BASIC     /     4 MIN
-- Find the mode and its frequency. Write a query that also works when two amounts tie for first place. Repeat it for successful payments.

-- 3    MEDIUM     /     5 MIN
-- Which amount is in sorted position 183? Write a direct lookup and explain how you would compute the median if one record disappeared.

-- 4    STRETCH     /     8 MIN
-- Compute Q1 and Q3 with nearest rank. Find the IQR and both 1.5 × IQR fences. Test how the lower quartile changes when you keep only successes.

-- 5    HARD     /     10 MIN
-- A rule flags every attempt of at least INR 10,000. The IQR screen flags none. Explain the disagreement, quantify the workload and tell operations whether any rows should be removed.


-- A1 | First six IDs sorted by amount
SELECT payment_id, customer_id, amount, status FROM payments
WHERE payment_id <= 6 ORDER BY amount, payment_id;

-- A2 | Profile all amounts
SELECT COUNT(*) AS attempts, COUNT(amount) AS known_n,
       MIN(amount) AS low_inr, MAX(amount) AS high_inr,
       SUM(amount) AS attempted_inr, ROUND(AVG(amount),2) AS mean_inr
FROM payments;

-- A3 | Outcomes
SELECT status, COUNT(*) AS n, SUM(amount) AS amount_inr,
       ROUND(AVG(amount),2) AS mean_inr
FROM payments GROUP BY status ORDER BY status;

-- A4 | Population and sample spread
SELECT ROUND(VAR_POP(amount),2) AS pop_var,
       ROUND(STDDEV_POP(amount),2) AS pop_sd,
       ROUND(VAR_SAMP(amount),2) AS sample_var,
       ROUND(STDDEV_SAMP(amount),2) AS sample_sd
FROM payments;

-- B1 | Counts at each amount
SELECT amount, COUNT(*) AS n FROM payments
WHERE amount IS NOT NULL GROUP BY amount
ORDER BY n DESC, amount;

-- B2 | Amount bands
WITH b AS (
  SELECT CASE WHEN amount IS NULL THEN '4 Missing'
              WHEN amount < 1000 THEN '1 Low'
              WHEN amount < 5000 THEN '2 Middle'
              ELSE '3 High' END AS band
  FROM payments
)
SELECT band, COUNT(*) AS n,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct
FROM b GROUP BY band ORDER BY band;

-- C1 | All percentiles
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE amount IS NOT NULL
)
SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
       MIN(CASE WHEN cd >= 0.50 THEN amount END) AS p50,
       MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3,
       MIN(CASE WHEN cd >= 0.95 THEN amount END) AS p95
FROM dist;

-- C2 | Success percentiles
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE status = 'SUCCESS' AND amount IS NOT NULL
)
SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
       MIN(CASE WHEN cd >= 0.50 THEN amount END) AS p50,
       MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3,
       MIN(CASE WHEN cd >= 0.95 THEN amount END) AS p95
FROM dist;

-- C3 | All conventional median
WITH numbered AS (
  SELECT amount, ROW_NUMBER() OVER (ORDER BY amount,payment_id) AS rn,
         COUNT(*) OVER () AS n
  FROM payments WHERE amount IS NOT NULL
)
SELECT AVG(amount) AS median_inr FROM numbered
WHERE 2*rn BETWEEN n AND n+2;

-- C4 | Six-row conventional median
WITH numbered AS (
  SELECT amount, ROW_NUMBER() OVER (ORDER BY amount,payment_id) AS rn,
         COUNT(*) OVER () AS n
  FROM payments WHERE payment_id<=6 AND amount IS NOT NULL
)
SELECT AVG(amount) AS median_inr FROM numbered
WHERE 2*rn BETWEEN n AND n+2;

-- C5 | All modes
WITH freq AS (
  SELECT amount, COUNT(*) AS n FROM payments
  WHERE amount IS NOT NULL GROUP BY amount
)
SELECT amount, n FROM freq
WHERE n = (SELECT MAX(n) FROM freq) ORDER BY amount;

-- C6 | Successful modes
WITH freq AS (
  SELECT amount, COUNT(*) AS n FROM payments
  WHERE status = 'SUCCESS' AND amount IS NOT NULL GROUP BY amount
)
SELECT amount, n FROM freq
WHERE n = (SELECT MAX(n) FROM freq) ORDER BY amount;

-- D1 | All fences
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT q1, q3, q3-q1 AS iqr, q1-1.5*(q3-q1) AS low_fence,
       q3+1.5*(q3-q1) AS high_fence FROM q;

-- D2 | Successful fences
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE status = 'SUCCESS' AND amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT q1, q3, q3-q1 AS iqr, q1-1.5*(q3-q1) AS low_fence,
       q3+1.5*(q3-q1) AS high_fence FROM q;

-- D3 | All flags
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT COUNT(*) AS n,
  SUM(d.amount < q.q1-1.5*(q.q3-q.q1)
      OR d.amount > q.q3+1.5*(q.q3-q.q1)) AS iqr_flags,
  SUM(d.amount >= 10000) AS review_flags
FROM dist d CROSS JOIN q;

-- D4 | Successful flags
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE status = 'SUCCESS' AND amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT COUNT(*) AS n,
  SUM(d.amount < q.q1-1.5*(q.q3-q.q1)
      OR d.amount > q.q3+1.5*(q.q3-q.q1)) AS iqr_flags,
  SUM(d.amount >= 10000) AS review_flags
FROM dist d CROSS JOIN q;

-- D5 | Operational queue
SELECT status, COUNT(*) AS n FROM payments
WHERE amount >= 10000 GROUP BY status ORDER BY status;

-- D6 | Standardized amounts
WITH stats AS (
  SELECT AVG(amount) AS mu, STDDEV_POP(amount) AS sd FROM payments
)
SELECT DISTINCT amount, ROUND((amount-mu)/NULLIF(sd,0),3) AS z
FROM payments CROSS JOIN stats WHERE amount IS NOT NULL
ORDER BY amount DESC;

-- E1 | Customer directory
SELECT customer_id, first_name, city, UPPER(TRIM(city)) AS clean_city,
       CONCAT(first_name,' / ',city) AS display_name
FROM customers ORDER BY customer_id;

-- E2 | Starts with A
SELECT customer_id, first_name FROM customers
WHERE UPPER(TRIM(first_name)) LIKE 'A%' ORDER BY customer_id;

-- E3 | Ends with A
SELECT customer_id, first_name FROM customers
WHERE UPPER(TRIM(first_name)) LIKE '%A' ORDER BY customer_id;

-- E4 | Four letters starting with R
SELECT customer_id, first_name FROM customers
WHERE UPPER(TRIM(first_name)) LIKE 'R___' ORDER BY customer_id;

-- E5 | Trim and uppercase
SELECT UPPER(TRIM(' Pune ')) AS cleaned;

-- =========== WORKED ANSWERS ===========

-- Q1 | 90 to 10000, range 9910
SELECT MIN(amount) AS smallest, MAX(amount) AS largest,
       MAX(amount)-MIN(amount) AS range_inr FROM payments;

-- Q2a | 5000 occurs 44 times
WITH freq AS (
  SELECT amount, COUNT(*) AS n FROM payments
  WHERE amount IS NOT NULL GROUP BY amount
)
SELECT amount, n FROM freq
WHERE n = (SELECT MAX(n) FROM freq) ORDER BY amount;

-- Q2b | Both 750 and 5000 occur 28 times
WITH freq AS (
  SELECT amount, COUNT(*) AS n FROM payments
  WHERE status = 'SUCCESS' AND amount IS NOT NULL GROUP BY amount
)
SELECT amount, n FROM freq
WHERE n = (SELECT MAX(n) FROM freq) ORDER BY amount;

-- Q3 | Position 183. See C3 for the general case.
SELECT payment_id, amount FROM payments
WHERE amount IS NOT NULL
ORDER BY amount, payment_id LIMIT 1 OFFSET 182;

-- Q4 | Fences -6500 and 11900. Compare with D2.
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT q1, q3, q3-q1 AS iqr, q1-1.5*(q3-q1) AS low_fence,
       q3+1.5*(q3-q1) AS high_fence FROM q;

-- Q5 | Zero IQR flags and 27 review flags. Keep all observations.
WITH dist AS (
  SELECT amount, CUME_DIST() OVER (ORDER BY amount) AS cd
  FROM payments WHERE amount IS NOT NULL
), q AS (
  SELECT MIN(CASE WHEN cd >= 0.25 THEN amount END) AS q1,
         MIN(CASE WHEN cd >= 0.75 THEN amount END) AS q3 FROM dist
)
SELECT COUNT(*) AS n,
  SUM(d.amount < q.q1-1.5*(q.q3-q.q1)
      OR d.amount > q.q3+1.5*(q.q3-q.q1)) AS iqr_flags,
  SUM(d.amount >= 10000) AS review_flags
FROM dist d CROSS JOIN q;
