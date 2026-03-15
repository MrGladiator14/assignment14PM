use my_workspace;

-- Number series from 1 to 100 using recursive CTE
WITH RECURSIVE numbers AS (
    SELECT 1 AS number
    
    UNION ALL
    
    SELECT number + 1
    FROM numbers
    WHERE number < 100
)
SELECT number 
FROM numbers
ORDER BY number;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders CASCADE;
CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    revenue DECIMAL(10,2) NOT NULL
);


INSERT INTO orders (order_id, order_date, revenue) VALUES
(1, '2024-01-01', 150.00),
(2, '2024-01-01', 200.50),
(3, '2024-01-03', 300.00),
(4, '2024-01-05', 175.25),
(5, '2024-01-05', 225.75),
(6, '2024-01-08', 400.00),
(7, '2024-01-10', 125.50);

-- Query to fill missing dates with revenue = 0
SET SESSION cte_max_recursion_depth = 5000;

WITH RECURSIVE 
range_bounds AS (
    SELECT MIN(order_date) as start_date, MAX(order_date) as end_date FROM orders
),
date_series AS (
    SELECT start_date AS date_value FROM range_bounds
    UNION ALL
    SELECT DATE_ADD(ds.date_value, INTERVAL 1 DAY)
    FROM date_series ds, range_bounds rb
    WHERE ds.date_value < rb.end_date
),
daily_revenue AS (
    SELECT order_date, SUM(revenue) as total_revenue
    FROM orders
    GROUP BY order_date
)
SELECT 
    ds.date_value, 
    COALESCE(dr.total_revenue, 0) as revenue
FROM date_series ds
LEFT JOIN daily_revenue dr ON ds.date_value = dr.order_date;
