-- ============================================================================
-- Banking Management System - Complete Unified Setup Script
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: Executes full setup: Schema -> Views -> Stored Procedures & Triggers -> Seed Data
-- ============================================================================

-- If using MySQL Command Line Client, you can run:
-- SOURCE 01_schema.sql;
-- SOURCE 02_views.sql;
-- SOURCE 03_procedures_and_triggers.sql;
-- SOURCE 04_seed_data.sql;
-- SOURCE 05_reports_and_analytics.sql;

-- Or execute this unified script directly in MySQL Workbench / DBeaver / phpMyAdmin:

DROP DATABASE IF EXISTS banking_system;
CREATE DATABASE banking_system
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE banking_system;

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- 1. TABLES
-- ----------------------------------------------------------------------------
CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_code VARCHAR(20) NOT NULL UNIQUE,
    branch_name VARCHAR(100) NOT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255) DEFAULT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    phone_number VARCHAR(25) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    manager_name VARCHAR(100) DEFAULT NULL,
    opened_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_branches_city_state (city, state),
    INDEX idx_branches_is_active (is_active)
) ENGINE=InnoDB;

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    employee_code VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(25) NOT NULL,
    designation ENUM('Branch Manager', 'Assistant Manager', 'Loan Officer', 'Senior Teller', 'Teller', 'Compliance Officer', 'IT Admin') NOT NULL,
    department ENUM('Retail Banking', 'Loans & Credit', 'Operations', 'Compliance', 'Customer Support') NOT NULL,
    salary DECIMAL(12, 2) NOT NULL CHECK (salary > 0),
    hire_date DATE NOT NULL,
    status ENUM('Active', 'On Leave', 'Terminated', 'Resigned') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_employees_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_employees_branch (branch_id),
    INDEX idx_employees_designation (designation)
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other', 'Prefer Not to Say') NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(25) NOT NULL UNIQUE,
    national_id VARCHAR(50) NOT NULL UNIQUE,
    tax_identifier VARCHAR(50) DEFAULT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255) DEFAULT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'United States',
    kyc_status ENUM('Pending', 'Verified', 'Rejected') NOT NULL DEFAULT 'Pending',
    kyc_verified_at TIMESTAMP NULL DEFAULT NULL,
    risk_profile ENUM('Low', 'Medium', 'High') NOT NULL DEFAULT 'Low',
    customer_status ENUM('Active', 'Suspended', 'Deactivated') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_customers_name (last_name, first_name),
    INDEX idx_customers_email (email)
) ENGINE=InnoDB;

CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type ENUM('Savings', 'Checking', 'Fixed Deposit', 'Money Market', 'Salary') NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    minimum_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    interest_rate DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    overdraft_limit DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    status ENUM('Active', 'Dormant', 'Frozen', 'Closed') NOT NULL DEFAULT 'Active',
    opened_date DATE NOT NULL,
    closed_date DATE DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_accounts_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_accounts_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_account_balance CHECK (balance >= -overdraft_limit),
    INDEX idx_accounts_customer (customer_id),
    INDEX idx_accounts_branch (branch_id)
) ENGINE=InnoDB;

CREATE TABLE transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_reference VARCHAR(40) NOT NULL UNIQUE,
    account_id INT NOT NULL,
    transaction_type ENUM('Deposit', 'Withdrawal', 'Transfer_Out', 'Transfer_In', 'Fee', 'Interest_Credit', 'Loan_Disbursement', 'Loan_Repayment') NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    balance_after DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    related_account_id INT DEFAULT NULL,
    channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer') NOT NULL DEFAULT 'Online Banking',
    description VARCHAR(255) DEFAULT NULL,
    status ENUM('Success', 'Pending', 'Failed', 'Reversed') NOT NULL DEFAULT 'Success',
    executed_by_employee_id INT DEFAULT NULL,
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transactions_account FOREIGN KEY (account_id) REFERENCES accounts (account_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_related_account FOREIGN KEY (related_account_id) REFERENCES accounts (account_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_transactions_employee FOREIGN KEY (executed_by_employee_id) REFERENCES employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_transactions_account (account_id),
    INDEX idx_transactions_date (transaction_date)
) ENGINE=InnoDB;

CREATE TABLE cards (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    card_number_masked VARCHAR(20) NOT NULL,
    card_type ENUM('Debit', 'Credit', 'Prepaid') NOT NULL,
    card_network ENUM('Visa', 'MasterCard', 'Amex', 'Discover') NOT NULL,
    expiry_date DATE NOT NULL,
    cvv_hash VARCHAR(64) NOT NULL,
    daily_withdrawal_limit DECIMAL(10, 2) NOT NULL DEFAULT 1000.00,
    daily_online_limit DECIMAL(10, 2) NOT NULL DEFAULT 3000.00,
    is_contactless_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    is_international_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    card_status ENUM('Active', 'Blocked', 'Expired', 'Cancelled') NOT NULL DEFAULT 'Active',
    issued_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_cards_account FOREIGN KEY (account_id) REFERENCES accounts (account_id) ON UPDATE CASCADE ON DELETE CASCADE,
    INDEX idx_cards_account (account_id)
) ENGINE=InnoDB;

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_number VARCHAR(25) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    approved_by_employee_id INT DEFAULT NULL,
    loan_type ENUM('Home Mortgage', 'Personal Loan', 'Auto Loan', 'Education Loan', 'Business Loan') NOT NULL,
    principal_amount DECIMAL(15, 2) NOT NULL CHECK (principal_amount > 0),
    annual_interest_rate DECIMAL(5, 2) NOT NULL CHECK (annual_interest_rate >= 0),
    tenure_months INT NOT NULL CHECK (tenure_months > 0),
    monthly_emi DECIMAL(15, 2) NOT NULL CHECK (monthly_emi > 0),
    total_amount_payable DECIMAL(15, 2) NOT NULL,
    total_interest_payable DECIMAL(15, 2) NOT NULL,
    balance_remaining DECIMAL(15, 2) NOT NULL,
    disbursed_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    loan_status ENUM('Pending', 'Approved', 'Active', 'Disbursed', 'Closed', 'Defaulted') NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_loans_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loans_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loans_approver FOREIGN KEY (approved_by_employee_id) REFERENCES employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_loans_customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE loan_payments (
    payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    payment_reference VARCHAR(40) NOT NULL UNIQUE,
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount_paid DECIMAL(15, 2) NOT NULL CHECK (amount_paid > 0),
    principal_component DECIMAL(15, 2) NOT NULL,
    interest_component DECIMAL(15, 2) NOT NULL,
    late_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    payment_method ENUM('Auto-Debit', 'Online Payment', 'Cash/Branch', 'Cheque') NOT NULL DEFAULT 'Auto-Debit',
    payment_status ENUM('Success', 'Failed', 'Pending') NOT NULL DEFAULT 'Success',
    source_account_id INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_loan_payments_loan FOREIGN KEY (loan_id) REFERENCES loans (loan_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loan_payments_account FOREIGN KEY (source_account_id) REFERENCES accounts (account_id) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_loan_payments_loan (loan_id)
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    record_id VARCHAR(50) NOT NULL,
    action_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    old_value JSON DEFAULT NULL,
    new_value JSON DEFAULT NULL,
    performed_by VARCHAR(100) NOT NULL DEFAULT 'SYSTEM',
    notes VARCHAR(255) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_table_record (table_name, record_id)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 2. VIEWS
-- ----------------------------------------------------------------------------
CREATE VIEW vw_customer_portfolio AS
SELECT 
    c.customer_id,
    c.customer_code,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.phone_number,
    c.kyc_status,
    c.risk_profile,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COALESCE(SUM(CASE WHEN a.status = 'Active' THEN a.balance ELSE 0 END), 0.00) AS total_active_balance,
    COUNT(DISTINCT l.loan_id) AS total_loans,
    COALESCE(SUM(CASE WHEN l.loan_status IN ('Active', 'Disbursed') THEN l.balance_remaining ELSE 0 END), 0.00) AS total_outstanding_loan_debt
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, c.email, c.phone_number, c.kyc_status, c.risk_profile;

CREATE VIEW vw_daily_branch_summary AS
SELECT 
    b.branch_id,
    b.branch_code,
    b.branch_name,
    b.city,
    DATE(t.transaction_date) AS transaction_day,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(CASE WHEN t.transaction_type IN ('Deposit', 'Transfer_In', 'Loan_Repayment') THEN t.amount ELSE 0 END) AS total_inflow,
    SUM(CASE WHEN t.transaction_type IN ('Withdrawal', 'Transfer_Out', 'Fee', 'Loan_Disbursement') THEN t.amount ELSE 0 END) AS total_outflow
FROM branches b
JOIN accounts a ON b.branch_id = a.branch_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.status = 'Success'
GROUP BY b.branch_id, b.branch_code, b.branch_name, b.city, DATE(t.transaction_date);

CREATE VIEW vw_high_value_customers AS
SELECT 
    c.customer_id,
    c.customer_code,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    SUM(a.balance) AS aggregate_balance,
    CASE 
        WHEN SUM(a.balance) >= 100000.00 THEN 'Platinum Club'
        WHEN SUM(a.balance) >= 50000.00 THEN 'Gold Preferred'
        ELSE 'Silver Premier'
    END AS customer_tier
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, c.email
HAVING aggregate_balance >= 20000.00;

-- ----------------------------------------------------------------------------
-- 3. TRIGGERS & PROCEDURES
-- ----------------------------------------------------------------------------
DELIMITER $$

CREATE TRIGGER trg_audit_account_update
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance OR OLD.status <> NEW.status OR OLD.overdraft_limit <> NEW.overdraft_limit THEN
        INSERT INTO audit_logs (table_name, record_id, action_type, old_value, new_value, performed_by, notes)
        VALUES (
            'accounts', CAST(NEW.account_id AS CHAR), 'UPDATE',
            JSON_OBJECT('balance', OLD.balance, 'status', OLD.status, 'overdraft_limit', OLD.overdraft_limit),
            JSON_OBJECT('balance', NEW.balance, 'status', NEW.status, 'overdraft_limit', NEW.overdraft_limit),
            CURRENT_USER(), 'Account updated'
        );
    END IF;
END$$

CREATE PROCEDURE sp_transfer_funds(
    IN p_from_account_number VARCHAR(20),
    IN p_to_account_number VARCHAR(20),
    IN p_amount DECIMAL(15, 2),
    IN p_channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer'),
    IN p_description VARCHAR(255),
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255),
    OUT p_txn_ref VARCHAR(40)
)
proc_label: BEGIN
    DECLARE v_from_id INT;
    DECLARE v_to_id INT;
    DECLARE v_from_balance DECIMAL(15, 2);
    DECLARE v_to_balance DECIMAL(15, 2);
    DECLARE v_from_overdraft DECIMAL(15, 2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);
    DECLARE v_from_new_balance DECIMAL(15, 2);
    DECLARE v_to_new_balance DECIMAL(15, 2);
    DECLARE v_ref_out VARCHAR(40);
    DECLARE v_ref_in VARCHAR(40);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Transfer failed and rolled back.';
        SET p_txn_ref = NULL;
    END;

    IF p_from_account_number = p_to_account_number THEN
        SET p_status = 'FAILED';
        SET p_message = 'Cannot transfer to identical account.';
        LEAVE proc_label;
    END IF;

    IF p_amount <= 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Amount must be greater than zero.';
        LEAVE proc_label;
    END IF;

    START TRANSACTION;

    SELECT account_id, balance, overdraft_limit, status INTO v_from_id, v_from_balance, v_from_overdraft, v_from_status
    FROM accounts WHERE account_number = p_from_account_number FOR UPDATE;

    SELECT account_id, balance, status INTO v_to_id, v_to_balance, v_to_status
    FROM accounts WHERE account_number = p_to_account_number FOR UPDATE;

    IF v_from_id IS NULL OR v_to_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Account does not exist.';
        LEAVE proc_label;
    END IF;

    IF v_from_status <> 'Active' OR v_to_status <> 'Active' THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'One or both accounts are not active.';
        LEAVE proc_label;
    END IF;

    IF (v_from_balance + v_from_overdraft) < p_amount THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Insufficient funds for transfer.';
        LEAVE proc_label;
    END IF;

    SET v_from_new_balance = v_from_balance - p_amount;
    SET v_to_new_balance = v_to_balance + p_amount;
    SET v_ref_out = CONCAT('TXN-TRF-OUT-', UNIX_TIMESTAMP(), '-', v_from_id);
    SET v_ref_in  = CONCAT('TXN-TRF-IN-', UNIX_TIMESTAMP(), '-', v_to_id);

    UPDATE accounts SET balance = v_from_new_balance WHERE account_id = v_from_id;
    INSERT INTO transactions (transaction_reference, account_id, transaction_type, amount, balance_after, currency, related_account_id, channel, description, status)
    VALUES (v_ref_out, v_from_id, 'Transfer_Out', p_amount, v_from_new_balance, 'USD', v_to_id, p_channel, COALESCE(p_description, 'Fund transfer out'), 'Success');

    UPDATE accounts SET balance = v_to_new_balance WHERE account_id = v_to_id;
    INSERT INTO transactions (transaction_reference, account_id, transaction_type, amount, balance_after, currency, related_account_id, channel, description, status)
    VALUES (v_ref_in, v_to_id, 'Transfer_In', p_amount, v_to_new_balance, 'USD', v_from_id, p_channel, COALESCE(p_description, 'Fund transfer in'), 'Success');

    COMMIT;
    SET p_status = 'SUCCESS';
    SET p_message = 'Transfer completed successfully.';
    SET p_txn_ref = v_ref_out;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- 4. SEED SAMPLE DATA
-- ----------------------------------------------------------------------------
INSERT INTO branches (branch_id, branch_code, branch_name, address_line1, city, state, postal_code, phone_number, email, opened_date) VALUES
(1, 'BR-NYC-001', 'Manhattan Flagship Branch', '350 Fifth Ave', 'New York', 'NY', '10118', '+1-212-555-0101', 'nyc.flagship@apexbank.com', '2015-03-15'),
(2, 'BR-BKL-002', 'Downtown Brooklyn Branch', '100 Atlantic Ave', 'Brooklyn', 'NY', '11201', '+1-718-555-0122', 'brooklyn@apexbank.com', '2017-06-20'),
(3, 'BR-SFO-003', 'San Francisco Financial Hub', '555 California St', 'San Francisco', 'CA', '94104', '+1-415-555-0188', 'sf.financial@apexbank.com', '2016-09-10');

INSERT INTO customers (customer_id, customer_code, first_name, last_name, date_of_birth, gender, email, phone_number, national_id, address_line1, city, state, postal_code, kyc_status) VALUES
(1, 'CUST-20001', 'Alice', 'Smith', '1985-04-12', 'Female', 'alice.smith@example.com', '+1-917-555-2001', 'PASS-US-982141', '124 E 40th St', 'New York', 'NY', '10016', 'Verified'),
(2, 'CUST-20002', 'Brian', 'Johnson', '1990-11-23', 'Male', 'brian.johnson@example.com', '+1-917-555-2002', 'PASS-US-482910', '78 Clinton St', 'New York', 'NY', '10002', 'Verified'),
(3, 'CUST-20003', 'Clara', 'Martinez', '1978-08-30', 'Female', 'clara.martinez@example.com', '+1-347-555-2003', 'PASS-US-771239', '412 Prospect Park W', 'Brooklyn', 'NY', '11215', 'Verified');

INSERT INTO accounts (account_id, account_number, customer_id, branch_id, account_type, balance, minimum_balance, interest_rate, status, opened_date) VALUES
(1, 'AC-1000000001', 1, 1, 'Savings', 28500.00, 100.00, 3.50, 'Active', '2021-01-20'),
(2, 'AC-1000000002', 1, 1, 'Checking', 4200.50, 0.00, 0.10, 'Active', '2021-01-20'),
(3, 'AC-1000000003', 2, 1, 'Checking', 1850.75, 0.00, 0.10, 'Active', '2021-03-22'),
(4, 'AC-1000000004', 3, 2, 'Savings', 45000.00, 100.00, 3.50, 'Active', '2021-05-12');

INSERT INTO transactions (transaction_id, transaction_reference, account_id, transaction_type, amount, balance_after, currency, channel, description, status) VALUES
(1, 'TXN-INIT-001', 1, 'Deposit', 25000.00, 25000.00, 'USD', 'Branch/Counter', 'Initial account deposit', 'Success'),
(2, 'TXN-DEP-002', 1, 'Deposit', 3500.00, 28500.00, 'USD', 'Online Banking', 'Direct salary credit', 'Success'),
(3, 'TXN-INIT-003', 2, 'Deposit', 4500.50, 4500.50, 'USD', 'Branch/Counter', 'Checking deposit', 'Success'),
(4, 'TXN-WDL-004', 2, 'Withdrawal', 300.00, 4200.50, 'USD', 'ATM', 'ATM cash withdrawal', 'Success'),
(5, 'TXN-INIT-005', 4, 'Deposit', 45000.00, 45000.00, 'USD', 'Wire Transfer', 'Savings deposit', 'Success');
