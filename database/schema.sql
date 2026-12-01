-- ============================================================================
-- Banking Management System - Database Schema
-- Aligned with Project Specifications
-- Dialect: MySQL 8.0+
-- ============================================================================

DROP DATABASE IF EXISTS banking_management_system;
CREATE DATABASE banking_management_system;
USE banking_management_system;

-- ----------------------------------------------------------------------------
-- Table 1: Branches
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS Branches;
CREATE TABLE Branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    location VARCHAR(100)
);

-- ----------------------------------------------------------------------------
-- Table 2: Customers
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS Customers;
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(255),
    registration_date DATE
);

-- ----------------------------------------------------------------------------
-- Table 3: Accounts
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- Table 4: Transactions
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS Transactions;
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(10,2),
    transaction_date DATE,
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- Table 5: Loans
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS Loans;
CREATE TABLE Loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    loan_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- Table 6: Employees
-- ----------------------------------------------------------------------------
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
