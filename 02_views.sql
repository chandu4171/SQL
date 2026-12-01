-- ============================================================================
-- Banking Management System - Database Views
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: Business intelligence, customer 360, and operational views
-- ============================================================================

USE banking_system;

-- ----------------------------------------------------------------------------
-- View 1: vw_customer_portfolio
-- Description: 360-degree customer view with combined balance & loan exposure
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_customer_portfolio;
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
GROUP BY 
    c.customer_id, c.customer_code, c.first_name, c.last_name, c.email, c.phone_number, c.kyc_status, c.risk_profile;

-- ----------------------------------------------------------------------------
-- View 2: vw_daily_branch_summary
-- Description: Aggregate transaction volume and counts per branch
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_daily_branch_summary;
CREATE VIEW vw_daily_branch_summary AS
SELECT 
    b.branch_id,
    b.branch_code,
    b.branch_name,
    b.city,
    DATE(t.transaction_date) AS transaction_day,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(CASE WHEN t.transaction_type IN ('Deposit', 'Transfer_In', 'Loan_Repayment') THEN t.amount ELSE 0 END) AS total_inflow,
    SUM(CASE WHEN t.transaction_type IN ('Withdrawal', 'Transfer_Out', 'Fee', 'Loan_Disbursement') THEN t.amount ELSE 0 END) AS total_outflow,
    SUM(CASE 
        WHEN t.transaction_type IN ('Deposit', 'Transfer_In', 'Loan_Repayment') THEN t.amount 
        WHEN t.transaction_type IN ('Withdrawal', 'Transfer_Out', 'Fee', 'Loan_Disbursement') THEN -t.amount 
        ELSE 0 
    END) AS net_cash_flow
FROM branches b
JOIN accounts a ON b.branch_id = a.branch_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.status = 'Success'
GROUP BY 
    b.branch_id, b.branch_code, b.branch_name, b.city, DATE(t.transaction_date);

-- ----------------------------------------------------------------------------
-- View 3: vw_account_transaction_ledger
-- Description: Statement-style transaction history with credit/debit indicators
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_account_transaction_ledger;
CREATE VIEW vw_account_transaction_ledger AS
SELECT 
    t.transaction_id,
    t.transaction_reference,
    t.transaction_date,
    a.account_number,
    a.account_type,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    t.transaction_type,
    CASE 
        WHEN t.transaction_type IN ('Deposit', 'Transfer_In', 'Interest_Credit', 'Loan_Disbursement') THEN 'CREDIT'
        ELSE 'DEBIT'
    END AS entry_type,
    t.amount,
    t.balance_after,
    t.channel,
    t.description,
    t.status
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id;

-- ----------------------------------------------------------------------------
-- View 4: vw_high_value_customers
-- Description: VIP tier categorization based on liquid holdings
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_high_value_customers;
CREATE VIEW vw_high_value_customers AS
SELECT 
    c.customer_id,
    c.customer_code,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.phone_number,
    SUM(a.balance) AS aggregate_balance,
    CASE 
        WHEN SUM(a.balance) >= 100000.00 THEN 'Platinum Club'
        WHEN SUM(a.balance) >= 50000.00 THEN 'Gold Preferred'
        WHEN SUM(a.balance) >= 20000.00 THEN 'Silver Premier'
        ELSE 'Standard'
    END AS customer_tier
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, c.email, c.phone_number
HAVING aggregate_balance >= 20000.00;

-- ----------------------------------------------------------------------------
-- View 5: vw_loan_performance_tracker
-- Description: Tracks loan repayment progress, percentages, and risk exposure
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_loan_performance_tracker;
CREATE VIEW vw_loan_performance_tracker AS
SELECT 
    l.loan_id,
    l.loan_number,
    CONCAT(c.first_name, ' ', c.last_name) AS borrower_name,
    b.branch_name,
    l.loan_type,
    l.principal_amount,
    l.total_amount_payable,
    (l.total_amount_payable - l.balance_remaining) AS total_repaid,
    l.balance_remaining,
    ROUND(((l.total_amount_payable - l.balance_remaining) / l.total_amount_payable) * 100, 2) AS repayment_percentage,
    l.monthly_emi,
    l.disbursed_date,
    l.maturity_date,
    l.loan_status,
    CASE 
        WHEN l.loan_status = 'Defaulted' THEN 'Non-Performing Asset (NPA)'
        WHEN l.loan_status = 'Active' AND l.balance_remaining > 0 THEN 'Standard Performing'
        WHEN l.loan_status = 'Closed' THEN 'Fully Settled'
        ELSE 'In Review / Pipeline'
    END AS asset_classification
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches b ON l.branch_id = b.branch_id;
