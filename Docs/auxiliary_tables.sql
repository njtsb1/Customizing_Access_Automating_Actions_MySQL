-- Auxiliary tables for e-commerce user archiving, salary change logs, and messages

USE company_constraints;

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
