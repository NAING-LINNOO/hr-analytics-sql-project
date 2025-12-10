/*
==============================================================================
HR ANALYTICS SQL PROJECT
==============================================================================
Project: HR Analytics using MySQL Employees Sample Database
Author: Naing Linn Oo
Database: employees (MySQL Employees Sample Database)
Tools: MySQL 8.0+
Description: Comprehensive HR analytics queries demonstrating advanced SQL
             techniques including CTEs, window functions, views, and stored
             procedures for salary analysis, department statistics, and
             employee mobility tracking.
==============================================================================
*/

USE employees;

/*
------------------------------------------------------------------------------
QUERY 1: CURRENT DEPARTMENT ASSIGNMENT PER EMPLOYEE
------------------------------------------------------------------------------
Business Question: Which department is each active employee currently assigned to?
Use Case: Organizational structure analysis, headcount reporting
------------------------------------------------------------------------------
*/

SELECT 
    e.emp_no,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.gender,
    e.hire_date,
    d.dept_name AS current_department,
    de.from_date AS dept_start_date
FROM employees e
JOIN dept_emp de ON e.emp_no = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
WHERE de.to_date = '9999-01-01'  -- Current assignment only
ORDER BY e.emp_no
LIMIT 100;


/*
------------------------------------------------------------------------------
QUERY 2: TOP 5 HIGHEST-PAID EMPLOYEES BY DEPARTMENT & GENDER
------------------------------------------------------------------------------
Business Question: Who are the top earners in each department by gender?
Use Case: Pay equity audits, compensation benchmarking
Techniques: CTEs, window functions (AVG OVER, DENSE_RANK), CASE expressions
------------------------------------------------------------------------------
*/

WITH Avg_Dept_Gen AS (
    SELECT 
        d.dept_name,
        e.gender,
        AVG(s.salary) AS avg_salary
    FROM employees e
    JOIN salaries s ON e.emp_no = s.emp_no
    JOIN dept_emp de ON e.emp_no = de.emp_no
    JOIN departments d ON de.dept_no = d.dept_no
    WHERE s.to_date = '9999-01-01' 
      AND de.to_date = '9999-01-01'
    GROUP BY d.dept_name, e.gender
),
RankedEmployees AS (
    SELECT 
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.gender,
        d.dept_name,
        s.salary,
        adg.avg_salary AS dept_gender_avg_salary,
        (s.salary - adg.avg_salary) AS salary_diff,
        ROUND(((s.salary - adg.avg_salary) / adg.avg_salary) * 100, 2) AS pct_above_avg,
        DENSE_RANK() OVER (
            PARTITION BY d.dept_name, e.gender 
            ORDER BY s.salary DESC
        ) AS salary_rank
    FROM employees e
    JOIN salaries s ON e.emp_no = s.emp_no
    JOIN dept_emp de ON e.emp_no = de.emp_no
    JOIN departments d ON de.dept_no = d.dept_no
    JOIN Avg_Dept_Gen adg 
        ON d.dept_name = adg.dept_name 
        AND e.gender = adg.gender
    WHERE s.to_date = '9999-01-01' 
      AND de.to_date = '9999-01-01'
)
SELECT 
    employee_name,
    gender,
    dept_name,
    salary,
    dept_gender_avg_salary,
    salary_diff,
    pct_above_avg
FROM RankedEmployees
WHERE salary_rank <= 5
ORDER BY dept_name, gender, salary_rank
LIMIT 50;


/*
------------------------------------------------------------------------------
QUERY 3: DEPARTMENTS WITH AVERAGE SALARY ABOVE 70,000
------------------------------------------------------------------------------
Business Question: Which departments have the highest average compensation?
Use Case: Budget allocation, cost center analysis
------------------------------------------------------------------------------
*/

SELECT 
    d.dept_name,
    COUNT(DISTINCT e.emp_no) AS employee_count,
    ROUND(AVG(s.salary), 2) AS avg_salary,
    ROUND(MIN(s.salary), 2) AS min_salary,
    ROUND(MAX(s.salary), 2) AS max_salary
FROM employees e
JOIN salaries s ON e.emp_no = s.emp_no
JOIN dept_emp de ON e.emp_no = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
WHERE s.to_date = '9999-01-01' 
  AND de.to_date = '9999-01-01'
GROUP BY d.dept_name
HAVING AVG(s.salary) > 70000
ORDER BY avg_salary DESC;


/*
------------------------------------------------------------------------------
QUERY 4: MOST COMMON JOB TITLE BY DEPARTMENT
------------------------------------------------------------------------------
Business Question: What is the most prevalent role in each department?
Use Case: Workforce composition analysis, org design
Techniques: Window functions (RANK), CTEs
------------------------------------------------------------------------------
*/

WITH JT_Counts AS (
    SELECT 
        d.dept_name,
        t.title,
        COUNT(*) AS title_count
    FROM employees e
    JOIN titles t ON e.emp_no = t.emp_no
    JOIN dept_emp de ON e.emp_no = de.emp_no
    JOIN departments d ON de.dept_no = d.dept_no
    WHERE t.to_date = '9999-01-01' 
      AND de.to_date = '9999-01-01'
    GROUP BY d.dept_name, t.title
),
Ranked_JT AS (
    SELECT 
        dept_name,
        title,
        title_count,
        RANK() OVER (
            PARTITION BY dept_name 
            ORDER BY title_count DESC
        ) AS ranked_title
    FROM JT_Counts
)
SELECT 
    dept_name,
    title AS most_common_title,
    title_count
FROM Ranked_JT
WHERE ranked_title = 1
ORDER BY title_count DESC;


/*
------------------------------------------------------------------------------
QUERY 5: EMPLOYEES WHO CHANGED DEPARTMENTS MORE THAN ONCE
------------------------------------------------------------------------------
Business Question: Which employees have high internal mobility?
Use Case: Internal mobility tracking, retention analysis, career path study
------------------------------------------------------------------------------
*/

SELECT 
    e.emp_no,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(DISTINCT de.dept_no) AS dept_count,
    GROUP_CONCAT(DISTINCT d.dept_name ORDER BY de.from_date SEPARATOR ' -> ') AS career_path
FROM employees e
JOIN dept_emp de ON e.emp_no = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
WHERE e.emp_no IN (
    SELECT emp_no
    FROM dept_emp
    GROUP BY emp_no
    HAVING COUNT(*) > 1
)
GROUP BY e.emp_no, employee_name
ORDER BY dept_count DESC
LIMIT 50;


/*
------------------------------------------------------------------------------
QUERY 6: SALARY GROWTH PERCENTAGE OVER TIME
------------------------------------------------------------------------------
Business Question: How much have employee salaries grown over time?
Use Case: Compensation review cycles, merit increase analysis
Techniques: LAG() window function
------------------------------------------------------------------------------
*/

WITH PreviousSalary AS (
    SELECT 
        e.emp_no,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        s.salary AS current_salary,
        s.from_date AS current_from_date,
        LAG(s.salary) OVER (
            PARTITION BY e.emp_no 
            ORDER BY s.from_date
        ) AS previous_salary,
        LAG(s.from_date) OVER (
            PARTITION BY e.emp_no 
            ORDER BY s.from_date
        ) AS previous_from_date
    FROM employees e
    JOIN salaries s ON e.emp_no = s.emp_no
)
SELECT 
    emp_no,
    employee_name,
    previous_salary,
    current_salary,
    (current_salary - previous_salary) AS salary_increase,
    CASE 
        WHEN previous_salary IS NULL THEN NULL
        ELSE ROUND(
            (current_salary - previous_salary) / previous_salary * 100,
            2
        )
    END AS salary_growth_pct,
    previous_from_date,
    current_from_date
FROM PreviousSalary
WHERE previous_salary IS NOT NULL
ORDER BY salary_growth_pct DESC
LIMIT 100;


/*
------------------------------------------------------------------------------
QUERY 7: GENDER DIVERSITY BY DEPARTMENT
------------------------------------------------------------------------------
Business Question: What is the gender breakdown in each department?
Use Case: DEI reporting, workforce demographics
------------------------------------------------------------------------------
*/

SELECT 
    d.dept_name,
    SUM(CASE WHEN e.gender = 'M' THEN 1 ELSE 0 END) AS male_count,
    SUM(CASE WHEN e.gender = 'F' THEN 1 ELSE 0 END) AS female_count,
    COUNT(*) AS total_employees,
    ROUND(
        SUM(CASE WHEN e.gender = 'F' THEN 1 ELSE 0 END) / COUNT(*) * 100,
        2
    ) AS female_percentage,
    ROUND(
        SUM(CASE WHEN e.gender = 'M' THEN 1 ELSE 0 END) / COUNT(*) * 100,
        2
    ) AS male_percentage
FROM employees e
JOIN dept_emp de ON e.emp_no = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
WHERE de.to_date = '9999-01-01'
GROUP BY d.dept_name
ORDER BY female_percentage DESC;


/*
------------------------------------------------------------------------------
QUERY 8: AVERAGE SALARY MANAGED PER DEPARTMENT MANAGER
------------------------------------------------------------------------------
Business Question: What is the average salary of employees under each manager?
Use Case: Manager benchmarking, span of control analysis
------------------------------------------------------------------------------
*/

SELECT 
    dm.emp_no AS manager_emp_no,
    CONCAT(e.first_name, ' ', e.last_name) AS manager_name,
    d.dept_name,
    COUNT(DISTINCT de.emp_no) AS employees_managed,
    ROUND(AVG(s.salary), 2) AS avg_managed_salary,
    ROUND(MIN(s.salary), 2) AS min_managed_salary,
    ROUND(MAX(s.salary), 2) AS max_managed_salary
FROM dept_manager dm
JOIN employees e ON dm.emp_no = e.emp_no
JOIN departments d ON dm.dept_no = d.dept_no
JOIN dept_emp de ON d.dept_no = de.dept_no
JOIN salaries s ON de.emp_no = s.emp_no
WHERE dm.to_date = '9999-01-01' 
  AND de.to_date = '9999-01-01' 
  AND s.to_date = '9999-01-01'
  AND de.emp_no <> dm.emp_no  -- Exclude manager themself
GROUP BY dm.emp_no, manager_name, d.dept_name
ORDER BY avg_managed_salary DESC;


/*
==============================================================================
REUSABLE DATABASE OBJECTS
==============================================================================
Views and procedures that make this analysis reusable for ongoing reporting.
==============================================================================
*/

/*
------------------------------------------------------------------------------
VIEW: CurrentEmployeeSalaries
------------------------------------------------------------------------------
Description: Returns current employee salaries with department and title.
------------------------------------------------------------------------------
*/

CREATE OR REPLACE VIEW CurrentEmployeeSalaries AS
SELECT 
    e.emp_no,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.gender,
    e.hire_date,
    d.dept_name,
    t.title,
    s.salary,
    s.from_date AS salary_start_date
FROM employees e
JOIN salaries s ON e.emp_no = s.emp_no
JOIN dept_emp de ON e.emp_no = de.emp_no
JOIN departments d ON de.dept_no = d.dept_no
JOIN titles t ON e.emp_no = t.emp_no
WHERE s.to_date = '9999-01-01'
  AND de.to_date = '9999-01-01'
  AND t.to_date = '9999-01-01';

-- Example:
-- SELECT * FROM CurrentEmployeeSalaries WHERE dept_name = 'Sales' LIMIT 10;


/*
------------------------------------------------------------------------------
STORED PROCEDURE: DeptLevelSummary
------------------------------------------------------------------------------
Description: Department-level summary stats for a given department name.
Parameters: IN dept_name VARCHAR(40)
------------------------------------------------------------------------------
*/

DELIMITER $$

CREATE PROCEDURE DeptLevelSummary(IN dept_name VARCHAR(40))
BEGIN
    SELECT 
        d.dept_name,
        COUNT(DISTINCT e.emp_no) AS total_employees,
        ROUND(AVG(s.salary), 2) AS avg_salary,
        ROUND(MIN(s.salary), 2) AS min_salary,
        ROUND(MAX(s.salary), 2) AS max_salary,
        SUM(CASE WHEN e.gender = 'M' THEN 1 ELSE 0 END) AS male_count,
        SUM(CASE WHEN e.gender = 'F' THEN 1 ELSE 0 END) AS female_count,
        ROUND(
            AVG(DATEDIFF(CURDATE(), e.hire_date) / 365.25),
            1
        ) AS avg_tenure_years
    FROM employees e
    JOIN salaries s ON e.emp_no = s.emp_no
    JOIN dept_emp de ON e.emp_no = de.emp_no
    JOIN departments d ON de.dept_no = d.dept_no
    WHERE s.to_date = '9999-01-01'
      AND de.to_date = '9999-01-01'
      AND d.dept_name = dept_name
    GROUP BY d.dept_name;
END$$

DELIMITER ;

-- Examples:
-- CALL DeptLevelSummary('Customer Service');
-- CALL DeptLevelSummary('Sales');
-- CALL DeptLevelSummary('Development');


/*
==============================================================================
END OF HR ANALYTICS SQL PROJECT
==============================================================================
This project demonstrates advanced SQL including:
- Complex joins across multiple tables
- CTEs with multiple levels
- Window functions: DENSE_RANK(), LAG(), AVG() OVER()
- Aggregations with GROUP BY and HAVING
- CASE expressions
- Subqueries
- Views for reusable logic
- Stored procedure for parameterized analysis
==============================================================================
*/
