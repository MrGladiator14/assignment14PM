# Senior Data Engineer SQL Interview Questions

## Question 1: Customer Churn Analysis with Window Functions

**Problem:** 
Given a table `subscriptions` with columns: `customer_id`, `subscription_date`, `cancellation_date` (NULL if active), write a query to find customers who cancelled within 30 days of their subscription start and identify the month with the highest churn rate.

**Expected Answer:**
```sql
WITH monthly_metrics AS (
    SELECT 
        DATE_TRUNC('month', subscription_date) as subscription_month,
        COUNT(*) as total_subscriptions,
        SUM(CASE WHEN cancellation_date IS NOT NULL 
                AND cancellation_date <= subscription_date + INTERVAL '30 days' 
                THEN 1 ELSE 0 END) as early_cancellations
    FROM subscriptions
    GROUP BY DATE_TRUNC('month', subscription_date)
),
churn_ranking AS (
    SELECT 
        subscription_month,
        total_subscriptions,
        early_cancellations,
        (early_cancellations::decimal / total_subscriptions) * 100 as churn_rate,
        RANK() OVER (ORDER BY (early_cancellations::decimal / total_subscriptions) DESC) as churn_rank
    FROM monthly_metrics
)
SELECT 
    subscription_month,
    total_subscriptions,
    early_cancellations,
    ROUND(churn_rate, 2) as churn_percentage
FROM churn_ranking
WHERE churn_rank = 1;
```

**Common Mistake:** 
Using `WHERE cancellation_date <= subscription_date + 30` instead of proper interval syntax, or forgetting to handle NULL cancellation dates properly, which can lead to incorrect churn calculations.

---

## Question 2: Employee Performance Ranking with CTEs and Window Functions

**Problem:**
Given tables `employees` (employee_id, name, department_id) and `sales` (employee_id, sale_date, amount), write a query to find the top 3 performers in each department based on total sales, and show their performance relative to the department average.

**Expected Answer:**
```sql
WITH employee_sales AS (
    SELECT 
        e.employee_id,
        e.name,
        e.department_id,
        SUM(s.amount) as total_sales,
        COUNT(s.amount) as sale_count
    FROM employees e
    LEFT JOIN sales s ON e.employee_id = s.employee_id
    GROUP BY e.employee_id, e.name, e.department_id
),
department_stats AS (
    SELECT 
        department_id,
        AVG(total_sales) as dept_avg_sales,
        STDDEV(total_sales) as dept_std_sales
    FROM employee_sales
    WHERE total_sales > 0
    GROUP BY department_id
),
ranked_employees AS (
    SELECT 
        es.employee_id,
        es.name,
        es.department_id,
        es.total_sales,
        ds.dept_avg_sales,
        (es.total_sales - ds.dept_avg_sales) / NULLIF(ds.dept_std_sales, 0) as performance_zscore,
        RANK() OVER (PARTITION BY es.department_id ORDER BY es.total_sales DESC) as dept_rank
    FROM employee_sales es
    JOIN department_stats ds ON es.department_id = ds.department_id
)
SELECT 
    employee_id,
    name,
    department_id,
    total_sales,
    ROUND(dept_avg_sales, 2) as department_average,
    ROUND(performance_zscore, 2) as performance_score
FROM ranked_employees
WHERE dept_rank <= 3
ORDER BY department_id, dept_rank;
```

**Common Mistake:**
Using `ROW_NUMBER()` instead of `RANK()` which can miss tied performers, or not handling NULLIF for division by zero in z-score calculation, causing errors when all employees in a department have identical sales.

---

## Question 3: Time Series Analysis with Gaps and Moving Averages

**Problem:**
Given a table `stock_prices` with columns: `symbol`, `price_date`, `closing_price`, write a query to calculate 7-day moving averages for each stock and identify days where the price was more than 2 standard deviations above the 30-day moving average. Fill in missing dates with NULL prices.

**Expected Answer:**
```sql
WITH date_series AS (
    SELECT generate_series(
        (SELECT MIN(price_date) FROM stock_prices),
        (SELECT MAX(price_date) FROM stock_prices),
        '1 day'::interval
    )::date as price_date
),
complete_data AS (
    SELECT 
        ds.price_date,
        sp.symbol,
        sp.closing_price
    FROM date_series ds
    CROSS JOIN (SELECT DISTINCT symbol FROM stock_prices) sp
    LEFT JOIN stock_prices sp_complete ON ds.price_date = sp_complete.price_date 
        AND sp.symbol = sp_complete.symbol
),
moving_averages AS (
    SELECT 
        symbol,
        price_date,
        closing_price,
        AVG(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) as ma_7_day,
        AVG(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) as ma_30_day,
        STDDEV(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) as stddev_30_day
    FROM complete_data
),
anomaly_detection AS (
    SELECT 
        symbol,
        price_date,
        closing_price,
        ma_7_day,
        ma_30_day,
        stddev_30_day,
        CASE 
            WHEN closing_price > ma_30_day + (2 * stddev_30_day) 
            THEN 'PRICE_SPIKE'
            WHEN closing_price < ma_30_day - (2 * stddev_30_day) 
            THEN 'PRICE_DROP'
            ELSE 'NORMAL'
        END as price_status
    FROM moving_averages
    WHERE closing_price IS NOT NULL
)
SELECT 
    symbol,
    price_date,
    closing_price,
    ROUND(ma_7_day, 2) as moving_avg_7_day,
    ROUND(ma_30_day, 2) as moving_avg_30_day,
    price_status
FROM anomaly_detection
WHERE price_status != 'NORMAL'
ORDER BY symbol, price_date;
```

**Common Mistake:**
Not handling the date gaps properly, which leads to incorrect moving averages. Another common error is using `RANGE` instead of `ROWS` in the window frame, which can produce incorrect results when there are missing dates in the data.
