-- ============================================================
-- EASY QUESTIONS (points: 10, time: 120s)
-- ============================================================

-- Easy 1: Filtering
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Find Active Employees',
  'The `employees` table contains employee records. Write a query to return the **name** and **salary** of all employees whose status is `''active''`.',
  'Easy', 'Filtering', 10, 120,
  $schema$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL, status TEXT);
INSERT INTO employees VALUES (1, 'Alice', 75000, 'active');
INSERT INTO employees VALUES (2, 'Bob', 60000, 'inactive');
INSERT INTO employees VALUES (3, 'Charlie', 80000, 'active');
INSERT INTO employees VALUES (4, 'Diana', 55000, 'inactive');
INSERT INTO employees VALUES (5, 'Eve', 90000, 'active');$schema$,
  '[{"name":"Alice","salary":75000},{"name":"Charlie","salary":80000},{"name":"Eve","salary":90000}]',
  $sol$SELECT name, salary FROM employees WHERE status = 'active';$sol$,
  false
);

-- Easy 2: Aggregations
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Count Products by Category',
  'The `products` table holds product listings. Write a query to return each **category** and the **count** of products in it. Name the count column `product_count`.',
  'Easy', 'Aggregations', 10, 120,
  $schema$CREATE TABLE products (id INTEGER, name TEXT, category TEXT, price REAL);
INSERT INTO products VALUES (1, 'Laptop', 'Electronics', 999.99);
INSERT INTO products VALUES (2, 'Phone', 'Electronics', 699.99);
INSERT INTO products VALUES (3, 'Desk', 'Furniture', 299.99);
INSERT INTO products VALUES (4, 'Chair', 'Furniture', 199.99);
INSERT INTO products VALUES (5, 'Tablet', 'Electronics', 499.99);
INSERT INTO products VALUES (6, 'Lamp', 'Furniture', 49.99);$schema$,
  '[{"category":"Electronics","product_count":3},{"category":"Furniture","product_count":3}]',
  $sol$SELECT category, COUNT(*) AS product_count FROM products GROUP BY category;$sol$,
  false
);

-- Easy 3: Filtering
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'High Value Orders',
  'The `orders` table stores customer orders. Return the **order_id** and **amount** for all orders where the amount is greater than **500**.',
  'Easy', 'Filtering', 10, 120,
  $schema$CREATE TABLE orders (order_id INTEGER, customer TEXT, amount REAL, order_date TEXT);
INSERT INTO orders VALUES (101, 'Alice', 250.00, '2024-01-10');
INSERT INTO orders VALUES (102, 'Bob', 750.00, '2024-01-11');
INSERT INTO orders VALUES (103, 'Charlie', 1200.00, '2024-01-12');
INSERT INTO orders VALUES (104, 'Diana', 450.00, '2024-01-13');
INSERT INTO orders VALUES (105, 'Eve', 890.00, '2024-01-14');$schema$,
  '[{"order_id":102,"amount":750},{"order_id":103,"amount":1200},{"order_id":105,"amount":890}]',
  $sol$SELECT order_id, amount FROM orders WHERE amount > 500;$sol$,
  false
);

-- Easy 4: Grouping
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Average Salary by Department',
  'The `staff` table contains employee records with departments. Write a query returning each **department** and the **avg_salary** (rounded to 2 decimal places).',
  'Easy', 'Grouping', 10, 120,
  $schema$CREATE TABLE staff (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO staff VALUES (1, 'Alice', 'Engineering', 90000);
INSERT INTO staff VALUES (2, 'Bob', 'Engineering', 85000);
INSERT INTO staff VALUES (3, 'Charlie', 'Marketing', 60000);
INSERT INTO staff VALUES (4, 'Diana', 'Marketing', 65000);
INSERT INTO staff VALUES (5, 'Eve', 'Engineering', 95000);
INSERT INTO staff VALUES (6, 'Frank', 'Marketing', 70000);$schema$,
  '[{"department":"Engineering","avg_salary":90000},{"department":"Marketing","avg_salary":65000}]',
  $sol$SELECT department, ROUND(AVG(salary), 2) AS avg_salary FROM staff GROUP BY department;$sol$,
  false
);

-- Easy 5: Filtering
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Students Who Passed',
  'The `students` table contains exam scores. Return the **name** and **score** of students who scored **60 or above**.',
  'Easy', 'Filtering', 10, 120,
  $schema$CREATE TABLE students (id INTEGER, name TEXT, score INTEGER);
INSERT INTO students VALUES (1, 'Aiden', 45);
INSERT INTO students VALUES (2, 'Bella', 78);
INSERT INTO students VALUES (3, 'Carlos', 60);
INSERT INTO students VALUES (4, 'Daisy', 92);
INSERT INTO students VALUES (5, 'Ethan', 55);$schema$,
  '[{"name":"Bella","score":78},{"name":"Carlos","score":60},{"name":"Daisy","score":92}]',
  $sol$SELECT name, score FROM students WHERE score >= 60;$sol$,
  false
);

-- Easy 6: Aggregations
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Total Revenue',
  'The `sales` table records sales transactions. Write a query to return the **total_revenue** across all sales.',
  'Easy', 'Aggregations', 10, 120,
  $schema$CREATE TABLE sales (id INTEGER, product TEXT, revenue REAL);
INSERT INTO sales VALUES (1, 'Widget A', 1500.00);
INSERT INTO sales VALUES (2, 'Widget B', 2300.00);
INSERT INTO sales VALUES (3, 'Widget C', 800.00);
INSERT INTO sales VALUES (4, 'Widget D', 3200.00);$schema$,
  '[{"total_revenue":7800}]',
  $sol$SELECT SUM(revenue) AS total_revenue FROM sales;$sol$,
  false
);

-- ============================================================
-- MEDIUM QUESTIONS (points: 20, time: 150s)
-- ============================================================

-- Medium 1: JOINs
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Employee Department Names',
  'The `employees` table has a `dept_id` foreign key. The `departments` table has `id` and `name`. Return each employee''s **name** and their **department_name**.',
  'Medium', 'JOINs', 20, 150,
  $schema$CREATE TABLE departments (id INTEGER, name TEXT);
INSERT INTO departments VALUES (1, 'Engineering');
INSERT INTO departments VALUES (2, 'Marketing');
INSERT INTO departments VALUES (3, 'Finance');
CREATE TABLE employees (id INTEGER, name TEXT, dept_id INTEGER);
INSERT INTO employees VALUES (1, 'Alice', 1);
INSERT INTO employees VALUES (2, 'Bob', 2);
INSERT INTO employees VALUES (3, 'Charlie', 1);
INSERT INTO employees VALUES (4, 'Diana', 3);$schema$,
  '[{"name":"Alice","department_name":"Engineering"},{"name":"Bob","department_name":"Marketing"},{"name":"Charlie","department_name":"Engineering"},{"name":"Diana","department_name":"Finance"}]',
  $sol$SELECT e.name, d.name AS department_name FROM employees e JOIN departments d ON e.dept_id = d.id;$sol$,
  false
);

-- Medium 2: Subqueries
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Above Average Earners',
  'The `employees` table has `name` and `salary`. Return the **name** and **salary** of employees who earn more than the average salary.',
  'Medium', 'Subqueries', 20, 150,
  $schema$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL);
INSERT INTO employees VALUES (1, 'Alice', 75000);
INSERT INTO employees VALUES (2, 'Bob', 50000);
INSERT INTO employees VALUES (3, 'Charlie', 90000);
INSERT INTO employees VALUES (4, 'Diana', 60000);
INSERT INTO employees VALUES (5, 'Eve', 110000);$schema$,
  '[{"name":"Alice","salary":75000},{"name":"Charlie","salary":90000},{"name":"Eve","salary":110000}]',
  $sol$SELECT name, salary FROM employees WHERE salary > (SELECT AVG(salary) FROM employees);$sol$,
  false
);

-- Medium 3: Grouping (HAVING)
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Active Categories with 2+ Products',
  'The `products` table has `name`, `category`, and `status`. Return each **category** and its **product_count**, but only for categories that have **2 or more** active products.',
  'Medium', 'Grouping', 20, 150,
  $schema$CREATE TABLE products (id INTEGER, name TEXT, category TEXT, status TEXT);
INSERT INTO products VALUES (1, 'Laptop', 'Electronics', 'active');
INSERT INTO products VALUES (2, 'Phone', 'Electronics', 'active');
INSERT INTO products VALUES (3, 'Desk', 'Furniture', 'active');
INSERT INTO products VALUES (4, 'Chair', 'Furniture', 'inactive');
INSERT INTO products VALUES (5, 'Tablet', 'Electronics', 'active');
INSERT INTO products VALUES (6, 'Lamp', 'Furniture', 'inactive');
INSERT INTO products VALUES (7, 'Book', 'Stationery', 'active');$schema$,
  '[{"category":"Electronics","product_count":3}]',
  $sol$SELECT category, COUNT(*) AS product_count FROM products WHERE status = 'active' GROUP BY category HAVING COUNT(*) >= 2;$sol$,
  false
);

-- Medium 4: JOINs
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Orders with Customer Names',
  'The `customers` table has `id` and `name`. The `orders` table has `id`, `customer_id`, and `amount`. Return each **customer_name** and **order_amount** for all orders.',
  'Medium', 'JOINs', 20, 150,
  $schema$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1, 'Alice');
INSERT INTO customers VALUES (2, 'Bob');
INSERT INTO customers VALUES (3, 'Charlie');
CREATE TABLE orders (id INTEGER, customer_id INTEGER, amount REAL);
INSERT INTO orders VALUES (1, 1, 250.00);
INSERT INTO orders VALUES (2, 2, 750.00);
INSERT INTO orders VALUES (3, 1, 1200.00);
INSERT INTO orders VALUES (4, 3, 450.00);$schema$,
  '[{"customer_name":"Alice","order_amount":250},{"customer_name":"Bob","order_amount":750},{"customer_name":"Alice","order_amount":1200},{"customer_name":"Charlie","order_amount":450}]',
  $sol$SELECT c.name AS customer_name, o.amount AS order_amount FROM orders o JOIN customers c ON o.customer_id = c.id;$sol$,
  false
);

-- Medium 5: Subqueries
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Most Expensive Product per Category',
  'The `products` table has `name`, `category`, and `price`. Return the **name**, **category**, and **price** of the most expensive product in each category.',
  'Medium', 'Subqueries', 20, 150,
  $schema$CREATE TABLE products (id INTEGER, name TEXT, category TEXT, price REAL);
INSERT INTO products VALUES (1, 'Laptop', 'Electronics', 999.99);
INSERT INTO products VALUES (2, 'Phone', 'Electronics', 699.99);
INSERT INTO products VALUES (3, 'Desk', 'Furniture', 299.99);
INSERT INTO products VALUES (4, 'Chair', 'Furniture', 199.99);
INSERT INTO products VALUES (5, 'Tablet', 'Electronics', 499.99);$schema$,
  '[{"name":"Laptop","category":"Electronics","price":999.99},{"name":"Desk","category":"Furniture","price":299.99}]',
  $sol$SELECT name, category, price FROM products p WHERE price = (SELECT MAX(price) FROM products WHERE category = p.category);$sol$,
  false
);

-- Medium 6: JOINs (LEFT JOIN)
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Customers Without Orders',
  'The `customers` table has `id` and `name`. The `orders` table has `id` and `customer_id`. Return the **name** of customers who have **no orders**.',
  'Medium', 'JOINs', 20, 150,
  $schema$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1, 'Alice');
INSERT INTO customers VALUES (2, 'Bob');
INSERT INTO customers VALUES (3, 'Charlie');
INSERT INTO customers VALUES (4, 'Diana');
CREATE TABLE orders (id INTEGER, customer_id INTEGER);
INSERT INTO orders VALUES (1, 1);
INSERT INTO orders VALUES (2, 3);
INSERT INTO orders VALUES (3, 1);$schema$,
  '[{"name":"Bob"},{"name":"Diana"}]',
  $sol$SELECT c.name FROM customers c LEFT JOIN orders o ON c.id = o.customer_id WHERE o.id IS NULL;$sol$,
  false
);

-- ============================================================
-- HARD QUESTIONS (points: 30, time: 180s)
-- ============================================================

-- Hard 1: Window Functions
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Rank Employees by Salary',
  'The `employees` table has `name`, `department`, and `salary`. Use a window function to return each employee''s **name**, **department**, **salary**, and their **salary_rank** within their department (1 = highest).',
  'Hard', 'Window Functions', 30, 180,
  $schema$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1, 'Alice', 'Engineering', 90000);
INSERT INTO employees VALUES (2, 'Bob', 'Engineering', 85000);
INSERT INTO employees VALUES (3, 'Charlie', 'Engineering', 95000);
INSERT INTO employees VALUES (4, 'Diana', 'Marketing', 70000);
INSERT INTO employees VALUES (5, 'Eve', 'Marketing', 75000);$schema$,
  '[{"name":"Charlie","department":"Engineering","salary":95000,"salary_rank":1},{"name":"Alice","department":"Engineering","salary":90000,"salary_rank":2},{"name":"Bob","department":"Engineering","salary":85000,"salary_rank":3},{"name":"Eve","department":"Marketing","salary":75000,"salary_rank":1},{"name":"Diana","department":"Marketing","salary":70000,"salary_rank":2}]',
  $sol$SELECT name, department, salary, RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS salary_rank FROM employees;$sol$,
  false
);

-- Hard 2: CTEs
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Top Spending Customers',
  'The `orders` table has `customer_id`, `customer_name`, and `amount`. Using a CTE, return the **customer_name** and **total_spent** for customers whose total spending exceeds **1000**, ordered by total_spent descending.',
  'Hard', 'CTEs', 30, 180,
  $schema$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, amount REAL);
INSERT INTO orders VALUES (1, 1, 'Alice', 500);
INSERT INTO orders VALUES (2, 2, 'Bob', 750);
INSERT INTO orders VALUES (3, 1, 'Alice', 800);
INSERT INTO orders VALUES (4, 3, 'Charlie', 200);
INSERT INTO orders VALUES (5, 2, 'Bob', 400);
INSERT INTO orders VALUES (6, 3, 'Charlie', 900);$schema$,
  '[{"customer_name":"Alice","total_spent":1300},{"customer_name":"Bob","total_spent":1150},{"customer_name":"Charlie","total_spent":1100}]',
  $sol$WITH spending AS (SELECT customer_name, SUM(amount) AS total_spent FROM orders GROUP BY customer_id, customer_name) SELECT customer_name, total_spent FROM spending WHERE total_spent > 1000 ORDER BY total_spent DESC;$sol$,
  true
);

-- Hard 3: Window Functions (running total)
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Running Sales Total',
  'The `daily_sales` table has `sale_date` and `amount`. Write a query returning **sale_date**, **amount**, and a **running_total** that accumulates sales ordered by date.',
  'Hard', 'Window Functions', 30, 180,
  $schema$CREATE TABLE daily_sales (id INTEGER, sale_date TEXT, amount REAL);
INSERT INTO daily_sales VALUES (1, '2024-01-01', 100);
INSERT INTO daily_sales VALUES (2, '2024-01-02', 250);
INSERT INTO daily_sales VALUES (3, '2024-01-03', 180);
INSERT INTO daily_sales VALUES (4, '2024-01-04', 320);$schema$,
  '[{"sale_date":"2024-01-01","amount":100,"running_total":100},{"sale_date":"2024-01-02","amount":250,"running_total":350},{"sale_date":"2024-01-03","amount":180,"running_total":530},{"sale_date":"2024-01-04","amount":320,"running_total":850}]',
  $sol$SELECT sale_date, amount, SUM(amount) OVER (ORDER BY sale_date) AS running_total FROM daily_sales ORDER BY sale_date;$sol$,
  true
);

-- Hard 4: Subqueries (correlated)
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Second Highest Salary',
  'The `employees` table has `name` and `salary`. Return the **name** and **salary** of the employee(s) with the **second highest** distinct salary.',
  'Hard', 'Subqueries', 30, 180,
  $schema$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL);
INSERT INTO employees VALUES (1, 'Alice', 95000);
INSERT INTO employees VALUES (2, 'Bob', 80000);
INSERT INTO employees VALUES (3, 'Charlie', 95000);
INSERT INTO employees VALUES (4, 'Diana', 70000);
INSERT INTO employees VALUES (5, 'Eve', 80000);$schema$,
  '[{"name":"Bob","salary":80000},{"name":"Eve","salary":80000}]',
  $sol$SELECT name, salary FROM employees WHERE salary = (SELECT MAX(salary) FROM employees WHERE salary < (SELECT MAX(salary) FROM employees));$sol$,
  false
);

-- Hard 5: CTEs
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Department Budget vs Salary',
  'The `employees` table has `name`, `department`, and `salary`. The `dept_budgets` table has `department` and `budget`. Using a CTE, return each **department**, its **total_salary**, **budget**, and the **difference** (budget minus total_salary).',
  'Hard', 'CTEs', 30, 180,
  $schema$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1, 'Alice', 'Engineering', 90000);
INSERT INTO employees VALUES (2, 'Bob', 'Engineering', 85000);
INSERT INTO employees VALUES (3, 'Charlie', 'Marketing', 60000);
INSERT INTO employees VALUES (4, 'Diana', 'Marketing', 65000);
CREATE TABLE dept_budgets (department TEXT, budget REAL);
INSERT INTO dept_budgets VALUES ('Engineering', 200000);
INSERT INTO dept_budgets VALUES ('Marketing', 150000);$schema$,
  '[{"department":"Engineering","total_salary":175000,"budget":200000,"difference":25000},{"department":"Marketing","total_salary":125000,"budget":150000,"difference":25000}]',
  $sol$WITH salary_totals AS (SELECT department, SUM(salary) AS total_salary FROM employees GROUP BY department) SELECT s.department, s.total_salary, b.budget, b.budget - s.total_salary AS difference FROM salary_totals s JOIN dept_budgets b ON s.department = b.department;$sol$,
  false
);

-- Hard 6: Window Functions (LAG)
INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output)
VALUES (
  'Month-over-Month Sales Change',
  'The `monthly_sales` table has `month` and `revenue`. Return **month**, **revenue**, and **prev_revenue** (previous month''s revenue, NULL for the first month).',
  'Hard', 'Window Functions', 30, 180,
  $schema$CREATE TABLE monthly_sales (id INTEGER, month TEXT, revenue REAL);
INSERT INTO monthly_sales VALUES (1, '2024-01', 10000);
INSERT INTO monthly_sales VALUES (2, '2024-02', 12000);
INSERT INTO monthly_sales VALUES (3, '2024-03', 9500);
INSERT INTO monthly_sales VALUES (4, '2024-04', 15000);$schema$,
  '[{"month":"2024-01","revenue":10000,"prev_revenue":null},{"month":"2024-02","revenue":12000,"prev_revenue":10000},{"month":"2024-03","revenue":9500,"prev_revenue":12000},{"month":"2024-04","revenue":15000,"prev_revenue":9500}]',
  $sol$SELECT month, revenue, LAG(revenue) OVER (ORDER BY month) AS prev_revenue FROM monthly_sales ORDER BY month;$sol$,
  true
);
