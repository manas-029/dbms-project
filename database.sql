CREATE DATABASE IF NOT EXISTS digital_footprint_db;
USE digital_footprint_db;

CREATE TABLE users (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  full_name VARCHAR(80) NOT NULL,
  email VARCHAR(120) UNIQUE NOT NULL,
  mobile VARCHAR(15),
  address VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE platforms (
  platform_id INT PRIMARY KEY AUTO_INCREMENT,
  platform_name VARCHAR(80) NOT NULL,
  category VARCHAR(50),
  privacy_url VARCHAR(255)
);

CREATE TABLE activity (
  activity_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  platform_id INT NOT NULL,
  data_type VARCHAR(80) NOT NULL,
  activity_date DATE NOT NULL,
  risk_level ENUM('High', 'Medium', 'Low') NOT NULL,
  retention_months INT NOT NULL,
  status VARCHAR(40) DEFAULT 'Active',
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (platform_id) REFERENCES platforms(platform_id)
);

CREATE TABLE consent (
  consent_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  platform_id INT NOT NULL,
  consent_status ENUM('Active', 'Expired', 'Revoked') NOT NULL,
  consent_date DATE NOT NULL,
  expiry_date DATE NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (platform_id) REFERENCES platforms(platform_id)
);

CREATE TABLE deletion_request (
  request_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  platform_id INT NOT NULL,
  reason VARCHAR(120) NOT NULL,
  priority ENUM('High', 'Medium', 'Low') NOT NULL,
  request_status VARCHAR(40) DEFAULT 'New request',
  request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (platform_id) REFERENCES platforms(platform_id)
);

CREATE TABLE alerts (
  alert_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  activity_id INT,
  alert_type VARCHAR(80) NOT NULL,
  alert_status VARCHAR(40) DEFAULT 'Open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (activity_id) REFERENCES activity(activity_id)
);

CREATE TABLE audit_log (
  log_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  action VARCHAR(120) NOT NULL,
  table_name VARCHAR(60) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

DELIMITER //

CREATE TRIGGER create_high_risk_alert
AFTER INSERT ON activity
FOR EACH ROW
BEGIN
  IF NEW.risk_level = 'High' THEN
    INSERT INTO alerts (user_id, activity_id, alert_type)
    VALUES (NEW.user_id, NEW.activity_id, 'High risk data exposure');
  END IF;
END //

CREATE PROCEDURE create_deletion_request(
  IN p_user_id INT,
  IN p_platform_id INT,
  IN p_reason VARCHAR(120),
  IN p_priority ENUM('High', 'Medium', 'Low')
)
BEGIN
  INSERT INTO deletion_request (user_id, platform_id, reason, priority)
  VALUES (p_user_id, p_platform_id, p_reason, p_priority);

  INSERT INTO audit_log (user_id, action, table_name)
  VALUES (p_user_id, 'Created deletion request', 'deletion_request');
END //

DELIMITER ;

CREATE VIEW high_risk_records AS
SELECT
  u.full_name,
  p.platform_name,
  a.data_type,
  a.risk_level,
  a.retention_months
FROM activity a
JOIN users u ON a.user_id = u.user_id
JOIN platforms p ON a.platform_id = p.platform_id
WHERE a.risk_level = 'High';

CREATE VIEW expired_consents AS
SELECT
  u.full_name,
  p.platform_name,
  c.consent_status,
  c.expiry_date
FROM consent c
JOIN users u ON c.user_id = u.user_id
JOIN platforms p ON c.platform_id = p.platform_id
WHERE c.consent_status = 'Expired' OR c.expiry_date < CURRENT_DATE;
