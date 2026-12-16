/*
MYSQL CONSTRAINTS - SINGLE RUNNABLE PRACTICE TEMPLATE
Based on: MySQL Constraints Detailed Practical Handbook (25 pages)
Target: MySQL 8.0.16+ / MySQL 8.4, InnoDB

HOW TO RUN:
1. Open this file in MySQL Workbench.
2. Connect to your LOCAL MySQL server.
3. Execute the whole script.

This script uses a separate database: ConstraintsTrainingDB.
It drops/recreates only its own practice tables so it can be rerun.
Invalid examples are written as comments so the complete script runs without stopping.
To see a rejected constraint, uncomment and execute that one statement separately.
*/

CREATE DATABASE IF NOT EXISTS ConstraintsTrainingDB;
USE ConstraintsTrainingDB;

SELECT VERSION() AS mysql_version;
SELECT @@SESSION.sql_mode AS sql_mode;
SELECT @@SESSION.foreign_key_checks AS fk_enabled;
SELECT DATABASE() AS active_database;

-- Remove old practice tables in child-before-parent order.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS EnrollmentPractice;
DROP TABLE IF EXISTS CoursePractice;
DROP TABLE IF EXISTS StudentPractice;
DROP TABLE IF EXISTS EmpNull;
DROP TABLE IF EXISTS DeptNull;
DROP TABLE IF EXISTS EmpCascade;
DROP TABLE IF EXISTS DeptCascade;
DROP TABLE IF EXISTS EmpRestrict;
DROP TABLE IF EXISTS DeptRestrict;
DROP TABLE IF EXISTS BookingLab;
DROP TABLE IF EXISTS EnrollmentLab;
DROP TABLE IF EXISTS AlterLab;
DROP TABLE IF EXISTS AutoIdLab;
DROP TABLE IF EXISTS DefaultLab;
DROP TABLE IF EXISTS CheckNullLab;
DROP TABLE IF EXISTS CheckLab;
DROP TABLE IF EXISTS NotNullLab;
DROP TABLE IF EXISTS UniqueLab;
DROP TABLE IF EXISTS PrimaryKeyLab;
DROP TABLE IF EXISTS TrialLab;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Department;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. BASIC TABLE AND PRIMARY KEY
CREATE TABLE TrialLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

INSERT INTO TrialLab VALUES (1,'Rahul'),(2,'Priya');
SELECT * FROM TrialLab ORDER BY id;
DESC TrialLab;
SHOW CREATE TABLE TrialLab;

CREATE TABLE PrimaryKeyLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100)
) ENGINE=InnoDB;

INSERT INTO PrimaryKeyLab VALUES (1,'Rahul'),(2,'Priya');
SELECT * FROM PrimaryKeyLab ORDER BY eid;
SELECT * FROM PrimaryKeyLab WHERE eid=1;
UPDATE PrimaryKeyLab SET name='Rahul Kumar' WHERE eid=1;
SELECT * FROM PrimaryKeyLab WHERE eid=1;

-- Deliberate failures - run separately to observe errors:
-- INSERT INTO PrimaryKeyLab VALUES (1,'Kiran'); -- duplicate primary key
-- INSERT INTO PrimaryKeyLab VALUES (NULL,'Sneha'); -- primary key cannot be NULL

-- 2. UNIQUE: multiple unique rules; nullable UNIQUE permits multiple NULLs in MySQL
CREATE TABLE UniqueLab (
    eid INT PRIMARY KEY,
    employee_code VARCHAR(10) NOT NULL,
    email VARCHAR(100),
    UNIQUE KEY uq_ul_code (employee_code),
    UNIQUE KEY uq_ul_email (email)
) ENGINE=InnoDB;

INSERT INTO UniqueLab VALUES
(1,'E001','rahul@lab.test'),
(2,'E002','priya@lab.test'),
(5,'E005',NULL),
(6,'E006',NULL);
SELECT * FROM UniqueLab ORDER BY eid;

-- Deliberate failures:
-- INSERT INTO UniqueLab VALUES (3,'E003','rahul@lab.test'); -- duplicate email
-- INSERT INTO UniqueLab VALUES (4,'E002','neha@lab.test'); -- duplicate employee code

-- 3. NOT NULL
CREATE TABLE NotNullLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    phone VARCHAR(20) NULL
) ENGINE=InnoDB;

INSERT INTO NotNullLab VALUES (1,'Rahul',35000,NULL);
INSERT INTO NotNullLab VALUES (4,'',0,NULL); -- Empty string and zero are not SQL NULL
SELECT * FROM NotNullLab ORDER BY id;

-- Deliberate failures:
-- INSERT INTO NotNullLab VALUES (2,NULL,40000,'9876500000');
-- INSERT INTO NotNullLab (id,name) VALUES (3,'Priya');

-- 4. CHECK
CREATE TABLE CheckLab (
    eid INT PRIMARY KEY,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_cl_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_cl_salary CHECK (salary >= 25000)
) ENGINE=InnoDB;

INSERT INTO CheckLab VALUES (1,25,35000);
SELECT * FROM CheckLab;

-- Deliberate failures:
-- INSERT INTO CheckLab VALUES (2,17,35000); -- age check
-- INSERT INTO CheckLab VALUES (3,30,20000); -- salary check
-- UPDATE CheckLab SET salary=10000 WHERE eid=1;

-- CHECK alone does not prohibit NULL; pair with NOT NULL when required.
CREATE TABLE CheckNullLab (
    id INT PRIMARY KEY,
    age INT CHECK (age >= 18)
) ENGINE=InnoDB;
INSERT INTO CheckNullLab VALUES (1,NULL);
SELECT * FROM CheckNullLab;

-- 5. DEFAULT
CREATE TABLE DefaultLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    designation VARCHAR(30) NOT NULL DEFAULT 'Trainee',
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    city VARCHAR(50) DEFAULT 'Bengaluru'
) ENGINE=InnoDB;

INSERT INTO DefaultLab(eid,name) VALUES (1,'Rahul');
INSERT INTO DefaultLab(eid,name,designation,salary,city)
VALUES (2,'Priya',DEFAULT,45000,NULL);
UPDATE DefaultLab SET salary=DEFAULT WHERE eid=2;
SELECT * FROM DefaultLab ORDER BY eid;

-- Deliberate failure: explicit NULL does not use the DEFAULT value.
-- INSERT INTO DefaultLab(eid,name,designation) VALUES (3,'Kiran',NULL);

-- 6. AUTO_INCREMENT
CREATE TABLE AutoIdLab (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

INSERT INTO AutoIdLab(name) VALUES ('Rahul'),('Priya');
SELECT * FROM AutoIdLab ORDER BY eid;
SELECT LAST_INSERT_ID() AS first_generated_id;
DELETE FROM AutoIdLab WHERE eid=2;
INSERT INTO AutoIdLab(name) VALUES ('Sneha');
SELECT * FROM AutoIdLab ORDER BY eid;

-- 7. FOREIGN KEY WITH RESTRICT
CREATE TABLE DeptRestrict (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE EmpRestrict (
    eid INT PRIMARY KEY,
    name VARCHAR(100),
    dept_id INT,
    CONSTRAINT fk_er_dept FOREIGN KEY (dept_id)
        REFERENCES DeptRestrict(dept_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

INSERT INTO DeptRestrict VALUES (10,'Engineering'),(20,'QA');
INSERT INTO EmpRestrict VALUES
(1,'Rahul',10),(2,'Priya',20),(3,'Meera',NULL);
SELECT * FROM EmpRestrict ORDER BY eid;

-- Deliberate failures:
-- INSERT INTO EmpRestrict VALUES (4,'Kiran',99); -- missing parent
-- UPDATE EmpRestrict SET dept_id=99 WHERE eid=1;
-- DELETE FROM DeptRestrict WHERE dept_id=10; -- referenced parent

-- Demonstrate reassigning a child before deleting an unused parent; undo changes.
START TRANSACTION;
UPDATE EmpRestrict SET dept_id=20 WHERE eid=1;
DELETE FROM DeptRestrict WHERE dept_id=10;
SELECT * FROM DeptRestrict;
SELECT * FROM EmpRestrict;
ROLLBACK;

-- 8. FOREIGN KEY WITH CASCADE
CREATE TABLE DeptCascade (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;

CREATE TABLE EmpCascade (
    eid INT PRIMARY KEY,
    dept_id INT NOT NULL,
    CONSTRAINT fk_ec_dept FOREIGN KEY (dept_id)
        REFERENCES DeptCascade(dept_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO DeptCascade VALUES (10),(20);
INSERT INTO EmpCascade VALUES (1,10),(2,10),(3,20);

START TRANSACTION;
UPDATE DeptCascade SET dept_id=30 WHERE dept_id=10;
SELECT * FROM EmpCascade ORDER BY eid; -- child department IDs become 30
DELETE FROM DeptCascade WHERE dept_id=30;
SELECT * FROM EmpCascade ORDER BY eid; -- matching child rows are deleted
ROLLBACK;
SELECT * FROM DeptCascade ORDER BY dept_id;
SELECT * FROM EmpCascade ORDER BY eid;

-- 9. FOREIGN KEY WITH SET NULL
CREATE TABLE DeptNull (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;

CREATE TABLE EmpNull (
    eid INT PRIMARY KEY,
    dept_id INT NULL,
    CONSTRAINT fk_en_dept FOREIGN KEY (dept_id)
        REFERENCES DeptNull(dept_id)
        ON DELETE SET NULL ON UPDATE SET NULL
) ENGINE=InnoDB;

INSERT INTO DeptNull VALUES (10),(20);
INSERT INTO EmpNull VALUES (1,10),(2,10),(3,20);

START TRANSACTION;
DELETE FROM DeptNull WHERE dept_id=10;
SELECT * FROM EmpNull ORDER BY eid; -- employees 1 and 2 remain with NULL department
ROLLBACK;
SELECT * FROM EmpNull ORDER BY eid;

-- MySQL InnoDB does not support ON DELETE SET DEFAULT / ON UPDATE SET DEFAULT.

-- 10. COMPOSITE PRIMARY KEY
CREATE TABLE EnrollmentLab (
    student_id INT,
    course_id INT,
    enrolled_date DATE NOT NULL,
    PRIMARY KEY (student_id,course_id)
) ENGINE=InnoDB;

INSERT INTO EnrollmentLab VALUES
(1,101,'2026-01-10'),
(1,102,'2026-01-10'),
(2,101,'2026-01-11');
SELECT * FROM EnrollmentLab ORDER BY student_id,course_id;

-- Deliberate failure: duplicate pair (1,101).
-- INSERT INTO EnrollmentLab VALUES (1,101,'2026-02-01');

-- 11. COMPOSITE UNIQUE KEY
CREATE TABLE BookingLab (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    room_no INT NOT NULL,
    booking_date DATE NOT NULL,
    UNIQUE KEY uq_bl_room_date (room_no,booking_date)
) ENGINE=InnoDB;

INSERT INTO BookingLab(room_no,booking_date)
VALUES (101,'2026-01-10'),(101,'2026-01-11');
SELECT * FROM BookingLab ORDER BY booking_id;

-- Deliberate failure: same room and same date.
-- INSERT INTO BookingLab(room_no,booking_date) VALUES (101,'2026-01-10');

-- 12. FULL EMPLOYEE MANAGEMENT SCHEMA (COMBINES MAIN CONSTRAINTS)
CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_dept_name (dept_name)
) ENGINE=InnoDB;

CREATE TABLE Employee (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    designation VARCHAR(50) NOT NULL DEFAULT 'Trainee',
    dept_id INT NULL,
    UNIQUE KEY uq_emp_email (email),
    CONSTRAINT ck_emp_name CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT ck_emp_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_emp_salary CHECK (salary >= 25000),
    CONSTRAINT fk_emp_department FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO Department VALUES
(10,'Engineering'),(20,'QA'),(30,'Operations'),(40,'Finance');

INSERT INTO Employee(name,email,age,salary,designation,dept_id)
VALUES
('Rahul','rahul@lab.test',25,35000,'Developer',10),
('Priya','priya@lab.test',28,45000,'Tester',20),
('Kiran','kiran@lab.test',30,60000,'Manager',10);

-- Omitted salary and designation use DEFAULT; NULL department means unassigned.
INSERT INTO Employee(name,email,age,dept_id)
VALUES ('Sneha','sneha@lab.test',24,NULL);

SELECT eid,name,age,salary,designation,dept_id
FROM Employee ORDER BY eid;

-- LEFT JOIN keeps employees who have no department.
SELECT e.name,e.designation,d.dept_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id
ORDER BY e.eid;

-- Deliberate failures: uncomment and run one at a time.
-- INSERT INTO Employee(eid,name,email,age) VALUES (1,'Duplicate','x@lab.test',25); -- duplicate PK
-- INSERT INTO Employee(name,email,age) VALUES ('Other','rahul@lab.test',25); -- duplicate email
-- INSERT INTO Employee(name,email,age) VALUES (NULL,'blank@lab.test',25); -- NOT NULL
-- INSERT INTO Employee(name,email,age) VALUES (' ','space@lab.test',25); -- blank-name CHECK
-- INSERT INTO Employee(name,email,age) VALUES ('Minor','minor@lab.test',17); -- age CHECK
-- UPDATE Employee SET salary=10000 WHERE eid=1; -- salary CHECK
-- INSERT INTO Employee(name,email,age,dept_id) VALUES ('Unknown dept','unknown@lab.test',25,99); -- FK
-- DELETE FROM Department WHERE dept_id=10; -- referenced parent RESTRICT

-- 13. ALTER TABLE: add and remove constraints
CREATE TABLE AlterLab (
    id INT NOT NULL,
    name VARCHAR(80),
    email VARCHAR(120),
    age INT,
    salary DECIMAL(10,2)
) ENGINE=InnoDB;

INSERT INTO AlterLab VALUES (1,'Rahul','r@lab.test',25,35000);
ALTER TABLE AlterLab ADD PRIMARY KEY (id);
ALTER TABLE AlterLab ADD UNIQUE INDEX uq_al_email (email);
ALTER TABLE AlterLab ADD CONSTRAINT ck_al_age CHECK (age >= 18);
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NOT NULL;
ALTER TABLE AlterLab ALTER COLUMN salary SET DEFAULT 25000;
SHOW CREATE TABLE AlterLab;

-- Remove the same rules.
ALTER TABLE AlterLab DROP INDEX uq_al_email;
ALTER TABLE AlterLab DROP CHECK ck_al_age;
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NULL;
ALTER TABLE AlterLab ALTER COLUMN salary DROP DEFAULT;
ALTER TABLE AlterLab DROP PRIMARY KEY;
SHOW CREATE TABLE AlterLab;

-- Drop and recreate a foreign key in the earlier relationship lab.
ALTER TABLE EmpRestrict DROP FOREIGN KEY fk_er_dept;
ALTER TABLE EmpRestrict ADD CONSTRAINT fk_er_dept
FOREIGN KEY(dept_id) REFERENCES DeptRestrict(dept_id)
ON DELETE RESTRICT ON UPDATE RESTRICT;

-- 14. INSPECT TABLES, CONSTRAINTS AND INDEXES
SHOW TABLES;
DESC Employee;
SHOW CREATE TABLE Employee;
SHOW INDEX FROM Employee;

SELECT constraint_name,constraint_type
FROM information_schema.table_constraints
WHERE table_schema=DATABASE() AND table_name='Employee'
ORDER BY constraint_name;

SELECT constraint_name,column_name,referenced_table_name,
       referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema=DATABASE() AND table_name='Employee'
ORDER BY constraint_name,ordinal_position;

-- 15. DATA QUALITY CHECKS BEFORE ADDING CONSTRAINTS
SELECT email,COUNT(*) AS total
FROM Employee
GROUP BY email
HAVING COUNT(*)>1;

SELECT * FROM Employee
WHERE name IS NULL OR age < 18;

SELECT e.eid,e.dept_id
FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id
WHERE e.dept_id IS NOT NULL AND d.dept_id IS NULL;

-- 16. STUDENT PRACTICE SOLUTION
CREATE TABLE StudentPractice (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT ck_sp_age CHECK (age BETWEEN 18 AND 30)
) ENGINE=InnoDB;

INSERT INTO StudentPractice(id,name,age,email)
VALUES (1,'Asha',22,'asha@lab.test');

-- These are deliberate failures; run separately if practising error messages:
-- INSERT INTO StudentPractice(id,name,age,email) VALUES (2,'Other',23,'asha@lab.test'); -- duplicate email
-- INSERT INTO StudentPractice(id,name,age,email) VALUES (2,'Other',15,'other@lab.test'); -- age CHECK

SELECT id,name,status FROM StudentPractice;

-- 17. COURSE AND ENROLLMENT WITH TWO FOREIGN KEYS + COMPOSITE PRIMARY KEY
CREATE TABLE CoursePractice (
    course_id INT PRIMARY KEY,
    title VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE EnrollmentPractice (
    student_id INT,
    course_id INT,
    PRIMARY KEY(student_id,course_id),
    CONSTRAINT fk_ep_student FOREIGN KEY(student_id)
        REFERENCES StudentPractice(id),
    CONSTRAINT fk_ep_course FOREIGN KEY(course_id)
        REFERENCES CoursePractice(course_id)
) ENGINE=InnoDB;

INSERT INTO StudentPractice(id,name,age,email)
VALUES (2,'Ravi',21,'ravi@lab.test');

INSERT INTO CoursePractice VALUES (101,'MySQL');
INSERT INTO EnrollmentPractice VALUES (1,101),(2,101);
SELECT * FROM EnrollmentPractice ORDER BY student_id,course_id;

-- Deliberate failure: duplicate student-course pair.
-- INSERT INTO EnrollmentPractice VALUES (1,101);

-- 18. ADD AND DROP A NAMED CHECK ON AN EXISTING TABLE
ALTER TABLE StudentPractice
ADD CONSTRAINT ck_sp_status CHECK (status IN ('Active','Inactive'));

SELECT constraint_name,constraint_type
FROM information_schema.table_constraints
WHERE table_schema=DATABASE()
  AND table_name='StudentPractice';

ALTER TABLE StudentPractice DROP CHECK ck_sp_status;

-- 19. FINAL REVIEW
SELECT * FROM Department ORDER BY dept_id;
SELECT * FROM Employee ORDER BY eid;
SELECT * FROM StudentPractice ORDER BY id;
SELECT * FROM CoursePractice ORDER BY course_id;
SELECT * FROM EnrollmentPractice ORDER BY student_id,course_id;

/*
QUICK REVISION:
PRIMARY KEY  - unique, non-NULL row identity; one per table (may be composite).
UNIQUE       - prevents duplicate non-NULL key values; multiple UNIQUE rules allowed.
FOREIGN KEY  - child value must refer to a parent key; nullable child values may be NULL.
NOT NULL     - prevents SQL NULL, but not blank strings or zero.
CHECK        - rejects rows when its condition is FALSE; CHECK alone does not prohibit NULL.
DEFAULT      - supplies a value when a column is omitted or DEFAULT is requested.
AUTO_INCREMENT - generates integer IDs; it is a column attribute, not a constraint.

FOREIGN KEY ACTIONS:
RESTRICT / NO ACTION - block parent change/delete while child rows refer to it.
CASCADE              - propagate parent key updates or delete matching child rows.
SET NULL             - keep child rows but clear their nullable FK.
SET DEFAULT          - not supported by MySQL InnoDB.

COMMON ERRORS:
1062 duplicate key | 1048 NULL not allowed | 1364 missing required value
3819 CHECK failed | 1452 invalid child reference | 1451 referenced parent blocked

Do not disable foreign_key_checks to bypass data problems. Keep strict SQL mode enabled.
*/
