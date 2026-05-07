-- 84 additional questions to reach 100 total
-- Existing 16: 6 Easy, 6 Medium, 4 Hard
-- New: 24 Easy, 34 Medium, 26 Hard

-- ============================================================
-- EASY (24 new)
-- ============================================================

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Products Under Budget',
  'The `products` table has `name`, `price`, and `category`. Return the **name** and **price** of all products where price is less than **50**.',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE products (id INTEGER, name TEXT, price REAL, category TEXT);
INSERT INTO products VALUES (1,'Pen',1.99,'Stationery');
INSERT INTO products VALUES (2,'Notebook',12.99,'Stationery');
INSERT INTO products VALUES (3,'Headphones',79.99,'Electronics');
INSERT INTO products VALUES (4,'USB Cable',9.99,'Electronics');
INSERT INTO products VALUES (5,'Backpack',45.00,'Accessories');$s$,
  '[{"name":"Pen","price":1.99},{"name":"Notebook","price":12.99},{"name":"USB Cable","price":9.99},{"name":"Backpack","price":45}]',
  $q$SELECT name, price FROM products WHERE price < 50;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Engineers Only',
  'The `employees` table has `name`, `role`, and `salary`. Return the **name** and **salary** of employees whose role is `''Engineer''`.',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, role TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice','Engineer',95000);
INSERT INTO employees VALUES (2,'Bob','Manager',110000);
INSERT INTO employees VALUES (3,'Charlie','Engineer',88000);
INSERT INTO employees VALUES (4,'Diana','Designer',72000);
INSERT INTO employees VALUES (5,'Eve','Engineer',91000);$s$,
  '[{"name":"Alice","salary":95000},{"name":"Charlie","salary":88000},{"name":"Eve","salary":91000}]',
  $q$SELECT name, salary FROM employees WHERE role = 'Engineer';$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Missing Email Contacts',
  'The `contacts` table has `name` and `email` (some NULL). Return the **name** of contacts who have **no email** (email IS NULL).',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE contacts (id INTEGER, name TEXT, email TEXT);
INSERT INTO contacts VALUES (1,'Alice','alice@example.com');
INSERT INTO contacts VALUES (2,'Bob',NULL);
INSERT INTO contacts VALUES (3,'Charlie','charlie@example.com');
INSERT INTO contacts VALUES (4,'Diana',NULL);
INSERT INTO contacts VALUES (5,'Eve','eve@example.com');$s$,
  '[{"name":"Bob"},{"name":"Diana"}]',
  $q$SELECT name FROM contacts WHERE email IS NULL;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Maximum Test Score',
  'The `test_results` table has `student` and `score`. Return the **max_score** across all students.',
  'Easy', 'Aggregations', 10, 120,
  $s$CREATE TABLE test_results (id INTEGER, student TEXT, score INTEGER);
INSERT INTO test_results VALUES (1,'Alice',88);
INSERT INTO test_results VALUES (2,'Bob',72);
INSERT INTO test_results VALUES (3,'Charlie',95);
INSERT INTO test_results VALUES (4,'Diana',61);
INSERT INTO test_results VALUES (5,'Eve',83);$s$,
  '[{"max_score":95}]',
  $q$SELECT MAX(score) AS max_score FROM test_results;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Total Units Sold',
  'The `transactions` table has `item` and `quantity`. Return the **total_sold** (sum of all quantities).',
  'Easy', 'Aggregations', 10, 120,
  $s$CREATE TABLE transactions (id INTEGER, item TEXT, quantity INTEGER);
INSERT INTO transactions VALUES (1,'Widget',5);
INSERT INTO transactions VALUES (2,'Gadget',12);
INSERT INTO transactions VALUES (3,'Widget',8);
INSERT INTO transactions VALUES (4,'Gizmo',3);
INSERT INTO transactions VALUES (5,'Gadget',7);$s$,
  '[{"total_sold":35}]',
  $q$SELECT SUM(quantity) AS total_sold FROM transactions;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Count Tasks by Status',
  'The `tasks` table has `name` and `status`. Return each **status** and its **task_count**.',
  'Easy', 'Aggregations', 10, 120,
  $s$CREATE TABLE tasks (id INTEGER, name TEXT, status TEXT);
INSERT INTO tasks VALUES (1,'Design','done');
INSERT INTO tasks VALUES (2,'Build','in_progress');
INSERT INTO tasks VALUES (3,'Test','pending');
INSERT INTO tasks VALUES (4,'Deploy','pending');
INSERT INTO tasks VALUES (5,'Review','done');
INSERT INTO tasks VALUES (6,'Document','in_progress');$s$,
  '[{"status":"done","task_count":2},{"status":"in_progress","task_count":2},{"status":"pending","task_count":2}]',
  $q$SELECT status, COUNT(*) AS task_count FROM tasks GROUP BY status;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Sales by Region',
  'The `sales` table has `region` and `amount`. Return each **region** and its **total_sales**.',
  'Easy', 'Grouping', 10, 120,
  $s$CREATE TABLE sales (id INTEGER, region TEXT, amount REAL);
INSERT INTO sales VALUES (1,'North',1200);
INSERT INTO sales VALUES (2,'South',800);
INSERT INTO sales VALUES (3,'North',950);
INSERT INTO sales VALUES (4,'East',1100);
INSERT INTO sales VALUES (5,'South',600);
INSERT INTO sales VALUES (6,'East',750);$s$,
  '[{"region":"North","total_sales":2150},{"region":"South","total_sales":1400},{"region":"East","total_sales":1850}]',
  $q$SELECT region, SUM(amount) AS total_sales FROM sales GROUP BY region;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Products per Supplier',
  'The `products` table has `name` and `supplier`. Return each **supplier** and the **product_count** they supply.',
  'Easy', 'Grouping', 10, 120,
  $s$CREATE TABLE products (id INTEGER, name TEXT, supplier TEXT);
INSERT INTO products VALUES (1,'Widget A','SupplierX');
INSERT INTO products VALUES (2,'Widget B','SupplierY');
INSERT INTO products VALUES (3,'Widget C','SupplierX');
INSERT INTO products VALUES (4,'Gadget A','SupplierZ');
INSERT INTO products VALUES (5,'Gadget B','SupplierY');
INSERT INTO products VALUES (6,'Gadget C','SupplierX');$s$,
  '[{"supplier":"SupplierX","product_count":3},{"supplier":"SupplierY","product_count":2},{"supplier":"SupplierZ","product_count":1}]',
  $q$SELECT supplier, COUNT(*) AS product_count FROM products GROUP BY supplier;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'March Orders',
  'The `orders` table has `customer`, `amount`, and `order_date`. Return the **customer** and **amount** for orders placed on or after `''2024-03-01''`.',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE orders (id INTEGER, customer TEXT, amount REAL, order_date TEXT);
INSERT INTO orders VALUES (1,'Alice',200,'2024-02-15');
INSERT INTO orders VALUES (2,'Bob',450,'2024-03-01');
INSERT INTO orders VALUES (3,'Charlie',300,'2024-03-10');
INSERT INTO orders VALUES (4,'Diana',150,'2024-02-28');
INSERT INTO orders VALUES (5,'Eve',600,'2024-03-22');$s$,
  '[{"customer":"Bob","amount":450},{"customer":"Charlie","amount":300},{"customer":"Eve","amount":600}]',
  $q$SELECT customer, amount FROM orders WHERE order_date >= '2024-03-01';$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Senior Sales Staff',
  'The `employees` table has `name`, `age`, and `department`. Return the **name** of employees who are older than **35** AND in the `''Sales''` department.',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, age INTEGER, department TEXT);
INSERT INTO employees VALUES (1,'Alice',40,'Sales');
INSERT INTO employees VALUES (2,'Bob',30,'Sales');
INSERT INTO employees VALUES (3,'Charlie',38,'Engineering');
INSERT INTO employees VALUES (4,'Diana',45,'Sales');
INSERT INTO employees VALUES (5,'Eve',28,'Marketing');$s$,
  '[{"name":"Alice"},{"name":"Diana"}]',
  $q$SELECT name FROM employees WHERE age > 35 AND department = 'Sales';$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Books and Toys',
  'The `products` table has `name` and `category`. Return the **name** of products in the `''Books''` or `''Toys''` category.',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE products (id INTEGER, name TEXT, category TEXT);
INSERT INTO products VALUES (1,'SQL Basics','Books');
INSERT INTO products VALUES (2,'Lego Set','Toys');
INSERT INTO products VALUES (3,'Headphones','Electronics');
INSERT INTO products VALUES (4,'Python Guide','Books');
INSERT INTO products VALUES (5,'Board Game','Toys');
INSERT INTO products VALUES (6,'Keyboard','Electronics');$s$,
  '[{"name":"SQL Basics"},{"name":"Lego Set"},{"name":"Python Guide"},{"name":"Board Game"}]',
  $q$SELECT name FROM products WHERE category IN ('Books', 'Toys');$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Average Item Price',
  'The `items` table has `name` and `price`. Return the **avg_price** (average of all prices, rounded to 2 decimal places).',
  'Easy', 'Aggregations', 10, 120,
  $s$CREATE TABLE items (id INTEGER, name TEXT, price REAL);
INSERT INTO items VALUES (1,'Apple',0.99);
INSERT INTO items VALUES (2,'Banana',0.49);
INSERT INTO items VALUES (3,'Cherry',2.99);
INSERT INTO items VALUES (4,'Date',4.99);
INSERT INTO items VALUES (5,'Elderberry',3.49);$s$,
  '[{"avg_price":2.59}]',
  $q$SELECT ROUND(AVG(price), 2) AS avg_price FROM items;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Top 3 Players',
  'The `leaderboard` table has `player` and `points`. Return the **player** and **points** of the top 3 players by points (highest first).',
  'Easy', 'Filtering', 10, 120,
  $s$CREATE TABLE leaderboard (id INTEGER, player TEXT, points INTEGER);
INSERT INTO leaderboard VALUES (1,'Alice',4500);
INSERT INTO leaderboard VALUES (2,'Bob',3800);
INSERT INTO leaderboard VALUES (3,'Charlie',5200);
INSERT INTO leaderboard VALUES (4,'Diana',2900);
INSERT INTO leaderboard VALUES (5,'Eve',4100);$s$,
  '[{"player":"Charlie","points":5200},{"player":"Alice","points":4500},{"player":"Eve","points":4100}]',
  $q$SELECT player, points FROM leaderboard ORDER BY points DESC LIMIT 3;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Max Salary per Department',
  'The `staff` table has `name`, `dept`, and `salary`. Return each **dept** and its **max_salary**.',
  'Easy', 'Grouping', 10, 120,
  $s$CREATE TABLE staff (id INTEGER, name TEXT, dept TEXT, salary REAL);
INSERT INTO staff VALUES (1,'Alice','Engineering',92000);
INSERT INTO staff VALUES (2,'Bob','Engineering',87000);
INSERT INTO staff VALUES (3,'Charlie','Marketing',63000);
INSERT INTO staff VALUES (4,'Diana','Marketing',68000);
INSERT INTO staff VALUES (5,'Eve','HR',55000);$s$,
  '[{"dept":"Engineering","max_salary":92000},{"dept":"Marketing","max_salary":68000},{"dept":"HR","max_salary":55000}]',
  $q$SELECT dept, MAX(salary) AS max_salary FROM staff GROUP BY dept;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Book Authors',
  'The `books` table has `title` and `author_id`. The `authors` table has `id` and `name`. Return each book''s **title** and its **author_name**.',
  'Easy', 'JOINs', 10, 120,
  $s$CREATE TABLE authors (id INTEGER, name TEXT);
INSERT INTO authors VALUES (1,'George Orwell');
INSERT INTO authors VALUES (2,'J.K. Rowling');
INSERT INTO authors VALUES (3,'Mark Twain');
CREATE TABLE books (id INTEGER, title TEXT, author_id INTEGER);
INSERT INTO books VALUES (1,'1984',1);
INSERT INTO books VALUES (2,'Harry Potter',2);
INSERT INTO books VALUES (3,'Tom Sawyer',3);
INSERT INTO books VALUES (4,'Animal Farm',1);$s$,
  '[{"title":"1984","author_name":"George Orwell"},{"title":"Harry Potter","author_name":"J.K. Rowling"},{"title":"Tom Sawyer","author_name":"Mark Twain"},{"title":"Animal Farm","author_name":"George Orwell"}]',
  $q$SELECT b.title, a.name AS author_name FROM books b JOIN authors a ON b.author_id = a.id;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Student Subject Grades',
  'The `students` table has `id` and `name`. The `grades` table has `student_id`, `subject`, and `grade`. Return each student''s **name**, **subject**, and **grade**.',
  'Easy', 'JOINs', 10, 120,
  $s$CREATE TABLE students (id INTEGER, name TEXT);
INSERT INTO students VALUES (1,'Alice');
INSERT INTO students VALUES (2,'Bob');
CREATE TABLE grades (id INTEGER, student_id INTEGER, subject TEXT, grade TEXT);
INSERT INTO grades VALUES (1,1,'Math','A');
INSERT INTO grades VALUES (2,1,'Science','B');
INSERT INTO grades VALUES (3,2,'Math','C');
INSERT INTO grades VALUES (4,2,'Science','A');$s$,
  '[{"name":"Alice","subject":"Math","grade":"A"},{"name":"Alice","subject":"Science","grade":"B"},{"name":"Bob","subject":"Math","grade":"C"},{"name":"Bob","subject":"Science","grade":"A"}]',
  $q$SELECT s.name, g.subject, g.grade FROM students s JOIN grades g ON s.id = g.student_id;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Employees Without Departments',
  'The `employees` table has `name` and `dept_id` (some NULL). The `departments` table has `id` and `name`. Return **employee name** for employees who have **no department assignment** (dept_id IS NULL).',
  'Easy', 'JOINs', 10, 120,
  $s$CREATE TABLE departments (id INTEGER, name TEXT);
INSERT INTO departments VALUES (1,'Engineering');
INSERT INTO departments VALUES (2,'Marketing');
CREATE TABLE employees (id INTEGER, name TEXT, dept_id INTEGER);
INSERT INTO employees VALUES (1,'Alice',1);
INSERT INTO employees VALUES (2,'Bob',NULL);
INSERT INTO employees VALUES (3,'Charlie',2);
INSERT INTO employees VALUES (4,'Diana',NULL);$s$,
  '[{"name":"Bob"},{"name":"Diana"}]',
  $q$SELECT name FROM employees WHERE dept_id IS NULL;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Active Department Employees',
  'The `employees` table has `name` and `dept_id`. The `departments` table has `id`, `name`, and `active`. Return **employee names** whose department is active (`active = 1`).',
  'Easy', 'Subqueries', 10, 120,
  $s$CREATE TABLE departments (id INTEGER, name TEXT, active INTEGER);
INSERT INTO departments VALUES (1,'Engineering',1);
INSERT INTO departments VALUES (2,'Marketing',0);
INSERT INTO departments VALUES (3,'Finance',1);
CREATE TABLE employees (id INTEGER, name TEXT, dept_id INTEGER);
INSERT INTO employees VALUES (1,'Alice',1);
INSERT INTO employees VALUES (2,'Bob',2);
INSERT INTO employees VALUES (3,'Charlie',3);
INSERT INTO employees VALUES (4,'Diana',2);
INSERT INTO employees VALUES (5,'Eve',1);$s$,
  '[{"name":"Alice"},{"name":"Charlie"},{"name":"Eve"}]',
  $q$SELECT name FROM employees WHERE dept_id IN (SELECT id FROM departments WHERE active = 1);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Cheapest Product',
  'The `products` table has `name` and `price`. Return the **name** and **price** of the cheapest product.',
  'Easy', 'Subqueries', 10, 120,
  $s$CREATE TABLE products (id INTEGER, name TEXT, price REAL);
INSERT INTO products VALUES (1,'Laptop',999.99);
INSERT INTO products VALUES (2,'Mouse',29.99);
INSERT INTO products VALUES (3,'Keyboard',49.99);
INSERT INTO products VALUES (4,'Monitor',299.99);
INSERT INTO products VALUES (5,'USB Hub',19.99);$s$,
  '[{"name":"USB Hub","price":19.99}]',
  $q$SELECT name, price FROM products WHERE price = (SELECT MIN(price) FROM products);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Users Without Orders',
  'The `users` table has `id` and `name`. The `orders` table has `user_id`. Return the **name** of users who have **no orders**.',
  'Easy', 'Subqueries', 10, 120,
  $s$CREATE TABLE users (id INTEGER, name TEXT);
INSERT INTO users VALUES (1,'Alice');
INSERT INTO users VALUES (2,'Bob');
INSERT INTO users VALUES (3,'Charlie');
INSERT INTO users VALUES (4,'Diana');
CREATE TABLE orders (id INTEGER, user_id INTEGER);
INSERT INTO orders VALUES (1,1);
INSERT INTO orders VALUES (2,3);
INSERT INTO orders VALUES (3,1);$s$,
  '[{"name":"Bob"},{"name":"Diana"}]',
  $q$SELECT name FROM users WHERE id NOT IN (SELECT user_id FROM orders);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Row Number by Salary',
  'The `employees` table has `name` and `salary`. Return **name**, **salary**, and **row_num** (row number ordered by salary descending, 1 = highest).',
  'Easy', 'Window Functions', 10, 120,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice',80000);
INSERT INTO employees VALUES (2,'Bob',65000);
INSERT INTO employees VALUES (3,'Charlie',90000);
INSERT INTO employees VALUES (4,'Diana',72000);$s$,
  '[{"name":"Charlie","salary":90000,"row_num":1},{"name":"Alice","salary":80000,"row_num":2},{"name":"Diana","salary":72000,"row_num":3},{"name":"Bob","salary":65000,"row_num":4}]',
  $q$SELECT name, salary, ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num FROM employees ORDER BY salary DESC;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Score Rank',
  'The `students` table has `name` and `score`. Return **name**, **score**, and **rank** (1 = highest score, ties get same rank).',
  'Easy', 'Window Functions', 10, 120,
  $s$CREATE TABLE students (id INTEGER, name TEXT, score INTEGER);
INSERT INTO students VALUES (1,'Alice',90);
INSERT INTO students VALUES (2,'Bob',85);
INSERT INTO students VALUES (3,'Charlie',90);
INSERT INTO students VALUES (4,'Diana',78);$s$,
  '[{"name":"Alice","score":90,"rank":1},{"name":"Charlie","score":90,"rank":1},{"name":"Bob","score":85,"rank":3},{"name":"Diana","score":78,"rank":4}]',
  $q$SELECT name, score, RANK() OVER (ORDER BY score DESC) AS rank FROM students ORDER BY rank;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'High Value Orders via CTE',
  'The `orders` table has `customer` and `amount`. Using a CTE named `big_orders`, find orders where `amount > 500`, then select the **customer** and **amount** from it.',
  'Easy', 'CTEs', 10, 120,
  $s$CREATE TABLE orders (id INTEGER, customer TEXT, amount REAL);
INSERT INTO orders VALUES (1,'Alice',350);
INSERT INTO orders VALUES (2,'Bob',800);
INSERT INTO orders VALUES (3,'Charlie',1200);
INSERT INTO orders VALUES (4,'Diana',490);
INSERT INTO orders VALUES (5,'Eve',620);$s$,
  '[{"customer":"Bob","amount":800},{"customer":"Charlie","amount":1200},{"customer":"Eve","amount":620}]',
  $q$WITH big_orders AS (SELECT customer, amount FROM orders WHERE amount > 500) SELECT customer, amount FROM big_orders;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Distinct Job Roles',
  'The `employees` table has `name` and `role`. Return the list of **distinct roles** (column alias: `role`) in the company.',
  'Easy', 'Aggregations', 10, 120,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, role TEXT);
INSERT INTO employees VALUES (1,'Alice','Engineer');
INSERT INTO employees VALUES (2,'Bob','Manager');
INSERT INTO employees VALUES (3,'Charlie','Engineer');
INSERT INTO employees VALUES (4,'Diana','Designer');
INSERT INTO employees VALUES (5,'Eve','Manager');$s$,
  '[{"role":"Engineer"},{"role":"Manager"},{"role":"Designer"}]',
  $q$SELECT DISTINCT role FROM employees;$q$,
  false
);

-- ============================================================
-- MEDIUM (34 new)
-- ============================================================

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Three-Table Order Summary',
  'The `customers` table has `id` and `name`. The `orders` table has `id`, `customer_id`, and `product_id`. The `products` table has `id`, `name`, and `price`. Return **customer_name**, **product_name**, and **price** for all orders.',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1,'Alice');
INSERT INTO customers VALUES (2,'Bob');
CREATE TABLE products (id INTEGER, name TEXT, price REAL);
INSERT INTO products VALUES (1,'Laptop',999);
INSERT INTO products VALUES (2,'Phone',599);
CREATE TABLE orders (id INTEGER, customer_id INTEGER, product_id INTEGER);
INSERT INTO orders VALUES (1,1,1);
INSERT INTO orders VALUES (2,1,2);
INSERT INTO orders VALUES (3,2,1);$s$,
  '[{"customer_name":"Alice","product_name":"Laptop","price":999},{"customer_name":"Alice","product_name":"Phone","price":599},{"customer_name":"Bob","product_name":"Laptop","price":999}]',
  $q$SELECT c.name AS customer_name, p.name AS product_name, p.price FROM orders o JOIN customers c ON o.customer_id = c.id JOIN products p ON o.product_id = p.id;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Employee Manager Pairs',
  'The `employees` table has `id`, `name`, and `manager_id` (references `id` in the same table). Return each **employee_name** and their **manager_name** (exclude employees with no manager).',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, manager_id INTEGER);
INSERT INTO employees VALUES (1,'Alice',NULL);
INSERT INTO employees VALUES (2,'Bob',1);
INSERT INTO employees VALUES (3,'Charlie',1);
INSERT INTO employees VALUES (4,'Diana',2);
INSERT INTO employees VALUES (5,'Eve',2);$s$,
  '[{"employee_name":"Bob","manager_name":"Alice"},{"employee_name":"Charlie","manager_name":"Alice"},{"employee_name":"Diana","manager_name":"Bob"},{"employee_name":"Eve","manager_name":"Bob"}]',
  $q$SELECT e.name AS employee_name, m.name AS manager_name FROM employees e JOIN employees m ON e.manager_id = m.id;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Total Sales per Customer',
  'The `customers` table has `id` and `name`. The `orders` table has `customer_id` and `amount`. Return each **customer_name** and their **total_spent** (sum of order amounts).',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1,'Alice');
INSERT INTO customers VALUES (2,'Bob');
INSERT INTO customers VALUES (3,'Charlie');
CREATE TABLE orders (id INTEGER, customer_id INTEGER, amount REAL);
INSERT INTO orders VALUES (1,1,200);
INSERT INTO orders VALUES (2,1,350);
INSERT INTO orders VALUES (3,2,500);
INSERT INTO orders VALUES (4,3,150);
INSERT INTO orders VALUES (5,2,200);$s$,
  '[{"customer_name":"Alice","total_spent":550},{"customer_name":"Bob","total_spent":700},{"customer_name":"Charlie","total_spent":150}]',
  $q$SELECT c.name AS customer_name, SUM(o.amount) AS total_spent FROM customers c JOIN orders o ON c.id = o.customer_id GROUP BY c.id, c.name;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Products Never Ordered',
  'The `products` table has `id` and `name`. The `order_items` table has `product_id`. Return the **name** of products that have **never been ordered**.',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE products (id INTEGER, name TEXT);
INSERT INTO products VALUES (1,'Laptop');
INSERT INTO products VALUES (2,'Mouse');
INSERT INTO products VALUES (3,'Keyboard');
INSERT INTO products VALUES (4,'Monitor');
CREATE TABLE order_items (id INTEGER, product_id INTEGER);
INSERT INTO order_items VALUES (1,1);
INSERT INTO order_items VALUES (2,3);
INSERT INTO order_items VALUES (3,1);$s$,
  '[{"name":"Mouse"},{"name":"Monitor"}]',
  $q$SELECT p.name FROM products p LEFT JOIN order_items oi ON p.id = oi.product_id WHERE oi.product_id IS NULL;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Department Head Count',
  'The `employees` table has `dept_id`. The `departments` table has `id` and `name`. Return each **department_name** and the number of **employees** in it.',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE departments (id INTEGER, name TEXT);
INSERT INTO departments VALUES (1,'Engineering');
INSERT INTO departments VALUES (2,'Marketing');
INSERT INTO departments VALUES (3,'HR');
CREATE TABLE employees (id INTEGER, name TEXT, dept_id INTEGER);
INSERT INTO employees VALUES (1,'Alice',1);
INSERT INTO employees VALUES (2,'Bob',1);
INSERT INTO employees VALUES (3,'Charlie',2);
INSERT INTO employees VALUES (4,'Diana',1);
INSERT INTO employees VALUES (5,'Eve',3);$s$,
  '[{"department_name":"Engineering","employees":3},{"department_name":"Marketing","employees":1},{"department_name":"HR","employees":1}]',
  $q$SELECT d.name AS department_name, COUNT(e.id) AS employees FROM departments d JOIN employees e ON d.id = e.dept_id GROUP BY d.id, d.name;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Employees Above Department Average',
  'The `employees` table has `name`, `dept_id`, and `salary`. Return the **name** and **salary** of employees who earn more than the **average salary of their own department**.',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, dept_id INTEGER, salary REAL);
INSERT INTO employees VALUES (1,'Alice',1,90000);
INSERT INTO employees VALUES (2,'Bob',1,70000);
INSERT INTO employees VALUES (3,'Charlie',1,80000);
INSERT INTO employees VALUES (4,'Diana',2,60000);
INSERT INTO employees VALUES (5,'Eve',2,75000);$s$,
  '[{"name":"Alice","salary":90000},{"name":"Eve","salary":75000}]',
  $q$SELECT name, salary FROM employees e WHERE salary > (SELECT AVG(salary) FROM employees WHERE dept_id = e.dept_id);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Categories with All Expensive Items',
  'The `products` table has `category` and `price`. Return **category** names where **every** product in that category costs more than **100** (use NOT EXISTS or subquery).',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE products (id INTEGER, name TEXT, category TEXT, price REAL);
INSERT INTO products VALUES (1,'Laptop','Electronics',999);
INSERT INTO products VALUES (2,'Phone','Electronics',599);
INSERT INTO products VALUES (3,'Desk','Furniture',299);
INSERT INTO products VALUES (4,'Pen','Stationery',1.99);
INSERT INTO products VALUES (5,'Chair','Furniture',199);$s$,
  '[{"category":"Electronics"},{"category":"Furniture"}]',
  $q$SELECT DISTINCT category FROM products p WHERE NOT EXISTS (SELECT 1 FROM products WHERE category = p.category AND price <= 100);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Top Product per Category',
  'The `products` table has `name`, `category`, and `sales_count`. Return the **name**, **category**, and **sales_count** of the best-selling product in each category.',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE products (id INTEGER, name TEXT, category TEXT, sales_count INTEGER);
INSERT INTO products VALUES (1,'Laptop','Electronics',150);
INSERT INTO products VALUES (2,'Phone','Electronics',300);
INSERT INTO products VALUES (3,'Desk','Furniture',80);
INSERT INTO products VALUES (4,'Chair','Furniture',120);
INSERT INTO products VALUES (5,'Pen','Stationery',500);$s$,
  '[{"name":"Phone","category":"Electronics","sales_count":300},{"name":"Chair","category":"Furniture","sales_count":120},{"name":"Pen","category":"Stationery","sales_count":500}]',
  $q$SELECT name, category, sales_count FROM products p WHERE sales_count = (SELECT MAX(sales_count) FROM products WHERE category = p.category);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Customers Who Ordered Everything',
  'The `customers` table has `id` and `name`. The `order_items` table has `customer_id` and `product_id`. The `products` table has `id`. Return **customer names** who have ordered **all** products.',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1,'Alice');
INSERT INTO customers VALUES (2,'Bob');
INSERT INTO customers VALUES (3,'Charlie');
CREATE TABLE products (id INTEGER, name TEXT);
INSERT INTO products VALUES (1,'Widget');
INSERT INTO products VALUES (2,'Gadget');
CREATE TABLE order_items (id INTEGER, customer_id INTEGER, product_id INTEGER);
INSERT INTO order_items VALUES (1,1,1);
INSERT INTO order_items VALUES (2,1,2);
INSERT INTO order_items VALUES (3,2,1);
INSERT INTO order_items VALUES (4,3,1);
INSERT INTO order_items VALUES (5,3,2);$s$,
  '[{"name":"Alice"},{"name":"Charlie"}]',
  $q$SELECT c.name FROM customers c WHERE NOT EXISTS (SELECT id FROM products WHERE id NOT IN (SELECT product_id FROM order_items WHERE customer_id = c.id));$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Monthly Revenue Trend',
  'The `sales` table has `month` and `amount`. Return each **month** and **total_revenue**, ordered by month ascending.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, month TEXT, amount REAL);
INSERT INTO sales VALUES (1,'2024-01',1200);
INSERT INTO sales VALUES (2,'2024-01',800);
INSERT INTO sales VALUES (3,'2024-02',1500);
INSERT INTO sales VALUES (4,'2024-02',900);
INSERT INTO sales VALUES (5,'2024-03',2200);$s$,
  '[{"month":"2024-01","total_revenue":2000},{"month":"2024-02","total_revenue":2400},{"month":"2024-03","total_revenue":2200}]',
  $q$SELECT month, SUM(amount) AS total_revenue FROM sales GROUP BY month ORDER BY month;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Departments with High Average Salary',
  'The `employees` table has `department` and `salary`. Return each **department** and its **avg_salary** (rounded to 0 decimal places) where the average exceeds **75000**.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice','Engineering',95000);
INSERT INTO employees VALUES (2,'Bob','Engineering',85000);
INSERT INTO employees VALUES (3,'Charlie','Marketing',65000);
INSERT INTO employees VALUES (4,'Diana','Marketing',70000);
INSERT INTO employees VALUES (5,'Eve','HR',50000);$s$,
  '[{"department":"Engineering","avg_salary":90000}]',
  $q$SELECT department, ROUND(AVG(salary), 0) AS avg_salary FROM employees GROUP BY department HAVING AVG(salary) > 75000;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Multi-Category Revenue',
  'The `orders` table has `category` and `amount`. Return each **category** with **order_count** and **total_amount**, only for categories with more than **1** order.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, category TEXT, amount REAL);
INSERT INTO orders VALUES (1,'Electronics',500);
INSERT INTO orders VALUES (2,'Electronics',800);
INSERT INTO orders VALUES (3,'Clothing',200);
INSERT INTO orders VALUES (4,'Electronics',650);
INSERT INTO orders VALUES (5,'Books',120);$s$,
  '[{"category":"Electronics","order_count":3,"total_amount":1950}]',
  $q$SELECT category, COUNT(*) AS order_count, SUM(amount) AS total_amount FROM orders GROUP BY category HAVING COUNT(*) > 1;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Revenue by Status and Region',
  'The `sales` table has `status`, `region`, and `amount`. Return each **region** + **status** combination with **total_revenue**.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, status TEXT, region TEXT, amount REAL);
INSERT INTO sales VALUES (1,'completed','North',500);
INSERT INTO sales VALUES (2,'completed','North',300);
INSERT INTO sales VALUES (3,'pending','North',200);
INSERT INTO sales VALUES (4,'completed','South',400);
INSERT INTO sales VALUES (5,'pending','South',150);$s$,
  '[{"region":"North","status":"completed","total_revenue":800},{"region":"North","status":"pending","total_revenue":200},{"region":"South","status":"completed","total_revenue":400},{"region":"South","status":"pending","total_revenue":150}]',
  $q$SELECT region, status, SUM(amount) AS total_revenue FROM sales GROUP BY region, status;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Suppliers with Multiple Products',
  'The `products` table has `supplier` and `name`. Return **supplier** names who supply **3 or more** products, along with their **product_count**.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE products (id INTEGER, name TEXT, supplier TEXT);
INSERT INTO products VALUES (1,'A','SupX');
INSERT INTO products VALUES (2,'B','SupX');
INSERT INTO products VALUES (3,'C','SupX');
INSERT INTO products VALUES (4,'D','SupY');
INSERT INTO products VALUES (5,'E','SupY');
INSERT INTO products VALUES (6,'F','SupZ');$s$,
  '[{"supplier":"SupX","product_count":3}]',
  $q$SELECT supplier, COUNT(*) AS product_count FROM products GROUP BY supplier HAVING COUNT(*) >= 3;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Dense Rank by Score',
  'The `players` table has `name` and `score`. Return **name**, **score**, and **dense_rank** (1 = highest, no gaps in ranking).',
  'Medium', 'Window Functions', 20, 150,
  $s$CREATE TABLE players (id INTEGER, name TEXT, score INTEGER);
INSERT INTO players VALUES (1,'Alice',100);
INSERT INTO players VALUES (2,'Bob',85);
INSERT INTO players VALUES (3,'Charlie',100);
INSERT INTO players VALUES (4,'Diana',70);
INSERT INTO players VALUES (5,'Eve',85);$s$,
  '[{"name":"Alice","score":100,"dense_rank":1},{"name":"Charlie","score":100,"dense_rank":1},{"name":"Bob","score":85,"dense_rank":2},{"name":"Eve","score":85,"dense_rank":2},{"name":"Diana","score":70,"dense_rank":3}]',
  $q$SELECT name, score, DENSE_RANK() OVER (ORDER BY score DESC) AS dense_rank FROM players ORDER BY dense_rank, name;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Next Day Sales',
  'The `daily_sales` table has `sale_date` and `amount`. Return **sale_date**, **amount**, and **next_day_amount** (the next row''s amount by date, NULL for last row).',
  'Medium', 'Window Functions', 20, 150,
  $s$CREATE TABLE daily_sales (id INTEGER, sale_date TEXT, amount REAL);
INSERT INTO daily_sales VALUES (1,'2024-01-01',100);
INSERT INTO daily_sales VALUES (2,'2024-01-02',200);
INSERT INTO daily_sales VALUES (3,'2024-01-03',150);
INSERT INTO daily_sales VALUES (4,'2024-01-04',300);$s$,
  '[{"sale_date":"2024-01-01","amount":100,"next_day_amount":200},{"sale_date":"2024-01-02","amount":200,"next_day_amount":150},{"sale_date":"2024-01-03","amount":150,"next_day_amount":300},{"sale_date":"2024-01-04","amount":300,"next_day_amount":null}]',
  $q$SELECT sale_date, amount, LEAD(amount) OVER (ORDER BY sale_date) AS next_day_amount FROM daily_sales ORDER BY sale_date;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Cumulative Sales by Region',
  'The `sales` table has `region`, `sale_date`, and `amount`. Return **region**, **sale_date**, **amount**, and **cumulative_sales** (running total within each region ordered by date).',
  'Medium', 'Window Functions', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, region TEXT, sale_date TEXT, amount REAL);
INSERT INTO sales VALUES (1,'North','2024-01-01',100);
INSERT INTO sales VALUES (2,'North','2024-01-02',200);
INSERT INTO sales VALUES (3,'South','2024-01-01',150);
INSERT INTO sales VALUES (4,'South','2024-01-02',250);
INSERT INTO sales VALUES (5,'North','2024-01-03',300);$s$,
  '[{"region":"North","sale_date":"2024-01-01","amount":100,"cumulative_sales":100},{"region":"North","sale_date":"2024-01-02","amount":200,"cumulative_sales":300},{"region":"North","sale_date":"2024-01-03","amount":300,"cumulative_sales":600},{"region":"South","sale_date":"2024-01-01","amount":150,"cumulative_sales":150},{"region":"South","sale_date":"2024-01-02","amount":250,"cumulative_sales":400}]',
  $q$SELECT region, sale_date, amount, SUM(amount) OVER (PARTITION BY region ORDER BY sale_date) AS cumulative_sales FROM sales ORDER BY region, sale_date;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Rank Within Department',
  'The `employees` table has `name`, `department`, and `salary`. Return **name**, **department**, **salary**, and **dept_rank** (rank within department, 1 = highest salary).',
  'Medium', 'Window Functions', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice','Engineering',90000);
INSERT INTO employees VALUES (2,'Bob','Engineering',80000);
INSERT INTO employees VALUES (3,'Charlie','Marketing',70000);
INSERT INTO employees VALUES (4,'Diana','Marketing',75000);
INSERT INTO employees VALUES (5,'Eve','Engineering',95000);$s$,
  '[{"name":"Eve","department":"Engineering","salary":95000,"dept_rank":1},{"name":"Alice","department":"Engineering","salary":90000,"dept_rank":2},{"name":"Bob","department":"Engineering","salary":80000,"dept_rank":3},{"name":"Diana","department":"Marketing","salary":75000,"dept_rank":1},{"name":"Charlie","department":"Marketing","salary":70000,"dept_rank":2}]',
  $q$SELECT name, department, salary, RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank FROM employees ORDER BY department, dept_rank;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'High Spenders via CTE',
  'The `orders` table has `customer_id`, `customer_name`, and `amount`. Using a CTE, find customers whose **total spending** exceeds **500**. Return **customer_name** and **total_spent**.',
  'Medium', 'CTEs', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, amount REAL);
INSERT INTO orders VALUES (1,1,'Alice',200);
INSERT INTO orders VALUES (2,1,'Alice',400);
INSERT INTO orders VALUES (3,2,'Bob',300);
INSERT INTO orders VALUES (4,3,'Charlie',600);
INSERT INTO orders VALUES (5,2,'Bob',150);$s$,
  '[{"customer_name":"Alice","total_spent":600},{"customer_name":"Charlie","total_spent":600}]',
  $q$WITH totals AS (SELECT customer_name, SUM(amount) AS total_spent FROM orders GROUP BY customer_id, customer_name) SELECT customer_name, total_spent FROM totals WHERE total_spent > 500;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Average vs Department Average',
  'Using a CTE to compute each **department** average salary, return employees whose salary exceeds their department average. Show **name**, **department**, **salary**, and **dept_avg**.',
  'Medium', 'CTEs', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice','Engineering',95000);
INSERT INTO employees VALUES (2,'Bob','Engineering',75000);
INSERT INTO employees VALUES (3,'Charlie','Marketing',65000);
INSERT INTO employees VALUES (4,'Diana','Marketing',80000);
INSERT INTO employees VALUES (5,'Eve','Engineering',85000);$s$,
  '[{"name":"Alice","department":"Engineering","salary":95000,"dept_avg":85000},{"name":"Diana","department":"Marketing","salary":80000,"dept_avg":72500}]',
  $q$WITH dept_avgs AS (SELECT department, AVG(salary) AS dept_avg FROM employees GROUP BY department) SELECT e.name, e.department, e.salary, da.dept_avg FROM employees e JOIN dept_avgs da ON e.department = da.department WHERE e.salary > da.dept_avg;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Category Percentage of Total',
  'The `sales` table has `category` and `amount`. Using a CTE for total, return each **category**, **total_sales**, and **pct** (percentage of total, rounded to 1 decimal).',
  'Medium', 'CTEs', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, category TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Electronics',500);
INSERT INTO sales VALUES (2,'Electronics',300);
INSERT INTO sales VALUES (3,'Clothing',200);
INSERT INTO sales VALUES (4,'Books',100);
INSERT INTO sales VALUES (5,'Books',100);$s$,
  '[{"category":"Electronics","total_sales":800,"pct":66.7},{"category":"Clothing","total_sales":200,"pct":16.7},{"category":"Books","total_sales":200,"pct":16.7}]',
  $q$WITH grand AS (SELECT SUM(amount) AS grand_total FROM sales), cat AS (SELECT category, SUM(amount) AS total_sales FROM sales GROUP BY category) SELECT c.category, c.total_sales, ROUND(c.total_sales * 100.0 / g.grand_total, 1) AS pct FROM cat c, grand g;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Best Month per Product',
  'The `sales` table has `product`, `month`, and `amount`. Using a CTE find the max amount per product, then return **product**, **month**, and **amount** for that best month.',
  'Medium', 'CTEs', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, product TEXT, month TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Widget','Jan',300);
INSERT INTO sales VALUES (2,'Widget','Feb',500);
INSERT INTO sales VALUES (3,'Widget','Mar',400);
INSERT INTO sales VALUES (4,'Gadget','Jan',200);
INSERT INTO sales VALUES (5,'Gadget','Feb',150);
INSERT INTO sales VALUES (6,'Gadget','Mar',350);$s$,
  '[{"product":"Widget","month":"Feb","amount":500},{"product":"Gadget","month":"Mar","amount":350}]',
  $q$WITH best AS (SELECT product, MAX(amount) AS max_amt FROM sales GROUP BY product) SELECT s.product, s.month, s.amount FROM sales s JOIN best b ON s.product = b.product AND s.amount = b.max_amt;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'CASE Status Label',
  'The `orders` table has `id`, `customer`, and `amount`. Return **customer**, **amount**, and a **label** column: `''High''` if amount > 500, `''Medium''` if 200-500, else `''Low''`.',
  'Medium', 'Filtering', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, customer TEXT, amount REAL);
INSERT INTO orders VALUES (1,'Alice',750);
INSERT INTO orders VALUES (2,'Bob',300);
INSERT INTO orders VALUES (3,'Charlie',150);
INSERT INTO orders VALUES (4,'Diana',500);
INSERT INTO orders VALUES (5,'Eve',1200);$s$,
  '[{"customer":"Alice","amount":750,"label":"High"},{"customer":"Bob","amount":300,"label":"Medium"},{"customer":"Charlie","amount":150,"label":"Low"},{"customer":"Diana","amount":500,"label":"Medium"},{"customer":"Eve","amount":1200,"label":"High"}]',
  $q$SELECT customer, amount, CASE WHEN amount > 500 THEN 'High' WHEN amount >= 200 THEN 'Medium' ELSE 'Low' END AS label FROM orders;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Orders in Q1',
  'The `orders` table has `customer`, `amount`, and `order_date`. Return **customer** and **amount** for orders placed in Q1 2024 (January through March).',
  'Medium', 'Filtering', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, customer TEXT, amount REAL, order_date TEXT);
INSERT INTO orders VALUES (1,'Alice',200,'2024-01-15');
INSERT INTO orders VALUES (2,'Bob',350,'2024-02-20');
INSERT INTO orders VALUES (3,'Charlie',500,'2024-04-05');
INSERT INTO orders VALUES (4,'Diana',150,'2024-03-30');
INSERT INTO orders VALUES (5,'Eve',800,'2024-05-10');$s$,
  '[{"customer":"Alice","amount":200},{"customer":"Bob","amount":350},{"customer":"Diana","amount":150}]',
  $q$SELECT customer, amount FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Customers With Recent Activity',
  'The `orders` table has `customer_id` and `order_date`. The `customers` table has `id` and `name`. Return **name** of customers who have **any order after** `''2024-02-01''` (use EXISTS).',
  'Medium', 'Filtering', 20, 150,
  $s$CREATE TABLE customers (id INTEGER, name TEXT);
INSERT INTO customers VALUES (1,'Alice');
INSERT INTO customers VALUES (2,'Bob');
INSERT INTO customers VALUES (3,'Charlie');
CREATE TABLE orders (id INTEGER, customer_id INTEGER, order_date TEXT);
INSERT INTO orders VALUES (1,1,'2024-01-10');
INSERT INTO orders VALUES (2,2,'2024-02-15');
INSERT INTO orders VALUES (3,3,'2024-01-25');
INSERT INTO orders VALUES (4,2,'2024-03-01');$s$,
  '[{"name":"Bob"}]',
  $q$SELECT name FROM customers c WHERE EXISTS (SELECT 1 FROM orders WHERE customer_id = c.id AND order_date > '2024-02-01');$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Conditional Revenue Count',
  'The `sales` table has `rep`, `category`, and `amount`. Return each **rep** with `high_value_count` (orders > 200) and `low_value_count` (orders <= 200).',
  'Medium', 'Aggregations', 20, 150,
  $s$CREATE TABLE sales (id INTEGER, rep TEXT, category TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Alice','Electronics',500);
INSERT INTO sales VALUES (2,'Alice','Books',150);
INSERT INTO sales VALUES (3,'Alice','Electronics',300);
INSERT INTO sales VALUES (4,'Bob','Books',100);
INSERT INTO sales VALUES (5,'Bob','Electronics',250);$s$,
  '[{"rep":"Alice","high_value_count":2,"low_value_count":1},{"rep":"Bob","high_value_count":1,"low_value_count":1}]',
  $q$SELECT rep, COUNT(CASE WHEN amount > 200 THEN 1 END) AS high_value_count, COUNT(CASE WHEN amount <= 200 THEN 1 END) AS low_value_count FROM sales GROUP BY rep;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Revenue Growth Rate',
  'The `monthly_revenue` table has `month` and `revenue`. Return **month**, **revenue**, and **growth_pct** (percentage change from previous month, rounded to 1 decimal, NULL for first month).',
  'Medium', 'Aggregations', 20, 150,
  $s$CREATE TABLE monthly_revenue (id INTEGER, month TEXT, revenue REAL);
INSERT INTO monthly_revenue VALUES (1,'Jan',10000);
INSERT INTO monthly_revenue VALUES (2,'Feb',12000);
INSERT INTO monthly_revenue VALUES (3,'Mar',11000);
INSERT INTO monthly_revenue VALUES (4,'Apr',14000);$s$,
  '[{"month":"Jan","revenue":10000,"growth_pct":null},{"month":"Feb","revenue":12000,"growth_pct":20},{"month":"Mar","revenue":11000,"growth_pct":-8.3},{"month":"Apr","revenue":14000,"growth_pct":27.3}]',
  $q$SELECT month, revenue, ROUND((revenue - LAG(revenue) OVER (ORDER BY id)) * 100.0 / LAG(revenue) OVER (ORDER BY id), 1) AS growth_pct FROM monthly_revenue ORDER BY id;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Derived Table Top Earners',
  'Using a subquery as derived table, return the **name** and **salary** of the top 2 earners from the `employees` table.',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice',80000);
INSERT INTO employees VALUES (2,'Bob',95000);
INSERT INTO employees VALUES (3,'Charlie',72000);
INSERT INTO employees VALUES (4,'Diana',110000);
INSERT INTO employees VALUES (5,'Eve',88000);$s$,
  '[{"name":"Diana","salary":110000},{"name":"Bob","salary":95000}]',
  $q$SELECT name, salary FROM (SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 2) AS top_earners;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Products Ordered More Than Once',
  'The `order_items` table has `product_id` and `product_name`. Return **product_name** and **order_count** for products ordered **more than once**.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE order_items (id INTEGER, product_id INTEGER, product_name TEXT);
INSERT INTO order_items VALUES (1,1,'Laptop');
INSERT INTO order_items VALUES (2,2,'Mouse');
INSERT INTO order_items VALUES (3,1,'Laptop');
INSERT INTO order_items VALUES (4,3,'Keyboard');
INSERT INTO order_items VALUES (5,2,'Mouse');
INSERT INTO order_items VALUES (6,1,'Laptop');$s$,
  '[{"product_name":"Laptop","order_count":3},{"product_name":"Mouse","order_count":2}]',
  $q$SELECT product_name, COUNT(*) AS order_count FROM order_items GROUP BY product_id, product_name HAVING COUNT(*) > 1;$q$,
  false
);

-- ============================================================
-- HARD (26 new)
-- ============================================================

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Percentile Rank',
  'The `scores` table has `student` and `score`. Return **student**, **score**, and **percentile** (PERCENT_RANK as a percentage, rounded to 0 decimal places).',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE scores (id INTEGER, student TEXT, score INTEGER);
INSERT INTO scores VALUES (1,'Alice',90);
INSERT INTO scores VALUES (2,'Bob',70);
INSERT INTO scores VALUES (3,'Charlie',80);
INSERT INTO scores VALUES (4,'Diana',60);
INSERT INTO scores VALUES (5,'Eve',100);$s$,
  '[{"student":"Diana","score":60,"percentile":0},{"student":"Bob","score":70,"percentile":25},{"student":"Charlie","score":80,"percentile":50},{"student":"Alice","score":90,"percentile":75},{"student":"Eve","score":100,"percentile":100}]',
  $q$SELECT student, score, CAST(ROUND(PERCENT_RANK() OVER (ORDER BY score) * 100, 0) AS INTEGER) AS percentile FROM scores ORDER BY score;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'First Sale per Region',
  'The `sales` table has `region`, `sale_date`, and `amount`. Return each **region**, the **first_sale_date**, and the **first_sale_amount** (the amount of the earliest sale in that region).',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE sales (id INTEGER, region TEXT, sale_date TEXT, amount REAL);
INSERT INTO sales VALUES (1,'North','2024-01-05',200);
INSERT INTO sales VALUES (2,'North','2024-01-03',150);
INSERT INTO sales VALUES (3,'South','2024-01-07',300);
INSERT INTO sales VALUES (4,'South','2024-01-02',250);
INSERT INTO sales VALUES (5,'North','2024-01-10',400);$s$,
  '[{"region":"North","first_sale_date":"2024-01-03","first_sale_amount":150},{"region":"South","first_sale_date":"2024-01-02","first_sale_amount":250}]',
  $q$SELECT DISTINCT region, FIRST_VALUE(sale_date) OVER (PARTITION BY region ORDER BY sale_date) AS first_sale_date, FIRST_VALUE(amount) OVER (PARTITION BY region ORDER BY sale_date) AS first_sale_amount FROM sales ORDER BY region;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  '3-Day Moving Average',
  'The `daily_sales` table has `day` (1-7) and `amount`. Return **day**, **amount**, and **moving_avg** (3-day moving average up to and including current day, rounded to 2 decimals). For days 1-2, average available rows.',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE daily_sales (id INTEGER, day INTEGER, amount REAL);
INSERT INTO daily_sales VALUES (1,1,100);
INSERT INTO daily_sales VALUES (2,2,200);
INSERT INTO daily_sales VALUES (3,3,150);
INSERT INTO daily_sales VALUES (4,4,300);
INSERT INTO daily_sales VALUES (5,5,250);$s$,
  '[{"day":1,"amount":100,"moving_avg":100},{"day":2,"amount":200,"moving_avg":150},{"day":3,"amount":150,"moving_avg":150},{"day":4,"amount":300,"moving_avg":216.67},{"day":5,"amount":250,"moving_avg":233.33}]',
  $q$SELECT day, amount, ROUND(AVG(amount) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg FROM daily_sales ORDER BY day;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Salary Quartiles',
  'The `employees` table has `name` and `salary`. Return **name**, **salary**, and **quartile** (1-4, using NTILE(4) ordered by salary ascending).',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice',50000);
INSERT INTO employees VALUES (2,'Bob',60000);
INSERT INTO employees VALUES (3,'Charlie',70000);
INSERT INTO employees VALUES (4,'Diana',80000);
INSERT INTO employees VALUES (5,'Eve',90000);
INSERT INTO employees VALUES (6,'Frank',100000);
INSERT INTO employees VALUES (7,'Grace',110000);
INSERT INTO employees VALUES (8,'Heidi',120000);$s$,
  '[{"name":"Alice","salary":50000,"quartile":1},{"name":"Bob","salary":60000,"quartile":1},{"name":"Charlie","salary":70000,"quartile":2},{"name":"Diana","salary":80000,"quartile":2},{"name":"Eve","salary":90000,"quartile":3},{"name":"Frank","salary":100000,"quartile":3},{"name":"Grace","salary":110000,"quartile":4},{"name":"Heidi","salary":120000,"quartile":4}]',
  $q$SELECT name, salary, NTILE(4) OVER (ORDER BY salary) AS quartile FROM employees ORDER BY salary;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Difference from Dept Average',
  'The `employees` table has `name`, `department`, and `salary`. Return **name**, **department**, **salary**, and **diff_from_avg** (salary minus department average, rounded to 0).',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, department TEXT, salary REAL);
INSERT INTO employees VALUES (1,'Alice','Engineering',90000);
INSERT INTO employees VALUES (2,'Bob','Engineering',70000);
INSERT INTO employees VALUES (3,'Charlie','Marketing',60000);
INSERT INTO employees VALUES (4,'Diana','Marketing',80000);
INSERT INTO employees VALUES (5,'Eve','Engineering',80000);$s$,
  '[{"name":"Alice","department":"Engineering","salary":90000,"diff_from_avg":10000},{"name":"Bob","department":"Engineering","salary":70000,"diff_from_avg":-10000},{"name":"Charlie","department":"Marketing","salary":60000,"diff_from_avg":-10000},{"name":"Diana","department":"Marketing","salary":80000,"diff_from_avg":10000},{"name":"Eve","department":"Engineering","salary":80000,"diff_from_avg":0}]',
  $q$SELECT name, department, salary, CAST(ROUND(salary - AVG(salary) OVER (PARTITION BY department), 0) AS INTEGER) AS diff_from_avg FROM employees;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Top N per Group',
  'The `products` table has `category`, `name`, and `sales`. Return the **top 2** products by sales within each category. Show **category**, **name**, **sales**, and **rank**.',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE products (id INTEGER, category TEXT, name TEXT, sales INTEGER);
INSERT INTO products VALUES (1,'Electronics','Laptop',500);
INSERT INTO products VALUES (2,'Electronics','Phone',800);
INSERT INTO products VALUES (3,'Electronics','Tablet',300);
INSERT INTO products VALUES (4,'Clothing','Shirt',200);
INSERT INTO products VALUES (5,'Clothing','Pants',350);
INSERT INTO products VALUES (6,'Clothing','Jacket',150);$s$,
  '[{"category":"Clothing","name":"Pants","sales":350,"rank":1},{"category":"Clothing","name":"Shirt","sales":200,"rank":2},{"category":"Electronics","name":"Phone","sales":800,"rank":1},{"category":"Electronics","name":"Laptop","sales":500,"rank":2}]',
  $q$SELECT category, name, sales, rank FROM (SELECT category, name, sales, RANK() OVER (PARTITION BY category ORDER BY sales DESC) AS rank FROM products) ranked WHERE rank <= 2 ORDER BY category, rank;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Consecutive Days Active',
  'The `logins` table has `user_id` and `login_date`. Using window functions, identify if each login is part of a consecutive streak. Return **user_id**, **login_date**, and **streak_group** (a number that increments when a streak breaks — use DATE subtraction trick).',
  'Hard', 'Window Functions', 30, 180,
  $s$CREATE TABLE logins (id INTEGER, user_id INTEGER, login_date TEXT);
INSERT INTO logins VALUES (1,1,'2024-01-01');
INSERT INTO logins VALUES (2,1,'2024-01-02');
INSERT INTO logins VALUES (3,1,'2024-01-03');
INSERT INTO logins VALUES (4,1,'2024-01-05');
INSERT INTO logins VALUES (5,1,'2024-01-06');$s$,
  '[{"user_id":1,"login_date":"2024-01-01","streak_group":1},{"user_id":1,"login_date":"2024-01-02","streak_group":1},{"user_id":1,"login_date":"2024-01-03","streak_group":1},{"user_id":1,"login_date":"2024-01-05","streak_group":2},{"user_id":1,"login_date":"2024-01-06","streak_group":2}]',
  $q$SELECT user_id, login_date, DENSE_RANK() OVER (PARTITION BY user_id ORDER BY DATE(login_date, '-' || (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) || ' days'))) AS streak_group FROM logins ORDER BY login_date;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Multi-Step CTE Pipeline',
  'The `transactions` table has `user_id`, `category`, and `amount`. Using two CTEs: first compute **per-user total** spend, then compute the **overall average** of those totals. Return **user_id** and **total_spent** for users above the overall average.',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE transactions (id INTEGER, user_id INTEGER, category TEXT, amount REAL);
INSERT INTO transactions VALUES (1,1,'Food',50);
INSERT INTO transactions VALUES (2,1,'Tech',200);
INSERT INTO transactions VALUES (3,2,'Food',30);
INSERT INTO transactions VALUES (4,2,'Tech',100);
INSERT INTO transactions VALUES (5,3,'Food',80);
INSERT INTO transactions VALUES (6,3,'Tech',500);
INSERT INTO transactions VALUES (7,4,'Food',20);$s$,
  '[{"user_id":3,"total_spent":580}]',
  $q$WITH user_totals AS (SELECT user_id, SUM(amount) AS total_spent FROM transactions GROUP BY user_id), avg_total AS (SELECT AVG(total_spent) AS avg_spent FROM user_totals) SELECT user_id, total_spent FROM user_totals, avg_total WHERE total_spent > avg_spent;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'CTE with Window Function',
  'The `sales` table has `rep`, `month`, and `amount`. Using a CTE, compute each rep''s monthly total, then use a window function to add a **running_total** per rep. Return **rep**, **month**, **monthly_total**, and **running_total**.',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE sales (id INTEGER, rep TEXT, month TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Alice','Jan',300);
INSERT INTO sales VALUES (2,'Alice','Jan',200);
INSERT INTO sales VALUES (3,'Alice','Feb',400);
INSERT INTO sales VALUES (4,'Bob','Jan',500);
INSERT INTO sales VALUES (5,'Bob','Feb',300);$s$,
  '[{"rep":"Alice","month":"Jan","monthly_total":500,"running_total":500},{"rep":"Alice","month":"Feb","monthly_total":400,"running_total":900},{"rep":"Bob","month":"Jan","monthly_total":500,"running_total":500},{"rep":"Bob","month":"Feb","monthly_total":300,"running_total":800}]',
  $q$WITH monthly AS (SELECT rep, month, SUM(amount) AS monthly_total FROM sales GROUP BY rep, month) SELECT rep, month, monthly_total, SUM(monthly_total) OVER (PARTITION BY rep ORDER BY month) AS running_total FROM monthly ORDER BY rep, month;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Churn Detection CTE',
  'The `subscriptions` table has `customer_id`, `customer_name`, `start_date`, and `end_date` (NULL if active). Using CTEs, find customers who churned (end_date IS NOT NULL) and whose subscription lasted **fewer than 90 days**. Return **customer_name** and **days_active**.',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE subscriptions (id INTEGER, customer_id INTEGER, customer_name TEXT, start_date TEXT, end_date TEXT);
INSERT INTO subscriptions VALUES (1,1,'Alice','2024-01-01','2024-03-15');
INSERT INTO subscriptions VALUES (2,2,'Bob','2024-01-01',NULL);
INSERT INTO subscriptions VALUES (3,3,'Charlie','2024-01-01','2024-01-30');
INSERT INTO subscriptions VALUES (4,4,'Diana','2024-01-01','2024-06-01');$s$,
  '[{"customer_name":"Charlie","days_active":29}]',
  $q$WITH churned AS (SELECT customer_name, CAST((julianday(end_date) - julianday(start_date)) AS INTEGER) AS days_active FROM subscriptions WHERE end_date IS NOT NULL) SELECT customer_name, days_active FROM churned WHERE days_active < 90;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Budget Allocation CTE',
  'The `projects` table has `dept`, `project`, and `cost`. The `budgets` table has `dept` and `budget`. Using a CTE for project totals per dept, join to budgets and return **dept**, **total_cost**, **budget**, and **remaining** (budget - total_cost).',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE projects (id INTEGER, dept TEXT, project TEXT, cost REAL);
INSERT INTO projects VALUES (1,'Engineering','API',50000);
INSERT INTO projects VALUES (2,'Engineering','UI',30000);
INSERT INTO projects VALUES (3,'Marketing','Campaign',20000);
INSERT INTO projects VALUES (4,'Marketing','SEO',15000);
CREATE TABLE budgets (dept TEXT, budget REAL);
INSERT INTO budgets VALUES ('Engineering',100000);
INSERT INTO budgets VALUES ('Marketing',40000);$s$,
  '[{"dept":"Engineering","total_cost":80000,"budget":100000,"remaining":20000},{"dept":"Marketing","total_cost":35000,"budget":40000,"remaining":5000}]',
  $q$WITH dept_costs AS (SELECT dept, SUM(cost) AS total_cost FROM projects GROUP BY dept) SELECT d.dept, d.total_cost, b.budget, b.budget - d.total_cost AS remaining FROM dept_costs d JOIN budgets b ON d.dept = b.dept;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Recursive Depth CTE',
  'The `categories` table has `id`, `name`, and `parent_id`. Using a recursive CTE, return each **category name** and its **depth** (0 for root, 1 for children, 2 for grandchildren), ordered by depth then name.',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE categories (id INTEGER, name TEXT, parent_id INTEGER);
INSERT INTO categories VALUES (1,'Electronics',NULL);
INSERT INTO categories VALUES (2,'Clothing',NULL);
INSERT INTO categories VALUES (3,'Phones',1);
INSERT INTO categories VALUES (4,'Laptops',1);
INSERT INTO categories VALUES (5,'Shirts',2);
INSERT INTO categories VALUES (6,'Smartphones',3);$s$,
  '[{"name":"Clothing","depth":0},{"name":"Electronics","depth":0},{"name":"Laptops","depth":1},{"name":"Phones","depth":1},{"name":"Shirts","depth":1},{"name":"Smartphones","depth":2}]',
  $q$WITH RECURSIVE cat_tree AS (SELECT id, name, parent_id, 0 AS depth FROM categories WHERE parent_id IS NULL UNION ALL SELECT c.id, c.name, c.parent_id, ct.depth + 1 FROM categories c JOIN cat_tree ct ON c.parent_id = ct.id) SELECT name, depth FROM cat_tree ORDER BY depth, name;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Customers With Multiple Product Types',
  'The `orders` table has `customer_id`, `customer_name`, and `category`. Return **customer_name** and **category_count** for customers who have ordered from **3 or more** distinct categories.',
  'Hard', 'Subqueries', 30, 180,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, category TEXT);
INSERT INTO orders VALUES (1,1,'Alice','Electronics');
INSERT INTO orders VALUES (2,1,'Alice','Books');
INSERT INTO orders VALUES (3,1,'Alice','Clothing');
INSERT INTO orders VALUES (4,2,'Bob','Electronics');
INSERT INTO orders VALUES (5,2,'Bob','Books');
INSERT INTO orders VALUES (6,3,'Charlie','Electronics');
INSERT INTO orders VALUES (7,3,'Charlie','Books');
INSERT INTO orders VALUES (8,3,'Charlie','Clothing');
INSERT INTO orders VALUES (9,3,'Charlie','Food');$s$,
  '[{"customer_name":"Alice","category_count":3},{"customer_name":"Charlie","category_count":4}]',
  $q$SELECT customer_name, COUNT(DISTINCT category) AS category_count FROM orders GROUP BY customer_id, customer_name HAVING COUNT(DISTINCT category) >= 3;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Employees Earning More Than Manager',
  'The `employees` table has `id`, `name`, `salary`, and `manager_id`. Return the **name** and **salary** of employees who earn **more than their manager**.',
  'Hard', 'Subqueries', 30, 180,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL, manager_id INTEGER);
INSERT INTO employees VALUES (1,'Alice',120000,NULL);
INSERT INTO employees VALUES (2,'Bob',95000,1);
INSERT INTO employees VALUES (3,'Charlie',130000,1);
INSERT INTO employees VALUES (4,'Diana',85000,2);
INSERT INTO employees VALUES (5,'Eve',100000,2);$s$,
  '[{"name":"Charlie","salary":130000},{"name":"Eve","salary":100000}]',
  $q$SELECT e.name, e.salary FROM employees e WHERE e.manager_id IS NOT NULL AND e.salary > (SELECT salary FROM employees WHERE id = e.manager_id);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Products in All Orders',
  'The `orders` table has `id`. The `order_items` table has `order_id` and `product_id`. The `products` table has `id` and `name`. Return **product names** that appear in **every** order.',
  'Hard', 'Subqueries', 30, 180,
  $s$CREATE TABLE orders (id INTEGER);
INSERT INTO orders VALUES (1);
INSERT INTO orders VALUES (2);
INSERT INTO orders VALUES (3);
CREATE TABLE products (id INTEGER, name TEXT);
INSERT INTO products VALUES (1,'Widget');
INSERT INTO products VALUES (2,'Gadget');
INSERT INTO products VALUES (3,'Gizmo');
CREATE TABLE order_items (id INTEGER, order_id INTEGER, product_id INTEGER);
INSERT INTO order_items VALUES (1,1,1);
INSERT INTO order_items VALUES (2,1,2);
INSERT INTO order_items VALUES (3,2,1);
INSERT INTO order_items VALUES (4,2,3);
INSERT INTO order_items VALUES (5,3,1);
INSERT INTO order_items VALUES (6,3,2);$s$,
  '[{"name":"Widget"}]',
  $q$SELECT p.name FROM products p WHERE NOT EXISTS (SELECT id FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_items WHERE order_id = o.id AND product_id = p.id));$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Gaps in Order Sequence',
  'The `orders` table has `id` (sequential integers). Find **missing IDs** in the sequence. Return each **missing_id**.',
  'Hard', 'Subqueries', 30, 180,
  $s$CREATE TABLE orders (id INTEGER);
INSERT INTO orders VALUES (1);
INSERT INTO orders VALUES (2);
INSERT INTO orders VALUES (4);
INSERT INTO orders VALUES (5);
INSERT INTO orders VALUES (8);$s$,
  '[{"missing_id":3},{"missing_id":6},{"missing_id":7}]',
  $q$WITH RECURSIVE seq(n) AS (SELECT MIN(id) FROM orders UNION ALL SELECT n+1 FROM seq WHERE n < (SELECT MAX(id) FROM orders)) SELECT n AS missing_id FROM seq WHERE n NOT IN (SELECT id FROM orders) ORDER BY n;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Pivot Sales by Quarter',
  'The `sales` table has `product`, `quarter` (Q1-Q4), and `amount`. Return each **product** with columns **Q1**, **Q2**, **Q3**, **Q4** showing total sales per quarter (0 if none).',
  'Hard', 'Aggregations', 30, 180,
  $s$CREATE TABLE sales (id INTEGER, product TEXT, quarter TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Widget','Q1',100);
INSERT INTO sales VALUES (2,'Widget','Q2',200);
INSERT INTO sales VALUES (3,'Widget','Q3',150);
INSERT INTO sales VALUES (4,'Widget','Q4',300);
INSERT INTO sales VALUES (5,'Gadget','Q1',250);
INSERT INTO sales VALUES (6,'Gadget','Q3',400);$s$,
  '[{"product":"Gadget","Q1":250,"Q2":0,"Q3":400,"Q4":0},{"product":"Widget","Q1":100,"Q2":200,"Q3":150,"Q4":300}]',
  $q$SELECT product, SUM(CASE WHEN quarter='Q1' THEN amount ELSE 0 END) AS Q1, SUM(CASE WHEN quarter='Q2' THEN amount ELSE 0 END) AS Q2, SUM(CASE WHEN quarter='Q3' THEN amount ELSE 0 END) AS Q3, SUM(CASE WHEN quarter='Q4' THEN amount ELSE 0 END) AS Q4 FROM sales GROUP BY product ORDER BY product;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Category Share of Total Revenue',
  'The `sales` table has `category` and `amount`. Return each **category**, **total_sales**, and **share_pct** (% of grand total, rounded to 1 decimal), ordered by share_pct descending.',
  'Hard', 'Aggregations', 30, 180,
  $s$CREATE TABLE sales (id INTEGER, category TEXT, amount REAL);
INSERT INTO sales VALUES (1,'Electronics',800);
INSERT INTO sales VALUES (2,'Electronics',400);
INSERT INTO sales VALUES (3,'Clothing',300);
INSERT INTO sales VALUES (4,'Books',200);
INSERT INTO sales VALUES (5,'Books',100);$s$,
  '[{"category":"Electronics","total_sales":1200,"share_pct":66.7},{"category":"Clothing","total_sales":300,"share_pct":16.7},{"category":"Books","total_sales":300,"share_pct":16.7}]',
  $q$SELECT category, SUM(amount) AS total_sales, ROUND(SUM(amount) * 100.0 / (SELECT SUM(amount) FROM sales), 1) AS share_pct FROM sales GROUP BY category ORDER BY share_pct DESC;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Non-Equi Join Price Bands',
  'The `orders` table has `id`, `customer`, and `amount`. The `price_bands` table has `band_name`, `min_amount`, and `max_amount`. Return each order''s **customer**, **amount**, and **band_name**.',
  'Hard', 'JOINs', 30, 180,
  $s$CREATE TABLE orders (id INTEGER, customer TEXT, amount REAL);
INSERT INTO orders VALUES (1,'Alice',150);
INSERT INTO orders VALUES (2,'Bob',450);
INSERT INTO orders VALUES (3,'Charlie',850);
CREATE TABLE price_bands (band_name TEXT, min_amount REAL, max_amount REAL);
INSERT INTO price_bands VALUES ('Low',0,199.99);
INSERT INTO price_bands VALUES ('Medium',200,499.99);
INSERT INTO price_bands VALUES ('High',500,9999);$s$,
  '[{"customer":"Alice","amount":150,"band_name":"Low"},{"customer":"Bob","amount":450,"band_name":"Medium"},{"customer":"Charlie","amount":850,"band_name":"High"}]',
  $q$SELECT o.customer, o.amount, pb.band_name FROM orders o JOIN price_bands pb ON o.amount BETWEEN pb.min_amount AND pb.max_amount;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Multi-Level Manager Hierarchy',
  'The `employees` table has `id`, `name`, and `manager_id`. Using a recursive CTE, return each employee''s **name** and the **full chain** from root to their manager (as a slash-separated **path**). Include the employee in the path.',
  'Hard', 'JOINs', 30, 180,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, manager_id INTEGER);
INSERT INTO employees VALUES (1,'CEO',NULL);
INSERT INTO employees VALUES (2,'VP Eng',1);
INSERT INTO employees VALUES (3,'Manager',2);
INSERT INTO employees VALUES (4,'Dev',3);$s$,
  '[{"name":"CEO","path":"CEO"},{"name":"VP Eng","path":"CEO/VP Eng"},{"name":"Manager","path":"CEO/VP Eng/Manager"},{"name":"Dev","path":"CEO/VP Eng/Manager/Dev"}]',
  $q$WITH RECURSIVE tree AS (SELECT id, name, manager_id, name AS path FROM employees WHERE manager_id IS NULL UNION ALL SELECT e.id, e.name, e.manager_id, t.path || '/' || e.name FROM employees e JOIN tree t ON e.manager_id = t.id) SELECT name, path FROM tree ORDER BY path;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Customers Active Every Month',
  'The `orders` table has `customer_id`, `customer_name`, and `month` (1-3). Return **customer_name** of customers who placed at least one order in **every** month (1, 2, and 3).',
  'Hard', 'JOINs', 30, 180,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, month INTEGER);
INSERT INTO orders VALUES (1,1,'Alice',1);
INSERT INTO orders VALUES (2,1,'Alice',2);
INSERT INTO orders VALUES (3,1,'Alice',3);
INSERT INTO orders VALUES (4,2,'Bob',1);
INSERT INTO orders VALUES (5,2,'Bob',2);
INSERT INTO orders VALUES (6,3,'Charlie',1);
INSERT INTO orders VALUES (7,3,'Charlie',2);
INSERT INTO orders VALUES (8,3,'Charlie',3);$s$,
  '[{"customer_name":"Alice"},{"customer_name":"Charlie"}]',
  $q$SELECT customer_name FROM orders GROUP BY customer_id, customer_name HAVING COUNT(DISTINCT month) = 3;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Complex HAVING with Subquery',
  'The `orders` table has `customer_id`, `customer_name`, and `amount`. Return **customer_name** and **avg_order** (average order amount) for customers whose average order is above the **median** order amount. Use a subquery for the median.',
  'Hard', 'Grouping', 30, 180,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, amount REAL);
INSERT INTO orders VALUES (1,1,'Alice',100);
INSERT INTO orders VALUES (2,1,'Alice',200);
INSERT INTO orders VALUES (3,2,'Bob',300);
INSERT INTO orders VALUES (4,2,'Bob',400);
INSERT INTO orders VALUES (5,3,'Charlie',50);
INSERT INTO orders VALUES (6,3,'Charlie',80);$s$,
  '[{"customer_name":"Bob","avg_order":350}]',
  $q$SELECT customer_name, AVG(amount) AS avg_order FROM orders GROUP BY customer_id, customer_name HAVING AVG(amount) > (SELECT AVG(amount) FROM orders);$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Classify and Aggregate',
  'The `employees` table has `name`, `salary`, and `department`. Using CASE, classify each employee as `''Junior''` (salary < 70000), `''Mid''` (70000-90000), `''Senior''` (> 90000). Return each **level** and its **headcount**, ordered by headcount desc.',
  'Hard', 'Grouping', 30, 180,
  $s$CREATE TABLE employees (id INTEGER, name TEXT, salary REAL, department TEXT);
INSERT INTO employees VALUES (1,'Alice',65000,'Engineering');
INSERT INTO employees VALUES (2,'Bob',80000,'Engineering');
INSERT INTO employees VALUES (3,'Charlie',95000,'Marketing');
INSERT INTO employees VALUES (4,'Diana',72000,'Marketing');
INSERT INTO employees VALUES (5,'Eve',55000,'HR');
INSERT INTO employees VALUES (6,'Frank',105000,'Engineering');$s$,
  '[{"level":"Mid","headcount":2},{"level":"Junior","headcount":2},{"level":"Senior","headcount":2}]',
  $q$SELECT CASE WHEN salary < 70000 THEN 'Junior' WHEN salary <= 90000 THEN 'Mid' ELSE 'Senior' END AS level, COUNT(*) AS headcount FROM employees GROUP BY level ORDER BY headcount DESC;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Orders Per Day of Week',
  'The `orders` table has `id` and `order_date`. Return each **day_of_week** (0=Sunday...6=Saturday via `strftime(''%w'', order_date)`) and **order_count**, ordered by day_of_week.',
  'Hard', 'Grouping', 30, 180,
  $s$CREATE TABLE orders (id INTEGER, order_date TEXT);
INSERT INTO orders VALUES (1,'2024-01-01');
INSERT INTO orders VALUES (2,'2024-01-02');
INSERT INTO orders VALUES (3,'2024-01-03');
INSERT INTO orders VALUES (4,'2024-01-08');
INSERT INTO orders VALUES (5,'2024-01-09');
INSERT INTO orders VALUES (6,'2024-01-10');$s$,
  '[{"day_of_week":"1","order_count":2},{"day_of_week":"2","order_count":2},{"day_of_week":"3","order_count":2}]',
  $q$SELECT strftime('%w', order_date) AS day_of_week, COUNT(*) AS order_count FROM orders GROUP BY day_of_week ORDER BY day_of_week;$q$,
  true
);

-- ============================================================
-- 5 additional MEDIUM to reach 34 new total
-- ============================================================

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Second Order for Each Customer',
  'The `orders` table has `customer_id`, `customer_name`, `order_date`, and `amount`. Return the **customer_name** and **amount** of each customer''s **second order** (by date). Exclude customers with fewer than 2 orders.',
  'Medium', 'Window Functions', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, customer_name TEXT, order_date TEXT, amount REAL);
INSERT INTO orders VALUES (1,1,'Alice','2024-01-05',100);
INSERT INTO orders VALUES (2,1,'Alice','2024-01-10',200);
INSERT INTO orders VALUES (3,1,'Alice','2024-01-15',300);
INSERT INTO orders VALUES (4,2,'Bob','2024-01-03',150);
INSERT INTO orders VALUES (5,2,'Bob','2024-01-12',250);
INSERT INTO orders VALUES (6,3,'Charlie','2024-01-07',180);$s$,
  '[{"customer_name":"Alice","amount":200},{"customer_name":"Bob","amount":250}]',
  $q$SELECT customer_name, amount FROM (SELECT customer_name, amount, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn FROM orders) ranked WHERE rn = 2;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Price Range Buckets',
  'The `products` table has `name` and `price`. Return each **bucket** (`''<10''`, `''10-50''`, `''50+''`) and its **product_count**, ordered by bucket.',
  'Medium', 'Grouping', 20, 150,
  $s$CREATE TABLE products (id INTEGER, name TEXT, price REAL);
INSERT INTO products VALUES (1,'Pen',1.99);
INSERT INTO products VALUES (2,'Notebook',12.99);
INSERT INTO products VALUES (3,'Backpack',45.00);
INSERT INTO products VALUES (4,'Headphones',79.99);
INSERT INTO products VALUES (5,'Cable',8.99);
INSERT INTO products VALUES (6,'Desk',199.99);$s$,
  '[{"bucket":"<10","product_count":2},{"bucket":"10-50","product_count":2},{"bucket":"50+","product_count":2}]',
  $q$SELECT CASE WHEN price < 10 THEN '<10' WHEN price <= 50 THEN '10-50' ELSE '50+' END AS bucket, COUNT(*) AS product_count FROM products GROUP BY bucket ORDER BY bucket;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Duplicate Email Detection',
  'The `users` table has `id`, `name`, and `email`. Return **email** addresses that appear **more than once**, along with the **count**.',
  'Medium', 'Subqueries', 20, 150,
  $s$CREATE TABLE users (id INTEGER, name TEXT, email TEXT);
INSERT INTO users VALUES (1,'Alice','alice@example.com');
INSERT INTO users VALUES (2,'Bob','bob@example.com');
INSERT INTO users VALUES (3,'Charlie','alice@example.com');
INSERT INTO users VALUES (4,'Diana','diana@example.com');
INSERT INTO users VALUES (5,'Eve','bob@example.com');$s$,
  '[{"email":"alice@example.com","count":2},{"email":"bob@example.com","count":2}]',
  $q$SELECT email, COUNT(*) AS count FROM users GROUP BY email HAVING COUNT(*) > 1;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Three-CTE Revenue Analysis',
  'The `orders` table has `customer_id`, `category`, and `amount`. Using CTEs, compute (1) total per customer, (2) total per category, then return customers whose spend in any single category exceeds their **own average category spend**. Return **customer_id** and **category** and **cat_total**.',
  'Medium', 'CTEs', 20, 150,
  $s$CREATE TABLE orders (id INTEGER, customer_id INTEGER, category TEXT, amount REAL);
INSERT INTO orders VALUES (1,1,'Food',50);
INSERT INTO orders VALUES (2,1,'Tech',300);
INSERT INTO orders VALUES (3,1,'Food',80);
INSERT INTO orders VALUES (4,2,'Tech',100);
INSERT INTO orders VALUES (5,2,'Books',150);
INSERT INTO orders VALUES (6,2,'Tech',200);$s$,
  '[{"customer_id":1,"category":"Tech","cat_total":300},{"customer_id":2,"category":"Tech","cat_total":300}]',
  $q$WITH cat_totals AS (SELECT customer_id, category, SUM(amount) AS cat_total FROM orders GROUP BY customer_id, category), cust_avgs AS (SELECT customer_id, AVG(cat_total) AS avg_cat FROM cat_totals GROUP BY customer_id) SELECT c.customer_id, c.category, c.cat_total FROM cat_totals c JOIN cust_avgs a ON c.customer_id = a.customer_id WHERE c.cat_total > a.avg_cat;$q$,
  false
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Customer Lifetime Value',
  'The `orders` table has `customer_id` and `amount`. The `customers` table has `id`, `name`, and `signup_date`. Return **name**, **total_spent**, and **order_count** for all customers, including those with no orders (show 0 for both). Order by total_spent desc.',
  'Medium', 'JOINs', 20, 150,
  $s$CREATE TABLE customers (id INTEGER, name TEXT, signup_date TEXT);
INSERT INTO customers VALUES (1,'Alice','2023-01-01');
INSERT INTO customers VALUES (2,'Bob','2023-02-01');
INSERT INTO customers VALUES (3,'Charlie','2023-03-01');
CREATE TABLE orders (id INTEGER, customer_id INTEGER, amount REAL);
INSERT INTO orders VALUES (1,1,200);
INSERT INTO orders VALUES (2,1,350);
INSERT INTO orders VALUES (3,2,500);$s$,
  '[{"name":"Alice","total_spent":550,"order_count":2},{"name":"Bob","total_spent":500,"order_count":1},{"name":"Charlie","total_spent":0,"order_count":0}]',
  $q$SELECT c.name, COALESCE(SUM(o.amount),0) AS total_spent, COUNT(o.id) AS order_count FROM customers c LEFT JOIN orders o ON c.id = o.customer_id GROUP BY c.id, c.name ORDER BY total_spent DESC;$q$,
  true
);

-- ============================================================
-- 2 additional HARD to reach 26 new total
-- ============================================================

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Cohort Week-1 Retention',
  'The `events` table has `user_id`, `event_date`, and `event_type`. The signup is `''signup''` and activity is `''active''`. Return each **user_id** and whether they were **retained** (had an active event within 7 days of signup): `''Yes''` or `''No''`.',
  'Hard', 'CTEs', 30, 180,
  $s$CREATE TABLE events (id INTEGER, user_id INTEGER, event_date TEXT, event_type TEXT);
INSERT INTO events VALUES (1,1,'2024-01-01','signup');
INSERT INTO events VALUES (2,1,'2024-01-05','active');
INSERT INTO events VALUES (3,2,'2024-01-01','signup');
INSERT INTO events VALUES (4,2,'2024-01-20','active');
INSERT INTO events VALUES (5,3,'2024-01-01','signup');$s$,
  '[{"user_id":1,"retained":"Yes"},{"user_id":2,"retained":"No"},{"user_id":3,"retained":"No"}]',
  $q$WITH signups AS (SELECT user_id, event_date AS signup_date FROM events WHERE event_type = 'signup'), activity AS (SELECT user_id, MIN(event_date) AS first_active FROM events WHERE event_type = 'active' GROUP BY user_id) SELECT s.user_id, CASE WHEN julianday(a.first_active) - julianday(s.signup_date) <= 7 THEN 'Yes' ELSE 'No' END AS retained FROM signups s LEFT JOIN activity a ON s.user_id = a.user_id ORDER BY s.user_id;$q$,
  true
);

INSERT INTO public.questions (title, description, difficulty, concept, points, time_limit_sec, schema_sql, expected_output, solution_sql, ordered_output) VALUES (
  'Pairs of Complementary Products',
  'The `order_items` table has `order_id` and `product_id`. The `products` table has `id` and `name`. Find all **pairs** of products that appear together in the same order. Return **product_a**, **product_b**, and **co_order_count** (times they appear together), where product_a name < product_b name alphabetically.',
  'Hard', 'JOINs', 30, 180,
  $s$CREATE TABLE products (id INTEGER, name TEXT);
INSERT INTO products VALUES (1,'Keyboard');
INSERT INTO products VALUES (2,'Mouse');
INSERT INTO products VALUES (3,'Monitor');
CREATE TABLE order_items (id INTEGER, order_id INTEGER, product_id INTEGER);
INSERT INTO order_items VALUES (1,1,1);
INSERT INTO order_items VALUES (2,1,2);
INSERT INTO order_items VALUES (3,2,1);
INSERT INTO order_items VALUES (4,2,2);
INSERT INTO order_items VALUES (5,2,3);
INSERT INTO order_items VALUES (6,3,2);
INSERT INTO order_items VALUES (7,3,3);$s$,
  '[{"product_a":"Keyboard","product_b":"Monitor","co_order_count":1},{"product_a":"Keyboard","product_b":"Mouse","co_order_count":2},{"product_a":"Monitor","product_b":"Mouse","co_order_count":2}]',
  $q$SELECT p1.name AS product_a, p2.name AS product_b, COUNT(*) AS co_order_count FROM order_items oi1 JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id JOIN products p1 ON oi1.product_id = p1.id JOIN products p2 ON oi2.product_id = p2.id GROUP BY p1.name, p2.name ORDER BY p1.name, p2.name;$q$,
  true
);
