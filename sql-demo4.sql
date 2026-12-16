CREATE DATABASE IF NOT EXISTS sql_joins_lab;
USE sql_joins_lab;

-- Drop tables if re-running in a clean lab environment
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS shifts;

-- Parent table: departments
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);

-- Child table: employees
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT NULL,
    salary INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments (dept_id)
);

-- Supporting practice tables: projects and shifts
CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50) NOT NULL,
    dept_id INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments (dept_id)
);

CREATE TABLE shifts (
    shift_id INT PRIMARY KEY,
    shift_name VARCHAR(50) NOT NULL
);

-- Insert sample records (departments first due to foreign keys)
INSERT INTO departments VALUES
(10, 'IT'),
(20, 'HR'),
(30, 'Finance'),
(40, 'Sales');

INSERT INTO employees VALUES
(1, 'Asha', 10, 70000),
(2, 'Ravi', 20, 50000),
(3, 'Meena', 10, 65000),
(4, 'Kiran', NULL, 45000),
(5, 'Sneha', 30, 75000),
(6, 'Arjun', 20, 55000);

INSERT INTO projects VALUES
(101, 'Portal', 10),
(102, 'Analytics', 10),
(103, 'Payroll', 20),
(104, 'Budget', 30),
(105, 'CRM', 40);

INSERT INTO shifts VALUES
(1, 'Morning'),
(2, 'Evening');

-- Verify reference data (expected: 4 departments, 6 employees, 5 projects, 2 shifts)
SELECT * FROM departments;
SELECT * FROM employees;
SELECT * FROM projects;
SELECT * FROM shifts;


-- ----------------------------------------------------------------------------
-- PART 2: CONCEPT & SECTION EXAMPLES (Pages 3, 13-17)
-- ----------------------------------------------------------------------------

-- Page 3: Anatomy of a JOIN
SELECT e.emp_name, d.dept_name
FROM employees AS e
INNER JOIN departments AS d
ON e.dept_id = d.dept_id;

-- Page 13: ON vs WHERE - Requirement A (all departments + high-paid employees >= 60000)
SELECT d.dept_name, e.emp_name, e.salary
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id AND e.salary >= 60000
ORDER BY d.dept_id, e.emp_id;

-- Page 13: ON vs WHERE - Requirement B (only matched high-paid employees >= 60000)
SELECT d.dept_name, e.emp_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.salary >= 60000
ORDER BY d.dept_id, e.emp_id;

-- Page 14: One-to-many example (Department IT, dept_id = 10)
SELECT d.dept_name, e.emp_name
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
WHERE d.dept_id = 10
ORDER BY e.emp_id;

-- Page 14: NULL missing-value check
SELECT emp_name
FROM employees
WHERE dept_id IS NULL;

-- Page 17: Seven-step method sample (all employees with department names, highest salary first)
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.salary DESC, e.emp_id;


-- ----------------------------------------------------------------------------
-- PART 3: WORKED SOLUTIONS Q01 - Q16 (Pages 20-35)
-- ----------------------------------------------------------------------------

-- Q01. List employees with valid departments (INNER JOIN)
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- Q02. Display every employee, even if unassigned (LEFT JOIN)
SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- Q03. Display every department, even if empty (RIGHT JOIN)
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_id;

-- Q04. Find employees without departments (LEFT JOIN + IS NULL)
SELECT e.emp_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL
ORDER BY e.emp_id;

-- Q05. Find empty departments (LEFT JOIN + IS NULL)
SELECT d.dept_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL
ORDER BY d.dept_id;

-- Q06. Create a reconciliation report (FULL OUTER JOIN emulation in MySQL)
SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION ALL
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL
ORDER BY dept_name, emp_name;

-- Q07. Show employees in IT (INNER JOIN + WHERE)
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'IT'
ORDER BY e.emp_id;

-- Q08. Find high-paid employees with departments (salary > 60000)
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > 60000
ORDER BY e.salary DESC, e.emp_id;

-- Q09. Generate all employee-shift options (CROSS JOIN)
SELECT e.emp_name, s.shift_name
FROM employees e
CROSS JOIN shifts s
ORDER BY e.emp_id, s.shift_id;

-- Q10. Keep departments with no high-paid staff (salary >= 60000 in ON clause)
SELECT d.dept_name, e.emp_name, e.salary
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id AND e.salary >= 60000
ORDER BY d.dept_id, e.emp_id;

-- Q11. Count employees per department, including empty departments
SELECT d.dept_name, COUNT(e.emp_id) AS total
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY d.dept_id;

-- Q12. Find average salary per department, including empty departments
SELECT d.dept_name, ROUND(AVG(e.salary), 2) AS avg_salary
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY d.dept_id;

-- Q13. Employees and departmental projects (Two INNER JOINs)
SELECT e.emp_name, d.dept_name, p.project_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
INNER JOIN projects p ON d.dept_id = p.dept_id
ORDER BY e.emp_id, p.project_id;

-- Q14. Retain employees without projects (Two LEFT JOINs)
SELECT e.emp_name, d.dept_name, p.project_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
LEFT JOIN projects p ON d.dept_id = p.dept_id
ORDER BY e.emp_id, p.project_id;

-- Q15. Departments with at least two employees (JOIN + GROUP BY + HAVING)
SELECT d.dept_name, COUNT(e.emp_id) AS total
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING COUNT(e.emp_id) >= 2
ORDER BY d.dept_id;

-- Q16. Total salary budget for each department (LEFT JOIN + SUM + COALESCE)
SELECT d.dept_name,
       COALESCE(SUM(e.salary), 0) AS salary_total
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY d.dept_id;
