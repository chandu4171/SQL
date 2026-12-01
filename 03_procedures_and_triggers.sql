-- ============================================================================
-- Banking Management System - Stored Procedures & Triggers
-- Version: 1.0.0
-- Dialect: MySQL 8.0+
-- Description: ACID transactions, automated audits, money movement & validations
-- ============================================================================

USE banking_system;

DELIMITER $$

-- ============================================================================
-- SECTION 1: TRIGGERS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Trigger 1: trg_audit_account_update
-- Description: Records balance, overdraft, and status changes in audit_logs
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_audit_account_update$$
CREATE TRIGGER trg_audit_account_update
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance OR OLD.status <> NEW.status OR OLD.overdraft_limit <> NEW.overdraft_limit THEN
        INSERT INTO audit_logs (
            table_name,
            record_id,
            action_type,
            old_value,
            new_value,
            performed_by,
            notes
        ) VALUES (
            'accounts',
            CAST(NEW.account_id AS CHAR),
            'UPDATE',
            JSON_OBJECT(
                'balance', OLD.balance,
                'status', OLD.status,
                'overdraft_limit', OLD.overdraft_limit
            ),
            JSON_OBJECT(
                'balance', NEW.balance,
                'status', NEW.status,
                'overdraft_limit', NEW.overdraft_limit
            ),
            CURRENT_USER(),
            'Account state/balance change detected'
        );
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 2: trg_audit_loan_status_change
-- Description: Audits loan state transitions (e.g., Active -> Defaulted / Closed)
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_audit_loan_status_change$$
CREATE TRIGGER trg_audit_loan_status_change
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF OLD.loan_status <> NEW.loan_status OR OLD.balance_remaining <> NEW.balance_remaining THEN
        INSERT INTO audit_logs (
            table_name,
            record_id,
            action_type,
            old_value,
            new_value,
            performed_by,
            notes
        ) VALUES (
            'loans',
            CAST(NEW.loan_id AS CHAR),
            'UPDATE',
            JSON_OBJECT(
                'loan_status', OLD.loan_status,
                'balance_remaining', OLD.balance_remaining
            ),
            JSON_OBJECT(
                'loan_status', NEW.loan_status,
                'balance_remaining', NEW.balance_remaining
            ),
            CURRENT_USER(),
            CONCAT('Loan status changed from ', OLD.loan_status, ' to ', NEW.loan_status)
        );
    END IF;
END$$

-- ============================================================================
-- SECTION 2: STORED PROCEDURES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Procedure 1: sp_open_account
-- Description: Creates a new bank account with initial deposit handling
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_open_account$$
CREATE PROCEDURE sp_open_account(
    IN p_customer_id INT,
    IN p_branch_id INT,
    IN p_account_type ENUM('Savings', 'Checking', 'Fixed Deposit', 'Money Market', 'Salary'),
    IN p_initial_deposit DECIMAL(15, 2),
    OUT p_account_number VARCHAR(20),
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255)
)
proc_label: BEGIN
    DECLARE v_cust_exists INT DEFAULT 0;
    DECLARE v_branch_exists INT DEFAULT 0;
    DECLARE v_new_acc_id INT;
    DECLARE v_generated_acc_num VARCHAR(20);
    DECLARE v_min_balance DECIMAL(15, 2) DEFAULT 0.00;
    DECLARE v_interest_rate DECIMAL(5, 2) DEFAULT 0.00;

    -- Error handling declaration
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Failed to open account due to an internal database error.';
    END;

    -- Validate initial deposit
    IF p_initial_deposit < 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Initial deposit amount cannot be negative.';
        LEAVE proc_label;
    END IF;

    -- Validate Customer
    SELECT COUNT(*) INTO v_cust_exists FROM customers WHERE customer_id = p_customer_id AND customer_status = 'Active';
    IF v_cust_exists = 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Invalid or non-active customer ID.';
        LEAVE proc_label;
    END IF;

    -- Validate Branch
    SELECT COUNT(*) INTO v_branch_exists FROM branches WHERE branch_id = p_branch_id AND is_active = TRUE;
    IF v_branch_exists = 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Invalid or inactive branch ID.';
        LEAVE proc_label;
    END IF;

    -- Business rules for account types
    IF p_account_type = 'Savings' THEN
        SET v_min_balance = 100.00;
        SET v_interest_rate = 3.50;
    ELSEIF p_account_type = 'Checking' THEN
        SET v_min_balance = 0.00;
        SET v_interest_rate = 0.10;
    ELSEIF p_account_type = 'Fixed Deposit' THEN
        SET v_min_balance = 1000.00;
        SET v_interest_rate = 6.25;
    ELSEIF p_account_type = 'Money Market' THEN
        SET v_min_balance = 2500.00;
        SET v_interest_rate = 4.75;
    ELSE
        SET v_min_balance = 0.00;
        SET v_interest_rate = 1.00;
    END IF;

    IF p_initial_deposit < v_min_balance THEN
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Initial deposit must meet minimum requirement of $', v_min_balance);
        LEAVE proc_label;
    END IF;

    -- Generate Account Number (AC + timestamp suffix + random 4 digits)
    SET v_generated_acc_num = CONCAT('AC', LPAD(FLOOR(RAND() * 8999999999 + 1000000000), 10, '0'));

    START TRANSACTION;

    INSERT INTO accounts (
        account_number,
        customer_id,
        branch_id,
        account_type,
        currency,
        balance,
        minimum_balance,
        interest_rate,
        status,
        opened_date
    ) VALUES (
        v_generated_acc_num,
        p_customer_id,
        p_branch_id,
        p_account_type,
        'USD',
        p_initial_deposit,
        v_min_balance,
        v_interest_rate,
        'Active',
        CURDATE()
    );

    SET v_new_acc_id = LAST_INSERT_ID();

    -- If initial deposit > 0, log transaction
    IF p_initial_deposit > 0 THEN
        INSERT INTO transactions (
            transaction_reference,
            account_id,
            transaction_type,
            amount,
            balance_after,
            currency,
            channel,
            description,
            status
        ) VALUES (
            CONCAT('TXN-DEP-', UNIX_TIMESTAMP(), '-', v_new_acc_id),
            v_new_acc_id,
            'Deposit',
            p_initial_deposit,
            p_initial_deposit,
            'USD',
            'Branch/Counter',
            'Account opening initial deposit',
            'Success'
        );
    END IF;

    COMMIT;

    SET p_account_number = v_generated_acc_num;
    SET p_status = 'SUCCESS';
    SET p_message = 'Account created successfully.';
END$$

-- ----------------------------------------------------------------------------
-- Procedure 2: sp_deposit_funds
-- Description: Secure deposit procedure updating balance and transaction ledger
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_deposit_funds$$
CREATE PROCEDURE sp_deposit_funds(
    IN p_account_number VARCHAR(20),
    IN p_amount DECIMAL(15, 2),
    IN p_channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer'),
    IN p_description VARCHAR(255),
    IN p_employee_id INT,
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255),
    OUT p_txn_ref VARCHAR(40)
)
proc_label: BEGIN
    DECLARE v_account_id INT;
    DECLARE v_current_balance DECIMAL(15, 2);
    DECLARE v_new_balance DECIMAL(15, 2);
    DECLARE v_account_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Transaction failed due to an internal system error.';
        SET p_txn_ref = NULL;
    END;

    IF p_amount <= 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Deposit amount must be greater than zero.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    START TRANSACTION;

    SELECT account_id, balance, status
    INTO v_account_id, v_current_balance, v_account_status
    FROM accounts
    WHERE account_number = p_account_number
    FOR UPDATE;

    IF v_account_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Account not found.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF v_account_status <> 'Active' THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Cannot deposit into ', v_account_status, ' account.');
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    SET v_new_balance = v_current_balance + p_amount;
    SET p_txn_ref = CONCAT('TXN-DEP-', UNIX_TIMESTAMP(), '-', v_account_id);

    UPDATE accounts
    SET balance = v_new_balance
    WHERE account_id = v_account_id;

    INSERT INTO transactions (
        transaction_reference,
        account_id,
        transaction_type,
        amount,
        balance_after,
        currency,
        channel,
        description,
        status,
        executed_by_employee_id
    ) VALUES (
        p_txn_ref,
        v_account_id,
        'Deposit',
        p_amount,
        v_new_balance,
        'USD',
        p_channel,
        COALESCE(p_description, 'Cash / Electronic Deposit'),
        'Success',
        p_employee_id
    );

    COMMIT;

    SET p_status = 'SUCCESS';
    SET p_message = 'Deposit completed successfully.';
END$$

-- ----------------------------------------------------------------------------
-- Procedure 3: sp_withdraw_funds
-- Description: Validates liquidity & overdraft limit before debiting balance
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_withdraw_funds$$
CREATE PROCEDURE sp_withdraw_funds(
    IN p_account_number VARCHAR(20),
    IN p_amount DECIMAL(15, 2),
    IN p_channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer'),
    IN p_description VARCHAR(255),
    IN p_employee_id INT,
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255),
    OUT p_txn_ref VARCHAR(40)
)
proc_label: BEGIN
    DECLARE v_account_id INT;
    DECLARE v_current_balance DECIMAL(15, 2);
    DECLARE v_overdraft_limit DECIMAL(15, 2);
    DECLARE v_new_balance DECIMAL(15, 2);
    DECLARE v_account_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Withdrawal failed due to an internal system error.';
        SET p_txn_ref = NULL;
    END;

    IF p_amount <= 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Withdrawal amount must be greater than zero.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    START TRANSACTION;

    SELECT account_id, balance, overdraft_limit, status
    INTO v_account_id, v_current_balance, v_overdraft_limit, v_account_status
    FROM accounts
    WHERE account_number = p_account_number
    FOR UPDATE;

    IF v_account_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Account not found.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF v_account_status <> 'Active' THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Cannot withdraw from ', v_account_status, ' account.');
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    -- Check if funds + overdraft limit are sufficient
    IF (v_current_balance + v_overdraft_limit) < p_amount THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Insufficient funds including available overdraft limit.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    SET v_new_balance = v_current_balance - p_amount;
    SET p_txn_ref = CONCAT('TXN-WDL-', UNIX_TIMESTAMP(), '-', v_account_id);

    UPDATE accounts
    SET balance = v_new_balance
    WHERE account_id = v_account_id;

    INSERT INTO transactions (
        transaction_reference,
        account_id,
        transaction_type,
        amount,
        balance_after,
        currency,
        channel,
        description,
        status,
        executed_by_employee_id
    ) VALUES (
        p_txn_ref,
        v_account_id,
        'Withdrawal',
        p_amount,
        v_new_balance,
        'USD',
        p_channel,
        COALESCE(p_description, 'Cash / Electronic Withdrawal'),
        'Success',
        p_employee_id
    );

    COMMIT;

    SET p_status = 'SUCCESS';
    SET p_message = 'Withdrawal completed successfully.';
END$$

-- ----------------------------------------------------------------------------
-- Procedure 4: sp_transfer_funds
-- Description: Atomic transfer with deadlock avoidance (ordered lock acquisition)
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_transfer_funds$$
CREATE PROCEDURE sp_transfer_funds(
    IN p_from_account_number VARCHAR(20),
    IN p_to_account_number VARCHAR(20),
    IN p_amount DECIMAL(15, 2),
    IN p_channel ENUM('Branch/Counter', 'ATM', 'Online Banking', 'Mobile App', 'Wire Transfer'),
    IN p_description VARCHAR(255),
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255),
    OUT p_txn_ref VARCHAR(40)
)
proc_label: BEGIN
    DECLARE v_from_id INT;
    DECLARE v_to_id INT;
    DECLARE v_from_balance DECIMAL(15, 2);
    DECLARE v_to_balance DECIMAL(15, 2);
    DECLARE v_from_overdraft DECIMAL(15, 2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);
    DECLARE v_from_new_balance DECIMAL(15, 2);
    DECLARE v_to_new_balance DECIMAL(15, 2);
    DECLARE v_ref_out VARCHAR(40);
    DECLARE v_ref_in VARCHAR(40);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Funds transfer failed and rolled back.';
        SET p_txn_ref = NULL;
    END;

    IF p_from_account_number = p_to_account_number THEN
        SET p_status = 'FAILED';
        SET p_message = 'Source and destination accounts cannot be identical.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF p_amount <= 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Transfer amount must be greater than zero.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    START TRANSACTION;

    -- Lock both rows in a consistent order to prevent deadlock
    IF p_from_account_number < p_to_account_number THEN
        SELECT account_id, balance, overdraft_limit, status
        INTO v_from_id, v_from_balance, v_from_overdraft, v_from_status
        FROM accounts WHERE account_number = p_from_account_number FOR UPDATE;

        SELECT account_id, balance, status
        INTO v_to_id, v_to_balance, v_to_status
        FROM accounts WHERE account_number = p_to_account_number FOR UPDATE;
    ELSE
        SELECT account_id, balance, status
        INTO v_to_id, v_to_balance, v_to_status
        FROM accounts WHERE account_number = p_to_account_number FOR UPDATE;

        SELECT account_id, balance, overdraft_limit, status
        INTO v_from_id, v_from_balance, v_from_overdraft, v_from_status
        FROM accounts WHERE account_number = p_from_account_number FOR UPDATE;
    END IF;

    -- Validation
    IF v_from_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Source account does not exist.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF v_to_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Destination account does not exist.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF v_from_status <> 'Active' THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Source account is ', v_from_status);
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF v_to_status <> 'Active' THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Destination account is ', v_to_status);
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    IF (v_from_balance + v_from_overdraft) < p_amount THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Insufficient funds for transfer.';
        SET p_txn_ref = NULL;
        LEAVE proc_label;
    END IF;

    -- Compute new balances
    SET v_from_new_balance = v_from_balance - p_amount;
    SET v_to_new_balance = v_to_balance + p_amount;

    SET v_ref_out = CONCAT('TXN-TRF-OUT-', UNIX_TIMESTAMP(), '-', v_from_id);
    SET v_ref_in  = CONCAT('TXN-TRF-IN-', UNIX_TIMESTAMP(), '-', v_to_id);

    -- Deduct from sender
    UPDATE accounts SET balance = v_from_new_balance WHERE account_id = v_from_id;
    INSERT INTO transactions (
        transaction_reference, account_id, transaction_type, amount, balance_after,
        currency, related_account_id, channel, description, status
    ) VALUES (
        v_ref_out, v_from_id, 'Transfer_Out', p_amount, v_from_new_balance,
        'USD', v_to_id, p_channel, COALESCE(p_description, CONCAT('Transfer to AC ', p_to_account_number)), 'Success'
    );

    -- Credit to receiver
    UPDATE accounts SET balance = v_to_new_balance WHERE account_id = v_to_id;
    INSERT INTO transactions (
        transaction_reference, account_id, transaction_type, amount, balance_after,
        currency, related_account_id, channel, description, status
    ) VALUES (
        v_ref_in, v_to_id, 'Transfer_In', p_amount, v_to_new_balance,
        'USD', v_from_id, p_channel, COALESCE(p_description, CONCAT('Transfer from AC ', p_from_account_number)), 'Success'
    );

    COMMIT;

    SET p_status = 'SUCCESS';
    SET p_message = 'Funds transferred successfully.';
    SET p_txn_ref = v_ref_out;
END$$

-- ----------------------------------------------------------------------------
-- Procedure 5: sp_pay_loan_emi
-- Description: Processes loan repayments, reduces debt, auto-settles loan
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_pay_loan_emi$$
CREATE PROCEDURE sp_pay_loan_emi(
    IN p_loan_number VARCHAR(25),
    IN p_payment_amount DECIMAL(15, 2),
    IN p_source_account_number VARCHAR(20),
    IN p_payment_method ENUM('Auto-Debit', 'Online Payment', 'Cash/Branch', 'Cheque'),
    OUT p_status VARCHAR(20),
    OUT p_message VARCHAR(255)
)
proc_label: BEGIN
    DECLARE v_loan_id INT;
    DECLARE v_balance_remaining DECIMAL(15, 2);
    DECLARE v_monthly_emi DECIMAL(15, 2);
    DECLARE v_loan_status VARCHAR(20);
    DECLARE v_interest_portion DECIMAL(15, 2);
    DECLARE v_principal_portion DECIMAL(15, 2);
    DECLARE v_source_acc_id INT DEFAULT NULL;
    DECLARE v_source_balance DECIMAL(15, 2);
    DECLARE v_source_overdraft DECIMAL(15, 2);
    DECLARE v_source_status VARCHAR(20);
    DECLARE v_pay_ref VARCHAR(40);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'ERROR';
        SET p_message = 'Loan repayment failed and rolled back.';
    END;

    IF p_payment_amount <= 0 THEN
        SET p_status = 'FAILED';
        SET p_message = 'Payment amount must be greater than zero.';
        LEAVE proc_label;
    END IF;

    START TRANSACTION;

    SELECT loan_id, balance_remaining, monthly_emi, loan_status
    INTO v_loan_id, v_balance_remaining, v_monthly_emi, v_loan_status
    FROM loans
    WHERE loan_number = p_loan_number
    FOR UPDATE;

    IF v_loan_id IS NULL THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = 'Loan account not found.';
        LEAVE proc_label;
    END IF;

    IF v_loan_status NOT IN ('Active', 'Disbursed') THEN
        ROLLBACK;
        SET p_status = 'FAILED';
        SET p_message = CONCAT('Cannot make payment on a loan with status: ', v_loan_status);
        LEAVE proc_label;
    END IF;

    -- If paying via an account, verify and deduct balance
    IF p_source_account_number IS NOT NULL THEN
        SELECT account_id, balance, overdraft_limit, status
        INTO v_source_acc_id, v_source_balance, v_source_overdraft, v_source_status
        FROM accounts
        WHERE account_number = p_source_account_number
        FOR UPDATE;

        IF v_source_acc_id IS NULL THEN
            ROLLBACK;
            SET p_status = 'FAILED';
            SET p_message = 'Source account for repayment not found.';
            LEAVE proc_label;
        END IF;

        IF v_source_status <> 'Active' THEN
            ROLLBACK;
            SET p_status = 'FAILED';
            SET p_message = 'Source account is not active.';
            LEAVE proc_label;
        END IF;

        IF (v_source_balance + v_source_overdraft) < p_payment_amount THEN
            ROLLBACK;
            SET p_status = 'FAILED';
            SET p_message = 'Insufficient balance in source account to pay loan installment.';
            LEAVE proc_label;
        END IF;

        -- Deduct from bank account
        UPDATE accounts SET balance = balance - p_payment_amount WHERE account_id = v_source_acc_id;

        INSERT INTO transactions (
            transaction_reference, account_id, transaction_type, amount, balance_after,
            currency, channel, description, status
        ) VALUES (
            CONCAT('TXN-LNREP-', UNIX_TIMESTAMP(), '-', v_source_acc_id),
            v_source_acc_id, 'Loan_Repayment', p_payment_amount,
            (v_source_balance - p_payment_amount), 'USD', 'Online Banking',
            CONCAT('EMI Repayment for Loan ', p_loan_number), 'Success'
        );
    END IF;

    -- Approximate interest/principal breakdown (e.g. 20% interest, 80% principal)
    SET v_interest_portion = ROUND(p_payment_amount * 0.20, 2);
    SET v_principal_portion = p_payment_amount - v_interest_portion;

    IF p_payment_amount >= v_balance_remaining THEN
        SET v_balance_remaining = 0.00;
        UPDATE loans SET balance_remaining = 0.00, loan_status = 'Closed' WHERE loan_id = v_loan_id;
    ELSE
        SET v_balance_remaining = v_balance_remaining - p_payment_amount;
        UPDATE loans SET balance_remaining = v_balance_remaining WHERE loan_id = v_loan_id;
    END IF;

    SET v_pay_ref = CONCAT('PAY-EMI-', UNIX_TIMESTAMP(), '-', v_loan_id);

    INSERT INTO loan_payments (
        loan_id, payment_reference, amount_paid, principal_component,
        interest_component, payment_method, payment_status, source_account_id
    ) VALUES (
        v_loan_id, v_pay_ref, p_payment_amount, v_principal_portion,
        v_interest_portion, p_payment_method, 'Success', v_source_acc_id
    );

    COMMIT;

    SET p_status = 'SUCCESS';
    SET p_message = CONCAT('Payment of $', p_payment_amount, ' applied successfully. Remaining loan balance: $', v_balance_remaining);
END$$

DELIMITER ;
