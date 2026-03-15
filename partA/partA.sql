use my_workspace;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department_id INT,
    salary DECIMAL(10,2) NOT NULL,
    hire_date DATE,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    registration_date DATE
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE NOT NULL,
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO departments VALUES 
(1, 'Sales', 'New York'),
(2, 'Engineering', 'San Francisco'),
(3, 'Marketing', 'Chicago'),
(4, 'Finance', 'Boston'),
(5, 'HR', 'Seattle');

INSERT INTO employees VALUES 
(1, 'John Smith', 1, 75000.00, '2022-01-15'),
(2, 'Jane Doe', 1, 82000.00, '2021-06-20'),
(3, 'Mike Johnson', 2, 95000.00, '2020-03-10'),
(4, 'Sarah Wilson', 2, 88000.00, '2021-11-05'),
(5, 'Tom Brown', 2, 105000.00, '2019-07-22'),
(6, 'Emily Davis', 3, 68000.00, '2022-02-14'),
(7, 'Chris Lee', 3, 72000.00, '2021-09-01'),
(8, 'Lisa Anderson', 4, 85000.00, '2020-12-15'),
(9, 'David Miller', 4, 92000.00, '2019-04-08'),
(10, 'Amy Taylor', 5, 65000.00, '2022-05-20'),
(11, 'Robert White', 5, 70000.00, '2021-08-12');

INSERT INTO customers VALUES 
(1, 'Alice Johnson', 'New York', 'alice@email.com', '2022-01-01'),
(2, 'Bob Smith', 'New York', 'bob@email.com', '2022-01-15'),
(3, 'Charlie Brown', 'Los Angeles', 'charlie@email.com', '2022-02-01'),
(4, 'Diana Prince', 'Los Angeles', 'diana@email.com', '2022-02-15'),
(5, 'Edward Norton', 'Chicago', 'edward@email.com', '2022-03-01'),
(6, 'Fiona Green', 'Chicago', 'fiona@email.com', '2022-03-15'),
(7, 'George Hill', 'Houston', 'george@email.com', '2022-04-01'),
(8, 'Helen Troy', 'Houston', 'helen@email.com', '2022-04-15'),
(9, 'Ivan Drago', 'Phoenix', 'ivan@email.com', '2022-05-01'),
(10, 'Julia Roberts', 'Phoenix', 'julia@email.com', '2022-05-15');

INSERT INTO categories VALUES 
(1, 'Electronics'),
(2, 'Clothing'),
(3, 'Books'),
(4, 'Home & Garden'),
(5, 'Sports');

INSERT INTO products VALUES 
(1, 'Laptop', 1, 999.99),
(2, 'Smartphone', 1, 699.99),
(3, 'T-Shirt', 2, 29.99),
(4, 'Jeans', 2, 79.99),
(5, 'Programming Book', 3, 49.99),
(6, 'Novel', 3, 19.99),
(7, 'Garden Tools', 4, 89.99),
(8, 'Kitchen Set', 4, 149.99),
(9, 'Tennis Racket', 5, 199.99),
(10, 'Yoga Mat', 5, 29.99);

INSERT INTO orders VALUES 
(1, 1, '2023-01-05', 'Completed'),
(2, 2, '2023-01-12', 'Completed'),
(3, 3, '2023-01-18', 'Completed'),
(4, 4, '2023-01-25', 'Completed'),
(5, 5, '2023-02-02', 'Completed'),
(6, 6, '2023-02-10', 'Completed'),
(7, 7, '2023-02-15', 'Completed'),
(8, 8, '2023-02-20', 'Completed'),
(9, 9, '2023-03-05', 'Completed'),
(10, 10, '2023-03-12', 'Completed'),
(11, 1, '2023-03-18', 'Completed'),
(12, 2, '2023-03-25', 'Completed'),
(13, 3, '2023-04-02', 'Completed'),
(14, 4, '2023-04-10', 'Completed'),
(15, 5, '2023-04-15', 'Completed');

INSERT INTO order_items VALUES 
(1, 1, 1, 1, 999.99),
(2, 1, 3, 2, 29.99),
(3, 2, 2, 1, 699.99),
(4, 2, 4, 1, 79.99),
(5, 3, 1, 1, 999.99),
(6, 3, 5, 3, 49.99),
(7, 4, 2, 2, 699.99),
(8, 4, 6, 2, 19.99),
(9, 5, 3, 3, 29.99),
(10, 5, 7, 1, 89.99),
(11, 6, 4, 2, 79.99),
(12, 6, 8, 1, 149.99),
(13, 7, 1, 1, 999.99),
(14, 7, 9, 1, 199.99),
(15, 8, 2, 1, 699.99),
(16, 8, 10, 2, 29.99),
(17, 9, 3, 4, 29.99),
(18, 9, 5, 2, 49.99),
(19, 10, 4, 1, 79.99),
(20, 10, 6, 3, 19.99),
(21, 11, 1, 2, 999.99),
(22, 11, 7, 1, 89.99),
(23, 12, 2, 1, 699.99),
(24, 12, 8, 2, 149.99),
(25, 13, 3, 2, 29.99),
(26, 13, 9, 1, 199.99),
(27, 14, 4, 3, 79.99),
(28, 14, 10, 1, 29.99),
(29, 15, 1, 1, 999.99),
(30, 15, 5, 2, 49.99);


-- 1. Running total: cumulative revenue per product category ordered by date
SELECT 
    c.category_name,
    o.order_date,
    SUM(oi.quantity * oi.unit_price) as daily_revenue,
    SUM(SUM(oi.quantity * oi.unit_price)) OVER (
        PARTITION BY c.category_name 
        ORDER BY o.order_date 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) as cumulative_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name, o.order_date
ORDER BY c.category_name, o.order_date;

-- 2. Top-N: top-3 customers by revenue per city using ROW_NUMBER()
WITH customer_revenue AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.city,
        SUM(oi.quantity * oi.unit_price) as total_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.customer_name, c.city
),
ranked_customers AS (
    SELECT 
        customer_id,
        customer_name,
        city,
        total_revenue,
        ROW_NUMBER() OVER (PARTITION BY city ORDER BY total_revenue DESC) as revenue_rank
    FROM customer_revenue
)
SELECT 
    customer_name,
    city,
    total_revenue,
    revenue_rank
FROM ranked_customers
WHERE revenue_rank <= 3
ORDER BY city, revenue_rank;

-- 3. MoM growth: month-over-month revenue change % using LAG, flag < -5% change
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m-01') as month,
        SUM(oi.quantity * oi.unit_price) as monthly_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
    ORDER BY month
),
mom_growth AS (
    SELECT 
        month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY month) as prev_month_revenue,
        CASE 
            WHEN LAG(monthly_revenue) OVER (ORDER BY month) IS NULL THEN NULL
            ELSE ROUND(((monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month)) / 
                       LAG(monthly_revenue) OVER (ORDER BY month)) * 100, 2)
        END as mom_growth_percent
    FROM monthly_revenue
)
SELECT 
    DATE_FORMAT(month, '%Y-%m') as month,
    monthly_revenue,
    prev_month_revenue,
    mom_growth_percent,
    CASE 
        WHEN mom_growth_percent < -5 THEN '⚠️ DECLINE > 5%'
        WHEN mom_growth_percent >= -5 THEN '✅ OK'
        ELSE 'N/A'
    END as growth_flag
FROM mom_growth
ORDER BY month;

-- 4. Multi-CTE: identify departments where all employees earn above the company average
-- ============================================
WITH company_avg_salary AS (
    SELECT AVG(salary) as avg_salary
    FROM employees
),
department_averages AS (
    SELECT 
        d.department_id,
        d.department_name,
        AVG(e.salary) as dept_avg_salary,
        MIN(e.salary) as min_dept_salary
    FROM departments d
    JOIN employees e ON d.department_id = e.department_id
    GROUP BY d.department_id, d.department_name
),
above_avg_departments AS (
    SELECT 
        da.department_id,
        da.department_name,
        da.dept_avg_salary,
        da.min_dept_salary,
        cas.avg_salary
    FROM department_averages da
    CROSS JOIN company_avg_salary cas
    WHERE da.min_dept_salary > cas.avg_salary
)
SELECT 
    department_name,
    dept_avg_salary,
    min_dept_salary,
    avg_salary as company_avg_salary,
    ROUND((min_dept_salary - avg_salary) / avg_salary * 100, 2) as min_above_avg_percent
FROM above_avg_departments
ORDER BY department_name;

-- 5. Correlated subquery: find the 2nd highest salary per department WITHOUT window functions
SELECT 
    d.department_name,
    e.employee_name,
    e.salary as second_highest_salary
FROM departments d
JOIN employees e ON d.department_id = e.department_id
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM employees e2
    WHERE e2.department_id = d.department_id
    AND e2.salary < (
        SELECT MAX(e3.salary)
        FROM employees e3
        WHERE e3.department_id = d.department_id
    )
)
ORDER BY d.department_name, e.salary DESC;

-- Alternative approach using NOT IN for the same result
SELECT 
    d.department_name,
    e.employee_name,
    e.salary as second_highest_salary
FROM departments d
JOIN employees e ON d.department_id = e.department_id
WHERE e.salary NOT IN (
    SELECT MAX(e2.salary)
    FROM employees e2
    WHERE e2.department_id = d.department_id
)
AND e.salary = (
    SELECT MAX(e2.salary)
    FROM employees e2
    WHERE e2.department_id = d.department_id
    AND e2.salary NOT IN (
        SELECT MAX(e3.salary)
        FROM employees e3
        WHERE e3.department_id = d.department_id
    )
)
ORDER BY d.department_name, e.salary DESC;
