-- ============================================================================
-- Banking Management System - Database Schema (MySQL)
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: Core tables, constraints, foreign keys, and indexes
-- ============================================================================

-- Drop database if exists and create fresh database
DROP DATABASE IF EXISTS banking_system;
CREATE DATABASE banking_system
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE banking_system;

-- Disable foreign key checks during creation
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- Table 1: branches
-- Description: Stores physical bank branches and regional details
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS branches;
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

-- ----------------------------------------------------------------------------
-- Table 2: employees
-- Description: Bank staff records for administrative tracking & audits
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS employees;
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
    CONSTRAINT fk_employees_branch FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    INDEX idx_employees_branch (branch_id),
    INDEX idx_employees_designation (designation),
    INDEX idx_employees_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 3: customers
-- Description: Customer profile with KYC compliance info
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other', 'Prefer Not to Say') NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(25) NOT NULL UNIQUE,
    national_id VARCHAR(50) NOT NULL UNIQUE COMMENT 'Passport / SSN / National Identity Number',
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
    INDEX idx_customers_email (email),
    INDEX idx_customers_kyc_status (kyc_status),
    INDEX idx_customers_status (customer_status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 4: accounts
-- Description: Depository and transactional accounts owned by customers
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS accounts;
CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type ENUM('Savings', 'Checking', 'Fixed Deposit', 'Money Market', 'Salary') NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    minimum_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    interest_rate DECIMAL(5, 2) NOT NULL DEFAULT 0.00 COMMENT 'Annual percentage yield',
    overdraft_limit DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    status ENUM('Active', 'Dormant', 'Frozen', 'Closed') NOT NULL DEFAULT 'Active',
    opened_date DATE NOT NULL,
    closed_date DATE DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_accounts_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_accounts_branch FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_account_balance CHECK (balance >= -overdraft_limit),
    INDEX idx_accounts_customer (customer_id),
    INDEX idx_accounts_branch (branch_id),
    INDEX idx_accounts_type (account_type),
    INDEX idx_accounts_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 5: transactions
-- Description: Real-time ledger of monetary movements (Credit / Debit / Transfers)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_reference VARCHAR(40) NOT NULL UNIQUE,
    account_id INT NOT NULL,
    transaction_type ENUM('Deposit', 'Withdrawal', 'Transfer_Out', 'Transfer_In', 'Fee', 'Interest_Credit', 'Loan_Disbursement', 'Loan_Repayment') NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    balance_after DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    related_account_id INT DEFAULT NULL COMMENT 'Target/Source account for transfer transactions',
    channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer') NOT NULL DEFAULT 'Online Banking',
    description VARCHAR(255) DEFAULT NULL,
    status ENUM('Success', 'Pending', 'Failed', 'Reversed') NOT NULL DEFAULT 'Success',
    executed_by_employee_id INT DEFAULT NULL,
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transactions_account FOREIGN KEY (account_id)
        REFERENCES accounts (account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_related_account FOREIGN KEY (related_account_id)
        REFERENCES accounts (account_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_transactions_employee FOREIGN KEY (executed_by_employee_id)
        REFERENCES employees (employee_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    INDEX idx_transactions_account (account_id),
    INDEX idx_transactions_date (transaction_date),
    INDEX idx_transactions_type (transaction_type),
    INDEX idx_transactions_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 6: cards
-- Description: Debit and Credit cards issued to accounts
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS cards;
CREATE TABLE cards (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    card_number_masked VARCHAR(20) NOT NULL COMMENT 'Store in masked format e.g. 4111-XXXX-XXXX-1234',
    card_type ENUM('Debit', 'Credit', 'Prepaid') NOT NULL,
    card_network ENUM('Visa', 'MasterCard', 'Amex', 'Discover') NOT NULL,
    expiry_date DATE NOT NULL,
    cvv_hash VARCHAR(64) NOT NULL COMMENT 'Hashed CVV for security',
    daily_withdrawal_limit DECIMAL(10, 2) NOT NULL DEFAULT 1000.00,
    daily_online_limit DECIMAL(10, 2) NOT NULL DEFAULT 3000.00,
    is_contactless_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    is_international_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    card_status ENUM('Active', 'Blocked', 'Expired', 'Cancelled') NOT NULL DEFAULT 'Active',
    issued_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_cards_account FOREIGN KEY (account_id)
        REFERENCES accounts (account_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    INDEX idx_cards_account (account_id),
    INDEX idx_cards_status (card_status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 7: loans
-- Description: Retail & commercial loans extended to bank customers
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS loans;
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
    CONSTRAINT fk_loans_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_loans_branch FOREIGN KEY (branch_id)
        REFERENCES branches (branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_loans_approver FOREIGN KEY (approved_by_employee_id)
        REFERENCES employees (employee_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    INDEX idx_loans_customer (customer_id),
    INDEX idx_loans_status (loan_status),
    INDEX idx_loans_type (loan_type)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 8: loan_payments
-- Description: Repayment installments (EMI) logged against active loans
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS loan_payments;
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
    CONSTRAINT fk_loan_payments_loan FOREIGN KEY (loan_id)
        REFERENCES loans (loan_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_loan_payments_account FOREIGN KEY (source_account_id)
        REFERENCES accounts (account_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    INDEX idx_loan_payments_loan (loan_id),
    INDEX idx_loan_payments_date (payment_date)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table 9: audit_logs
-- Description: Security and compliance tracking for critical updates & anomalies
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS audit_logs;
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
    INDEX idx_audit_table_record (table_name, record_id),
    INDEX idx_audit_action (action_type),
    INDEX idx_audit_created_at (created_at)
) ENGINE=InnoDB;

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
