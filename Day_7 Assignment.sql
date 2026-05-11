CREATE DATABASE telecom_user_mgmt;

USE telecom_user_mgmt;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    department VARCHAR(50),
    status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE roles (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE permissions (
    permission_id INT PRIMARY KEY AUTO_INCREMENT,
    permission_name VARCHAR(100),
    module_name VARCHAR(100)
);

CREATE TABLE user_roles (
    user_role_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    role_id INT,

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

CREATE TABLE audit_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    action VARCHAR(255),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users (username, email, department)
VALUES
('john_admin', 'john@telecom.com', 'IT'),
('mary_bill', 'mary@telecom.com', 'Billing'),
('alex_support', 'alex@telecom.com', 'Customer Support'),
('david_network', 'david@telecom.com', 'Network Operations'),
('susan_manager', 'susan@telecom.com', 'Management');

INSERT INTO roles (role_name, description)
VALUES
('Admin', 'Full system access'),
('Billing Officer', 'Handles billing operations'),
('Support Agent', 'Customer support access'),
('Network Engineer', 'Network management access'),
('Viewer', 'Read-only access');

INSERT INTO permissions (permission_name, module_name)
VALUES
('Create User', 'User Management'),
('Update Billing', 'Billing'),
('View Reports', 'Reports'),
('Manage Network', 'Network'),
('Delete User', 'User Management');

INSERT INTO user_roles (user_id, role_id)
VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

UPDATE users
SET status = 'INACTIVE'
WHERE user_id = 3;

DELETE FROM permissions
WHERE permission_id = 5;

SELECT * FROM users;

SELECT * FROM users
WHERE status = 'ACTIVE';

SELECT 
    u.username,
    u.department,
    r.role_name
FROM users u
JOIN user_roles ur ON u.user_id = ur.user_id
JOIN roles r ON ur.role_id = r.role_id;

SELECT 
    department,
    COUNT(*) AS total_users
FROM users
GROUP BY department;

SELECT * FROM users
WHERE department = 'Billing';

SELECT 
    r.role_name,
    p.permission_name
FROM roles r
CROSS JOIN permissions p;

SELECT * FROM users
ORDER BY username ASC;

SELECT COUNT(*) AS total_users
FROM users;

START TRANSACTION;

INSERT INTO audit_logs (user_id, action)
VALUES (1, 'User login');

COMMIT;

START TRANSACTION;

UPDATE users
SET status = 'INACTIVE'
WHERE user_id = 2;

ROLLBACK;

SELECT * FROM users
WHERE user_id = 2;

START TRANSACTION;

UPDATE users
SET department = 'IT'
WHERE user_id = 3;

SAVEPOINT before_second_update;

UPDATE users
SET department = 'Billing'
WHERE user_id = 4;

ROLLBACK TO before_second_update;

COMMIT;

START TRANSACTION;

INSERT INTO audit_logs (user_id, action)
VALUES (2, 'Password Changed');

COMMIT;

START TRANSACTION;

DELETE FROM users
WHERE user_id = 5;

ROLLBACK;

CREATE USER 'billing_user'@'localhost'
IDENTIFIED BY 'Billing@123';

GRANT SELECT, UPDATE
ON telecom_user_mgmt.users
TO 'billing_user'@'localhost';

GRANT INSERT
ON telecom_user_mgmt.audit_logs
TO 'billing_user'@'localhost';

SHOW GRANTS FOR 'billing_user'@'localhost';

REVOKE UPDATE
ON telecom_user_mgmt.users
FROM 'billing_user'@'localhost';

CREATE USER 'viewer_user'@'localhost'
IDENTIFIED BY 'Viewer@123';

GRANT SELECT
ON telecom_user_mgmt.*
TO 'viewer_user'@'localhost';

GRANT ALL PRIVILEGES
ON telecom_user_mgmt.users
TO 'admin_user'@'localhost';

GRANT SELECT, UPDATE
ON telecom_user_mgmt.billing_records
TO 'billing_user'@'localhost';

GRANT SELECT
ON telecom_user_mgmt.*
TO 'support_agent'@'localhost';

SELECT 
    u.username,
    r.role_name,
    p.permission_name,
    p.module_name
FROM users u
JOIN user_roles ur 
    ON u.user_id = ur.user_id
JOIN roles r 
    ON ur.role_id = r.role_id
JOIN permissions p;