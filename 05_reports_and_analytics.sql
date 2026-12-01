-- ============================================================================
-- Banking Management System - Reports and Analytics Queries
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: Business analytics, compliance, risk monitoring, and executive KPIs
-- ============================================================================

USE banking_system;

-- ----------------------------------------------------------------------------
-- Report 1: Top 5 High-Net-Worth Customers (CTE & Window Functions)
-- Description: Ranks customers by total aggregate balance across all accounts
-- ----------------------------------------------------------------------------
WITH CustomerTotals AS (
    SELECT 
        c.customer_id,
        c.customer_code,
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        c.email,
        COUNT(a.account_id) AS active_accounts,
        SUM(a.balance) AS total_liquid_balance,
        DENSE_RANK() OVER (ORDER BY SUM(a.balance) DESC) as wealth_rank
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    WHERE a.status = 'Active'
    GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, c.email
)
SELECT 
    wealth_rank,
    customer_code,
    full_name,
    email,
    active_accounts,
    FORMAT(total_liquid_balance, 2) AS formatted_balance
FROM CustomerTotals
WHERE wealth_rank <= 5;

-- ----------------------------------------------------------------------------
-- Report 2: Branch Performance Scorecard
-- Description: Evaluates branches by deposit size, active customer base & loans
-- ----------------------------------------------------------------------------
SELECT 
    b.branch_code,
    b.branch_name,
    b.city,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT a.customer_id) AS total_customers,
    FORMAT(COALESCE(SUM(a.balance), 0), 2) AS total_deposits_usd,
    COUNT(DISTINCT l.loan_id) AS active_loans,
    FORMAT(COALESCE(SUM(l.principal_amount), 0), 2) AS total_loan_book_usd
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id AND a.status = 'Active'
LEFT JOIN loans l ON b.branch_id = l.branch_id AND l.loan_status IN ('Active', 'Disbursed')
GROUP BY b.branch_id, b.branch_code, b.branch_name, b.city
ORDER BY SUM(a.balance) DESC;

-- ----------------------------------------------------------------------------
-- Report 3: Loan Delinquency & Credit Risk Portfolio
-- Description: Segregates loans into Performing, Settled, and Non-Performing Assets
-- ----------------------------------------------------------------------------
SELECT 
    l.loan_type,
    COUNT(l.loan_id) AS total_loans_issued,
    FORMAT(SUM(l.principal_amount), 2) AS total_principal_issued,
    FORMAT(SUM(l.balance_remaining), 2) AS current_debt_exposure,
    COUNT(CASE WHEN l.loan_status = 'Defaulted' THEN 1 END) AS defaulted_loans_count,
    FORMAT(COALESCE(SUM(CASE WHEN l.loan_status = 'Defaulted' THEN l.balance_remaining ELSE 0 END), 0), 2) AS npa_bad_debt_usd,
    ROUND(
        (COALESCE(SUM(CASE WHEN l.loan_status = 'Defaulted' THEN l.balance_remaining ELSE 0 END), 0) / 
         NULLIF(SUM(l.balance_remaining), 0)) * 100, 2
    ) AS default_rate_percentage
FROM loans l
GROUP BY l.loan_type
ORDER BY current_debt_exposure DESC;

-- ----------------------------------------------------------------------------
-- Report 4: Transaction Breakdown by Banking Channel
-- Description: Digital vs In-Branch utilization volume and transaction sizes
-- ----------------------------------------------------------------------------
SELECT 
    t.channel,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND((COUNT(t.transaction_id) * 100.0 / (SELECT COUNT(*) FROM transactions WHERE status = 'Success')), 2) AS percentage_of_total_ops,
    FORMAT(SUM(t.amount), 2) AS total_volume_usd,
    FORMAT(AVG(t.amount), 2) AS avg_ticket_size_usd
FROM transactions t
WHERE t.status = 'Success'
GROUP BY t.channel
ORDER BY total_transactions DESC;

-- ----------------------------------------------------------------------------
-- Report 5: Large Transaction Flagging (Anti-Money Laundering / Fraud Detection)
-- Description: Identifies single transactions >= $10,000 requiring audit review
-- ----------------------------------------------------------------------------
SELECT 
    t.transaction_id,
    t.transaction_reference,
    t.transaction_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.risk_profile,
    a.account_number,
    t.transaction_type,
    FORMAT(t.amount, 2) AS transaction_amount,
    t.channel,
    t.description
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.amount >= 10000.00
ORDER BY t.amount DESC;

-- ----------------------------------------------------------------------------
-- Report 6: Customer Age Demographics & Account Distribution
-- Description: Analyzes banking segments by age bracket
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 25 THEN 'Under 25 (Gen Z)'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 25 AND 40 THEN '25-40 (Millennials)'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 41 AND 60 THEN '41-60 (Gen X)'
        ELSE '60+ (Seniors)'
    END AS age_cohort,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT a.account_id) AS accounts_held,
    FORMAT(AVG(a.balance), 2) AS avg_account_balance
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY age_cohort
ORDER BY customer_count DESC;

-- ----------------------------------------------------------------------------
-- Report 7: Cumulative Balance Distribution (Running Total)
-- Description: Uses Window Function to display cumulative liquid capital
-- ----------------------------------------------------------------------------
SELECT 
    account_number,
    account_type,
    balance,
    SUM(balance) OVER (ORDER BY balance DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_liquidity
FROM accounts
WHERE status = 'Active'
ORDER BY balance DESC;

-- ----------------------------------------------------------------------------
-- Report 8: Loan EMI Collection Efficiency
-- Description: Total collections vs expected installments per loan
-- ----------------------------------------------------------------------------
SELECT 
    l.loan_number,
    l.loan_type,
    CONCAT(c.first_name, ' ', c.last_name) AS borrower,
    l.monthly_emi,
    COUNT(lp.payment_id) AS installments_paid,
    FORMAT(COALESCE(SUM(lp.amount_paid), 0), 2) AS total_repaid_to_date,
    FORMAT(l.balance_remaining, 2) AS balance_left,
    l.loan_status
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id AND lp.payment_status = 'Success'
GROUP BY l.loan_id, l.loan_number, l.loan_type, c.first_name, c.last_name, l.monthly_emi, l.balance_remaining, l.loan_status
ORDER BY installments_paid DESC;
