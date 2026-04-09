-- Auxiliary tables and triggers for e-commerce and employee scenarios
-- Run as a DBA user (root) or a user with CREATE TRIGGER privileges

USE company_constraints;

-- -------------------------
-- Auxiliary tables
-- -------------------------

-- Archive table for deleted users (e-commerce)
CREATE TABLE IF NOT EXISTS users_archive (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  username VARCHAR(255),
  email VARCHAR(255),
  archived_data JSON,
  deleted_by VARCHAR(255),
  deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Log table for salary changes
CREATE TABLE IF NOT EXISTS salary_changes (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  employee_ssn VARCHAR(20) NOT NULL,
  old_salary DECIMAL(15,2),
  new_salary DECIMAL(15,2),
  changed_by VARCHAR(255),
  changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Messages table for notifications or data quality alerts
CREATE TABLE IF NOT EXISTS user_messages (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  message TEXT,
  ssn VARCHAR(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -------------------------
-- Triggers
-- -------------------------
-- Note: adjust table/column names if your e-commerce users table is named differently.
-- Example assumes a table named `users` with columns (id, username, email, created_at, ...)

-- Drop triggers if they exist (safe re-run)
DROP TRIGGER IF EXISTS trg_users_before_delete;
DROP TRIGGER IF EXISTS trg_employee_before_update_salary;
DROP TRIGGER IF EXISTS trg_employee_before_insert_defaults;

DELIMITER //

-- BEFORE DELETE trigger: archive user data before deletion
CREATE TRIGGER trg_users_before_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
  -- Insert explicit fields into JSON for archive (avoid using OLD.*)
  INSERT INTO users_archive (user_id, username, email, archived_data, deleted_by)
  VALUES (
    OLD.id,
    OLD.username,
    OLD.email,
    JSON_OBJECT(
      'id', OLD.id,
      'username', OLD.username,
      'email', OLD.email,
      'created_at', DATE_FORMAT(OLD.created_at, '%Y-%m-%d %H:%i:%s')
    ),
    USER()
  );

  -- Optional: create a user message for support/audit
  INSERT INTO user_messages (message, ssn)
  VALUES (CONCAT('User archived before delete: ', OLD.username, ' (id=', OLD.id, ')'), NULL);
END;
//

-- BEFORE UPDATE trigger: log salary changes for employee table
CREATE TRIGGER trg_employee_before_update_salary
BEFORE UPDATE ON employee
FOR EACH ROW
BEGIN
  -- If salary changed, insert a record into salary_changes
  IF NEW.Salary IS NOT NULL AND OLD.Salary IS NOT NULL AND NEW.Salary <> OLD.Salary THEN
    INSERT INTO salary_changes (employee_ssn, old_salary, new_salary, changed_by)
    VALUES (OLD.Ssn, OLD.Salary, NEW.Salary, USER());
  END IF;

  -- Business rule example: prevent salary reduction greater than 20%
  IF OLD.Salary IS NOT NULL AND NEW.Salary IS NOT NULL AND NEW.Salary < OLD.Salary * 0.8 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salary reduction greater than 20% is not allowed';
  END IF;
END;
//

-- BEFORE INSERT trigger: defaults and validations for employee
CREATE TRIGGER trg_employee_before_insert_defaults
BEFORE INSERT ON employee
FOR EACH ROW
BEGIN
  -- If Salary is NULL, set a default base salary
  IF NEW.Salary IS NULL THEN
    SET NEW.Salary = 20000.00;
  END IF;

  -- If Address is NULL, create a message asking the employee to update address
  IF NEW.Address IS NULL THEN
    INSERT INTO user_messages (message, ssn)
    VALUES (CONCAT('Please update your address, ', NEW.Fname, ' ', NEW.Lname), NEW.Ssn);
  END IF;

  -- If Super_ssn is NULL, set a default supervisor based on department (example)
  IF NEW.Super_ssn IS NULL THEN
    CASE NEW.Dno
      WHEN 1 THEN SET NEW.Super_ssn = '333445555';
      WHEN 2 THEN SET NEW.Super_ssn = '888665555';
      ELSE SET NEW.Super_ssn = NULL;
    END CASE;
  END IF;
END;
//

DELIMITER ;

-- -------------------------
-- Example test statements (uncomment to run)
-- -------------------------
-- INSERT INTO employee (Fname, Minit, Lname, Ssn, Bdate, Address, Sex, Salary, Super_ssn, Dno)
-- VALUES ('Test', 'T', 'User', '999888777', '1990-01-01', NULL, 'M', NULL, NULL, 1);

-- UPDATE employee SET Salary = Salary * 1.10 WHERE Ssn = '999888777';

-- DELETE FROM users WHERE id = 123;
