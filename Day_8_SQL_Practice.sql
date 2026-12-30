-- DAY 8 | MySQL 8+ | Comparing groups, correlation and monthly boundaries
-- Select one block at a time. These queries only read the course data.
-- If absent, create the course schema once with SQL_60_Days_Setup.sql.
USE sql_omkar_lab;

-- First try these questions without the worked SQL.
-- 1    EASY     /     3 MIN
-- Count the pending attempts across all methods. Explain why you cannot call these records failed payments.

-- 2    BASIC     /     4 MIN
-- Calculate the share of all UPI attempts that succeeded. Show the numerator, denominator and percentage rounded to two decimal places.

-- 3    MEDIUM     /     5 MIN
-- Explain why there are 313 resolved attempts. Compute the overall success rate twice, first with pending attempts included and then with them excluded.

-- 4    STRETCH     /     8 MIN
-- Compare NET attempts below INR 5,000 with those at or above it. Calculate the gap in percentage points. Repeat for resolved attempts and explain the change.

-- 5    HARD     /     10 MIN
-- A manager wants to move everyone to NET. Give two reasons why the observed percentages are insufficient. Use the monthly data to propose a check and write a short recommendation.


-- A1 | Check counts and status validity
SELECT COUNT(*) AS n, COUNT(amount) AS amounts_n,
       COUNT(DISTINCT customer_id) AS people,
       SUM(CASE WHEN status IN ('SUCCESS','FAILED','PENDING')
                THEN 0 ELSE 1 END) AS unknown_status
FROM payments;

-- A2 | Six-row hand calculation
SELECT payment_id, customer_id, channel, amount, status
FROM payments WHERE payment_id <= 6 ORDER BY payment_id;

-- A3 | Overall outcome counts
SELECT status, COUNT(*) AS attempts FROM payments
GROUP BY status ORDER BY status;

-- A4 | Method by outcome
SELECT channel, COUNT(*) AS n,
       SUM(CASE WHEN status='SUCCESS' THEN 1 ELSE 0 END) AS ok_n,
       SUM(CASE WHEN status='FAILED' THEN 1 ELSE 0 END) AS failed_n,
       SUM(CASE WHEN status='PENDING' THEN 1 ELSE 0 END) AS pending_n
FROM payments GROUP BY channel ORDER BY channel;

-- A5 | All and resolved success rates
SELECT channel, COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
 ROUND(100.0*SUM(status='SUCCESS')/COUNT(*),2) AS all_pct,
 ROUND(100.0*SUM(status='SUCCESS')/
       NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments GROUP BY channel ORDER BY channel;

-- B1 | Method by amount band
SELECT channel, CASE WHEN amount>=5000 THEN 'High'
                     ELSE 'Low' END AS band,
       COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
       ROUND(100.0*AVG(status='SUCCESS'),2) AS pct
FROM payments WHERE amount IS NOT NULL
GROUP BY channel, band ORDER BY channel, band;

-- B2 | NET denominator check
SELECT CASE WHEN amount>=5000 THEN 'High' ELSE 'Low' END AS band,
       COUNT(*) AS n, COUNT(DISTINCT customer_id) AS people,
       SUM(status='SUCCESS') AS ok_n, SUM(status='PENDING') AS pending_n,
       ROUND(100.0*SUM(status='SUCCESS')/
         NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments WHERE channel='NET' AND amount IS NOT NULL
GROUP BY band ORDER BY band;

-- B3 | Segment customers including inactive people
WITH per_user AS (
  SELECT c.customer_id, COUNT(p.payment_id) AS n,
    SUM(CASE WHEN p.status='SUCCESS' THEN 1 ELSE 0 END) AS ok_n
  FROM customers c LEFT JOIN payments p ON p.customer_id=c.customer_id
  GROUP BY c.customer_id
)
SELECT CASE WHEN n=0 THEN 'A None' WHEN n<15 THEN 'B 1-14'
            ELSE 'C 15+' END AS segment,
       COUNT(*) AS people, SUM(n) AS attempts, SUM(ok_n) AS successes,
       ROUND(100.0*SUM(ok_n)/NULLIF(SUM(n),0),2) AS pct
FROM per_user GROUP BY segment ORDER BY segment;

-- B4 | Distinct people by method. Groups overlap.
SELECT channel, COUNT(DISTINCT customer_id) AS users_n
FROM payments GROUP BY channel ORDER BY channel;

-- B5 | Compare attempt and active-customer weights
WITH u AS (
  SELECT customer_id, COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n
  FROM payments GROUP BY customer_id
)
SELECT ROUND(100.0*SUM(ok_n)/SUM(n),2) AS attempt_pct,
       ROUND(AVG(100.0*ok_n/n),2) AS customer_pct FROM u;

-- C1 | Month by method
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS month_id, channel,
       COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
       SUM(status='PENDING') AS pending_n,
       ROUND(100.0*AVG(status='SUCCESS'),2) AS pct
FROM payments GROUP BY month_id, channel ORDER BY month_id, channel;

-- C2 | NET monthly denominators
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS month_id,
  COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
  SUM(status='PENDING') AS pending_n,
  ROUND(100.0*AVG(status='SUCCESS'),2) AS all_pct,
  ROUND(100.0*SUM(status='SUCCESS')/
    NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments WHERE channel='NET' GROUP BY month_id ORDER BY month_id;

-- C3 | NET high band only by month
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS month_id,
  COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
  SUM(status='PENDING') AS pending_n,
  ROUND(100.0*AVG(status='SUCCESS'),2) AS all_pct,
  ROUND(100.0*SUM(status='SUCCESS')/
    NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments WHERE channel='NET' AND amount>=5000 GROUP BY month_id ORDER BY month_id;

-- C4 | Sensitivity to the pending outcomes
SELECT channel, COUNT(*) AS n,
 ROUND(100.0*SUM(status='SUCCESS')/COUNT(*),2) AS lower_pct,
 ROUND(100.0*SUM(status IN ('SUCCESS','PENDING'))/COUNT(*),2) AS upper_pct
FROM payments GROUP BY channel ORDER BY channel;

-- D1 | Association across all attempts
WITH xy AS (
  SELECT amount AS x, CASE WHEN status='SUCCESS'
    THEN 1.0 ELSE 0.0 END AS y
  FROM payments WHERE amount IS NOT NULL AND status IS NOT NULL
), centered AS (
  SELECT x-AVG(x) OVER () AS dx, y-AVG(y) OVER () AS dy FROM xy
)
SELECT ROUND(AVG(dx*dy)/
       NULLIF(SQRT(AVG(dx*dx)*AVG(dy*dy)),0),5) AS r FROM centered;

-- D2 | Association among resolved attempts
WITH xy AS (
  SELECT amount AS x, CASE WHEN status='SUCCESS'
    THEN 1.0 ELSE 0.0 END AS y
  FROM payments WHERE amount IS NOT NULL AND status IN ('SUCCESS','FAILED')
), centered AS (
  SELECT x-AVG(x) OVER () AS dx, y-AVG(y) OVER () AS dy FROM xy
)
SELECT ROUND(AVG(dx*dy)/
       NULLIF(SQRT(AVG(dx*dx)*AVG(dy*dy)),0),5) AS r FROM centered;

-- E1 | January only
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-01-01' AND paid_at < '2026-02-01'
ORDER BY paid_at, payment_id;

-- E2 | February only
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-02-01' AND paid_at < '2026-03-01'
ORDER BY paid_at, payment_id;

-- E3 | Direct two-month extract
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-01-01' AND paid_at < '2026-03-01'
ORDER BY paid_at, payment_id;

-- E4 | Partitions and distinct IDs
WITH parts AS (
  SELECT payment_id FROM payments
  WHERE paid_at >= '2026-01-01' AND paid_at < '2026-02-01'
  UNION ALL
  SELECT payment_id FROM payments
  WHERE paid_at >= '2026-02-01' AND paid_at < '2026-03-01'
)
SELECT COUNT(*) AS rows_n, COUNT(DISTINCT payment_id) AS ids
FROM parts;

-- E5 | Compare the actual sets, expect zero rows
WITH parts AS (
  SELECT payment_id FROM payments
  WHERE paid_at >= '2026-01-01' AND paid_at < '2026-02-01'
  UNION ALL
  SELECT payment_id FROM payments
  WHERE paid_at >= '2026-02-01' AND paid_at < '2026-03-01'
), combined AS (
 SELECT payment_id FROM payments
 WHERE paid_at >= '2026-01-01' AND paid_at < '2026-03-01'
)
SELECT 'Missing' AS issue, c.payment_id FROM combined c
LEFT JOIN parts p ON c.payment_id=p.payment_id WHERE p.payment_id IS NULL
UNION ALL
SELECT 'Extra', p.payment_id FROM parts p
LEFT JOIN combined c ON c.payment_id=p.payment_id WHERE c.payment_id IS NULL;

-- E6 | Intentionally flawed date filter
SELECT payment_id, paid_at FROM payments
WHERE paid_at BETWEEN '2026-02-01' AND '2026-02-28'
ORDER BY paid_at, payment_id;

-- E7 | Four late February attempts
SELECT payment_id, DATE(paid_at) AS local_day, paid_at FROM payments
WHERE paid_at >= '2026-02-28' AND paid_at < '2026-03-01'
ORDER BY paid_at;

-- E8 | A date column on the same final day
SELECT order_id, ordered_on FROM orders
WHERE ordered_on='2026-02-28' ORDER BY order_id;

-- E9 | January 1 only
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-01-01' AND paid_at < '2026-01-02'
ORDER BY paid_at, payment_id;

-- ================= SOLUTIONS =================

-- Q1 | 52 pending attempts
SELECT COUNT(*) AS pending_n FROM payments
WHERE status='PENDING';

-- Q2 | 113 of 194
SELECT COUNT(*) AS attempts, SUM(status='SUCCESS') AS ok_n,
       ROUND(100.0*SUM(status='SUCCESS')/NULLIF(COUNT(*),0),2) AS pct
FROM payments WHERE channel='UPI';

-- Q3a | 227 successes over all 365 attempts
SELECT COUNT(*) AS attempts, SUM(status='SUCCESS') AS ok_n,
       ROUND(100.0*SUM(status='SUCCESS')/NULLIF(COUNT(*),0),2) AS pct
FROM payments;

-- Q3b | 227 of 313 resolved attempts
SELECT COUNT(*) AS resolved_n, SUM(status='SUCCESS') AS ok_n,
       ROUND(100.0*SUM(status='SUCCESS')/NULLIF(COUNT(*),0),2) AS pct
FROM payments WHERE status IN ('SUCCESS','FAILED');

-- Q4a | High and low NET percentages among all attempts
SELECT channel, CASE WHEN amount>=5000 THEN 'High'
                     ELSE 'Low' END AS band,
       COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
       ROUND(100.0*AVG(status='SUCCESS'),2) AS pct
FROM payments WHERE channel='NET' AND amount IS NOT NULL
GROUP BY channel, band ORDER BY channel, band;

-- Q4b | Repeat with resolved denominators
SELECT CASE WHEN amount>=5000 THEN 'High' ELSE 'Low' END AS band,
       COUNT(*) AS n, COUNT(DISTINCT customer_id) AS people,
       SUM(status='SUCCESS') AS ok_n, SUM(status='PENDING') AS pending_n,
       ROUND(100.0*SUM(status='SUCCESS')/
         NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments WHERE channel='NET' AND amount IS NOT NULL
GROUP BY band ORDER BY band;

-- Q5 | Inspect denominators and monthly variability before recommending a change
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS month_id,
  COUNT(*) AS n, SUM(status='SUCCESS') AS ok_n,
  SUM(status='PENDING') AS pending_n,
  ROUND(100.0*AVG(status='SUCCESS'),2) AS all_pct,
  ROUND(100.0*SUM(status='SUCCESS')/
    NULLIF(SUM(status IN ('SUCCESS','FAILED')),0),2) AS resolved_pct
FROM payments WHERE channel='NET' GROUP BY month_id ORDER BY month_id;
