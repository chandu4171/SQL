-- ============================================================================
-- Banking Management System - Seed Data
-- Aligned with Project Specifications
-- ============================================================================

USE banking_management_system;

-- ----------------------------------------------------------------------------
-- 1. Insert Branches
-- ----------------------------------------------------------------------------
INSERT INTO Branches (branch_id, branch_name, location) VALUES
(1, 'Hitech City Branch', 'Hyderabad'),
(2, 'Banjara Hills Branch', 'Hyderabad'),
(3, 'Indiranagar Branch', 'Bangalore'),
(4, 'Bandra Kurla Branch', 'Mumbai'),
(5, 'Connaught Place Branch', 'Delhi');

-- ----------------------------------------------------------------------------
-- 2. Insert Customers
-- Note: Includes customers from Hyderabad and other cities, plus customers
-- without accounts to test subqueries (e.g. Vikram Verma, Ananya Roy).
-- ----------------------------------------------------------------------------
INSERT INTO Customers (customer_id, name, email, phone, address, registration_date) VALUES
(1, 'Rahul Sharma', 'rahul.sharma@example.com', '9876543210', 'Plot 45, Jubilee Hills, Hyderabad', '2021-01-15'),
(2, 'Priya Reddy', 'priya.reddy@example.com', '9876543211', 'Flat 302, Madhapur, Hyderabad', '2021-03-20'),
(3, 'Amit Patel', 'amit.patel@example.com', '9876543212', '12 MG Road, Bangalore', '2021-06-10'),
(4, 'Sneha Rao', 'sneha.rao@example.com', '9876543213', 'B-104 Gachibowli, Hyderabad', '2022-02-14'),
(5, 'Rohan Mehta', 'rohan.mehta@example.com', '9876543214', '74 Marine Drive, Mumbai', '2022-05-18'),
(6, 'Vikram Verma', 'vikram.verma@example.com', '9876543215', 'Sector 18, Noida, Delhi', '2023-01-10'),
(7, 'Ananya Roy', 'ananya.roy@example.com', '9876543216', 'Kondapur, Hyderabad', '2023-04-22'),
(8, 'Suresh Kumar', 'suresh.kumar@example.com', '9876543217', 'Koramangala, Bangalore', '2020-11-05');

-- ----------------------------------------------------------------------------
-- 3. Insert Accounts
-- Note: Includes balances > 50000 and < 50000, and accounts with no transactions
-- (e.g. account_id 106, 107) to test subqueries.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 4. Insert Transactions
-- Note: Covers deposits, withdrawals, different months, and high-value amounts.
-- Accounts 106 and 107 have no transactions.
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- 5. Insert Loans
-- ----------------------------------------------------------------------------
INSERT INTO Loans (loan_id, customer_id, loan_amount, interest_rate, loan_date) VALUES
(201, 1, 500000.00, 8.50, '2022-01-10'),
(202, 2, 250000.00, 9.20, '2022-06-15'),
(203, 3, 150000.00, 10.00, '2022-09-20'),
(204, 5, 800000.00, 7.80, '2023-02-01'),
(205, 8, 350000.00, 8.75, '2023-05-10');

-- ----------------------------------------------------------------------------
-- 6. Insert Employees
-- Note: Includes employees joined both before and after 2022.
-- ----------------------------------------------------------------------------
INSERT INTO Employees (employee_id, employee_name, branch_id, position, salary, joining_date) VALUES
(1, 'Kavita Iyer', 1, 'Branch Manager', 85000.00, '2020-03-15'),
(2, 'Naresh Kumar', 1, 'Senior Teller', 45000.00, '2021-08-20'),
(3, 'Deepika Sen', 2, 'Loan Officer', 55000.00, '2023-02-01'),
(4, 'Manoj Joshi', 3, 'Branch Manager', 82000.00, '2019-11-10'),
(5, 'Siddharth Rao', 3, 'Assistant Manager', 60000.00, '2023-07-15'),
(6, 'Pooja Hegde', 4, 'Relationship Manager', 58000.00, '2024-01-10'),
(7, 'Arjun Rampal', 5, 'Cashier', 38000.00, '2023-10-05');
