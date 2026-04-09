-- Views to support reporting requirements

USE company_constraints;

-- 1) Number of employees per department and location
CREATE OR REPLACE VIEW v_emp_count_by_dept_location AS
SELECT
  d.Dnumber AS dept_number,
  d.Dname AS dept_name,
  dl.Dlocation AS location,
  COUNT(e.Ssn) AS employee_count
FROM department d
LEFT JOIN dept_locations dl ON d.Dnumber = dl.Dnumber
LEFT JOIN employee e ON e.Dno = d.Dnumber
GROUP BY d.Dnumber, d.Dname, dl.Dlocation;

-- 2) List of departments and their managers
CREATE OR REPLACE VIEW v_departments_and_managers AS
SELECT
  d.Dnumber AS dept_number,
  d.Dname AS dept_name,
  d.Mgr_ssn AS mgr_ssn,
  CONCAT(m.Fname, ' ', COALESCE(m.Minit,''), ' ', m.Lname) AS mgr_name,
  d.Mgr_start_date AS mgr_start_date
FROM department d
LEFT JOIN employee m ON d.Mgr_ssn = m.Ssn;

-- 3) Projects ordered by number of employees (descending)
CREATE OR REPLACE VIEW v_projects_by_employee_count AS
SELECT
  p.Pnumber AS project_number,
  p.Pname AS project_name,
  p.Dnum AS dept_number,
  COUNT(w.Essn) AS employee_count
FROM project p
LEFT JOIN works_on w ON p.Pnumber = w.Pno
GROUP BY p.Pnumber, p.Pname, p.Dnum
ORDER BY employee_count DESC;

-- 4) List of projects, departments and managers
CREATE OR REPLACE VIEW v_projects_departments_managers AS
SELECT
  p.Pnumber AS project_number,
  p.Pname AS project_name,
  p.Plocation AS project_location,
  d.Dnumber AS dept_number,
  d.Dname AS dept_name,
  d.Mgr_ssn AS mgr_ssn,
  CONCAT(m.Fname, ' ', COALESCE(m.Minit,''), ' ', m.Lname) AS mgr_name
FROM project p
LEFT JOIN department d ON p.Dnum = d.Dnumber
LEFT JOIN employee m ON d.Mgr_ssn = m.Ssn;

-- 5) Which employees have dependents and whether they are managers
CREATE OR REPLACE VIEW v_employees_with_dependents_and_manager_flag AS
SELECT
  e.Ssn AS employee_ssn,
  CONCAT(e.Fname, ' ', COALESCE(e.Minit,''), ' ', e.Lname) AS employee_name,
  e.Dno AS dept_number,
  CASE WHEN EXISTS (
      SELECT 1 FROM dependent d WHERE d.Essn = e.Ssn
  ) THEN 'YES' ELSE 'NO' END AS has_dependents,
  CASE WHEN EXISTS (
      SELECT 1 FROM department dept WHERE dept.Mgr_ssn = e.Ssn
  ) THEN 'YES' ELSE 'NO' END AS is_manager
FROM employee e;
