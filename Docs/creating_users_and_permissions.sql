-- Adjust host and passwords according to your security policy

USE company_constraints;

-- Create users (adjust host and passwords as needed)
CREATE USER IF NOT EXISTS 'manager'@'localhost' IDENTIFIED BY 'Manager#2026';
CREATE USER IF NOT EXISTS 'employee_user'@'localhost' IDENTIFIED BY 'Employee#2026';

-- Example: grant manager full (or restricted) access on employee and department tables
GRANT SELECT, INSERT, UPDATE, DELETE ON company_constraints.employee TO 'manager'@'localhost';
GRANT SELECT, UPDATE ON company_constraints.department TO 'manager'@'localhost';

-- For employee_user: revoke all privileges and then grant only view access
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'employee_user'@'localhost';

-- Ensure employee_user does not have direct SELECT on sensitive tables
REVOKE SELECT ON company_constraints.department FROM 'employee_user'@'localhost';
REVOKE SELECT ON company_constraints.employee FROM 'employee_user'@'localhost';

-- Grant SELECT only on the required views
GRANT SELECT ON company_constraints.v_emp_count_by_dept_location TO 'employee_user'@'localhost';
GRANT SELECT ON company_constraints.v_projects_by_employee_count TO 'employee_user'@'localhost';
GRANT SELECT ON company_constraints.v_projects_departments_managers TO 'employee_user'@'localhost';
GRANT SELECT ON company_constraints.v_employees_with_dependents_and_manager_flag TO 'employee_user'@'localhost';

-- Manager can also query the departments-and-managers view
GRANT SELECT ON company_constraints.v_departments_and_managers TO 'manager'@'localhost';

-- Optional: allow manager to create or alter views in the schema
GRANT CREATE VIEW, ALTER ROUTINE ON company_constraints.* TO 'manager'@'localhost';

-- Apply changes
FLUSH PRIVILEGES;
