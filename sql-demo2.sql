
-- ==========================================
-- 1. DATABASE SETUP
-- ==========================================

DROP DATABASE IF EXISTS sql_training;
CREATE DATABASE sql_training;
USE sql_training;

SELECT DATABASE();
SHOW DATABASES;

-- ==========================================
-- 2. CREATE DEPARTMENTS AND EMPLOYEES
-- ==========================================

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT,
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
    city VARCHAR(40),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
) ENGINE=InnoDB;

-- ==========================================
-- 3. INSERT RECORDS
-- ==========================================

INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'IT'),
(2, 'HR'),
(3, 'Finance'),
(4, 'Sales');

INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(101, 'Asha', 1, 60000, 'Bangalore'),
(102, 'Ravi', 2, 45000, 'Mysore'),
(103, 'Neha', 1, 75000, 'Bangalore'),
(104, 'Kiran', 3, 50000, 'Pune'),
(105, 'Meera', 2, 55000, 'Bangalore'),
(106, 'Arjun', NULL, 40000, NULL);

SELECT * FROM employees ORDER BY emp_id;

-- ==========================================
-- 4. CREATE EMP_SCHEMA TABLE
-- ==========================================

CREATE TABLE emp_schema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    age INT CHECK (age >= 18),
    salary DECIMAL(10,2) DEFAULT 30000.00,
    city VARCHAR(40) DEFAULT 'Bangalore'
) ENGINE=InnoDB;

SHOW TABLES;
DESCRIBE emp_schema;
SHOW CREATE TABLE emp_schema;

-- ==========================================
-- 5. ALTER TABLE OPERATIONS
-- ==========================================

ALTER TABLE emp_schema ADD phone VARCHAR(15);

ALTER TABLE emp_schema MODIFY phone VARCHAR(20);

ALTER TABLE emp_schema RENAME COLUMN phone TO mobile;

DESCRIBE emp_schema;

ALTER TABLE emp_schema
ALTER COLUMN city SET DEFAULT 'Pune';

ALTER TABLE emp_schema
ALTER COLUMN city DROP DEFAULT;

ALTER TABLE emp_schema
ADD CONSTRAINT chk_salary CHECK (salary >= 0);

ALTER TABLE emp_schema DROP CHECK chk_salary;

ALTER TABLE emp_schema DROP COLUMN mobile;

RENAME TABLE emp_schema TO emp_schema_v2;

SHOW TABLES;

RENAME TABLE emp_schema_v2 TO emp_schema;

-- ==========================================
-- 6. INSERT, COUNT AND TRUNCATE
-- ==========================================

INSERT INTO emp_schema (name, age, city)
VALUES ('Demo', 25, 'Bangalore');

SELECT COUNT(*) FROM emp_schema;

TRUNCATE TABLE emp_schema;

SELECT COUNT(*) FROM emp_schema;

-- ==========================================
-- 7. DROP TABLE
-- ==========================================

DROP TABLE emp_schema;

SHOW TABLES;

-- ==========================================
-- 8. VIEWS
-- ==========================================

CREATE VIEW high_earners AS
SELECT emp_id, emp_name, salary
FROM employees
WHERE salary >= 60000;

SELECT * FROM high_earners ORDER BY emp_id;

DROP VIEW high_earners;

-- ==========================================
-- 9. INDEXES
-- ==========================================

CREATE INDEX idx_emp_salary ON employees(salary);

SHOW INDEX FROM employees;

DROP INDEX idx_emp_salary ON employees;

-- ==========================================
-- 10. DELETE AND ROLLBACK
-- ==========================================

SELECT * FROM employees WHERE emp_id = 106;

START TRANSACTION;

DELETE FROM employees WHERE emp_id = 106;

ROLLBACK;

-- ==========================================
-- 11. INSERT TRANSACTION
-- ==========================================

START TRANSACTION;

INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (107, 'Vijay', 1, 48000, 'Bangalore');

INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(108, 'Divya', 2, 52000, 'Mysore'),
(109, 'Suman', NULL, 42000, NULL);

SELECT emp_id, emp_name, salary
FROM employees
WHERE emp_id >= 107
ORDER BY emp_id;

ROLLBACK;

-- ==========================================
-- 12. UPDATE TRANSACTION
-- ==========================================

SELECT * FROM employees WHERE emp_id = 101;

START TRANSACTION;

UPDATE employees
SET salary = 65000
WHERE emp_id = 101;

UPDATE employees
SET city = 'Mysore', dept_id = 2
WHERE emp_id = 101;

SELECT * FROM employees WHERE emp_id = 101;

ROLLBACK;

-- ==========================================
-- 13. DELETE TRANSACTION
-- ==========================================

START TRANSACTION;

DELETE FROM employees WHERE emp_id = 106;

SELECT COUNT(*) AS remaining FROM employees;

ROLLBACK;

SELECT COUNT(*) AS restored FROM employees;

-- ==========================================
-- 14. EMPLOYEE ARCHIVE
-- ==========================================

CREATE TABLE employee_archive LIKE employees;

INSERT INTO employee_archive
SELECT * FROM employees
WHERE salary >= 60000;

SELECT emp_id, emp_name
FROM employee_archive
ORDER BY emp_id;

-- ==========================================
-- 15. ON DUPLICATE KEY UPDATE
-- ==========================================

START TRANSACTION;

INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 62000, 'Bangalore')
ON DUPLICATE KEY UPDATE salary = 62000;

SELECT salary FROM employees WHERE emp_id = 101;

ROLLBACK;

-- ==========================================
-- 16. REPLACE INTO
-- ==========================================

REPLACE INTO employee_archive
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 63000, 'Bangalore');

SELECT salary
FROM employee_archive
WHERE emp_id = 101;

DROP TABLE employee_archive;

-- ==========================================
-- 17. BASIC SELECT QUERIES
-- ==========================================

SELECT * FROM employees ORDER BY emp_id;

SELECT emp_name, salary
FROM employees
ORDER BY emp_id;

SELECT emp_name AS employee,
       salary AS monthly_salary
FROM employees
ORDER BY emp_id;

SELECT DISTINCT dept_id
FROM employees
ORDER BY dept_id;

SELECT emp_name, salary * 12 AS annual_salary
FROM employees
WHERE emp_id = 101;

-- ==========================================
-- 18. WHERE CONDITIONS
-- ==========================================

SELECT emp_name
FROM employees
WHERE salary >= 55000;

SELECT emp_name
FROM employees
WHERE city = 'Bangalore' AND salary > 55000;

SELECT emp_name
FROM employees
WHERE city = 'Pune' OR city = 'Mysore';

SELECT emp_name
FROM employees
WHERE salary BETWEEN 45000 AND 55000;

SELECT emp_name
FROM employees
WHERE dept_id IN (1, 3);

SELECT emp_name
FROM employees
WHERE emp_name LIKE 'A%';

SELECT emp_name
FROM employees
WHERE dept_id IS NULL;

-- ==========================================
-- 19. ORDER BY AND LIMIT
-- ==========================================

SELECT emp_name, salary
FROM employees
ORDER BY salary DESC, emp_id ASC
LIMIT 3;

SELECT emp_name
FROM employees
ORDER BY emp_id
LIMIT 2 OFFSET 2;

-- ==========================================
-- 20. SQL FUNCTIONS
-- ==========================================

SELECT
    UPPER(emp_name),
    LOWER(city),
    CHAR_LENGTH(emp_name),
    ROUND(salary, 0)
FROM employees
WHERE emp_id = 101;

SELECT NOW() AS current_datetime,
       CURDATE() AS today;

SELECT emp_name,
       COALESCE(city, 'Unknown') AS city_name
FROM employees
WHERE emp_id = 106;

-- ==========================================
-- 21. AGGREGATE FUNCTIONS
-- ==========================================

SELECT
    COUNT(*) AS total,
    COUNT(dept_id) AS assigned,
    SUM(salary) AS total_salary,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary
FROM employees;

-- ==========================================
-- 22. GROUP BY AND HAVING
-- ==========================================

SELECT
    dept_id,
    COUNT(*) AS employee_count,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 2
ORDER BY dept_id;

-- ==========================================
-- 23. JOINS
-- ==========================================

-- INNER JOIN

SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- LEFT JOIN

SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- RIGHT JOIN

SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_id;

-- CROSS JOIN

SELECT COUNT(*) AS pairs
FROM employees CROSS JOIN departments;

-- Departments without employees

SELECT d.dept_name
FROM departments d
LEFT JOIN employees e
ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- ==========================================
-- 24. SUBQUERIES
-- ==========================================

SELECT emp_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;

SELECT emp_name
FROM employees
WHERE dept_id IN (
    SELECT dept_id
    FROM departments
    WHERE dept_name = 'IT'
);

SELECT d.dept_name
FROM departments d
WHERE EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.dept_id = d.dept_id
);

-- ==========================================
-- 25. UNION AND UNION ALL
-- ==========================================

SELECT dept_id
FROM employees
WHERE dept_id IS NOT NULL

UNION

SELECT dept_id
FROM departments
ORDER BY dept_id;

SELECT dept_id
FROM employees
WHERE dept_id IS NOT NULL

UNION ALL

SELECT dept_id
FROM departments
ORDER BY dept_id;

-- ==========================================
-- 26. FULL OUTER JOIN USING UNION
-- ==========================================

SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id

UNION ALL

SELECT e.emp_name, d.dept_name
FROM departments d
LEFT JOIN employees e
ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- ==========================================
-- 27. CTE
-- ==========================================

WITH avg_pay AS (
    SELECT AVG(salary) AS av
    FROM employees
)
SELECT e.emp_name
FROM employees e
CROSS JOIN avg_pay
WHERE e.salary > avg_pay.av;

-- ==========================================
-- 28. WINDOW FUNCTION
-- ==========================================

SELECT
    emp_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees
ORDER BY salary_rank;

-- ==========================================
-- 29. BANK ACCOUNTS
-- ==========================================

CREATE TABLE bank_accounts (
    account_id INT PRIMARY KEY,
    holder VARCHAR(40) NOT NULL,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
) ENGINE=InnoDB;

INSERT INTO bank_accounts VALUES
(1, 'Asha', 10000),
(2, 'Ravi', 5000);

-- ==========================================
-- 30. COMMIT TRANSACTION
-- ==========================================

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 2000
WHERE account_id = 1;

UPDATE bank_accounts
SET balance = balance + 2000
WHERE account_id = 2;

SELECT * FROM bank_accounts ORDER BY account_id;

COMMIT;

-- ==========================================
-- 31. ROLLBACK TRANSACTION
-- ==========================================

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 1000
WHERE account_id = 1;

ROLLBACK;

SELECT * FROM bank_accounts ORDER BY account_id;

-- ==========================================
-- 32. SAVEPOINT
-- ==========================================

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance + 500
WHERE account_id = 1;

SAVEPOINT after_deposit;

UPDATE bank_accounts
SET balance = balance - 1000
WHERE account_id = 2;

ROLLBACK TO SAVEPOINT after_deposit;

RELEASE SAVEPOINT after_deposit;

COMMIT;

SELECT * FROM bank_accounts ORDER BY account_id;

-- ==========================================
-- 33. AUTOCOMMIT
-- ==========================================

SELECT @@autocommit;

SET autocommit = 0;

UPDATE bank_accounts
SET balance = balance + 100
WHERE account_id = 1;

ROLLBACK;

SET autocommit = 1;

-- ==========================================
-- 34. TRANSACTION ISOLATION
-- ==========================================

SELECT @@transaction_isolation;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT *
FROM bank_accounts
WHERE account_id = 1
FOR UPDATE;

ROLLBACK;

-- ==========================================
-- 35. USER AND PRIVILEGES
-- ==========================================

DROP USER IF EXISTS 'sql_student_demo'@'localhost';

CREATE USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'ChangeMe_2026!';

GRANT SELECT ON sql_training.employees
TO 'sql_student_demo'@'localhost';

SHOW GRANTS FOR 'sql_student_demo'@'localhost';

-- ==========================================
-- 36. GRANT AND REVOKE
-- ==========================================

GRANT UPDATE ON sql_training.employees
TO 'sql_student_demo'@'localhost';

REVOKE UPDATE ON sql_training.employees
FROM 'sql_student_demo'@'localhost';

SHOW GRANTS FOR 'sql_student_demo'@'localhost';

-- ==========================================
-- 37. ROLES
-- ==========================================

DROP ROLE IF EXISTS 'sql_readers_demo';

CREATE ROLE 'sql_readers_demo';

GRANT SELECT ON sql_training.departments
TO 'sql_readers_demo';

GRANT 'sql_readers_demo'
TO 'sql_student_demo'@'localhost';

SET DEFAULT ROLE 'sql_readers_demo'
TO 'sql_student_demo'@'localhost';

REVOKE 'sql_readers_demo'
FROM 'sql_student_demo'@'localhost';

REVOKE SELECT ON sql_training.employees
FROM 'sql_student_demo'@'localhost';

ALTER USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'ChangeMe_2026!';

DROP USER 'sql_student_demo'@'localhost';

DROP ROLE 'sql_readers_demo';

-- ==========================================
-- 38. COMPLETE CRUD OPERATION
-- ==========================================

START TRANSACTION;

-- CREATE

INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (110, 'Priya', 1, 58000, 'Bangalore');

-- READ

SELECT *
FROM employees
WHERE emp_id = 110;

-- UPDATE

UPDATE employees
SET salary = 61000
WHERE emp_id = 110;

SELECT emp_name, salary
FROM employees
WHERE emp_id = 110;

-- DELETE

DELETE FROM employees
WHERE emp_id = 110;

SELECT COUNT(*) AS found
FROM employees
WHERE emp_id = 110;

COMMIT;

-- ==========================================
-- 39. EXPLAIN
-- ==========================================

EXPLAIN
SELECT emp_id, emp_name
FROM employees
WHERE emp_id = 101;

-- ==========================================
-- END OF SQL PRACTICE SCRIPT
-- ==========================================

SELECT * FROM employees ORDER BY emp_id;
SELECT * FROM departments ORDER BY dept_id;
SELECT * FROM bank_accounts ORDER BY account_id;