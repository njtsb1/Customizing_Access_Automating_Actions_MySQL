DELIMITER //

CREATE TRIGGER trg_users_before_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
  -- Insert a copy of the deleted user's data into the archive table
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

  -- Additional example: create a message for the support team / audit
  INSERT INTO user_messages (message, ssn)
  VALUES (CONCAT('User removed: ', OLD.username, ' (id=', OLD.id, ')'), NULL);
END;
//

DELIMITER ;
