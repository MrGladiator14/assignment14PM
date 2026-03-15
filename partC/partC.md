# SQL Questions & Answers

## Q1 — RANK() vs DENSE_RANK()

**Difference:**

- RANK() leaves gaps when there are ties (1, 2, 2, 4)
- DENSE_RANK() doesn't leave gaps (1, 2, 2, 3)

When you need consecutive numbering for calculations like pagination, tier assignments, or when gaps would break business logic (e.g., "top 3 customers" should return exactly 3 rows even with ties).

## Q2 — Consecutive Months Query

```sql
WITH monthly_purchases AS (
    SELECT 
        user_id,
        DATE_TRUNC('month', transaction_date) as month,
        COUNT(*) as purchase_count
    FROM transactions
    WHERE amount > 0
    GROUP BY user_id, DATE_TRUNC('month', transaction_date)
),
consecutive_check AS (
    SELECT 
        user_id,
        month,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY month) as rn,
        DATE_TRUNC('month', month) - INTERVAL '1 month' * ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY month) as grp
    FROM monthly_purchases
)
SELECT DISTINCT user_id
FROM consecutive_check
GROUP BY user_id, grp
HAVING COUNT(*) >= 3;
```

## Q3 — Optimized with Window Function

```sql
SELECT DISTINCT name, salary
FROM (
    SELECT 
        name, 
        salary,
        AVG(salary) OVER (PARTITION BY department) as dept_avg
    FROM employees
) e
WHERE salary > dept_avg;
```
