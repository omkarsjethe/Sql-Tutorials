-- DAY 9 | MySQL 8+ | Time-series analysis and customer retention
-- Use the existing course database. For a fresh start load SQL_60_Days_Setup.sql once.
-- Read-only. Run each labelled statement in full, including every WITH clause.
-- The course uses Indian local time, January through April 2026.
USE sql_omkar_lab;

-- 1    EASY     /     3 MIN
-- Count all February 2026 attempts with a timestamp filter. Explain which query includes the final evening of February and excludes March 1 at midnight.

-- 2    BASIC     /     4 MIN
-- Find the first observed payment day for customers 19, 20 and 21. Which monthly cohort contains them? Can you infer their registration dates from these results?

-- 3    MEDIUM     /     5 MIN
-- Why is the first LAG value NULL? Find the payment just before customer 1’s first February attempt. What goes wrong if you filter the history to February first?

-- 4    STRETCH     /     8 MIN
-- At payment 35, compute the sum of the previous two attempts for customer 1 and the running total including payment 35. Explain why the values differ.

-- 5    HARD     /     10 MIN
-- A dashboard labels a seven-row average as seven days. List the conditions required for that label. If January 4 is missing, which full-week results in early January should be withheld?


-- A1 | Check date coverage.
SELECT COUNT(*) AS events_n, COUNT(DISTINCT DATE(paid_at)) AS days_n,
       MIN(paid_at) AS first_event, MAX(paid_at) AS last_event
FROM payments;

-- A2 | Calendar months and active days.
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS month_id,
 COUNT(*) AS attempts, SUM(status='SUCCESS') AS ok_n,
 COUNT(DISTINCT DATE(paid_at)) AS active_days,
 ROUND(COUNT(*)*1.0/COUNT(DISTINCT DATE(paid_at)),2) AS per_active_day
FROM payments GROUP BY month_id ORDER BY month_id;

-- A3 | Build one row per day.
SELECT DATE(paid_at) AS d, COUNT(*) AS n,
       SUM(status='SUCCESS') AS successes
FROM payments GROUP BY DATE(paid_at) ORDER BY d;

-- A4 | Raw windows. First six averages are partial.
WITH daily AS (
 SELECT DATE(paid_at) AS d, COUNT(*) AS n
 FROM payments GROUP BY DATE(paid_at)
)
SELECT d, n, SUM(n) OVER w AS trailing_n,
       ROUND(AVG(n) OVER w,2) AS rolling_avg, COUNT(*) OVER w AS days_n
FROM daily
WINDOW w AS (ORDER BY d ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
ORDER BY d;

-- A5 | Complete windows only. Check the number of non-NULL averages.
WITH RECURSIVE cal AS (
 SELECT CAST('2026-01-01' AS DATE) AS d
 UNION ALL
 SELECT DATE_ADD(d, INTERVAL 1 DAY) FROM cal WHERE d<'2026-04-30'
), daily AS (
 SELECT DATE(paid_at) AS d, COUNT(*) AS n
 FROM payments GROUP BY DATE(paid_at)
)
SELECT c.d, p.n, COUNT(p.n) OVER w AS known_days,
 CASE WHEN COUNT(p.n) OVER w=7 THEN SUM(p.n) OVER w END AS total_7d,
 CASE WHEN COUNT(p.n) OVER w=7 THEN ROUND(AVG(p.n) OVER w,2) END AS avg_7d
FROM cal c LEFT JOIN daily p ON c.d=p.d
WINDOW w AS (ORDER BY c.d ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
ORDER BY c.d;

-- A6 | Missing January 4 simulation. No records are changed.
WITH RECURSIVE cal AS (
 SELECT CAST('2026-01-01' AS DATE) AS d
 UNION ALL
 SELECT DATE_ADD(d, INTERVAL 1 DAY) FROM cal WHERE d<'2026-04-30'
), daily AS (
 SELECT DATE(paid_at) AS d, COUNT(*) AS n
 FROM payments WHERE DATE(paid_at)<>'2026-01-04' GROUP BY DATE(paid_at)
)
SELECT c.d, p.n, COUNT(p.n) OVER w AS known_days,
 CASE WHEN COUNT(p.n) OVER w=7 THEN SUM(p.n) OVER w END AS total_7d,
 CASE WHEN COUNT(p.n) OVER w=7 THEN ROUND(AVG(p.n) OVER w,2) END AS avg_7d
FROM cal c LEFT JOIN daily p ON c.d=p.d
WINDOW w AS (ORDER BY c.d ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
ORDER BY c.d;

-- B1 | First six payments for customer 1.
SELECT payment_id, paid_at, amount, status FROM payments
WHERE customer_id=1 ORDER BY paid_at, payment_id LIMIT 6;

-- B2 | Previous and next amounts. LEAD is for retrospective analysis.
SELECT payment_id, amount,
       LAG(amount) OVER w AS prev_inr,
       LEAD(amount) OVER w AS next_inr
FROM payments WHERE customer_id=1
WINDOW w AS (PARTITION BY customer_id ORDER BY paid_at, payment_id)
ORDER BY paid_at, payment_id;

-- B3 | Prior two and cumulative values.
SELECT payment_id, amount,
 SUM(amount) OVER (PARTITION BY customer_id ORDER BY paid_at, payment_id
   ROWS BETWEEN 2 PRECEDING AND 1 PRECEDING) AS prior_two,
 SUM(amount) OVER (PARTITION BY customer_id ORDER BY paid_at, payment_id
   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_inr
FROM payments WHERE customer_id=1 ORDER BY paid_at, payment_id;

-- B4 | Days between dates. Two events can share a day.
WITH seq AS (
 SELECT payment_id, paid_at, LAG(paid_at) OVER
  (PARTITION BY customer_id ORDER BY paid_at, payment_id) AS earlier
 FROM payments WHERE customer_id=1
)
SELECT payment_id, paid_at, DATEDIFF(paid_at,earlier) AS day_gap
FROM seq ORDER BY paid_at,payment_id;

-- B5 | Focus on payment 35 after calculating the window.
WITH history AS (
 SELECT payment_id, amount, LAG(amount) OVER w AS prev_inr,
   SUM(amount) OVER (w ROWS BETWEEN 2 PRECEDING AND 1 PRECEDING)
     AS prior_two
 FROM payments WHERE customer_id=1
 WINDOW w AS (PARTITION BY customer_id ORDER BY paid_at, payment_id)
)
SELECT * FROM history WHERE payment_id=35;

-- B6 | Within February only.
SELECT payment_id, paid_at,
 LAG(payment_id) OVER (ORDER BY paid_at, payment_id) AS prev_id
FROM payments WHERE customer_id=1
 AND paid_at>='2026-02-01' AND paid_at<'2026-03-01'
ORDER BY paid_at, payment_id LIMIT 1;

-- B7 | Allow the first February event to see January.
WITH history AS (
 SELECT payment_id, paid_at,
   LAG(payment_id) OVER (ORDER BY paid_at, payment_id) AS prev_id
 FROM payments WHERE customer_id=1
)
SELECT * FROM history
WHERE paid_at>='2026-02-01' AND paid_at<'2026-03-01'
ORDER BY paid_at, payment_id LIMIT 1;

-- C1 | First observed dates for customers 19, 20 and 21.
SELECT customer_id, MIN(DATE(paid_at)) AS first_day
FROM payments WHERE customer_id BETWEEN 19 AND 21
GROUP BY customer_id ORDER BY customer_id;

-- C2 | Unique customer-month pairs.
SELECT DISTINCT customer_id, DATE_FORMAT(paid_at,'%Y-%m') AS m
FROM payments ORDER BY customer_id, m;

-- C3 | Entry and return defined by any attempt.
WITH active AS (
 SELECT DISTINCT customer_id, DATE_FORMAT(paid_at,'%Y-%m') AS m
 FROM payments
), tagged AS (
 SELECT m, customer_id,
        MIN(m) OVER (PARTITION BY customer_id) AS cohort_m
 FROM active
), counts AS (
 SELECT cohort_m, m, COUNT(*) AS n FROM tagged GROUP BY cohort_m, m
)
SELECT cohort_m, m, n,
 ROUND(100.0*n/FIRST_VALUE(n) OVER
       (PARTITION BY cohort_m ORDER BY m),2) AS retained_pct
FROM counts ORDER BY cohort_m, m;

-- C4 | Require success for both entry and return.
WITH active AS (
 SELECT DISTINCT customer_id, DATE_FORMAT(paid_at,'%Y-%m') AS m
 FROM payments WHERE status='SUCCESS'
), tagged AS (
 SELECT m, customer_id,
        MIN(m) OVER (PARTITION BY customer_id) AS cohort_m
 FROM active
), counts AS (
 SELECT cohort_m, m, COUNT(*) AS n FROM tagged GROUP BY cohort_m, m
)
SELECT cohort_m, m, n,
 ROUND(100.0*n/FIRST_VALUE(n) OVER
       (PARTITION BY cohort_m ORDER BY m),2) AS retained_pct
FROM counts ORDER BY cohort_m, m;

-- C5 | Require NET for both entry and return.
WITH active AS (
 SELECT DISTINCT customer_id, DATE_FORMAT(paid_at,'%Y-%m') AS m
 FROM payments WHERE channel='NET'
), tagged AS (
 SELECT m, customer_id,
        MIN(m) OVER (PARTITION BY customer_id) AS cohort_m
 FROM active
), counts AS (
 SELECT cohort_m, m, COUNT(*) AS n FROM tagged GROUP BY cohort_m, m
)
SELECT cohort_m, m, n,
 ROUND(100.0*n/FIRST_VALUE(n) OVER
       (PARTITION BY cohort_m ORDER BY m),2) AS retained_pct
FROM counts ORDER BY cohort_m, m;

-- D1 | Detail with signed calendar delay.
SELECT shipment_id, promised_on, delivered_on,
 CASE WHEN delivered_on IS NULL THEN 'OPEN'
      WHEN delivered_on > promised_on THEN 'LATE'
      ELSE 'ON TIME' END AS delivery_state,
 DATEDIFF(delivered_on,promised_on) AS delay_days
FROM shipments ORDER BY shipment_id;

-- D2 | April 30 closing status. All course shipments already exist.
SELECT CASE
 WHEN delivered_on <= '2026-04-30' AND delivered_on > promised_on
   THEN 'LATE'
 WHEN delivered_on <= '2026-04-30' THEN 'ON TIME'
 WHEN promised_on <= '2026-04-30' THEN 'OPEN OVERDUE'
 ELSE 'OPEN NOT DUE' END AS delivery_state, COUNT(*) AS n
FROM shipments GROUP BY delivery_state ORDER BY delivery_state;

-- ============= WORKED SOLUTIONS AND CHECKS =============

-- Q1 | 84 attempts
SELECT COUNT(*) AS attempts FROM payments
WHERE paid_at >= '2026-02-01' AND paid_at < '2026-03-01';

-- Q2 | March 6, March 6 and March 3
SELECT customer_id, MIN(DATE(paid_at)) AS first_day
FROM payments WHERE customer_id BETWEEN 19 AND 21
GROUP BY customer_id ORDER BY customer_id;

-- Q3 | 97 follows 93
WITH history AS (
 SELECT payment_id, paid_at,
   LAG(payment_id) OVER (ORDER BY paid_at, payment_id) AS prev_id
 FROM payments WHERE customer_id=1
)
SELECT * FROM history
WHERE paid_at>='2026-02-01' AND paid_at<'2026-03-01'
ORDER BY paid_at, payment_id LIMIT 1;

-- Q4 | 5090 previous two, 9790 running. Check ID 35.
SELECT payment_id, amount,
 SUM(amount) OVER (PARTITION BY customer_id ORDER BY paid_at, payment_id
   ROWS BETWEEN 2 PRECEDING AND 1 PRECEDING) AS prior_two,
 SUM(amount) OVER (PARTITION BY customer_id ORDER BY paid_at, payment_id
   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_inr
FROM payments WHERE customer_id=1 ORDER BY paid_at, payment_id;

-- Q5 | Original feed. Expect 114.
WITH RECURSIVE cal AS (
 SELECT CAST('2026-01-01' AS DATE) AS d
 UNION ALL
 SELECT DATE_ADD(d, INTERVAL 1 DAY) FROM cal WHERE d<'2026-04-30'
), daily AS (
 SELECT DATE(paid_at) AS d, COUNT(*) AS n
 FROM payments GROUP BY DATE(paid_at)
), windows_n AS (
SELECT c.d, p.n, COUNT(p.n) OVER w AS known_days,
 CASE WHEN COUNT(p.n) OVER w=7 THEN SUM(p.n) OVER w END AS total_7d,
 CASE WHEN COUNT(p.n) OVER w=7 THEN ROUND(AVG(p.n) OVER w,2) END AS avg_7d
FROM cal c LEFT JOIN daily p ON c.d=p.d
WINDOW w AS (ORDER BY c.d ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
)
SELECT COUNT(*) AS days_n, COUNT(avg_7d) AS complete_windows
FROM windows_n;

-- Q5 | Simulated missing date. Expect 110.
WITH RECURSIVE cal AS (
 SELECT CAST('2026-01-01' AS DATE) AS d
 UNION ALL
 SELECT DATE_ADD(d, INTERVAL 1 DAY) FROM cal WHERE d<'2026-04-30'
), daily AS (
 SELECT DATE(paid_at) AS d, COUNT(*) AS n
 FROM payments WHERE DATE(paid_at)<>'2026-01-04' GROUP BY DATE(paid_at)
), windows_n AS (
SELECT c.d, p.n, COUNT(p.n) OVER w AS known_days,
 CASE WHEN COUNT(p.n) OVER w=7 THEN SUM(p.n) OVER w END AS total_7d,
 CASE WHEN COUNT(p.n) OVER w=7 THEN ROUND(AVG(p.n) OVER w,2) END AS avg_7d
FROM cal c LEFT JOIN daily p ON c.d=p.d
WINDOW w AS (ORDER BY c.d ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
)
SELECT COUNT(*) AS days_n, COUNT(avg_7d) AS complete_windows
FROM windows_n;
