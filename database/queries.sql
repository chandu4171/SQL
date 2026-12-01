-- ============================================================================
-- Banking Management System - Queries
-- Aligned with Project Specifications
-- ============================================================================

USE banking_management_system;

-- ============================================================================
-- SECTION 1: BASIC QUERIES
-- ============================================================================

-- 1. Display accounts with balance greater than 50000
SELECT account_id, customer_id, account_type, balance, opening_date
FROM Accounts
WHERE balance > 50000.00
ORDER BY balance DESC;

-- 2. Show all customers from Hyderabad
SELECT customer_id, name, email, phone, address, registration_date
FROM Customers
WHERE address LIKE '%Hyderabad%'
ORDER BY name ASC;

-- 3. List savings accounts
SELECT account_id, customer_id, account_type, balance, opening_date
FROM Accounts
WHERE account_type = 'Savings'
ORDER BY balance DESC;

-- 4. Display employees joined after 2022
SELECT employee_id, employee_name, position, salary, joining_date
FROM Employees
WHERE joining_date > '2022-12-31'
ORDER BY joining_date ASC;


-- ============================================================================
-- SECTION 2: JOINS
-- ============================================================================

-- 1. Show customer name with their accounts
SELECT 
    c.customer_id,
    c.name AS customer_name,
    a.account_id,
    a.account_type,
    a.balance
FROM Customers c
INNER JOIN Accounts a ON c.customer_id = a.customer_id
ORDER BY c.customer_id, a.account_id;

-- 2. Display account with transaction details
SELECT 
    a.account_id,
    a.account_type,
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date
FROM Accounts a
INNER JOIN Transactions t ON a.account_id = t.account_id
ORDER BY t.transaction_date DESC;

-- 3. Show loan details with customer information
SELECT 
    l.loan_id,
    c.customer_id,
    c.name AS customer_name,
    c.phone,
    l.loan_amount,
    l.interest_rate,
    l.loan_date
FROM Loans l
INNER JOIN Customers c ON l.customer_id = c.customer_id
ORDER BY l.loan_amount DESC;

-- 4. List employees with their branch
SELECT 
    e.employee_id,
    e.employee_name,
    e.position,
    e.salary,
    b.branch_name,
    b.location AS branch_location
FROM Employees e
LEFT JOIN Branches b ON e.branch_id = b.branch_id
ORDER BY b.branch_name, e.employee_name;

-- 5. Show customers with their transactions
SELECT 
    c.customer_id,
    c.name AS customer_name,
    a.account_id,
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date
FROM Customers c
INNER JOIN Accounts a ON c.customer_id = a.customer_id
INNER JOIN Transactions t ON a.account_id = t.account_id
ORDER BY c.customer_id, t.transaction_date DESC;


-- ============================================================================
-- SECTION 3: AGGREGATE FUNCTIONS
-- ============================================================================

-- 1. Count total number of customers
SELECT COUNT(*) AS total_customers 
FROM Customers;

-- 2. Find average account balance
SELECT ROUND(AVG(balance), 2) AS average_account_balance 
FROM Accounts;

-- 3. Calculate total loan amount
SELECT SUM(loan_amount) AS total_loan_amount 
FROM Loans;

-- 4. Count total transactions
SELECT COUNT(*) AS total_transactions 
FROM Transactions;

-- 5. Find highest account balance
SELECT MAX(balance) AS highest_account_balance 
FROM Accounts;


-- ============================================================================
-- SECTION 4: SUBQUERIES
-- ============================================================================

-- 1. Find customers who have no accounts
SELECT customer_id, name, email, phone, address
FROM Customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id 
    FROM Accounts 
    WHERE customer_id IS NOT NULL
);

-- 2. Find accounts with no transactions
SELECT account_id, customer_id, account_type, balance, opening_date
FROM Accounts
WHERE account_id NOT IN (
    SELECT DISTINCT account_id 
    FROM Transactions 
    WHERE account_id IS NOT NULL
);

-- 3. Show accounts with balance greater than average
SELECT account_id, customer_id, account_type, balance
FROM Accounts
WHERE balance > (
    SELECT AVG(balance) 
    FROM Accounts
)
ORDER BY balance DESC;

-- 4. Find customers with loan amount above average
SELECT c.customer_id, c.name, l.loan_id, l.loan_amount
FROM Customers c
JOIN Loans l ON c.customer_id = l.customer_id
WHERE l.loan_amount > (
    SELECT AVG(loan_amount) 
    FROM Loans
)
ORDER BY l.loan_amount DESC;

-- 5. Show transactions above average amount
SELECT transaction_id, account_id, transaction_type, amount, transaction_date
FROM Transactions
WHERE amount > (
    SELECT AVG(amount) 
    FROM Transactions
)
ORDER BY amount DESC;


-- ============================================================================
-- SECTION 5: UPDATES & DELETES
-- (Executed safely with conditions)
-- ============================================================================

-- 1. Update account balance (e.g. adding 1500 to account 101)
UPDATE Accounts
SET balance = balance + 1500.00
WHERE account_id = 101;

-- 2. Change customer email
UPDATE Customers
SET email = 'rahul.s.updated@example.com'
WHERE customer_id = 1;

-- 3. Update branch location
UPDATE Branches
SET location = 'Cyberabad, Hyderabad'
WHERE branch_id = 1;

-- 4. Delete inactive accounts (Accounts with zero balance and older than 1 year or without transactions)
-- Safe demonstration deleting test inactive account (if zero balance exists):
DELETE FROM Accounts
WHERE balance = 0.00 
  AND account_id NOT IN (SELECT DISTINCT account_id FROM Transactions);

-- 5. Delete customers with no accounts
-- Deletes prospective/lead customers who never opened an account:
DELETE FROM Customers
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Accounts WHERE customer_id IS NOT NULL);
