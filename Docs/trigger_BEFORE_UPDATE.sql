DELIMITER //

CREATE TRIGGER trg_employee_before_update_salary
BEFORE UPDATE ON employee
FOR EACH ROW
BEGIN
  -- If the salary changed, record it in the log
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

DELIMITER ;
