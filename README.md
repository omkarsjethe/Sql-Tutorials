# 60 Days of SQL for AI and Data Science

**Omkar Jethe** · MySQL 8+ · 120 hours · 300 graded problems · 60 practical labs

Six payment attempts appear in a transaction log. Four succeed. How many customers actually paid?

That question starts my 60-day SQL roadmap. By Day 60, I’ll use the same payment history to build a dataset for predicting which customers will pay next month. The challenge throughout is deciding what each row represents, which records belong in the analysis and how to check the answer.

[Start with Day 1](./Day_1_SQL_for_AI_and_Data_Science.pdf) · [Open the workbook](./SQL_for_AI_60_Day_Workbook.pdf) · [Track all 60 days](#daily-roadmap) · [Explore the final project](#final-project)

## How I study

I spend two hours each day on one concept, five problems and a practical lab.

| Time | Activity | What I produce |
| --- | --- | --- |
| 30 minutes | Theory | A short explanation and a prediction of the query output |
| 30 minutes | Five problems | Answers progressing from easy to hard |
| 60 minutes | Practical SQL | A saved query, a result check and a business conclusion |

I give the five problems 3, 4, 5, 8 and 10 minutes respectively. If a query fails, I reduce it to a few rows and trace what happens by hand. I mark a day complete when I can explain the result and reproduce it without copying the solution.

## Run the labs

1. Connect to a MySQL 8+ server using MySQL Workbench or another SQL editor.
2. Run the [database setup script](./SQL_60_Days_Setup.sql) once. It creates `sql_omkar_lab` and loads eight practice tables. If you already have an empty practice schema, follow the opening comments in the script.
3. Open the [Day 1 practice file](./Day_1_SQL_Practice.sql). Run the database selection statement, then execute one query at a time.
4. For subsequent lessons, find the matching day in the [SQL examples](./SQL_60_Days_Examples.sql). Use the [workbook](./SQL_for_AI_60_Day_Workbook.pdf) for exercises, labs and answer keys.

The database contains 834 synthetic records. Payment timestamps use Indian local time, and monetary values are in Indian rupees.

| Tables | Business question |
| --- | --- |
| `customers`, `payments` | How many customers paid successfully, and how often? |
| `loans` | Which loans were overdue on a particular reporting date? |
| `orders`, `shipments` | Which placed orders have no shipment record? |
| `visits` | How do missing wait times affect clinic comparisons? |
| `events` | Which users returned seven days after their first visit? |
| `scores` | How many confirmed incidents would a review team catch? |

## First query

Try predicting the output before running this check on payment IDs 1 through 6.

```sql
USE sql_omkar_lab;

SELECT
    COUNT(*) AS successful_attempts,
    COUNT(DISTINCT customer_id) AS paying_customers,
    SUM(amount) AS successful_value_inr
FROM payments
WHERE payment_id BETWEEN 1 AND 6
  AND status = 'SUCCESS';
```

| Successful attempts | Paying customers | Successful value |
| ---: | ---: | ---: |
| 4 | 3 | ₹17,700 |

Asha paid twice, so four successful payments came from three people. Two payments also share the same ₹5,000 amount. Removing repeated amounts would understate transaction value by ₹5,000. The right place to use `DISTINCT` depends on the question.

## Daily roadmap

Each checkbox represents one study session. Edit the Markdown from `[ ]` to `[x]` as you finish each day.

### Days 01–10 · Query foundations

- [ ] **Day 01** — Identify rows, columns and primary keys in a payment log.
- [ ] **Day 02** — Choose data types and calculate a sample loan fee.
- [ ] **Day 03** — Combine `WHERE`, `AND`, `OR` and `IN` to filter transactions.
- [ ] **Day 04** — Sort orders and resolve ties with a unique identifier.
- [ ] **Day 05** — Compare distinct patients, visits and patient-clinic pairs.
- [ ] **Day 06** — Separate unknown waiting times from recorded zeroes.
- [ ] **Day 07** — Clean customer names using `TRIM`, `UPPER` and `LIKE`.
- [ ] **Day 08** — Filter timestamps without losing the final day of a month.
- [ ] **Day 09** — Classify shipments as open, late or on time using `CASE`.
- [ ] **Day 10** — Build a review queue for high-value UPI payments.

### Days 11–20 · Business metrics

- [ ] **Day 11** — Compare row counts, observed values and distinct customers.
- [ ] **Day 12** — Calculate order totals, averages and weighted means.
- [ ] **Day 13** — Group payment attempts by channel and status.
- [ ] **Day 14** — Filter individual rows with `WHERE` and groups with `HAVING`.
- [ ] **Day 15** — Count successful, failed and pending attempts using conditional aggregation.
- [ ] **Day 16** — Calculate delivery rates and distinguish percentages from percentage points.
- [ ] **Day 17** — Track monthly payment volume and active customers.
- [ ] **Day 18** — Investigate variation and unusually long clinic waits.
- [ ] **Day 19** — Trace the logical order of a grouped query.
- [ ] **Day 20** — Build a channel scorecard and reconcile its totals.

### Days 21–30 · Relational analysis

- [ ] **Day 21** — Map primary keys and relationships across eight tables.
- [ ] **Day 22** — Use `INNER JOIN` to calculate retail sales by city.
- [ ] **Day 23** — Preserve inactive customers with `LEFT JOIN`.
- [ ] **Day 24** — Find placed orders without shipments using an anti-join.
- [ ] **Day 25** — Diagnose inflated totals when joining payments and loans.
- [ ] **Day 26** — Compare clinic waits against a benchmark using a scalar subquery.
- [ ] **Day 27** — Aggregate each source separately using common table expressions.
- [ ] **Day 28** — Identify borrowers with open loans using `EXISTS`.
- [ ] **Day 29** — Combine app and payment histories with `UNION ALL`.
- [ ] **Day 30** — Deliver a customer summary with independent reconciliation checks.

### Days 31–40 · Windows and time

- [ ] **Day 31** — Calculate category shares while retaining individual order details.
- [ ] **Day 32** — Find each customer’s latest attempt with `ROW_NUMBER`.
- [ ] **Day 33** — Compare `RANK` and `DENSE_RANK` when prices tie.
- [ ] **Day 34** — Explore consecutive payments using `LAG` and `LEAD`.
- [ ] **Day 35** — Calculate running payment totals with explicit window frames.
- [ ] **Day 36** — Compare three-day and seven-day moving averages.
- [ ] **Day 37** — Generate a complete calendar using a recursive CTE.
- [ ] **Day 38** — Calculate median waiting times for each clinic.
- [ ] **Day 39** — Measure exact day-seven retention by customer cohort.
- [ ] **Day 40** — Build an ordered funnel from app opens to purchases.

### Days 41–50 · Machine learning datasets

- [ ] **Day 41** — Test uniqueness, missing values, valid ranges and relationships.
- [ ] **Day 42** — Remove repeated imports while preserving legitimate transactions.
- [ ] **Day 43** — Create missingness indicators and learn imputation values from training rows.
- [ ] **Day 44** — Set prediction cutoffs and identify future information leakage.
- [ ] **Day 45** — Engineer recency, frequency and monetary value features.
- [ ] **Day 46** — Encode categories and standardize income using training statistics.
- [ ] **Day 47** — Define a binary target for future payment activity.
- [ ] **Day 48** — Design chronological training, validation and test periods.
- [ ] **Day 49** — Compare reusable views with stored historical snapshots.
- [ ] **Day 50** — Assemble and validate a customer-level training dataset.

### Days 51–60 · Model evaluation and projects

- [ ] **Day 51** — Build a confusion matrix from incident scores.
- [ ] **Day 52** — Calculate precision, recall and F1 in SQL.
- [ ] **Day 53** — Compare classification thresholds against review capacity and error costs.
- [ ] **Day 54** — Compare predicted probabilities with observed incident rates.
- [ ] **Day 55** — Evaluate clinic wait predictions using MAE and RMSE.
- [ ] **Day 56** — Monitor changes in channel mix and transaction amounts.
- [ ] **Day 57** — Inspect query plans with `EXPLAIN` and evaluate a composite index.
- [ ] **Day 58** — Reconstruct historical loan delinquency at two reporting dates.
- [ ] **Day 59** — Audit retail fulfilment and quantify delivery backlogs.
- [ ] **Day 60** — Build a reproducible dataset for predicting customer activity.

## Three questions worth investigating

### Which payment success rate should a dashboard show?

In the opening example, four of six attempts succeeded, one failed and one remains pending. A customer experience dashboard might show 66.67% because it includes every attempt. A team investigating resolved payments might report 80% because only five attempts have a final outcome. I would display both counts alongside the rate and label the denominator explicitly.

### Why did the loan total double?

Suppose a borrower has two payments and three loans. Joining the tables directly on customer ID produces six combinations. Each loan appears twice, so summing principal doubles the amount borrowed. On Day 25, I reproduce this error. On Day 27, I summarize each table by customer before joining and compare both totals with the original records.

### How many alerts can the team review?

A threshold of 0.50 flags nine cases in the sample incident data. Four are confirmed incidents. Raising the threshold to 0.70 reduces the queue to five cases and catches three incidents. If the team can review only six cases, the higher threshold fits its capacity but misses an additional incident. The exercise makes that tradeoff visible before anyone recommends a threshold.

## Final project

**Can payment history help predict whether a customer will pay successfully in April 2026?**

At midnight on April 1, create one row for every eligible customer. Use March 2 through March 31 to calculate payment frequency, successful value, recency and failure rate. Add a shorter seven-day count covering March 25 through March 31.

For each feature, I record when the underlying information became available. A payment initiated in March but confirmed only in April could otherwise leak its final status into the earlier prediction.

A customer receives a positive label if at least one payment succeeds during April. Keep April transactions out of the predictors. Customers with no recent successes receive zero frequency and value, while their recency remains unknown.

| Validation check | Expected result |
| --- | ---: |
| Unique customer rows | 24 |
| Successful payments in the previous 30 days | 57 |
| Successful payments in the previous 7 days | 15 |
| Customers active in April | 19 |
| Customers whose seven-day count exceeds their 30-day count | 0 |

The final submission includes SQL, a data dictionary, validation results and a short explanation of possible leakage. The sample is small enough to inspect manually. It cannot establish how well a model would perform on real customers.
