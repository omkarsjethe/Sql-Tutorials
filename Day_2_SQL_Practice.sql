-- Day 2 | MySQL 8+ | Data types and arithmetic expressions
-- Use SQL_60_Days_Setup.sql once if you have not loaded the course database.
-- Adjust USE only if you selected a different practice schema.
-- Run a single statement at a time. All statements are read-only.
USE sql_omkar_lab;
SELECT DATABASE() AS current_database;
DESCRIBE loans;

-- First four loan records
SELECT loan_id, customer_id, issued_on, principal, due_on, repaid_on
FROM loans
ORDER BY loan_id LIMIT 4;

-- Convert clean text to an exact decimal
SELECT CAST('25000.50' AS DECIMAL(12,2)) AS amount_inr,
       CAST('25000.50' AS DECIMAL(12,2)) * 0.02 AS fee_raw;

-- Signed calendar days. A missing repayment leaves a NULL result.
SELECT loan_id, due_on, repaid_on,
       DATEDIFF(repaid_on, due_on) AS signed_days
FROM loans ORDER BY loan_id LIMIT 4;

-- Preview check. Expected 20, 20, 16, 20.
SELECT COUNT(*) AS rows_n,
       COUNT(DISTINCT loan_id) AS unique_loans,
       COUNT(DISTINCT customer_id) AS borrowers,
       COUNT(principal) AS known_amounts
FROM loans;

-- PRACTICE | Try your own queries here before scrolling down.

-- 1    EASY     /     3 MIN
-- What data type is due_on? Explain one advantage over storing a deadline as free text. Write the MySQL command that confirms the type.


-- 2    BASIC     /     4 MIN
-- Which field measures the original loan amount? Return the first three loan IDs and their amounts. Explain why customer_id is a poor choice for arithmetic.


-- 3    MEDIUM     /     5 MIN
-- Calculate the 2% fee for the INR 25,000 loan. Show the conversion from percent to decimal and write a query returning just this loan and its fee.


-- 4    STRETCH     /     8 MIN
-- Return loan ID, principal, 2% fee and principal plus the rounded fee for the first three loans. Explain why multiplying by 0.02 alone cannot produce the total.


-- 5    HARD     /     10 MIN
-- A partner exports the postal code 00127 as an integer. What is lost? Choose a type for fixed five-character codes, explain how to handle variable lengths and say when the original code can be recovered.


-- LAB | Make a fee sheet for 20 loans at 1%, 2% and 2.5%.
-- Round each fee to two decimals, then add the fees for each scenario.
-- Compare the first three loans with your own arithmetic.
-- Check what happens when rounding to whole rupees.

-- -------------------------------------------------------------------
-- SOLUTIONS AND CHECKS | All fees are hypothetical and denominated in INR.
-- -------------------------------------------------------------------

-- Q1 | due_on is DATE
DESCRIBE loans;

-- Q2 | Principal amounts
SELECT loan_id, principal
FROM loans
ORDER BY loan_id LIMIT 3;

-- Q3 | INR 500 for loan 3
SELECT loan_id, principal, ROUND(principal * 0.02, 2) AS fee_inr
FROM loans
WHERE loan_id = 3;

-- Q4 | First three loans and totals
SELECT loan_id, principal,
       ROUND(principal * 0.02, 2) AS fee_inr,
       principal + ROUND(principal * 0.02, 2) AS total_inr
FROM loans
ORDER BY loan_id LIMIT 3;

-- Q5 | Leading zeros survive in text
SELECT '00127' AS postal_text, 127 AS numeric_value;

-- Three fee scenarios. Expected 20 rows.
SELECT loan_id, customer_id, principal,
       ROUND(principal * 0.01, 2)  AS fee_1_pct,
       ROUND(principal * 0.02, 2)  AS fee_2_pct,
       ROUND(principal * 0.025, 2) AS fee_2_5_pct
FROM loans
ORDER BY loan_id;

-- Compare INR 499.70 with INR 500.
SELECT ROUND(19988.00 * 0.025, 2) AS fee_paise_precision,
       ROUND(19988.00 * 0.025, 0) AS fee_whole_rupees;

-- Exact decimal rounding. Expected 0.42 and 0.41.
SELECT ROUND(10.25 * 0.02, 2) * 2 AS sum_of_fees,
       ROUND((10.25 + 10.25) * 0.02, 2) AS fee_on_sum;

-- Expected 20, 16, 1250000, 12500, 25000, 31250.
SELECT COUNT(*) AS loans_n, COUNT(DISTINCT customer_id) AS people,
       SUM(principal) AS principal_inr,
       SUM(ROUND(principal * 0.01, 2))  AS fees_1_pct,
       SUM(ROUND(principal * 0.02, 2))  AS fees_2_pct,
       SUM(ROUND(principal * 0.025, 2)) AS fees_2_5_pct
FROM loans;

-- Extra check. Recover the 2% fee rate. NULLIF guards a zero denominator.
SELECT loan_id, ROUND(100.0 * ROUND(principal * 0.02, 2)
       / NULLIF(principal, 0), 2) AS implied_pct
FROM loans ORDER BY loan_id LIMIT 3;
