-- ============================================================================
-- Banking Management System - Stored Procedures
-- Aligned with Project Specifications
-- ============================================================================

USE banking_management_system;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. Insert New Customer
-- Description: Procedure to insert a new customer with name, email, phone,
--              address, and registration_date.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_insert_customer$$
CREATE PROCEDURE sp_insert_customer(
    IN p_customer_id INT,
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_address VARCHAR(255),
    IN p_registration_date DATE
)
BEGIN
    INSERT INTO Customers (customer_id, name, email, phone, address, registration_date)
    VALUES (p_customer_id, p_name, p_email, p_phone, p_address, p_registration_date);
    
    SELECT CONCAT('Customer ', p_name, ' registered successfully with ID: ', p_customer_id) AS confirmation_message;
END$$

-- ----------------------------------------------------------------------------
-- 2. Update Account Balance
-- Description: Procedure to update account balance using account_id and new balance.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_update_account_balance$$
CREATE PROCEDURE sp_update_account_balance(
    IN p_account_id INT,
    IN p_new_balance DECIMAL(12,2)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM Accounts WHERE account_id = p_account_id;
    
    IF v_exists > 0 THEN
        UPDATE Accounts
        SET balance = p_new_balance
        WHERE account_id = p_account_id;
        
        SELECT CONCAT('Account ID ', p_account_id, ' balance updated successfully to ', p_new_balance) AS confirmation_message;
    ELSE
        SELECT CONCAT('Error: Account ID ', p_account_id, ' does not exist.') AS error_message;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 3. Display Transactions of an Account
-- Description: Procedure to display all transactions of a given account.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_display_account_transactions$$
CREATE PROCEDURE sp_display_account_transactions(
    IN p_account_id INT
)
BEGIN
    SELECT 
        t.transaction_id,
        t.account_id,
        t.transaction_type,
        t.amount,
        t.transaction_date
    FROM Transactions t
    WHERE t.account_id = p_account_id
    ORDER BY t.transaction_date DESC;
END$$

-- ----------------------------------------------------------------------------
-- 4. Calculate Total Bank Balance
-- Description: Procedure to calculate total balance of all accounts.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_calculate_total_bank_balance$$
CREATE PROCEDURE sp_calculate_total_bank_balance(
    OUT p_total_balance DECIMAL(15,2)
)
BEGIN
    SELECT COALESCE(SUM(balance), 0.00) INTO p_total_balance
    FROM Accounts;
    
    SELECT p_total_balance AS total_bank_balance_held;
END$$

-- ----------------------------------------------------------------------------
-- 5. List Accounts of a Customer
-- Description: Procedure to list all accounts of a specific customer.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_list_customer_accounts$$
CREATE PROCEDURE sp_list_customer_accounts(
    IN p_customer_id INT
)
BEGIN
    SELECT 
        c.customer_id,
        c.name AS customer_name,
        a.account_id,
        a.account_type,
        a.balance,
        a.opening_date,
        b.branch_name,
        b.location AS branch_location
    FROM Customers c
    JOIN Accounts a ON c.customer_id = a.customer_id
    LEFT JOIN Branches b ON a.branch_id = b.branch_id
    WHERE c.customer_id = p_customer_id
    ORDER BY a.account_id ASC;
END$$

DELIMITER ;


-- ============================================================================
-- VERIFICATION & EXECUTION EXAMPLES
-- ============================================================================

-- Test 1: Insert New Customer
-- CALL sp_insert_customer(9, 'Manoj Kumar', 'manoj.kumar@example.com', '9876543299', 'Hitech City, Hyderabad', '2024-01-10');

-- Test 2: Update Account Balance
-- CALL sp_update_account_balance(101, 80000.00);

-- Test 3: Display Transactions of Account 101
-- CALL sp_display_account_transactions(101);

-- Test 4: Calculate Total Bank Balance
-- CALL sp_calculate_total_bank_balance(@total_balance);

-- Test 5: List Accounts of Customer 1
-- CALL sp_list_customer_accounts(1);
