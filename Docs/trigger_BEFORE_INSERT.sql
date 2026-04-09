DELIMITER //

CREATE TRIGGER trg_employee_before_insert_defaults
BEFORE INSERT ON employee
FOR EACH ROW
BEGIN
  -- If Salary is NULL, assign a minimum base salary (e.g., 20000)
  IF NEW.Salary IS NULL THEN
    SET NEW.Salary = 20000.00;
  END IF;

  -- If Address is NULL, create a message asking the employee to update their address
  IF NEW.Address IS NULL THEN
    INSERT INTO user_messages (message, ssn)
    VALUES (CONCAT('Please update your address, ', NEW.Fname, ' ', NEW.Lname), NEW.Ssn);
  END IF;

  -- Example: set a default Super_ssn by department if not provided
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
