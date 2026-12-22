-- SQL for AI and Data Science | 60 annotated demonstrations
-- First run SQL_60_Days_Setup.sql once. Then highlight just today's statement.
-- If using a different schema, replace the USE line with your schema name.
-- All examples below are read-only. Q1-Q5 for Day 1 and a Day 60 solution follow the lessons.
USE sql_omkar_lab;

-- DAY 01    Rows, keys and SELECT
-- 6 rows    /    First row    1   |   1   |   1200
SELECT payment_id, customer_id, amount
FROM payments
WHERE payment_id <= 6
ORDER BY payment_id;

-- DAY 02    Data types and expressions
-- 3 rows    /    First row    1   |   15000   |   300.0
SELECT loan_id, principal,
       ROUND(principal * 0.02, 2) AS demo_fee
FROM loans ORDER BY loan_id LIMIT 3;

-- DAY 03    Filters and logical operators
-- 5 rows    /    First row    3   |   UPI   |   5000
SELECT payment_id, channel, amount FROM payments
WHERE status = 'SUCCESS' AND channel IN ('UPI','CARD')
  AND amount >= 5000 ORDER BY payment_id LIMIT 5;

-- DAY 04    Sorting and ties
-- 5 rows    /    First row    4   |   1250
SELECT order_id, total FROM orders
WHERE state = 'PLACED'
ORDER BY total DESC, order_id ASC LIMIT 5;

-- DAY 05    Distinct values and grain
-- 50 rows    /    First row    1   |   Dental
SELECT DISTINCT patient_id, clinic
FROM visits
ORDER BY patient_id, clinic;

-- DAY 06    NULL and missing observations
-- 9 rows    /    First row    8   |   General   |   NULL
SELECT visit_id, clinic, wait_min
FROM visits WHERE wait_min IS NULL ORDER BY visit_id;

-- DAY 07    Strings and category cleaning
-- 6 rows    /    First row    1   |   ASHA
SELECT customer_id, UPPER(TRIM(first_name)) AS clean_name
FROM customers WHERE first_name LIKE 'A%'
ORDER BY customer_id;

-- DAY 08    Dates and time boundaries
-- 3 rows    /    First row    97   |   2026-02-01 14:19:00
SELECT payment_id, paid_at FROM payments
WHERE paid_at >= '2026-02-01' AND paid_at < '2026-03-01'
ORDER BY paid_at, payment_id LIMIT 3;

-- DAY 09    CASE and business rules
-- 10 rows    /    First row    1   |   ON TIME
SELECT shipment_id, CASE
  WHEN delivered_on IS NULL THEN 'OPEN'
  WHEN delivered_on > promised_on THEN 'LATE'
  ELSE 'ON TIME' END AS delivery_state
FROM shipments ORDER BY shipment_id LIMIT 10;

-- DAY 10    Checkpoint 1 · Payment review
-- 5 rows    /    First row    44   |   14   |   10000   |   REVIEW
SELECT payment_id, customer_id, amount,
  CASE WHEN amount >= 5000 THEN 'REVIEW' ELSE 'NORMAL' END AS flag
FROM payments WHERE status = 'SUCCESS'
  AND paid_at < '2026-02-01' ORDER BY amount DESC, payment_id LIMIT 5;

-- DAY 11    Counts and denominators
-- 1 row    /    First row    76   |   67   |   17
SELECT COUNT(*) AS visits_n, COUNT(wait_min) AS recorded,
       COUNT(DISTINCT patient_id) AS patients_n FROM visits;

-- DAY 12    SUM, AVG and weighted means
-- 1 row    /    First row    79   |   58750   |   743.67
SELECT COUNT(*) AS n, SUM(total) AS value_inr,
       ROUND(AVG(total),2) AS mean_inr
FROM orders WHERE state = 'PLACED';

-- DAY 13    GROUP BY and output grain
-- 3 rows    /    First row    FAILED   |   86   |   251500
SELECT status, COUNT(*) AS attempts, SUM(amount) AS value_inr
FROM payments GROUP BY status ORDER BY status;

-- DAY 14    WHERE versus HAVING
-- 3 rows    /    First row    Books   |   26   |   19000
SELECT category, COUNT(*) AS n, SUM(total) AS gross
FROM orders WHERE state = 'PLACED'
GROUP BY category HAVING COUNT(*) >= 26 ORDER BY category;

-- DAY 15    Conditional aggregation
-- 3 rows    /    First row    CARD   |   93   |   62
SELECT channel, COUNT(*) AS n,
  SUM(CASE WHEN status='SUCCESS' THEN 1 ELSE 0 END) AS ok
FROM payments GROUP BY channel ORDER BY channel;

-- DAY 16    Ratios and percentage points
-- 1 row    /    First row    64   |   32
SELECT COUNT(delivered_on) AS finished,
  SUM(CASE WHEN delivered_on > promised_on THEN 1 ELSE 0 END) AS late_n
FROM shipments;

-- DAY 17    Time buckets and trends
-- 4 rows    /    First row    2026-01   |   175020
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS ym, SUM(amount) AS volume
FROM payments WHERE status='SUCCESS'
GROUP BY DATE_FORMAT(paid_at,'%Y-%m') ORDER BY ym;

-- DAY 18    Spread and outliers
-- 3 rows    /    First row    Dental   |   28.43   |   14.81
SELECT clinic, ROUND(AVG(wait_min),2) AS mean_wait,
       ROUND(STDDEV_POP(wait_min),2) AS sd
FROM visits GROUP BY clinic ORDER BY clinic;

-- DAY 19    Logical query order
-- 4 rows    /    First row    Nashik   |   55000.0
SELECT city, AVG(income) AS mean_income
FROM customers WHERE income IS NOT NULL
GROUP BY city HAVING COUNT(*) >= 3
ORDER BY mean_income DESC, city;

-- DAY 20    Checkpoint 2 · Channel scorecard
-- 3 rows    /    First row    CARD   |   93   |   26.88
SELECT channel, COUNT(*) AS n,
  ROUND(100.0 * AVG(CASE WHEN status='FAILED' THEN 1 ELSE 0 END),2)
    AS fail_pct FROM payments GROUP BY channel ORDER BY channel;

-- DAY 21    Primary keys and relationships
-- 3 rows    /    First row    18   |   26
SELECT customer_id, COUNT(*) AS attempts
FROM payments GROUP BY customer_id
ORDER BY attempts DESC, customer_id LIMIT 3;

-- DAY 22    INNER JOIN and matching rows
-- 4 rows    /    First row    Mumbai   |   29   |   21000
SELECT c.city, COUNT(*) AS placed_n, SUM(o.total) AS value_inr
FROM orders o JOIN customers c ON c.customer_id=o.customer_id
WHERE o.state='PLACED' GROUP BY c.city ORDER BY c.city;

-- DAY 23    LEFT JOIN and missing matches
-- 5 rows    /    First row    22   |   0
SELECT c.customer_id, COUNT(p.payment_id) AS ok
FROM customers c LEFT JOIN payments p
  ON c.customer_id=p.customer_id AND p.status='SUCCESS'
GROUP BY c.customer_id ORDER BY ok, c.customer_id LIMIT 5;

-- DAY 24    Finding gaps with anti-joins
-- 6 rows    /    First row    13
SELECT o.order_id FROM orders o
LEFT JOIN shipments s ON s.order_id=o.order_id
WHERE o.state='PLACED' AND s.shipment_id IS NULL
ORDER BY o.order_id;

-- DAY 25    Join multiplication
-- 4 rows    /    First row    1   |   48   |   24
SELECT p.customer_id, COUNT(*) AS pairs_n,
  COUNT(DISTINCT p.payment_id) AS attempts
FROM payments p JOIN loans l ON p.customer_id=l.customer_id
GROUP BY p.customer_id ORDER BY p.customer_id LIMIT 4;

-- DAY 26    Scalar subqueries
-- 5 rows    /    First row    47   |   54
SELECT visit_id, wait_min FROM visits
WHERE wait_min > (SELECT AVG(wait_min) FROM visits)
ORDER BY wait_min DESC, visit_id LIMIT 5;

-- DAY 27    Common table expressions
-- 3 rows    /    First row    1   |   49040   |   110000
WITH p AS (SELECT customer_id, SUM(amount) AS amt
  FROM payments GROUP BY customer_id),
l AS (SELECT customer_id, SUM(principal) AS debt
  FROM loans GROUP BY customer_id)
SELECT p.customer_id, amt, debt FROM p JOIN l
ON p.customer_id=l.customer_id ORDER BY p.customer_id LIMIT 3;

-- DAY 28    EXISTS and correlated queries
-- 4 rows    /    First row    4
SELECT c.customer_id FROM customers c
WHERE EXISTS (SELECT 1 FROM loans l
  WHERE l.customer_id=c.customer_id AND l.repaid_on IS NULL)
ORDER BY c.customer_id;

-- DAY 29    UNION and event histories
-- 4 rows    /    First row    1   |   2026-01-01 09:07:00   |   PAY   |   1
SELECT customer_id, paid_at AS ts, 'PAY' AS src, payment_id AS id
FROM payments UNION ALL
SELECT customer_id, event_at, 'APP', event_id FROM events
ORDER BY ts, src, id LIMIT 4;

-- DAY 30    Checkpoint 3 · Customer summary
-- 1 row    /    First row    24   |   24   |   640130
WITH x AS (SELECT customer_id, SUM(amount) AS vol
  FROM payments WHERE status='SUCCESS' GROUP BY customer_id)
SELECT COUNT(*) AS n, COUNT(DISTINCT c.customer_id) AS people,
  SUM(COALESCE(x.vol,0)) AS total_inr FROM customers c
LEFT JOIN x ON c.customer_id=x.customer_id;

-- DAY 31    Window functions and partitions
-- 4 rows    /    First row    1   |   Food   |   500   |   19250
SELECT order_id, category, total,
  SUM(total) OVER (PARTITION BY category) AS category_value
FROM orders WHERE state='PLACED' ORDER BY order_id LIMIT 4;

-- DAY 32    ROW_NUMBER and latest records
-- 21 rows    /    First row    1   |   331
WITH x AS (SELECT customer_id, payment_id, paid_at,
  ROW_NUMBER() OVER (PARTITION BY customer_id
    ORDER BY paid_at DESC, payment_id DESC) AS rn FROM payments)
SELECT customer_id, payment_id FROM x WHERE rn=1 ORDER BY customer_id;

-- DAY 33    RANK and DENSE_RANK
-- 5 rows    /    First row    4   |   1250   |   1   |   1
SELECT order_id, total, RANK() OVER (ORDER BY total DESC) AS pos,
  DENSE_RANK() OVER (ORDER BY total DESC) AS tier
FROM orders WHERE state='PLACED' ORDER BY total DESC, order_id LIMIT 5;

-- DAY 34    LAG, LEAD and previous events
-- 4 rows    /    First row    1   |   1200   |   NULL
SELECT payment_id, amount, LAG(amount) OVER (
  PARTITION BY customer_id ORDER BY paid_at, payment_id) AS prev
FROM payments WHERE customer_id=1 ORDER BY paid_at, payment_id LIMIT 4;

-- DAY 35    Running totals and frames
-- 4 rows    /    First row    1   |   1200   |   1200
SELECT payment_id, amount, SUM(amount) OVER (
  ORDER BY paid_at, payment_id ROWS BETWEEN UNBOUNDED PRECEDING
  AND CURRENT ROW) AS running_inr FROM payments
WHERE status='SUCCESS' ORDER BY paid_at, payment_id LIMIT 4;

-- DAY 36    Moving averages and calendar gaps
-- 8 rows    /    First row    2026-01-01   |   6   |   6.0
WITH d AS (SELECT DATE(paid_at) AS dt, COUNT(*) AS n
  FROM payments GROUP BY DATE(paid_at))
SELECT dt, n, ROUND(AVG(n) OVER (ORDER BY dt
  ROWS BETWEEN 6 PRECEDING AND CURRENT ROW),2) AS ma7
FROM d ORDER BY dt LIMIT 8;

-- DAY 37    Recursive CTEs and date spines
-- 7 rows    /    First row    0   |   2026-01-01
WITH RECURSIVE seq AS (SELECT 0 AS n UNION ALL
  SELECT n+1 FROM seq WHERE n<6)
SELECT n, DATE_ADD('2026-01-01', INTERVAL n DAY) AS dt
FROM seq ORDER BY n;

-- DAY 38    Median and ordered positions
-- 1 row    /    First row    29.0
WITH x AS (SELECT wait_min, COUNT(*) OVER () AS n,
  ROW_NUMBER() OVER (ORDER BY wait_min, visit_id) AS rn
  FROM visits WHERE wait_min IS NOT NULL)
SELECT AVG(wait_min) AS median_wait FROM x
WHERE rn BETWEEN FLOOR((n+1)/2.0) AND FLOOR((n+2)/2.0);

-- DAY 39    Cohorts and retention
-- 1 row    /    First row    11
WITH f AS (SELECT customer_id, MIN(DATE(event_at)) AS d
  FROM events GROUP BY customer_id)
SELECT COUNT(DISTINCT f.customer_id) AS returned_n
FROM f JOIN events e ON e.customer_id=f.customer_id
WHERE DATEDIFF(e.event_at,f.d)=7;

-- DAY 40    Checkpoint 4 · Ordered funnels
-- 4 rows    /    First row    1   |   2026-01-02   |   ...
SELECT customer_id, DATE(event_at) AS dt,
  MIN(CASE WHEN action_name='OPEN' THEN event_at END) AS opened,
  MIN(CASE WHEN action_name='VIEW' THEN event_at END) AS viewed,
  MIN(CASE WHEN action_name='BUY' THEN event_at END) AS bought
FROM events GROUP BY customer_id, DATE(event_at) ORDER BY 1,2 LIMIT 4;

-- DAY 41    Data quality contracts
-- 0 rows expected. No exceptions found.
SELECT payment_id FROM payments WHERE amount IS NULL OR amount<=0
  OR status IS NULL OR status NOT IN ('SUCCESS','FAILED','PENDING');

-- DAY 42    Deduplication and natural keys
-- 3 rows    /    First row    1   |   2
WITH raw AS (SELECT payment_id, 1 AS batch FROM payments
  UNION ALL SELECT payment_id, 2 FROM payments WHERE payment_id<=3)
SELECT payment_id, COUNT(*) AS copies FROM raw
GROUP BY payment_id HAVING COUNT(*)>1 ORDER BY payment_id;

-- DAY 43    Missingness as a feature
-- 7 rows    /    First row    1   |   22500   |   0
SELECT customer_id, income,
  CASE WHEN income IS NULL THEN 1 ELSE 0 END AS income_missing
FROM customers ORDER BY customer_id LIMIT 7;

-- DAY 44    Prediction time and leakage
-- 1 row    /    First row    57
SELECT COUNT(*) AS prior_successes FROM payments
WHERE paid_at >= '2026-03-02' AND paid_at < '2026-04-01'
  AND status='SUCCESS';

-- DAY 45    Recency, frequency and value
-- 20 rows    /    First row    1   |   1   |   2   |   4700
SELECT customer_id, DATEDIFF('2026-04-01',MAX(paid_at)) AS recency,
  COUNT(*) AS freq, SUM(amount) AS value_inr FROM payments
WHERE status='SUCCESS' AND paid_at >= '2026-03-02'
  AND paid_at < '2026-04-01' GROUP BY customer_id ORDER BY customer_id;

-- DAY 46    Encoding categories and scaling
-- 5 rows    /    First row    1   |   1   |   0
SELECT customer_id,
  CASE WHEN city='Mumbai' THEN 1 ELSE 0 END AS is_mumbai,
  CASE WHEN city='Pune' THEN 1 ELSE 0 END AS is_pune
FROM customers ORDER BY customer_id LIMIT 5;

-- DAY 47    Labels and outcome windows
-- 24 rows    /    First row    1   |   1
SELECT c.customer_id, CASE WHEN EXISTS (SELECT 1 FROM payments p
  WHERE p.customer_id=c.customer_id AND p.status='SUCCESS'
    AND p.paid_at >= '2026-04-01' AND p.paid_at < '2026-05-01')
  THEN 1 ELSE 0 END AS active_apr FROM customers c
ORDER BY c.customer_id;

-- DAY 48    Temporal validation splits
-- 3 rows    /    First row    TEST   |   90
SELECT CASE WHEN paid_at < '2026-03-01' THEN 'TRAIN'
  WHEN paid_at < '2026-04-01' THEN 'VALID' ELSE 'TEST' END AS part,
  COUNT(*) AS n FROM payments GROUP BY part ORDER BY part;

-- DAY 49    Reusable views and feature tables
-- 1 row    /    First row    21   |   275
WITH feature_rows AS (SELECT customer_id, '2026-04-01' AS as_of,
  COUNT(*) AS attempts FROM payments WHERE paid_at < '2026-04-01'
  GROUP BY customer_id)
SELECT COUNT(*) AS n, SUM(attempts) AS events_n FROM feature_rows;

-- DAY 50    Checkpoint 5 · Training dataset
-- 1 row    /    First row    24   |   57
WITH f AS (SELECT customer_id, COUNT(*) AS n FROM payments
  WHERE paid_at >= '2026-03-02' AND paid_at < '2026-04-01'
  AND status='SUCCESS' GROUP BY customer_id)
SELECT COUNT(*) AS n_rows, SUM(COALESCE(f.n,0)) AS total_freq
FROM customers c LEFT JOIN f ON c.customer_id=f.customer_id;

-- DAY 51    Confusion matrices
-- 4 rows    /    First row    0   |   0   |   13
WITH x AS (SELECT observed, CASE WHEN prob>=0.50 THEN 1 ELSE 0 END
  AS predicted FROM scores)
SELECT observed, predicted, COUNT(*) AS n FROM x
GROUP BY observed, predicted ORDER BY observed, predicted;

-- DAY 52    Precision, recall and F1
-- 1 row    /    First row    4   |   9   |   6
SELECT SUM(CASE WHEN prob>=0.50 THEN observed ELSE 0 END) AS tp,
  SUM(CASE WHEN prob>=0.50 THEN 1 ELSE 0 END) AS alerts,
  SUM(observed) AS actual_n FROM scores;

-- DAY 53    Thresholds and review costs
-- 3 rows    /    First row    0.3   |   15
WITH t AS (SELECT 0.30 AS cut UNION ALL SELECT 0.50
  UNION ALL SELECT 0.70)
SELECT cut, SUM(CASE WHEN prob>=cut THEN 1 ELSE 0 END) AS alerts
FROM scores CROSS JOIN t GROUP BY cut ORDER BY cut;

-- DAY 54    Calibration and score bands
-- 3 rows    /    First row    HIGH   |   5   |   0.824   |   0.6
WITH x AS (SELECT prob, observed, CASE WHEN prob<0.30 THEN 'LOW'
  WHEN prob<0.70 THEN 'MID' ELSE 'HIGH' END AS band FROM scores)
SELECT band, COUNT(*) AS n, ROUND(AVG(prob),3) AS forecast,
  ROUND(AVG(observed),3) AS actual FROM x GROUP BY band ORDER BY band;

-- DAY 55    Regression errors in SQL
-- 1 row    /    First row    12.68   |   15.11
WITH b AS (SELECT AVG(wait_min) AS pred FROM visits
  WHERE visit_on<'2026-02-15')
SELECT ROUND(AVG(ABS(wait_min-pred)),2) AS mae,
  ROUND(SQRT(AVG((wait_min-pred)*(wait_min-pred))),2) AS rmse
FROM visits CROSS JOIN b WHERE visit_on>='2026-02-15';

-- DAY 56    Data drift and monitoring
-- 4 rows    /    First row    2026-01   |   96   |   0.688
SELECT DATE_FORMAT(paid_at,'%Y-%m') AS ym, COUNT(*) AS n,
  ROUND(AVG(CASE WHEN channel='UPI' THEN 1 ELSE 0 END),3) AS upi_share
FROM payments GROUP BY DATE_FORMAT(paid_at,'%Y-%m') ORDER BY ym;

-- DAY 57    Indexes and execution plans
-- Inspect the plan on your server. The chosen key and row estimates can vary.
EXPLAIN SELECT payment_id, amount FROM payments
WHERE customer_id=1 AND paid_at >= '2026-03-01'
  AND paid_at < '2026-04-01';

-- DAY 58    Capstone · Loan status at a cutoff
-- 20 rows    /    First row    1   |   2026-01-24   |   CLOSED
SELECT loan_id, due_on, CASE
  WHEN repaid_on <= '2026-03-01' THEN 'CLOSED'
  WHEN due_on < '2026-03-01' THEN 'OVERDUE'
  ELSE 'CURRENT' END AS loan_state FROM loans
WHERE issued_on <= '2026-03-01' ORDER BY loan_id;

-- DAY 59    Capstone · Cross-sector audit
-- 1 row    /    First row    79   |   73   |   64
SELECT COUNT(*) AS placed, COUNT(s.shipment_id) AS shipped,
  COUNT(s.delivered_on) AS completed FROM orders o
LEFT JOIN shipments s ON s.order_id=o.order_id
WHERE o.state='PLACED';

-- DAY 60    Final project · Customer activity
-- 1 row    /    First row    24   |   19
WITH y AS (SELECT DISTINCT customer_id FROM payments
  WHERE paid_at >= '2026-04-01' AND paid_at < '2026-05-01'
  AND status='SUCCESS')
SELECT COUNT(*) AS eligible, COUNT(y.customer_id) AS positives
FROM customers c LEFT JOIN y ON y.customer_id=c.customer_id;

-- DAY 01    Worked solutions for the six-row practice set

-- Q1   Which column identifies one attempt?
-- payment_id
SELECT payment_id FROM payments
WHERE payment_id <= 6 ORDER BY payment_id;

-- Q2   Show only the customer IDs and amounts for IDs 1 to 6.
-- Select customer_id, amount with payment_id <= 6.
SELECT customer_id, amount FROM payments
WHERE payment_id <= 6 ORDER BY payment_id;

-- Q3   Which of the six attempts succeeded?
-- IDs 1, 3, 4 and 5.
SELECT payment_id FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS'
ORDER BY payment_id;

-- Q4   How many distinct customers made those successes?
-- Three customers, IDs 1, 3 and 4.
SELECT COUNT(DISTINCT customer_id) AS payers FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS';

-- Q5   Which two successes tie for the largest UPI amount?
-- IDs 3 and 4, each INR 5,000.
SELECT payment_id, amount FROM payments
WHERE payment_id <= 6 AND status = 'SUCCESS' AND channel = 'UPI'
  AND amount = (
    SELECT MAX(amount) FROM payments
    WHERE payment_id <= 6 AND status = 'SUCCESS' AND channel = 'UPI'
  )
ORDER BY payment_id;

-- DAY 60    Reference solution for the April activity project
-- Assume recorded status was available at event time; amounts are INR.
-- Failure rate uses all attempts, including pending. Recency is limited to the lookback.
WITH features AS (
  SELECT customer_id,
    DATEDIFF('2026-04-01', MAX(CASE WHEN status='SUCCESS' THEN paid_at END)) AS recency_days,
    SUM(CASE WHEN status='SUCCESS' THEN 1 ELSE 0 END) AS freq_30d,
    SUM(CASE WHEN status='SUCCESS' AND paid_at>='2026-03-25' THEN 1 ELSE 0 END) AS freq_7d,
    SUM(CASE WHEN status='SUCCESS' THEN amount ELSE 0 END) AS value_30d,
    SUM(CASE WHEN status='FAILED' THEN 1 ELSE 0 END) AS failed_30d,
    COUNT(*) AS attempts_30d
  FROM payments
  WHERE paid_at >= '2026-03-02' AND paid_at < '2026-04-01'
  GROUP BY customer_id
), labels AS (
  SELECT DISTINCT customer_id FROM payments
  WHERE paid_at >= '2026-04-01' AND paid_at < '2026-05-01'
    AND status='SUCCESS'
), dataset AS (
  SELECT c.customer_id, '2026-04-01' AS as_of,
    f.recency_days, COALESCE(f.freq_30d,0) AS freq_30d,
    COALESCE(f.freq_7d,0) AS freq_7d, COALESCE(f.value_30d,0) AS value_30d,
    COALESCE(f.failed_30d,0) AS failed_30d,
    ROUND(1.0*f.failed_30d / NULLIF(f.attempts_30d,0),4) AS failure_rate,
    CASE WHEN y.customer_id IS NULL THEN 0 ELSE 1 END AS active_apr
  FROM customers c
  LEFT JOIN features f ON c.customer_id=f.customer_id
  LEFT JOIN labels y ON c.customer_id=y.customer_id
  WHERE c.joined_on < '2026-04-01'
)
SELECT * FROM dataset ORDER BY customer_id;

-- Validation. Expect 24, 24, 57, 15, 19, 0.
WITH features AS (
  SELECT customer_id,
    DATEDIFF('2026-04-01', MAX(CASE WHEN status='SUCCESS' THEN paid_at END)) AS recency_days,
    SUM(CASE WHEN status='SUCCESS' THEN 1 ELSE 0 END) AS freq_30d,
    SUM(CASE WHEN status='SUCCESS' AND paid_at>='2026-03-25' THEN 1 ELSE 0 END) AS freq_7d,
    SUM(CASE WHEN status='SUCCESS' THEN amount ELSE 0 END) AS value_30d,
    SUM(CASE WHEN status='FAILED' THEN 1 ELSE 0 END) AS failed_30d,
    COUNT(*) AS attempts_30d
  FROM payments
  WHERE paid_at >= '2026-03-02' AND paid_at < '2026-04-01'
  GROUP BY customer_id
), labels AS (
  SELECT DISTINCT customer_id FROM payments
  WHERE paid_at >= '2026-04-01' AND paid_at < '2026-05-01'
    AND status='SUCCESS'
), dataset AS (
  SELECT c.customer_id, '2026-04-01' AS as_of,
    f.recency_days, COALESCE(f.freq_30d,0) AS freq_30d,
    COALESCE(f.freq_7d,0) AS freq_7d, COALESCE(f.value_30d,0) AS value_30d,
    COALESCE(f.failed_30d,0) AS failed_30d,
    ROUND(1.0*f.failed_30d / NULLIF(f.attempts_30d,0),4) AS failure_rate,
    CASE WHEN y.customer_id IS NULL THEN 0 ELSE 1 END AS active_apr
  FROM customers c
  LEFT JOIN features f ON c.customer_id=f.customer_id
  LEFT JOIN labels y ON c.customer_id=y.customer_id
  WHERE c.joined_on < '2026-04-01'
)
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT customer_id) AS people,
       SUM(freq_30d) AS successes_30d, SUM(freq_7d) AS successes_7d,
       SUM(active_apr) AS positives,
       SUM(CASE WHEN freq_7d > freq_30d THEN 1 ELSE 0 END) AS bad_windows
FROM dataset;
