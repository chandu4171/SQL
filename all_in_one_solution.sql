-- ============================================================================
-- Banking Management System - Complete Unified Solution
-- Aligned with Project Specifications
-- ============================================================================

-- Disable foreign key checks to avoid child constraint errors during setup
SET FOREIGN_KEY_CHECKS = 0;

DROP DATABASE IF EXISTS banking_management_system;
CREATE DATABASE banking_management_system;
USE banking_management_system;

-- ============================================================================
-- 1. TABLES CREATION
-- ============================================================================

DROP TABLE IF EXISTS Branches;
CREATE TABLE Branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    location VARCHAR(100)
);

DROP TABLE IF EXISTS Customers;
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(255),
    registration_date DATE
);

DROP TABLE IF EXISTS Accounts;
CREATE TABLE Accounts (
    account_id INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    account_type VARCHAR(50),
    balance DECIMAL(12,2),
    opening_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id) ON DELETE SET NULL
);

DROP TABLE IF EXISTS Transactions;
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(10,2),
    transaction_date DATE,
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id) ON DELETE CASCADE
);

DROP TABLE IF EXISTS Loans;
CREATE TABLE Loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    loan_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

DROP TABLE IF EXISTS Employees;
CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    branch_id INT,
    position VARCHAR(50),
    salary DECIMAL(10,2),
    joining_date DATE,
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id) ON DELETE SET NULL
);

-- ============================================================================
-- 2. SAMPLE DATA INSERTION (With Explicit Column Names)
-- ============================================================================

INSERT INTO Branches (branch_id, branch_name, location) VALUES
(1, 'Hitech City Branch', 'Hyderabad'),
(2, 'Banjara Hills Branch', 'Hyderabad'),
(3, 'Indiranagar Branch', 'Bangalore'),
(4, 'Bandra Kurla Branch', 'Mumbai'),
(5, 'Connaught Place Branch', 'Delhi');

INSERT INTO Customers (customer_id, name, email, phone, address, registration_date) VALUES
(1, 'Rahul Sharma', 'rahul.sharma@example.com', '9876543210', 'Plot 45, Jubilee Hills, Hyderabad', '2021-01-15'),
(2, 'Priya Reddy', 'priya.reddy@example.com', '9876543211', 'Flat 302, Madhapur, Hyderabad', '2021-03-20'),
(3, 'Amit Patel', 'amit.patel@example.com', '9876543212', '12 MG Road, Bangalore', '2021-06-10'),
(4, 'Sneha Rao', 'sneha.rao@example.com', '9876543213', 'B-104 Gachibowli, Hyderabad', '2022-02-14'),
(5, 'Rohan Mehta', 'rohan.mehta@example.com', '9876543214', '74 Marine Drive, Mumbai', '2022-05-18'),
(6, 'Vikram Verma', 'vikram.verma@example.com', '9876543215', 'Sector 18, Noida, Delhi', '2023-01-10'),
(7, 'Ananya Roy', 'ananya.roy@example.com', '9876543216', 'Kondapur, Hyderabad', '2023-04-22'),
(8, 'Suresh Kumar', 'suresh.kumar@example.com', '9876543217', 'Koramangala, Bangalore', '2020-11-05');

INSERT INTO Accounts (account_id, customer_id, branch_id, account_type, balance, opening_date) VALUES
(101, 1, 1, 'Savings', 75000.00, '2021-01-20'),
(102, 1, 1, 'Current', 120000.00, '2021-02-10'),
(103, 2, 2, 'Savings', 42000.00, '2021-03-25'),
(104, 3, 3, 'Savings', 88000.00, '2021-06-15'),
(105, 4, 1, 'Salary', 35000.00, '2022-02-15'),
(106, 4, 1, 'Savings', 62000.00, '2022-03-01'),
(107, 5, 4, 'Current', 95000.00, '2022-05-20'),
(108, 8, 3, 'Savings', 150000.00, '2020-11-10'),
(109, 8, 3, 'Fixed Deposit', 200000.00, '2021-01-05');

INSERT INTO Transactions (transaction_id, account_id, transaction_type, amount, transaction_date) VALUES
(1001, 101, 'Deposit', 25000.00, '2023-01-05'),
(1002, 101, 'Withdrawal', 5000.00, '2023-01-15'),
(1003, 101, 'Deposit', 10000.00, '2023-02-10'),
(1004, 102, 'Deposit', 50000.00, '2023-02-12'),
(1005, 102, 'Withdrawal', 15000.00, '2023-02-25'),
(1006, 103, 'Deposit', 12000.00, '2023-03-02'),
(1007, 103, 'Withdrawal', 4000.00, '2023-03-14'),
(1008, 104, 'Deposit', 30000.00, '2023-03-20'),
(1009, 104, 'Withdrawal', 8000.00, '2023-04-05'),
(1010, 105, 'Deposit', 35000.00, '2023-04-10'),
(1011, 108, 'Deposit', 60000.00, '2023-04-15'),
(1012, 108, 'Withdrawal', 20000.00, '2023-05-02'),
(1013, 109, 'Deposit', 100000.00, '2023-05-18');

INSERT INTO Loans (loan_id, customer_id, loan_amount, interest_rate, loan_date) VALUES
(201, 1, 500000.00, 8.50, '2022-01-10'),
(202, 2, 250000.00, 9.20, '2022-06-15'),
(203, 3, 150000.00, 10.00, '2022-09-20'),
(204, 5, 800000.00, 7.80, '2023-02-01'),
(205, 8, 350000.00, 8.75, '2023-05-10');

INSERT INTO Employees (employee_id, employee_name, branch_id, position, salary, joining_date) VALUES
(1, 'Kavita Iyer', 1, 'Branch Manager', 85000.00, '2020-03-15'),
(2, 'Naresh Kumar', 1, 'Senior Teller', 45000.00, '2021-08-20'),
(3, 'Deepika Sen', 2, 'Loan Officer', 55000.00, '2023-02-01'),
(4, 'Manoj Joshi', 3, 'Branch Manager', 82000.00, '2019-11-10'),
(5, 'Siddharth Rao', 3, 'Assistant Manager', 60000.00, '2023-07-15'),
(6, 'Pooja Hegde', 4, 'Relationship Manager', 58000.00, '2024-01-10'),
(7, 'Arjun Rampal', 5, 'Cashier', 38000.00, '2023-10-05');

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 3. VIEWS
-- ============================================================================

DROP VIEW IF EXISTS vw_customer_accounts;
CREATE VIEW vw_customer_accounts AS
SELECT c.customer_id, c.name AS customer_name, c.email, a.account_id, a.account_type, a.balance, b.branch_name
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Branches b ON a.branch_id = b.branch_id;

DROP VIEW IF EXISTS vw_transaction_details;
CREATE VIEW vw_transaction_details AS
SELECT t.transaction_id, t.transaction_date, t.transaction_type, t.amount, a.account_id, c.name AS customer_name
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id;

DROP VIEW IF EXISTS vw_customer_loans;
CREATE VIEW vw_customer_loans AS
SELECT l.loan_id, l.loan_amount, l.interest_rate, l.loan_date, c.customer_id, c.name AS customer_name, c.phone
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id;

DROP VIEW IF EXISTS vw_total_balance_per_customer;
CREATE VIEW vw_total_balance_per_customer AS
SELECT c.customer_id, c.name AS customer_name, COUNT(a.account_id) AS total_accounts, COALESCE(SUM(a.balance), 0.00) AS total_balance
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.name;

DROP VIEW IF EXISTS vw_high_value_transactions;
CREATE VIEW vw_high_value_transactions AS
SELECT t.transaction_id, t.transaction_date, c.name AS customer_name, a.account_id, t.transaction_type, t.amount
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
WHERE t.amount >= 25000.00;

-- ============================================================================
-- 4. STORED PROCEDURES
-- ============================================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_insert_customer$$
CREATE PROCEDURE sp_insert_customer(
    IN p_customer_id INT,
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_address VARCHAR(255),
    IN p_registration_date DATE
)
BEGIN
    INSERT INTO Customers (customer_id, name, email, phone, address, registration_date)
    VALUES (p_customer_id, p_name, p_email, p_phone, p_address, p_registration_date);
    SELECT CONCAT('Customer registered with ID: ', p_customer_id) AS message;
END$$

DROP PROCEDURE IF EXISTS sp_update_account_balance$$
CREATE PROCEDURE sp_update_account_balance(
    IN p_account_id INT,
    IN p_new_balance DECIMAL(12,2)
)
BEGIN
    UPDATE Accounts SET balance = p_new_balance WHERE account_id = p_account_id;
    SELECT CONCAT('Account ID ', p_account_id, ' balance updated.') AS message;
END$$

DROP PROCEDURE IF EXISTS sp_display_account_transactions$$
CREATE PROCEDURE sp_display_account_transactions(
    IN p_account_id INT
)
BEGIN
    SELECT transaction_id, account_id, transaction_type, amount, transaction_date
    FROM Transactions WHERE account_id = p_account_id
    ORDER BY transaction_date DESC;
END$$

DROP PROCEDURE IF EXISTS sp_calculate_total_bank_balance$$
CREATE PROCEDURE sp_calculate_total_bank_balance(
    OUT p_total_balance DECIMAL(15,2)
)
BEGIN
    SELECT COALESCE(SUM(balance), 0.00) INTO p_total_balance FROM Accounts;
    SELECT p_total_balance AS total_bank_balance;
END$$

DROP PROCEDURE IF EXISTS sp_list_customer_accounts$$
CREATE PROCEDURE sp_list_customer_accounts(
    IN p_customer_id INT
)
BEGIN
    SELECT a.account_id, a.account_type, a.balance, a.opening_date, b.branch_name
    FROM Accounts a
    LEFT JOIN Branches b ON a.branch_id = b.branch_id
    WHERE a.customer_id = p_customer_id;
END$$

DELIMITER ;
