# HR Analytics SQL Project

![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![Status](https://img.shields.io/badge/Status-Complete-success)

## 📊 Project Overview

This project demonstrates advanced SQL querying techniques applied to HR analytics using the MySQL Employees sample database. The analysis focuses on extracting actionable insights about employee salaries, department structures, gender diversity, internal mobility, and compensation trends.

**Key Focus Areas:**
- Salary benchmarking and pay equity analysis
- Department-level performance metrics
- Employee mobility and retention patterns
- Gender diversity tracking
- Compensation growth trends

## 🛠️ Technical Skills Demonstrated

### Advanced SQL Techniques
- **Common Table Expressions (CTEs)** - Multi-level CTEs for complex analytical queries
- **Window Functions** - `DENSE_RANK()`, `LAG()`, `AVG() OVER()` for ranking and time-series analysis
- **Aggregate Functions** - Complex grouping with `GROUP BY` and `HAVING` clauses
- **Joins** - Multi-table joins across 6 related tables
- **Conditional Logic** - `CASE` expressions for data transformation
- **Views** - Reusable query structures for current employee data
- **Stored Procedures** - Parameterized procedures for department-level summaries

### Database Structure
The MySQL Employees database contains:
- `employees` - Employee master data (300,024 records)
- `salaries` - Historical salary information
- `dept_emp` - Department assignments over time
- `dept_manager` - Department manager assignments
- `departments` - Department master data
- `titles` - Job title history

## 📈 Business Questions Answered

### 1. Current Department Assignment
Identifies which department each active employee currently belongs to, filtering for ongoing assignments.

**Use Case:** Organizational structure analysis, headcount reporting

---

### 2. Top 5 Highest-Paid Employees by Department & Gender
Ranks employees within each department-gender combination, calculates their salary differential from the group average, and identifies top performers.

**Key Metrics:**
- Employee salary vs. department-gender average
- Percentage above/below average
- Dense ranking to handle ties

**Use Case:** Pay equity audits, compensation benchmarking, identifying outliers

---

### 3. High-Paying Departments
Filters departments where average salary exceeds $70,000, sorted by highest average.

**Use Case:** Budget allocation, cost center analysis, compensation planning

---

### 4. Most Common Job Titles by Department
Uses window functions to rank job titles by frequency within each department, returning the most prevalent role(s).

**Use Case:** Workforce composition analysis, organizational design, skills inventory

---

### 5. Employees with Multiple Department Changes
Identifies employees who have transferred between departments more than once.

**Use Case:** Internal mobility tracking, retention risk analysis, career path analysis

---

### 6. Salary Growth Over Time
Calculates year-over-year salary growth for each employee using the `LAG()` window function.

**Key Metrics:**
- Previous salary
- Current salary
- Growth percentage

**Use Case:** Compensation review cycles, merit increase analysis, inflation adjustments

---

### 7. Gender Diversity by Department
Breaks down employee count by gender within each department.

**Use Case:** DEI (Diversity, Equity & Inclusion) reporting, workforce demographics

---

### 8. Average Salary Managed per Department Manager
Calculates the average salary of employees managed by each department manager.

**Use Case:** Manager compensation benchmarking, span of control analysis

---

### 9. Reusable Database Objects

#### View: CurrentEmployeeSalaries
A reusable view that returns only current employee salaries and department assignments.

#### Stored Procedure: DeptLevelSummary
Parameterized procedure that accepts a department name and returns aggregated metrics:
- Total employees
- Average salary
- Min/Max salary
- Headcount by gender

**Example Usage:**
```sql
CALL DeptLevelSummary('Customer Service');
```

## 🛠️ Tools & Technologies

- **Database:** MySQL 8.0+
- **Dataset:** MySQL Employees Sample Database
- **IDE:** MySQL Workbench / Command Line

## 🚀 How to Run This Project

### Prerequisites
1. MySQL Server 8.0 or higher installed
2. MySQL Workbench or MySQL CLI

### Installation Steps

1. **Download and Install the MySQL Employees Database:**
   ```bash
   git clone https://github.com/datacharmer/test_db.git
   cd test_db
   mysql -u root -p < employees.sql
   ```

2. **Verify Installation:**
   ```sql
   USE employees;
   SHOW TABLES;
   SELECT COUNT(*) FROM employees;
   ```

3. **Run the Project Queries:**
   - Clone this repository
   - Open `hr_analytics_project.sql` in MySQL Workbench
   - Execute queries individually or all at once

### File Structure
```
hr-analytics-sql-project/
├── README.md
└── hr_analytics_project.sql    # Main project file with all queries
```

## 📊 Key Insights & Findings

This project showcases the ability to:
- Extract complex insights from relational databases
- Use advanced SQL techniques for business intelligence
- Create reusable database objects for ongoing analysis
- Answer real-world HR analytics questions

## 📝 Portfolio Value

This project demonstrates:
- ✅ Proficiency in MySQL and advanced SQL
- ✅ Understanding of HR metrics and KPIs
- ✅ Ability to translate business questions into SQL queries
- ✅ Experience with data warehousing concepts
- ✅ Code organization and documentation skills

## 👤 About

Created by Naing Linn Oo as part of a data analytics portfolio.

**Connect with me:**
- GitHub: [NAING-LINNOO](https://github.com/NAING-LINNOO)
- Portfolio: [Your Portfolio Link]

## 📝 License

This project is open source and available under the MIT License.

---

*Note: This project uses the MySQL Employees sample database, which is a publicly available dataset for educational purposes.*
