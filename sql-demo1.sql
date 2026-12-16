/*
MYSQL CRUD & SQL COMPLETE HANDBOOK
Single-script practice template based on the uploaded 32-page handbook.
Target: MySQL 8.0.16+ | Run in MySQL Workbench or mysql client.

IMPORTANT:
- This script creates/uses a training database named EmployeeDB.
- It resets only the two practice tables in EmployeeDB at the beginning.
- Run against a local practice server, never production.
- The UPDATE/DELETE examples use transactions and ROLLBACK to preserve sample data.
- Run the terminal-only export/import commands at the bottom in your system terminal,
  not in the SQL editor.
*/

CREATE DATABASE IF NOT EXISTS EmployeeDB;
USE EmployeeDB;

SELECT VERSION(), CURRENT_USER();
SHOW DATABASES;
SELECT DATABASE();

-- RESET THE TRAINING TABLES ONLY (safe to rerun this complete script)
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Department;

-- 1. CREATE TABLES AND CONSTRAINTS
CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Employee (
    eid INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age BETWEEN 18 AND 65),
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
    designation VARCHAR(50) NOT NULL,
    dept_id INT,
    manager_id INT,
    joining_date DATE NOT NULL,
    email VARCHAR(100) UNIQUE,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id),
    FOREIGN KEY (manager_id) REFERENCES Employee(eid)
) ENGINE=InnoDB;

SHOW TABLES;
DESC Employee;
SHOW CREATE TABLE Employee;

-- 2. INSERT THE SAMPLE DATASET
INSERT INTO Department VALUES
(10,'Engineering'), (20,'Quality Assurance'),
(30,'Operations'), (40,'Finance');

-- Managers first to satisfy the self-referencing foreign key
INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,joining_date,email)
VALUES
(1,'Kiran',30,60000,'Manager',10,NULL,'2021-01-10','kiran@example.com'),
(2,'Arjun',35,75000,'Manager',30,NULL,'2020-03-15','arjun@example.com');

INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,joining_date,email)
VALUES
(3,'Rahul',25,35000,'Developer',10,1,'2023-06-01','rahul@example.com'),
(4,'Priya',28,45000,'Tester',20,1,'2022-08-12','priya@example.com'),
(5,'Sneha',24,30000,'Developer',10,1,'2024-01-08',NULL),
(6,'Meera',29,50000,'Analyst',NULL,2,'2022-11-05','meera@example.com');

-- 3. INSERT EXAMPLES (ROLLBACK PRESERVES BASELINE)
START TRANSACTION;
INSERT INTO Employee (name,age,salary,designation,dept_id,joining_date)
VALUES ('Anita',26,38000,'Tester',20,'2025-01-10');
SELECT LAST_INSERT_ID() AS new_id;
ROLLBACK;

START TRANSACTION;
INSERT INTO Employee (name,age,salary,designation,joining_date)
VALUES ('Varun',25,32000,'Developer','2025-02-01'),
       ('Neha',27,42000,'Tester','2025-02-02');
SELECT ROW_COUNT() AS inserted_rows;
ROLLBACK;

CREATE TEMPORARY TABLE ManagerNames (name VARCHAR(100));
INSERT INTO ManagerNames (name)
SELECT name FROM Employee WHERE designation='Manager';
SELECT * FROM ManagerNames;
DROP TEMPORARY TABLE ManagerNames;

-- 4. BASIC SELECT / READ
SELECT * FROM Employee ORDER BY eid;
SELECT name, salary FROM Employee ORDER BY eid;
SELECT * FROM Employee WHERE eid = 3;
SELECT * FROM Employee WHERE name = 'Priya';
SELECT name AS employee_name, salary * 12 AS annual_salary
FROM Employee WHERE eid = 3;

-- 5. WHERE, COMPARISON AND LOGICAL OPERATORS
SELECT name FROM Employee WHERE salary >= 45000;
SELECT name FROM Employee WHERE age > 25 AND salary > 40000;
SELECT name FROM Employee
WHERE (designation='Manager' OR designation='Developer')
  AND salary >= 35000;
SELECT name FROM Employee WHERE NOT designation='Manager';

-- 6. BETWEEN, IN, LIKE AND DATE FILTERS
SELECT name, salary FROM Employee
WHERE salary BETWEEN 30000 AND 50000;

SELECT name, designation FROM Employee
WHERE designation IN ('Manager','Tester');

SELECT name FROM Employee WHERE name LIKE 'S%';
SELECT name FROM Employee WHERE name LIKE '%a';
SELECT name FROM Employee WHERE name LIKE '%ra%';
SELECT name FROM Employee WHERE name LIKE '_a%';

SELECT name, joining_date FROM Employee
WHERE joining_date >= '2022-01-01'
  AND joining_date < '2023-01-01';

-- 7. NULL AND BUILT-IN FUNCTIONS
SELECT name FROM Employee WHERE email IS NULL;
SELECT name FROM Employee WHERE dept_id IS NOT NULL;

SELECT name, COALESCE(email, 'Not provided') AS contact
FROM Employee WHERE eid = 5;

SELECT UPPER(name), CHAR_LENGTH(name),
       CONCAT(name, ' - ', designation) AS label
FROM Employee WHERE eid = 3;

SELECT ROUND(salary * 1.075, 2) AS proposed_salary,
       YEAR(joining_date) AS joined_year
FROM Employee WHERE eid = 3;
SELECT CURRENT_DATE();

-- 8. SORTING, LIMIT, OFFSET AND DISTINCT
SELECT name, salary FROM Employee ORDER BY salary DESC;
SELECT name, designation, salary FROM Employee
ORDER BY designation ASC, salary DESC, eid ASC;

SELECT name, salary FROM Employee
ORDER BY salary DESC, eid ASC LIMIT 3;

SELECT eid, name FROM Employee ORDER BY eid LIMIT 2 OFFSET 2;

SELECT DISTINCT designation FROM Employee ORDER BY designation;

-- 9. UPDATE EXAMPLES (EACH IS UNDONE)
START TRANSACTION;
SELECT eid,name,salary FROM Employee WHERE eid=3;
UPDATE Employee SET salary=50000 WHERE eid=3;
SELECT eid,name,salary FROM Employee WHERE eid=3;
ROLLBACK;

START TRANSACTION;
UPDATE Employee
SET age=29, salary=55000, designation='Senior Tester'
WHERE eid=4;
SELECT * FROM Employee WHERE eid=4;
ROLLBACK;

START TRANSACTION;
UPDATE Employee SET salary=salary+5000
WHERE eid IN (3,5);
SELECT name,salary FROM Employee
WHERE designation='Developer';
ROLLBACK;

-- 10. DELETE EXAMPLES (EACH IS UNDONE)
START TRANSACTION;
SELECT * FROM Employee WHERE eid=5;
DELETE FROM Employee WHERE eid=5;
SELECT COUNT(*) FROM Employee;
ROLLBACK;

START TRANSACTION;
SELECT eid,name FROM Employee WHERE salary < 40000;
DELETE FROM Employee WHERE eid IN (3,5);
SELECT COUNT(*) FROM Employee;
ROLLBACK;

-- Disposable table for DELETE-all practice
DROP TABLE IF EXISTS Employee_DeleteLab;
CREATE TABLE Employee_DeleteLab (eid INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO Employee_DeleteLab SELECT eid FROM Employee;
START TRANSACTION;
DELETE FROM Employee_DeleteLab WHERE eid IN (1,2,3,4,5,6);
SELECT COUNT(*) FROM Employee_DeleteLab;
ROLLBACK;
DROP TABLE Employee_DeleteLab;

-- 11. DDL / SCHEMA CHANGE PRACTICE (SEPARATE LAB TABLE)
DROP TABLE IF EXISTS Employee_Lab;
DROP TABLE IF EXISTS EmployeeDetails_Lab;
CREATE TABLE Employee_Lab (
    eid INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);
ALTER TABLE Employee_Lab ADD email VARCHAR(100);
ALTER TABLE Employee_Lab MODIFY name VARCHAR(150) NOT NULL;
DESC Employee_Lab;

ALTER TABLE Employee_Lab RENAME COLUMN name TO emp_name;
ALTER TABLE Employee_Lab DROP COLUMN email;
RENAME TABLE Employee_Lab TO EmployeeDetails_Lab;
DESC EmployeeDetails_Lab;

-- TRUNCATE and DROP are intentionally shown only on the lab table
TRUNCATE TABLE EmployeeDetails_Lab;
DROP TABLE EmployeeDetails_Lab;

-- 12. AGGREGATE FUNCTIONS, GROUP BY AND HAVING
SELECT COUNT(*) AS total, COUNT(email) AS email_count,
       SUM(salary) AS total_salary, AVG(salary) AS avg_salary,
       MIN(salary) AS min_salary, MAX(salary) AS max_salary
FROM Employee;

SELECT designation, COUNT(*) AS total,
       SUM(salary) AS salary_total
FROM Employee
GROUP BY designation
ORDER BY designation;

SELECT designation, COUNT(*) AS total
FROM Employee
WHERE salary >= 30000
GROUP BY designation
HAVING COUNT(*) > 1;

-- 13. RELATIONSHIPS AND FOREIGN KEYS
SHOW CREATE TABLE Employee;
SELECT eid,name FROM Employee WHERE dept_id IS NULL;

-- 14. INNER JOIN AND LEFT JOIN
SELECT e.name, d.dept_name
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
ORDER BY e.eid;

SELECT e.name, d.dept_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id = d.dept_id
ORDER BY e.eid;

-- 15. RIGHT JOIN, SELF JOIN, CROSS JOIN AND FULL OUTER JOIN EMULATION
SELECT e.name, d.dept_name
FROM Employee e
RIGHT JOIN Department d ON e.dept_id = d.dept_id
ORDER BY d.dept_id,e.eid;

SELECT e.name AS employee, m.name AS manager
FROM Employee e
LEFT JOIN Employee m ON e.manager_id = m.eid
ORDER BY e.eid;

SELECT COUNT(*) AS combinations
FROM Employee CROSS JOIN Department;

-- MySQL has no native FULL OUTER JOIN; emulate it with LEFT + unmatched RIGHT rows
SELECT e.name,d.dept_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id
UNION ALL
SELECT e.name,d.dept_name
FROM Employee e
RIGHT JOIN Department d ON e.dept_id=d.dept_id
WHERE e.eid IS NULL;

-- 16. SUBQUERIES AND EXISTS
SELECT name,salary FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee);

SELECT MAX(salary) AS second_highest
FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);

SELECT name FROM Employee
WHERE dept_id IN (
    SELECT dept_id FROM Department
    WHERE dept_name IN ('Engineering','Operations')
);

SELECT dept_name FROM Department d
WHERE EXISTS (
    SELECT 1 FROM Employee e WHERE e.dept_id=d.dept_id
);

SELECT dept_name FROM Department d
WHERE NOT EXISTS (
    SELECT 1 FROM Employee e WHERE e.dept_id=d.dept_id
);

-- 17. UNION, UNION ALL AND CASE
SELECT eid,name FROM Employee WHERE designation='Manager'
UNION
SELECT eid,name FROM Employee WHERE salary >= 60000;

SELECT eid,name FROM Employee WHERE designation='Manager'
UNION ALL
SELECT eid,name FROM Employee WHERE salary >= 60000;

SELECT name, salary,
 CASE WHEN salary >= 60000 THEN 'High'
      WHEN salary >= 40000 THEN 'Medium'
      ELSE 'Entry' END AS salary_band
FROM Employee ORDER BY eid;

-- 18. TRANSACTIONS, ROLLBACK, SAVEPOINT AND COMMIT
START TRANSACTION;
UPDATE Employee SET salary=salary+1000 WHERE eid=3;
ROLLBACK;
SELECT salary FROM Employee WHERE eid=3;

START TRANSACTION;
UPDATE Employee SET salary=36000 WHERE eid=3;
SAVEPOINT first_change;
UPDATE Employee SET salary=46000 WHERE eid=4;
ROLLBACK TO SAVEPOINT first_change;
SELECT eid,salary FROM Employee WHERE eid IN (3,4);
ROLLBACK;

DROP TABLE IF EXISTS CommitLab;
CREATE TABLE CommitLab (eid INT PRIMARY KEY, salary DECIMAL(10,2)) ENGINE=InnoDB;
INSERT INTO CommitLab SELECT eid,salary FROM Employee;
START TRANSACTION;
UPDATE CommitLab SET salary=salary+1000 WHERE eid=3;
COMMIT;
SELECT * FROM CommitLab;
DROP TABLE CommitLab;

-- 19. INDEXES AND EXPLAIN
SHOW INDEX FROM Employee;

CREATE INDEX idx_employee_salary ON Employee(salary);
EXPLAIN SELECT name,salary FROM Employee WHERE salary >= 50000;

CREATE INDEX idx_employee_role_salary
ON Employee(designation,salary);
EXPLAIN SELECT name FROM Employee
WHERE designation='Developer' AND salary>30000;

DROP INDEX idx_employee_salary ON Employee;
DROP INDEX idx_employee_role_salary ON Employee;

-- 20. VIEWS AND CTEs
CREATE OR REPLACE VIEW EmployeeSummary AS
SELECT e.eid,e.name,e.salary,d.dept_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id;

SELECT * FROM EmployeeSummary ORDER BY eid;

SELECT name,salary FROM EmployeeSummary
WHERE salary>=60000;

WITH HighSalary AS (
    SELECT name,salary FROM Employee WHERE salary>=50000
)
SELECT * FROM HighSalary ORDER BY salary DESC;

DROP VIEW EmployeeSummary;

-- 21. WINDOW FUNCTIONS AND RANKING
SELECT name,salary,
 ROW_NUMBER() OVER(ORDER BY salary DESC,eid) AS row_num,
 DENSE_RANK() OVER(ORDER BY salary DESC) AS salary_rank
FROM Employee ORDER BY salary DESC,eid;

SELECT name,designation,salary,
 AVG(salary) OVER(PARTITION BY designation) AS role_avg
FROM Employee ORDER BY eid;

WITH ranked AS (
    SELECT name,designation,salary,
    ROW_NUMBER() OVER(
        PARTITION BY designation ORDER BY salary DESC,eid
    ) AS rn
    FROM Employee
)
SELECT name,designation,salary FROM ranked WHERE rn=1;

-- 22. STORED PROCEDURES
DROP PROCEDURE IF EXISTS GetAllEmployees;
DROP PROCEDURE IF EXISTS GetEmployeeById;
DROP PROCEDURE IF EXISTS GetEmployeeCount;

DELIMITER //
CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT eid,name,salary FROM Employee ORDER BY eid;
END //

CREATE PROCEDURE GetEmployeeById(IN p_eid INT)
BEGIN
    SELECT * FROM Employee WHERE eid=p_eid;
END //

CREATE PROCEDURE GetEmployeeCount(OUT p_count INT)
BEGIN
    SELECT COUNT(*) INTO p_count FROM Employee;
END //
DELIMITER ;

CALL GetAllEmployees();
CALL GetEmployeeById(3);
CALL GetEmployeeCount(@total);
SELECT @total;

-- Remove procedures after testing (uncomment if you want cleanup)
-- DROP PROCEDURE GetAllEmployees;
-- DROP PROCEDURE GetEmployeeById;
-- DROP PROCEDURE GetEmployeeCount;

-- 23. TRIGGER AND AUDIT LOGGING
DROP TRIGGER IF EXISTS trg_salary_audit;
DROP TABLE IF EXISTS SalaryAudit;

CREATE TABLE SalaryAudit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    eid INT NOT NULL,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER trg_salary_audit
AFTER UPDATE ON Employee FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO SalaryAudit(eid,old_salary,new_salary)
        VALUES(OLD.eid,OLD.salary,NEW.salary);
    END IF;
END //
DELIMITER ;

START TRANSACTION;
UPDATE Employee SET salary=36000 WHERE eid=3;
SELECT eid,old_salary,new_salary FROM SalaryAudit;
ROLLBACK;

DROP TRIGGER trg_salary_audit;
DROP TABLE SalaryAudit;

-- 24. ADMIN USER / PERMISSIONS (OPTIONAL; RUN AS AN ADMIN ACCOUNT)
-- Replace the placeholder with your own strong password before uncommenting.
-- CREATE USER 'employee_app'@'localhost'
-- IDENTIFIED BY 'REPLACE_WITH_STRONG_PASSWORD';
-- GRANT SELECT,INSERT,UPDATE,DELETE
-- ON EmployeeDB.Employee TO 'employee_app'@'localhost';
-- SHOW GRANTS FOR 'employee_app'@'localhost';
-- REVOKE DELETE ON EmployeeDB.Employee FROM 'employee_app'@'localhost';
-- DROP USER 'employee_app'@'localhost';

-- 25. ASSIGNMENT ANSWERS 1-15
-- 1. List names and salaries
SELECT name,salary FROM Employee ORDER BY eid;

-- 2. Employees earning more than 40000
SELECT name FROM Employee WHERE salary > 40000;

-- 3. Employees aged 25 to 30
SELECT name FROM Employee WHERE age BETWEEN 25 AND 30;

-- 4. Names starting with M
SELECT name FROM Employee WHERE name LIKE 'M%';

-- 5. Employees without email
SELECT name FROM Employee WHERE email IS NULL;

-- 6. Top three salaries
SELECT name,salary FROM Employee ORDER BY salary DESC,eid LIMIT 3;

-- 7. Count employees per department, including NULL
SELECT dept_id,COUNT(*) AS total
FROM Employee GROUP BY dept_id;

-- 8. Designations with at least two employees
SELECT designation,COUNT(*) AS total
FROM Employee GROUP BY designation HAVING COUNT(*) >= 2;

-- 9. Employee name and department, including unassigned
SELECT e.name,d.dept_name
FROM Employee e LEFT JOIN Department d ON e.dept_id=d.dept_id;

-- 10. Departments with no employees
SELECT d.dept_name FROM Department d
WHERE NOT EXISTS (
    SELECT 1 FROM Employee e WHERE e.dept_id=d.dept_id
);

-- 11. Employees earning above average
SELECT name FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee);

-- 12. Second-highest distinct salary
SELECT MAX(salary) FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);

-- 13. Update Rahul to 40000, then undo
START TRANSACTION;
UPDATE Employee SET salary=40000 WHERE eid=3;
ROLLBACK;

-- 14. Delete Sneha, then undo
START TRANSACTION;
DELETE FROM Employee WHERE eid=5;
ROLLBACK;

-- 15. Salary rank within each designation
SELECT name,designation,salary,
 DENSE_RANK() OVER (
    PARTITION BY designation ORDER BY salary DESC
 ) AS role_rank
FROM Employee;

-- 26. INSPECT FINAL BASELINE
SELECT * FROM Department ORDER BY dept_id;
SELECT * FROM Employee ORDER BY eid;

-- TERMINAL COMMANDS (NOT SQL EDITOR COMMANDS)
-- Connect:
-- mysql -u root -p
--
-- Export:
-- mysqldump -u root -p EmployeeDB > EmployeeDB.sql
--
-- Create a separate restore database:
-- mysql -u root -p -e "CREATE DATABASE EmployeeRestore"
--
-- Import:
-- mysql -u root -p EmployeeRestore < EmployeeDB.sql
