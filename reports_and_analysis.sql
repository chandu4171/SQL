-- ============================================================================
-- Banking Management System - Reports and Analysis
-- Aligned with Project Specifications
-- ============================================================================

USE banking_management_system;

-- ----------------------------------------------------------------------------
-- Report 1: Top 5 customers with highest balance
-- Description: Identifies the top 5 customers across all their combined accounts
-- ----------------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.phone,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.name, c.email, c.phone
ORDER BY total_balance DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Report 2: Most active customers
-- Description: Ranks customers by their total number of transactions executed
-- ----------------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transacted_volume
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.name, c.email
ORDER BY total_transactions DESC, total_transacted_volume DESC;

-- ----------------------------------------------------------------------------
-- Report 3: Monthly transaction report
-- Description: Aggregates total transaction count, total volume, and breakdown
-- ----------------------------------------------------------------------------
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS transaction_month,
    COUNT(transaction_id) AS total_transactions,
    SUM(CASE WHEN transaction_type = 'Deposit' THEN amount ELSE 0 END) AS total_deposits,
    SUM(CASE WHEN transaction_type = 'Withdrawal' THEN amount ELSE 0 END) AS total_withdrawals,
    SUM(amount) AS gross_transaction_volume
FROM Transactions
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY transaction_month ASC;

-- ----------------------------------------------------------------------------
-- Report 4: Branch with highest deposits
-- Description: Analyzes aggregate deposit balances held at each branch
-- ----------------------------------------------------------------------------
SELECT 
    b.branch_id,
    b.branch_name,
    b.location,
    COUNT(a.account_id) AS accounts_managed,
    COALESCE(SUM(a.balance), 0.00) AS total_branch_deposits
FROM Branches b
LEFT JOIN Accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name, b.location
ORDER BY total_branch_deposits DESC;

-- ----------------------------------------------------------------------------
-- Report 5: Customer transaction analysis
-- Description: In-depth breakdown per customer showing deposits vs withdrawals
-- ----------------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.name AS customer_name,
    COUNT(t.transaction_id) AS transaction_count,
    COALESCE(SUM(CASE WHEN t.transaction_type = 'Deposit' THEN t.amount ELSE 0 END), 0.00) AS total_deposited,
    COALESCE(SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END), 0.00) AS total_withdrawn,
    (COALESCE(SUM(CASE WHEN t.transaction_type = 'Deposit' THEN t.amount ELSE 0 END), 0.00) - 
     COALESCE(SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END), 0.00)) AS net_cashflow
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.name
ORDER BY transaction_count DESC;

-- ----------------------------------------------------------------------------
-- Report 6: Highest loan customers
-- Description: Ranks customers by their loan borrowing amount
-- ----------------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.phone,
    c.address,
    l.loan_id,
    l.loan_amount,
    l.interest_rate,
    l.loan_date
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id
ORDER BY l.loan_amount DESC;
