-- ============================================================================
-- Banking Management System - Seed Data
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: Realistic sample data for branches, staff, customers, accounts,
--              cards, loans, payments, and transaction ledger.
-- ============================================================================

USE banking_system;

-- Disable foreign key checks for clean bulk population
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- 1. SEED: branches
-- ----------------------------------------------------------------------------
TRUNCATE TABLE branches;
INSERT INTO branches (branch_id, branch_code, branch_name, address_line1, address_line2, city, state, postal_code, phone_number, email, manager_name, opened_date, is_active) VALUES
(1, 'BR-NYC-001', 'Manhattan Flagship Branch', '350 Fifth Ave', 'Suite 100', 'New York', 'NY', '10118', '+1-212-555-0101', 'nyc.flagship@apexbank.com', 'Eleanor Vance', '2015-03-15', TRUE),
(2, 'BR-BKL-002', 'Downtown Brooklyn Branch', '100 Atlantic Ave', NULL, 'Brooklyn', 'NY', '11201', '+1-718-555-0122', 'brooklyn@apexbank.com', 'Marcus Brody', '2017-06-20', TRUE),
(3, 'BR-SFO-003', 'San Francisco Financial Hub', '555 California St', 'Floor 12', 'San Francisco', 'CA', '94104', '+1-415-555-0188', 'sf.financial@apexbank.com', 'Sarah Chen', '2016-09-10', TRUE),
(4, 'BR-CHI-004', 'Chicago Loop Branch', '233 S Wacker Dr', NULL, 'Chicago', 'IL', '60606', '+1-312-555-0144', 'chicago.loop@apexbank.com', 'David Miller', '2018-01-25', TRUE),
(5, 'BR-ATX-005', 'Austin Downtown Branch', '500 W 2nd St', 'Suite 800', 'Austin', 'TX', '78701', '+1-512-555-0199', 'austin@apexbank.com', 'Sofia Rodriguez', '2020-11-05', TRUE);

-- ----------------------------------------------------------------------------
-- 2. SEED: employees
-- ----------------------------------------------------------------------------
TRUNCATE TABLE employees;
INSERT INTO employees (employee_id, branch_id, employee_code, first_name, last_name, email, phone_number, designation, department, salary, hire_date, status) VALUES
(1, 1, 'EMP-1001', 'Eleanor', 'Vance', 'eleanor.vance@apexbank.com', '+1-212-555-1101', 'Branch Manager', 'Operations', 125000.00, '2015-03-01', 'Active'),
(2, 1, 'EMP-1002', 'Jonathan', 'Hayes', 'jonathan.hayes@apexbank.com', '+1-212-555-1102', 'Senior Teller', 'Retail Banking', 58000.00, '2018-04-12', 'Active'),
(3, 1, 'EMP-1003', 'Emily', 'Watson', 'emily.watson@apexbank.com', '+1-212-555-1103', 'Loan Officer', 'Loans & Credit', 84000.00, '2019-07-15', 'Active'),
(4, 2, 'EMP-1004', 'Marcus', 'Brody', 'marcus.brody@apexbank.com', '+1-718-555-1104', 'Branch Manager', 'Operations', 118000.00, '2017-06-01', 'Active'),
(5, 2, 'EMP-1005', 'Rachel', 'Green', 'rachel.green@apexbank.com', '+1-718-555-1105', 'Teller', 'Retail Banking', 48000.00, '2021-02-18', 'Active'),
(6, 3, 'EMP-1006', 'Sarah', 'Chen', 'sarah.chen@apexbank.com', '+1-415-555-1106', 'Branch Manager', 'Operations', 135000.00, '2016-08-15', 'Active'),
(7, 3, 'EMP-1007', 'Alex', 'Rivera', 'alex.rivera@apexbank.com', '+1-415-555-1107', 'Loan Officer', 'Loans & Credit', 92000.00, '2019-10-01', 'Active'),
(8, 4, 'EMP-1008', 'David', 'Miller', 'david.miller@apexbank.com', '+1-312-555-1108', 'Branch Manager', 'Operations', 115000.00, '2018-01-10', 'Active'),
(9, 4, 'EMP-1009', 'Chloe', 'Bennett', 'chloe.bennett@apexbank.com', '+1-312-555-1109', 'Compliance Officer', 'Compliance', 89000.00, '2020-05-11', 'Active'),
(10, 5, 'EMP-1010', 'Sofia', 'Rodriguez', 'sofia.rodriguez@apexbank.com', '+1-512-555-1110', 'Branch Manager', 'Operations', 120000.00, '2020-10-15', 'Active');

-- ----------------------------------------------------------------------------
-- 3. SEED: customers
-- ----------------------------------------------------------------------------
TRUNCATE TABLE customers;
INSERT INTO customers (customer_id, customer_code, first_name, last_name, date_of_birth, gender, email, phone_number, national_id, tax_identifier, address_line1, address_line2, city, state, postal_code, country, kyc_status, kyc_verified_at, risk_profile, customer_status) VALUES
(1, 'CUST-20001', 'Alice', 'Smith', '1985-04-12', 'Female', 'alice.smith@example.com', '+1-917-555-2001', 'PASS-US-982141', 'TX-982-141', '124 E 40th St', 'Apt 4B', 'New York', 'NY', '10016', 'United States', 'Verified', '2021-01-15 10:30:00', 'Low', 'Active'),
(2, 'CUST-20002', 'Brian', 'Johnson', '1990-11-23', 'Male', 'brian.johnson@example.com', '+1-917-555-2002', 'PASS-US-482910', 'TX-482-910', '78 Clinton St', NULL, 'New York', 'NY', '10002', 'United States', 'Verified', '2021-03-20 14:15:00', 'Low', 'Active'),
(3, 'CUST-20003', 'Clara', 'Martinez', '1978-08-30', 'Female', 'clara.martinez@example.com', '+1-347-555-2003', 'PASS-US-771239', 'TX-771-239', '412 Prospect Park W', NULL, 'Brooklyn', 'NY', '11215', 'United States', 'Verified', '2021-05-10 09:00:00', 'Low', 'Active'),
(4, 'CUST-20004', 'David', 'Kim', '1995-02-14', 'Male', 'david.kim@example.com', '+1-415-555-2004', 'PASS-US-332901', 'TX-332-901', '2100 Mission St', 'Suite 12', 'San Francisco', 'CA', '94110', 'United States', 'Verified', '2022-02-01 11:20:00', 'Medium', 'Active'),
(5, 'CUST-20005', 'Emma', 'Brown', '1988-12-05', 'Female', 'emma.brown@example.com', '+1-415-555-2005', 'PASS-US-102948', 'TX-102-948', '840 Sutter St', 'Apt 2A', 'San Francisco', 'CA', '94109', 'United States', 'Verified', '2022-04-18 16:45:00', 'Low', 'Active'),
(6, 'CUST-20006', 'Frank', 'Thomas', '1965-07-19', 'Male', 'frank.thomas@example.com', '+1-312-555-2006', 'PASS-US-891024', 'TX-891-024', '600 N Michigan Ave', NULL, 'Chicago', 'IL', '60611', 'United States', 'Verified', '2020-08-14 13:00:00', 'Low', 'Active'),
(7, 'CUST-20007', 'Grace', 'Lee', '1992-09-08', 'Female', 'grace.lee@example.com', '+1-312-555-2007', 'PASS-US-661902', 'TX-661-902', '1400 S Lake Shore Dr', NULL, 'Chicago', 'IL', '60605', 'United States', 'Verified', '2022-09-05 15:30:00', 'Low', 'Active'),
(8, 'CUST-20008', 'Henry', 'Wilson', '1982-01-29', 'Male', 'henry.wilson@example.com', '+1-512-555-2008', 'PASS-US-554129', 'TX-554-129', '1100 Congress Ave', NULL, 'Austin', 'TX', '78701', 'United States', 'Verified', '2021-11-22 10:10:00', 'Medium', 'Active'),
(9, 'CUST-20009', 'Isabella', 'Garcia', '1998-05-17', 'Female', 'isabella.g@example.com', '+1-512-555-2009', 'PASS-US-778811', 'TX-778-811', '2400 E 6th St', NULL, 'Austin', 'TX', '78702', 'United States', 'Pending', NULL, 'Medium', 'Active'),
(10, 'CUST-20010', 'James', 'Taylor', '1972-10-03', 'Male', 'james.taylor@example.com', '+1-917-555-2010', 'PASS-US-339911', 'TX-339-911', '15 Central Park W', 'Penthouse 3', 'New York', 'NY', '10023', 'United States', 'Verified', '2019-04-10 11:00:00', 'Low', 'Active'),
(11, 'CUST-20011', 'Kavita', 'Patel', '1987-03-25', 'Female', 'kavita.patel@example.com', '+1-415-555-2011', 'PASS-US-224488', 'TX-224-488', '350 Townsend St', NULL, 'San Francisco', 'CA', '94107', 'United States', 'Verified', '2021-07-19 14:00:00', 'Low', 'Active'),
(12, 'CUST-20012', 'Lucas', 'Muller', '1993-06-11', 'Male', 'lucas.muller@example.com', '+1-312-555-2012', 'PASS-US-991133', 'TX-991-133', '850 W Adams St', NULL, 'Chicago', 'IL', '60607', 'United States', 'Rejected', NULL, 'High', 'Suspended');

-- ----------------------------------------------------------------------------
-- 4. SEED: accounts
-- ----------------------------------------------------------------------------
TRUNCATE TABLE accounts;
INSERT INTO accounts (account_id, account_number, customer_id, branch_id, account_type, currency, balance, minimum_balance, interest_rate, overdraft_limit, status, opened_date) VALUES
(1, 'AC-1000000001', 1, 1, 'Savings', 'USD', 28500.00, 100.00, 3.50, 0.00, 'Active', '2021-01-20'),
(2, 'AC-1000000002', 1, 1, 'Checking', 'USD', 4200.50, 0.00, 0.10, 1000.00, 'Active', '2021-01-20'),
(3, 'AC-1000000003', 2, 1, 'Checking', 'USD', 1850.75, 0.00, 0.10, 500.00, 'Active', '2021-03-22'),
(4, 'AC-1000000004', 3, 2, 'Savings', 'USD', 45000.00, 100.00, 3.50, 0.00, 'Active', '2021-05-12'),
(5, 'AC-1000000005', 3, 2, 'Fixed Deposit', 'USD', 50000.00, 1000.00, 6.25, 0.00, 'Active', '2022-01-10'),
(6, 'AC-1000000006', 4, 3, 'Checking', 'USD', 12350.00, 0.00, 0.10, 2000.00, 'Active', '2022-02-05'),
(7, 'AC-1000000007', 5, 3, 'Savings', 'USD', 18900.25, 100.00, 3.50, 0.00, 'Active', '2022-04-20'),
(8, 'AC-1000000008', 6, 4, 'Money Market', 'USD', 95400.00, 2500.00, 4.75, 0.00, 'Active', '2020-08-20'),
(9, 'AC-1000000009', 7, 4, 'Checking', 'USD', 3600.00, 0.00, 0.10, 500.00, 'Active', '2022-09-10'),
(10, 'AC-1000000010', 8, 5, 'Savings', 'USD', 32000.00, 100.00, 3.50, 0.00, 'Active', '2021-11-25'),
(11, 'AC-1000000011', 10, 1, 'Money Market', 'USD', 185000.00, 2500.00, 4.75, 5000.00, 'Active', '2019-04-15'),
(12, 'AC-1000000012', 10, 1, 'Checking', 'USD', 32500.00, 0.00, 0.10, 10000.00, 'Active', '2019-04-15'),
(13, 'AC-1000000013', 11, 3, 'Savings', 'USD', 64000.00, 100.00, 3.50, 0.00, 'Active', '2021-07-25'),
(14, 'AC-1000000014', 11, 3, 'Fixed Deposit', 'USD', 100000.00, 1000.00, 6.25, 0.00, 'Active', '2022-05-15'),
(15, 'AC-1000000015', 12, 4, 'Checking', 'USD', 250.00, 0.00, 0.10, 0.00, 'Frozen', '2022-10-01');

-- ----------------------------------------------------------------------------
-- 5. SEED: cards
-- ----------------------------------------------------------------------------
TRUNCATE TABLE cards;
INSERT INTO cards (card_id, account_id, card_number_masked, card_type, card_network, expiry_date, cvv_hash, daily_withdrawal_limit, daily_online_limit, is_contactless_enabled, is_international_enabled, card_status, issued_date) VALUES
(1, 2, '4111-XXXX-XXXX-1021', 'Debit', 'Visa', '2027-01-31', SHA2('892', 256), 1000.00, 3000.00, TRUE, TRUE, 'Active', '2021-01-20'),
(2, 3, '5200-XXXX-XXXX-3342', 'Debit', 'MasterCard', '2026-03-31', SHA2('441', 256), 800.00, 2000.00, TRUE, FALSE, 'Active', '2021-03-22'),
(3, 4, '4000-XXXX-XXXX-8821', 'Debit', 'Visa', '2027-05-31', SHA2('719', 256), 1500.00, 5000.00, TRUE, TRUE, 'Active', '2021-05-15'),
(4, 6, '5412-XXXX-XXXX-9912', 'Debit', 'MasterCard', '2026-02-28', SHA2('102', 256), 1000.00, 3500.00, TRUE, TRUE, 'Active', '2022-02-07'),
(5, 7, '4242-XXXX-XXXX-4242', 'Debit', 'Visa', '2027-04-30', SHA2('315', 256), 1000.00, 2500.00, TRUE, FALSE, 'Active', '2022-04-22'),
(6, 9, '3782-XXXXXX-0012', 'Credit', 'Amex', '2026-09-30', SHA2('558', 256), 2000.00, 10000.00, TRUE, TRUE, 'Active', '2022-09-12'),
(7, 10, '5100-XXXX-XXXX-7721', 'Debit', 'MasterCard', '2026-11-30', SHA2('904', 256), 1200.00, 4000.00, TRUE, TRUE, 'Active', '2021-11-26'),
(8, 12, '3714-XXXXXX-4491', 'Credit', 'Amex', '2028-04-30', SHA2('662', 256), 5000.00, 25000.00, TRUE, TRUE, 'Active', '2019-04-18'),
(9, 13, '4312-XXXX-XXXX-1129', 'Debit', 'Visa', '2027-07-31', SHA2('801', 256), 1500.00, 5000.00, TRUE, TRUE, 'Active', '2021-07-28'),
(10, 15, '5500-XXXX-XXXX-9001', 'Debit', 'MasterCard', '2025-10-31', SHA2('344', 256), 500.00, 1000.00, FALSE, FALSE, 'Blocked', '2022-10-02');

-- ----------------------------------------------------------------------------
-- 6. SEED: loans
-- ----------------------------------------------------------------------------
TRUNCATE TABLE loans;
INSERT INTO loans (loan_id, loan_number, customer_id, branch_id, approved_by_employee_id, loan_type, principal_amount, annual_interest_rate, tenure_months, monthly_emi, total_amount_payable, total_interest_payable, balance_remaining, disbursed_date, maturity_date, loan_status) VALUES
(1, 'LN-2022-001', 1, 1, 3, 'Auto Loan', 35000.00, 5.50, 48, 813.58, 39051.84, 4051.84, 18500.00, '2022-03-01', '2026-03-01', 'Active'),
(2, 'LN-2021-002', 3, 2, 4, 'Home Mortgage', 450000.00, 4.25, 360, 2213.73, 796942.80, 346942.80, 418000.00, '2021-06-15', '2051-06-15', 'Active'),
(3, 'LN-2022-003', 4, 3, 7, 'Personal Loan', 15000.00, 9.80, 36, 482.60, 17373.60, 2373.60, 6200.00, '2022-05-10', '2025-05-10', 'Active'),
(4, 'LN-2020-004', 6, 4, 8, 'Business Loan', 200000.00, 6.75, 60, 3936.85, 236211.00, 36211.00, 0.00, '2020-09-01', '2025-09-01', 'Closed'),
(5, 'LN-2023-005', 8, 5, 10, 'Personal Loan', 25000.00, 8.50, 24, 1136.56, 27277.44, 2277.44, 14800.00, '2023-01-15', '2025-01-15', 'Active'),
(6, 'LN-2022-006', 12, 4, 8, 'Personal Loan', 10000.00, 11.50, 24, 468.43, 11242.32, 1242.32, 9400.00, '2022-10-15', '2024-10-15', 'Defaulted');

-- ----------------------------------------------------------------------------
-- 7. SEED: loan_payments
-- ----------------------------------------------------------------------------
TRUNCATE TABLE loan_payments;
INSERT INTO loan_payments (payment_id, loan_id, payment_reference, payment_date, amount_paid, principal_component, interest_component, late_fee, payment_method, payment_status, source_account_id) VALUES
(1, 1, 'LPAY-202401-01', '2024-01-05 10:00:00', 813.58, 650.00, 163.58, 0.00, 'Auto-Debit', 'Success', 2),
(2, 1, 'LPAY-202402-01', '2024-02-05 10:00:00', 813.58, 653.00, 160.58, 0.00, 'Auto-Debit', 'Success', 2),
(3, 1, 'LPAY-202403-01', '2024-03-05 10:00:00', 813.58, 656.00, 157.58, 0.00, 'Auto-Debit', 'Success', 2),
(4, 2, 'LPAY-202401-02', '2024-01-15 08:30:00', 2213.73, 733.73, 1480.00, 0.00, 'Online Payment', 'Success', 4),
(5, 2, 'LPAY-202402-02', '2024-02-15 08:30:00', 2213.73, 736.33, 1477.40, 0.00, 'Online Payment', 'Success', 4),
(6, 2, 'LPAY-202403-02', '2024-03-15 08:30:00', 2213.73, 738.94, 1474.79, 0.00, 'Online Payment', 'Success', 4),
(7, 3, 'LPAY-202401-03', '2024-01-10 14:20:00', 482.60, 360.00, 122.60, 0.00, 'Auto-Debit', 'Success', 6),
(8, 3, 'LPAY-202402-03', '2024-02-10 14:20:00', 482.60, 363.00, 119.60, 0.00, 'Auto-Debit', 'Success', 6),
(9, 5, 'LPAY-202401-05', '2024-01-15 16:45:00', 1136.56, 950.00, 186.56, 0.00, 'Online Payment', 'Success', 10),
(10, 5, 'LPAY-202402-05', '2024-02-15 16:45:00', 1136.56, 956.70, 179.86, 0.00, 'Online Payment', 'Success', 10);

-- ----------------------------------------------------------------------------
-- 8. SEED: transactions
-- ----------------------------------------------------------------------------
TRUNCATE TABLE transactions;
INSERT INTO transactions (transaction_id, transaction_reference, account_id, transaction_type, amount, balance_after, currency, related_account_id, channel, description, status, executed_by_employee_id, transaction_date) VALUES
(1, 'TXN-INIT-001', 1, 'Deposit', 25000.00, 25000.00, 'USD', NULL, 'Branch/Counter', 'Initial account funding', 'Success', 2, '2021-01-20 10:00:00'),
(2, 'TXN-INIT-002', 2, 'Deposit', 5000.00, 5000.00, 'USD', NULL, 'Branch/Counter', 'Initial checking deposit', 'Success', 2, '2021-01-20 10:05:00'),
(3, 'TXN-DEP-003', 1, 'Deposit', 3500.00, 28500.00, 'USD', NULL, 'Online Banking', 'Payroll direct deposit', 'Success', NULL, '2024-03-01 06:00:00'),
(4, 'TXN-WDL-004', 2, 'Withdrawal', 500.00, 4500.00, 'USD', NULL, 'ATM', 'ATM Cash Withdrawal Midtown', 'Success', NULL, '2024-03-02 12:15:00'),
(5, 'TXN-TRF-005', 2, 'Transfer_Out', 300.00, 4200.00, 'USD', 3, 'Mobile App', 'Dinner bill split transfer', 'Success', NULL, '2024-03-03 19:30:00'),
(6, 'TXN-TRF-006', 3, 'Transfer_In', 300.00, 1850.75, 'USD', 2, 'Mobile App', 'Dinner bill split received', 'Success', NULL, '2024-03-03 19:30:00'),
(7, 'TXN-INIT-007', 4, 'Deposit', 40000.00, 40000.00, 'USD', NULL, 'Branch/Counter', 'Branch savings deposit', 'Success', 5, '2021-05-12 11:00:00'),
(8, 'TXN-DEP-008', 4, 'Deposit', 5000.00, 45000.00, 'USD', NULL, 'Wire Transfer', 'Inward wire transfer from employer', 'Success', NULL, '2024-02-28 09:30:00'),
(9, 'TXN-INIT-009', 5, 'Deposit', 50000.00, 50000.00, 'USD', NULL, 'Branch/Counter', 'Fixed Deposit booking for 12 months', 'Success', 5, '2022-01-10 14:00:00'),
(10, 'TXN-INIT-010', 6, 'Deposit', 15000.00, 15000.00, 'USD', NULL, 'Branch/Counter', 'Initial checking deposit', 'Success', 7, '2022-02-05 10:30:00'),
(11, 'TXN-WDL-011', 6, 'Withdrawal', 2650.00, 12350.00, 'USD', NULL, 'Online Banking', 'Merchant electronic payment', 'Success', NULL, '2024-03-04 15:45:00'),
(12, 'TXN-INIT-012', 8, 'Deposit', 95400.00, 95400.00, 'USD', NULL, 'Wire Transfer', 'Treasury bond liquidity proceeds', 'Success', 8, '2020-08-20 16:00:00'),
(13, 'TXN-INIT-013', 10, 'Deposit', 30000.00, 30000.00, 'USD', NULL, 'Branch/Counter', 'Savings deposit', 'Success', 10, '2021-11-25 11:20:00'),
(14, 'TXN-DEP-014', 10, 'Deposit', 2000.00, 32000.00, 'USD', NULL, 'Mobile App', 'Mobile check deposit', 'Success', NULL, '2024-02-14 13:10:00'),
(15, 'TXN-INIT-015', 11, 'Deposit', 185000.00, 185000.00, 'USD', NULL, 'Wire Transfer', 'Wealth management fund transfer', 'Success', 1, '2019-04-15 15:00:00'),
(16, 'TXN-INIT-016', 12, 'Deposit', 35000.00, 35000.00, 'USD', NULL, 'Branch/Counter', 'Commercial checking account opening', 'Success', 1, '2019-04-15 15:15:00'),
(17, 'TXN-WDL-017', 12, 'Withdrawal', 2500.00, 32500.00, 'USD', NULL, 'Wire Transfer', 'Quarterly tax disbursement', 'Success', NULL, '2024-03-01 11:00:00'),
(18, 'TXN-INIT-018', 13, 'Deposit', 64000.00, 64000.00, 'USD', NULL, 'Branch/Counter', 'High-yield savings opening', 'Success', 6, '2021-07-25 10:45:00'),
(19, 'TXN-INIT-019', 14, 'Deposit', 100000.00, 100000.00, 'USD', NULL, 'Branch/Counter', '24-Month Fixed Deposit certificate', 'Success', 6, '2022-05-15 11:15:00'),
(20, 'TXN-FEE-020', 2, 'Fee', 15.00, 4185.50, 'USD', NULL, 'Online Banking', 'Monthly service maintenance charge', 'Success', NULL, '2024-03-01 00:00:01'),
(21, 'TXN-DEP-021', 2, 'Deposit', 15.00, 4200.50, 'USD', NULL, 'Online Banking', 'Rebate on monthly account charge', 'Success', NULL, '2024-03-02 10:00:00');

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
