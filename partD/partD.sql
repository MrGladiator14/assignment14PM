-- Run and test all 3 interview questions
USE my_workspace;

-- Question 1: Customer Churn Analysis (MySQL version)
SELECT '=== QUESTION 1: CUSTOMER CHURN ANALYSIS ===' as test_name;

WITH monthly_metrics AS (
    SELECT 
        DATE_FORMAT(subscription_date, '%Y-%m-01') as subscription_month,
        COUNT(*) as total_subscriptions,
        SUM(CASE WHEN cancellation_date IS NOT NULL 
                AND DATEDIFF(cancellation_date, subscription_date) <= 30 
                THEN 1 ELSE 0 END) as early_cancellations
    FROM subscriptions
    GROUP BY DATE_FORMAT(subscription_date, '%Y-%m-01')
),
churn_ranking AS (
    SELECT 
        subscription_month,
        total_subscriptions,
        early_cancellations,
        (early_cancellations / total_subscriptions) * 100 as churn_rate,
        RANK() OVER (ORDER BY (early_cancellations / total_subscriptions) DESC) as churn_rank
    FROM monthly_metrics
)
SELECT 
    subscription_month,
    total_subscriptions,
    early_cancellations,
    ROUND(churn_rate, 2) as churn_percentage
FROM churn_ranking
WHERE churn_rank = 1;

-- Test common mistake for Question 1
SELECT '--- Common Mistake Test (Q1) ---' as test_name;
SELECT 
    DATE_FORMAT(subscription_date, '%Y-%m-01') as month,
    COUNT(*) as total,
    SUM(CASE WHEN cancellation_date IS NOT NULL 
            AND DATEDIFF(cancellation_date, subscription_date) <= 30 
            THEN 1 ELSE 0 END) as early_cancel
FROM subscriptions
GROUP BY DATE_FORMAT(subscription_date, '%Y-%m-01');

-- Question 2: Employee Performance Ranking
SELECT '=== QUESTION 2: EMPLOYEE PERFORMANCE RANKING ===' as test_name;

WITH employee_sales AS (
    SELECT 
        e.employee_id,
        e.name,
        e.department_id,
        COALESCE(SUM(s.amount), 0) as total_sales,
        COUNT(s.amount) as sale_count
    FROM employees e
    LEFT JOIN sales s ON e.employee_id = s.employee_id
    GROUP BY e.employee_id, e.name, e.department_id
),
department_stats AS (
    SELECT 
        department_id,
        AVG(total_sales) as dept_avg_sales,
        STDDEV_SAMP(total_sales) as dept_std_sales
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
        CASE WHEN ds.dept_std_sales = 0 THEN 0
             ELSE (es.total_sales - ds.dept_avg_sales) / ds.dept_std_sales END as performance_zscore,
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

-- Test common mistake for Question 2 (ROW_NUMBER vs RANK)
SELECT '--- Common Mistake Test (Q2) - ROW_NUMBER vs RANK ---' as test_name;
WITH employee_sales AS (
    SELECT 
        e.employee_id,
        e.name,
        e.department_id,
        COALESCE(SUM(s.amount), 0) as total_sales
    FROM employees e
    LEFT JOIN sales s ON e.employee_id = s.employee_id
    GROUP BY e.employee_id, e.name, e.department_id
),
ranked_row_number AS (
    SELECT 
        employee_id,
        name,
        department_id,
        total_sales,
        ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY total_sales DESC) as rn_rank
    FROM employee_sales
),
ranked_rank AS (
    SELECT 
        employee_id,
        name,
        department_id,
        total_sales,
        RANK() OVER (PARTITION BY department_id ORDER BY total_sales DESC) as r_rank
    FROM employee_sales
)
SELECT 'ROW_NUMBER results:' as method, employee_id, name, department_id, total_sales, rn_rank as rank_value
FROM ranked_row_number WHERE department_id = 1
UNION ALL
SELECT 'RANK results:', employee_id, name, department_id, total_sales, r_rank
FROM ranked_rank WHERE department_id = 1;

-- Question 3: Stock Price Analysis (MySQL version)
SELECT '=== QUESTION 3: STOCK PRICE ANALYSIS ===' as test_name;

WITH recursive date_series AS (
    SELECT MIN(price_date) as price_date, MAX(price_date) as max_date
    FROM stock_prices
    UNION ALL
    SELECT DATE_ADD(price_date, INTERVAL 1 DAY), max_date
    FROM date_series
    WHERE price_date < max_date
),
complete_data AS (
    SELECT 
        ds.price_date,
        sp.symbol,
        sp_main.closing_price
    FROM (SELECT DISTINCT price_date FROM date_series) ds
    CROSS JOIN (SELECT DISTINCT symbol FROM stock_prices) sp
    LEFT JOIN stock_prices sp_main ON ds.price_date = sp_main.price_date 
        AND sp.symbol = sp_main.symbol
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
        STDDEV_SAMP(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) as stddev_30_day
    FROM complete_data
)
SELECT 
    symbol,
    price_date,
    closing_price,
    ROUND(ma_7_day, 2) as moving_avg_7_day,
    ROUND(ma_30_day, 2) as moving_avg_30_day,
    price_status
FROM (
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
) filtered_data
WHERE price_status != 'NORMAL'
ORDER BY symbol, price_date;

-- Test common mistake for Question 3 (RANGE vs ROWS)
SELECT '--- Common Mistake Test (Q3) - RANGE vs ROWS ---' as test_name;
WITH test_data AS (
    SELECT 
        symbol,
        price_date,
        closing_price,
        AVG(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) as ma_rows,
        AVG(closing_price) OVER (
            PARTITION BY symbol 
            ORDER BY price_date 
            RANGE BETWEEN INTERVAL 2 DAY PRECEDING AND CURRENT ROW
        ) as ma_range
    FROM stock_prices
    WHERE symbol = 'AAPL' AND price_date <= '2024-01-05'
)
SELECT 
    price_date,
    closing_price,
    ROUND(ma_rows, 2) as moving_avg_rows,
    ROUND(ma_range, 2) as moving_avg_range
FROM test_data
ORDER BY price_date;
