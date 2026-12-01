-- ============================================================================
-- Banking Management System - Views
-- Aligned with Project Specifications
-- ============================================================================

USE banking_management_system;

-- ----------------------------------------------------------------------------
-- View 1: Customer Accounts
-- Description: View showing customer information alongside their accounts
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_customer_accounts;
CREATE VIEW vw_customer_accounts AS
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.phone,
    a.account_id,
    a.account_type,
    a.balance,
    a.opening_date,
    b.branch_name,
    b.location AS branch_location
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Branches b ON a.branch_id = b.branch_id;

-- ----------------------------------------------------------------------------
-- View 2: Transaction Details
-- Description: Detailed view of transactions with account and customer info
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_transaction_details;
CREATE VIEW vw_transaction_details AS
SELECT 
    t.transaction_id,
    t.transaction_date,
    t.transaction_type,
    t.amount,
    a.account_id,
    a.account_type,
    c.customer_id,
    c.name AS customer_name
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id;

-- ----------------------------------------------------------------------------
-- View 3: Loan Details with Customers
-- Description: Loan information combined with borrower profile
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_customer_loans;
CREATE VIEW vw_customer_loans AS
SELECT 
    l.loan_id,
    l.loan_amount,
    l.interest_rate,
    l.loan_date,
    c.customer_id,
    c.name AS customer_name,
    c.phone,
    c.email,
    c.address
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id;

-- ----------------------------------------------------------------------------
-- View 4: Total Balance per Customer
-- Description: Aggregated financial holdings for each customer
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_total_balance_per_customer;
CREATE VIEW vw_total_balance_per_customer AS
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    COUNT(a.account_id) AS total_accounts,
    COALESCE(SUM(a.balance), 0.00) AS total_balance
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.name, c.email;

-- ----------------------------------------------------------------------------
-- View 5: High Value Transactions
-- Description: Filters transactions with amount >= 25,000 for monitoring
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_high_value_transactions;
CREATE VIEW vw_high_value_transactions AS
SELECT 
    t.transaction_id,
    t.transaction_date,
    c.name AS customer_name,
    a.account_id,
    t.transaction_type,
    t.amount
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
WHERE t.amount >= 25000.00;
