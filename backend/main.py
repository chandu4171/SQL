import os
import datetime
from decimal import Decimal
from typing import Optional, List, Any, Dict
from fastapi import FastAPI, HTTPException, Query, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse, JSONResponse
from fastapi.encoders import jsonable_encoder
from pydantic import BaseModel, EmailStr
import mysql.connector

# ============================================================================
# Database Configuration
# ============================================================================
DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "root")
DB_NAME = os.getenv("DB_NAME", "banking_management_system")
DB_PORT = int(os.getenv("DB_PORT", "3306"))

def get_connection():
    try:
        conn = mysql.connector.connect(
            host=DB_HOST,
            user=DB_USER,
            password=DB_PASSWORD,
            database=DB_NAME,
            port=DB_PORT,
            use_pure=True,
            autocommit=True
        )
        return conn
    except mysql.connector.Error as err:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Database connection failed: {err.msg}"
        )

def serialize_data(data: Any) -> Any:
    """Recursively formats Decimal to float and date to string."""
    if isinstance(data, list):
        return [serialize_data(item) for item in data]
    elif isinstance(data, dict):
        return {k: serialize_data(v) for k, v in data.items()}
    elif isinstance(data, Decimal):
        return float(data)
    elif isinstance(data, (datetime.date, datetime.datetime)):
        return data.isoformat()
    return data

def execute_query(query: str, params: tuple = None, fetch_one: bool = False, fetch_all: bool = True):
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(query, params or ())
        if fetch_one:
            res = cursor.fetchone()
        elif fetch_all:
            res = cursor.fetchall()
        else:
            res = cursor.rowcount
        return serialize_data(res)
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=str(err))
    finally:
        cursor.close()
        conn.close()

# ============================================================================
# FastAPI Application Initialization
# ============================================================================
app = FastAPI(
    title="Banking Management System API",
    description="Full REST API engineered according to project specifications.",
    version="2.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============================================================================
# Pydantic Request Models
# ============================================================================
class CustomerCreate(BaseModel):
    customer_id: int
    name: str
    email: str
    phone: Optional[str] = None
    address: Optional[str] = None
    registration_date: Optional[str] = None

class CustomerEmailUpdate(BaseModel):
    email: str

class AccountCreate(BaseModel):
    account_id: int
    customer_id: int
    branch_id: Optional[int] = 1
    account_type: str = "Savings"
    balance: float = 0.0
    opening_date: Optional[str] = None

class AccountBalanceUpdate(BaseModel):
    balance: float

class TransactionCreate(BaseModel):
    transaction_id: int
    account_id: int
    transaction_type: str  # Deposit or Withdrawal
    amount: float
    transaction_date: Optional[str] = None

class BranchLocationUpdate(BaseModel):
    location: str

class QueryRequest(BaseModel):
    sql: str

# ============================================================================
# System Status & Health
# ============================================================================
@app.get("/api/status")
def get_system_status():
    stats = {}
    try:
        conn = get_connection()
        cur = conn.cursor()
        for tbl in ['Customers', 'Accounts', 'Transactions', 'Loans', 'Employees', 'Branches']:
            cur.execute(f"SELECT COUNT(*) FROM {tbl}")
            stats[tbl.lower() + "_count"] = cur.fetchone()[0]
        cur.close()
        conn.close()
        return {
            "status": "online",
            "database": DB_NAME,
            "counts": stats,
            "timestamp": datetime.datetime.now().isoformat()
        }
    except Exception as e:
        return {"status": "degraded", "error": str(e)}

# ============================================================================
# SECTION 1: CUSTOMER ENDPOINTS & BASIC QUERIES
# ============================================================================
@app.get("/api/customers")
def get_all_customers(search: Optional[str] = None):
    if search:
        return execute_query(
            "SELECT * FROM Customers WHERE name LIKE %s OR email LIKE %s OR address LIKE %s ORDER BY customer_id",
            (f"%{search}%", f"%{search}%", f"%{search}%")
        )
    return execute_query("SELECT * FROM Customers ORDER BY customer_id")

@app.get("/api/customers/hyderabad")
def get_customers_from_hyderabad():
    """Requirement: Show all customers from Hyderabad"""
    return execute_query(
        "SELECT * FROM Customers WHERE address LIKE '%Hyderabad%' ORDER BY customer_id"
    )

@app.get("/api/customers/no-accounts")
def get_customers_with_no_accounts():
    """Requirement: Find customers who have no accounts (Subquery)"""
    sql = """
    SELECT * FROM Customers 
    WHERE customer_id NOT IN (
        SELECT DISTINCT customer_id FROM Accounts WHERE customer_id IS NOT NULL
    )
    ORDER BY customer_id;
    """
    return execute_query(sql)

@app.get("/api/customers/{customer_id}")
def get_customer_by_id(customer_id: int):
    res = execute_query("SELECT * FROM Customers WHERE customer_id = %s", (customer_id,), fetch_one=True)
    if not res:
        raise HTTPException(status_code=404, detail="Customer not found")
    return res

@app.post("/api/customers")
def create_customer(customer: CustomerCreate):
    reg_date = customer.registration_date or datetime.date.today().isoformat()
    sql = """
    INSERT INTO Customers (customer_id, name, email, phone, address, registration_date)
    VALUES (%s, %s, %s, %s, %s, %s)
    """
    execute_query(sql, (customer.customer_id, customer.name, customer.email, customer.phone, customer.address, reg_date), fetch_all=False)
    return {"message": "Customer created successfully", "customer_id": customer.customer_id}

@app.post("/api/customers/procedure-insert")
def insert_customer_procedure(customer: CustomerCreate):
    """Requirement: Stored Procedure 1 - Insert New Customer"""
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        reg_date = customer.registration_date or datetime.date.today().isoformat()
        cursor.callproc('sp_insert_customer', (
            customer.customer_id, customer.name, customer.email, customer.phone, customer.address, reg_date
        ))
        msg = f"Customer {customer.name} (ID: {customer.customer_id}) registered via Stored Procedure!"
        return {"status": "success", "message": msg, "customer_id": customer.customer_id}
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=f"Procedure error: {err.msg}")
    finally:
        cursor.close()
        conn.close()

@app.put("/api/customers/{customer_id}/email")
def update_customer_email(customer_id: int, payload: CustomerEmailUpdate):
    """Requirement: Change customer email (Update)"""
    execute_query(
        "UPDATE Customers SET email = %s WHERE customer_id = %s",
        (payload.email, customer_id),
        fetch_all=False
    )
    return {"message": f"Customer ID {customer_id} email updated to {payload.email}"}

@app.delete("/api/customers/no-accounts")
def delete_customers_with_no_accounts():
    """Requirement: Delete customers with no accounts (Delete)"""
    sql = """
    DELETE FROM Customers 
    WHERE customer_id NOT IN (
        SELECT DISTINCT customer_id FROM Accounts WHERE customer_id IS NOT NULL
    );
    """
    rows_affected = execute_query(sql, fetch_all=False)
    return {"message": f"Deleted {rows_affected} customers without accounts."}

# ============================================================================
# SECTION 2: ACCOUNTS ENDPOINTS
# ============================================================================
@app.get("/api/accounts")
def get_all_accounts():
    sql = """
    SELECT a.*, c.name AS customer_name, b.branch_name 
    FROM Accounts a
    JOIN Customers c ON a.customer_id = c.customer_id
    LEFT JOIN Branches b ON a.branch_id = b.branch_id
    ORDER BY a.account_id;
    """
    return execute_query(sql)

@app.get("/api/accounts/gt-50000")
def get_accounts_gt_50000():
    """Requirement: Display accounts with balance greater than 50000"""
    sql = """
    SELECT a.*, c.name AS customer_name 
    FROM Accounts a
    JOIN Customers c ON a.customer_id = c.customer_id
    WHERE a.balance > 50000.00
    ORDER BY a.balance DESC;
    """
    return execute_query(sql)

@app.get("/api/accounts/savings")
def get_savings_accounts():
    """Requirement: List savings accounts"""
    sql = """
    SELECT a.*, c.name AS customer_name 
    FROM Accounts a
    JOIN Customers c ON a.customer_id = c.customer_id
    WHERE a.account_type = 'Savings'
    ORDER BY a.balance DESC;
    """
    return execute_query(sql)

@app.get("/api/accounts/no-transactions")
def get_accounts_no_transactions():
    """Requirement: Find accounts with no transactions (Subquery)"""
    sql = """
    SELECT a.*, c.name AS customer_name
    FROM Accounts a
    JOIN Customers c ON a.customer_id = c.customer_id
    WHERE a.account_id NOT IN (
        SELECT DISTINCT account_id FROM Transactions WHERE account_id IS NOT NULL
    )
    ORDER BY a.account_id;
    """
    return execute_query(sql)

@app.get("/api/accounts/above-average")
def get_accounts_above_average():
    """Requirement: Show accounts with balance greater than average (Subquery)"""
    sql = """
    SELECT a.*, c.name AS customer_name,
           (SELECT ROUND(AVG(balance), 2) FROM Accounts) AS average_balance
    FROM Accounts a
    JOIN Customers c ON a.customer_id = c.customer_id
    WHERE a.balance > (SELECT AVG(balance) FROM Accounts)
    ORDER BY a.balance DESC;
    """
    return execute_query(sql)

@app.post("/api/accounts")
def create_account(account: AccountCreate):
    opening_date = account.opening_date or datetime.date.today().isoformat()
    sql = """
    INSERT INTO Accounts (account_id, customer_id, branch_id, account_type, balance, opening_date)
    VALUES (%s, %s, %s, %s, %s, %s)
    """
    execute_query(sql, (account.account_id, account.customer_id, account.branch_id, account.account_type, account.balance, opening_date), fetch_all=False)
    return {"message": "Account created successfully", "account_id": account.account_id}

@app.put("/api/accounts/{account_id}/balance")
def update_account_balance(account_id: int, payload: AccountBalanceUpdate):
    """Requirement: Update account balance (Update)"""
    execute_query(
        "UPDATE Accounts SET balance = %s WHERE account_id = %s",
        (payload.balance, account_id),
        fetch_all=False
    )
    return {"message": f"Account ID {account_id} balance updated to {payload.balance}"}

@app.post("/api/accounts/{account_id}/procedure-update-balance")
def procedure_update_account_balance(account_id: int, payload: AccountBalanceUpdate):
    """Requirement: Stored Procedure 2 - Update Account Balance"""
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('sp_update_account_balance', (account_id, payload.balance))
        return {"status": "success", "message": f"Account ID {account_id} balance updated to {payload.balance} via Stored Procedure."}
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=f"Procedure error: {err.msg}")
    finally:
        cursor.close()
        conn.close()

@app.get("/api/accounts/customer/{customer_id}/procedure-list")
def procedure_list_customer_accounts(customer_id: int):
    """Requirement: Stored Procedure 5 - List Accounts of a Customer"""
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('sp_list_customer_accounts', (customer_id,))
        results = []
        for result in cursor.stored_results():
            results.extend(result.fetchall())
        return serialize_data(results)
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=f"Procedure error: {err.msg}")
    finally:
        cursor.close()
        conn.close()

@app.delete("/api/accounts/inactive")
def delete_inactive_accounts():
    """Requirement: Delete inactive accounts (balance = 0 and no transactions)"""
    sql = """
    DELETE FROM Accounts 
    WHERE balance = 0.00 
      AND account_id NOT IN (SELECT DISTINCT account_id FROM Transactions);
    """
    deleted = execute_query(sql, fetch_all=False)
    return {"message": f"Deleted {deleted} inactive zero-balance accounts."}

# ============================================================================
# SECTION 3: TRANSACTIONS ENDPOINTS
# ============================================================================
@app.get("/api/transactions")
def get_all_transactions():
    sql = """
    SELECT t.*, a.customer_id, c.name AS customer_name
    FROM Transactions t
    JOIN Accounts a ON t.account_id = a.account_id
    JOIN Customers c ON a.customer_id = c.customer_id
    ORDER BY t.transaction_date DESC, t.transaction_id DESC;
    """
    return execute_query(sql)

@app.get("/api/transactions/above-average")
def get_transactions_above_average():
    """Requirement: Show transactions above average amount (Subquery)"""
    sql = """
    SELECT t.*, c.name AS customer_name,
           (SELECT ROUND(AVG(amount), 2) FROM Transactions) AS average_transaction_amount
    FROM Transactions t
    JOIN Accounts a ON t.account_id = a.account_id
    JOIN Customers c ON a.customer_id = c.customer_id
    WHERE t.amount > (SELECT AVG(amount) FROM Transactions)
    ORDER BY t.amount DESC;
    """
    return execute_query(sql)

@app.get("/api/transactions/high-value")
def get_high_value_transactions():
    """Requirement: High Value Transactions (View / Threshold >= 25,000)"""
    return execute_query("SELECT * FROM vw_high_value_transactions ORDER BY amount DESC")

@app.get("/api/transactions/account/{account_id}/procedure")
def procedure_get_account_transactions(account_id: int):
    """Requirement: Stored Procedure 3 - Display Transactions of an Account"""
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('sp_display_account_transactions', (account_id,))
        results = []
        for result in cursor.stored_results():
            results.extend(result.fetchall())
        return serialize_data(results)
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=f"Procedure error: {err.msg}")
    finally:
        cursor.close()
        conn.close()

@app.post("/api/transactions")
def create_transaction(txn: TransactionCreate):
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        # Check account
        cursor.execute("SELECT balance FROM Accounts WHERE account_id = %s", (txn.account_id,))
        acc = cursor.fetchone()
        if not acc:
            raise HTTPException(status_code=404, detail="Account not found")
        
        current_balance = float(acc["balance"])
        if txn.transaction_type.lower() == "withdrawal" and current_balance < txn.amount:
            raise HTTPException(status_code=400, detail="Insufficient funds for withdrawal")

        # Insert transaction
        txn_date = txn.transaction_date or datetime.date.today().isoformat()
        cursor.execute(
            "INSERT INTO Transactions (transaction_id, account_id, transaction_type, amount, transaction_date) VALUES (%s, %s, %s, %s, %s)",
            (txn.transaction_id, txn.account_id, txn.transaction_type, txn.amount, txn_date)
        )
        
        # Update balance
        if txn.transaction_type.lower() == "deposit":
            new_bal = current_balance + txn.amount
        else:
            new_bal = current_balance - txn.amount
            
        cursor.execute("UPDATE Accounts SET balance = %s WHERE account_id = %s", (new_bal, txn.account_id))
        return {
            "message": f"{txn.transaction_type} of ₹{txn.amount:,.2f} recorded.",
            "transaction_id": txn.transaction_id,
            "new_balance": new_bal
        }
    finally:
        cursor.close()
        conn.close()

# ============================================================================
# SECTION 4: LOANS ENDPOINTS
# ============================================================================
@app.get("/api/loans")
def get_all_loans():
    """Requirement: Show loan details with customer information (Join)"""
    return execute_query("SELECT * FROM vw_customer_loans ORDER BY loan_amount DESC")

@app.get("/api/loans/above-average")
def get_loans_above_average():
    """Requirement: Find customers with loan amount above average (Subquery)"""
    sql = """
    SELECT c.customer_id, c.name, l.loan_id, l.loan_amount, l.interest_rate,
           (SELECT ROUND(AVG(loan_amount), 2) FROM Loans) AS avg_bank_loan
    FROM Customers c
    JOIN Loans l ON c.customer_id = l.customer_id
    WHERE l.loan_amount > (SELECT AVG(loan_amount) FROM Loans)
    ORDER BY l.loan_amount DESC;
    """
    return execute_query(sql)

@app.get("/api/loans/highest")
def get_highest_loan_customers():
    """Requirement: Highest loan customers (Reports/Analysis)"""
    sql = """
    SELECT c.customer_id, c.name, SUM(l.loan_amount) AS total_borrowed, COUNT(l.loan_id) AS total_loans
    FROM Customers c
    JOIN Loans l ON c.customer_id = l.customer_id
    GROUP BY c.customer_id, c.name
    ORDER BY total_borrowed DESC;
    """
    return execute_query(sql)

# ============================================================================
# SECTION 5: EMPLOYEES & BRANCHES ENDPOINTS
# ============================================================================
@app.get("/api/employees")
def get_all_employees():
    """Requirement: List employees with their branch (Join)"""
    sql = """
    SELECT e.employee_id, e.employee_name, e.position, e.salary, e.joining_date,
           b.branch_name, b.location AS branch_location
    FROM Employees e
    LEFT JOIN Branches b ON e.branch_id = b.branch_id
    ORDER BY e.employee_id;
    """
    return execute_query(sql)

@app.get("/api/employees/joined-after-2022")
def get_employees_after_2022():
    """Requirement: Display employees joined after 2022 (Basic Query)"""
    sql = """
    SELECT e.employee_id, e.employee_name, e.position, e.salary, e.joining_date, b.branch_name
    FROM Employees e
    LEFT JOIN Branches b ON e.branch_id = b.branch_id
    WHERE e.joining_date > '2022-12-31'
    ORDER BY e.joining_date ASC;
    """
    return execute_query(sql)

@app.get("/api/branches")
def get_branches():
    return execute_query("SELECT * FROM Branches ORDER BY branch_id")

@app.put("/api/branches/{branch_id}/location")
def update_branch_location(branch_id: int, payload: BranchLocationUpdate):
    """Requirement: Update branch location (Update)"""
    execute_query(
        "UPDATE Branches SET location = %s WHERE branch_id = %s",
        (payload.location, branch_id),
        fetch_all=False
    )
    return {"message": f"Branch ID {branch_id} location updated to '{payload.location}'"}

@app.get("/api/branches/highest-deposits")
def get_branches_highest_deposits():
    """Requirement: Branch with highest deposits (Reports/Analysis)"""
    sql = """
    SELECT b.branch_id, b.branch_name, b.location,
           COUNT(a.account_id) AS account_count,
           COALESCE(SUM(a.balance), 0.00) AS total_deposits
    FROM Branches b
    LEFT JOIN Accounts a ON b.branch_id = a.branch_id
    GROUP BY b.branch_id, b.branch_name, b.location
    ORDER BY total_deposits DESC;
    """
    return execute_query(sql)

# ============================================================================
# SECTION 6: AGGREGATE FUNCTIONS & REPORTS
# ============================================================================
@app.get("/api/analytics/aggregates")
def get_aggregate_metrics():
    """Requirement: All 5 Document Aggregate Functions"""
    sql = """
    SELECT
        (SELECT COUNT(*) FROM Customers) AS total_customers,
        (SELECT ROUND(COALESCE(AVG(balance), 0), 2) FROM Accounts) AS average_account_balance,
        (SELECT COALESCE(SUM(loan_amount), 0) FROM Loans) AS total_loan_amount,
        (SELECT COUNT(*) FROM Transactions) AS total_transactions,
        (SELECT COALESCE(MAX(balance), 0) FROM Accounts) AS highest_account_balance;
    """
    return execute_query(sql, fetch_one=True)

@app.get("/api/analytics/procedure-total-balance")
def procedure_calculate_total_bank_balance():
    """Requirement: Stored Procedure 4 - Calculate Total Bank Balance"""
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        # OUT parameter passed as None, returns result set from procedure
        cursor.callproc('sp_calculate_total_bank_balance', (0,))
        results = []
        for result in cursor.stored_results():
            results.extend(result.fetchall())
        return serialize_data(results[0] if results else {"total_bank_balance": 0.0})
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=f"Procedure error: {err.msg}")
    finally:
        cursor.close()
        conn.close()

@app.get("/api/reports/top-customers")
def get_top_5_customers():
    """Requirement: Top 5 customers with highest balance"""
    sql = """
    SELECT c.customer_id, c.name, c.email, c.phone,
           COUNT(a.account_id) AS total_accounts,
           COALESCE(SUM(a.balance), 0.00) AS total_balance
    FROM Customers c
    JOIN Accounts a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.name, c.email, c.phone
    ORDER BY total_balance DESC
    LIMIT 5;
    """
    return execute_query(sql)

@app.get("/api/reports/most-active")
def get_most_active_customers():
    """Requirement: Most active customers (by transaction count)"""
    sql = """
    SELECT c.customer_id, c.name,
           COUNT(t.transaction_id) AS transaction_count,
           SUM(CASE WHEN t.transaction_type = 'Deposit' THEN t.amount ELSE 0 END) AS total_deposited,
           SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END) AS total_withdrawn
    FROM Customers c
    JOIN Accounts a ON c.customer_id = a.customer_id
    JOIN Transactions t ON a.account_id = t.account_id
    GROUP BY c.customer_id, c.name
    ORDER BY transaction_count DESC;
    """
    return execute_query(sql)

@app.get("/api/reports/monthly-transactions")
def get_monthly_transaction_report():
    """Requirement: Monthly transaction report"""
    sql = """
    SELECT 
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        transaction_type,
        COUNT(transaction_id) AS total_transactions,
        SUM(amount) AS total_volume,
        ROUND(AVG(amount), 2) AS average_amount
    FROM Transactions
    GROUP BY DATE_FORMAT(transaction_date, '%Y-%m'), transaction_type
    ORDER BY month DESC, transaction_type ASC;
    """
    return execute_query(sql)

@app.get("/api/reports/customer-analysis")
def get_customer_transaction_analysis():
    """Requirement: Customer transaction analysis"""
    sql = """
    SELECT 
        c.customer_id, 
        c.name, 
        COUNT(t.transaction_id) AS total_transactions,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'Deposit' THEN t.amount ELSE 0 END), 0.00) AS total_deposited,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'Withdrawal' THEN t.amount ELSE 0 END), 0.00) AS total_withdrawn,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'Deposit' THEN t.amount ELSE -t.amount END), 0.00) AS net_cashflow
    FROM Customers c
    LEFT JOIN Accounts a ON c.customer_id = a.customer_id
    LEFT JOIN Transactions t ON a.account_id = t.account_id
    GROUP BY c.customer_id, c.name
    ORDER BY total_transactions DESC;
    """
    return execute_query(sql)

# ============================================================================
# SECTION 7: VIEWS ENDPOINTS
# ============================================================================
@app.get("/api/views/customer-accounts")
def view_customer_accounts():
    """Requirement: View - Customer Accounts"""
    return execute_query("SELECT * FROM vw_customer_accounts")

@app.get("/api/views/transaction-details")
def view_transaction_details():
    """Requirement: View - Transaction Details"""
    return execute_query("SELECT * FROM vw_transaction_details ORDER BY transaction_date DESC")

@app.get("/api/views/customer-loans")
def view_customer_loans():
    """Requirement: View - Loan Details with Customers"""
    return execute_query("SELECT * FROM vw_customer_loans")

@app.get("/api/views/total-balance-per-customer")
def view_total_balance_per_customer():
    """Requirement: View - Total Balance per Customer"""
    return execute_query("SELECT * FROM vw_total_balance_per_customer ORDER BY total_balance DESC")

@app.get("/api/views/high-value-transactions")
def view_high_value_transactions():
    """Requirement: View - High Value Transactions"""
    return execute_query("SELECT * FROM vw_high_value_transactions ORDER BY amount DESC")

# ============================================================================
# SECTION 8: INTERACTIVE SQL QUERY RUNNER
# ============================================================================
@app.post("/api/queries/execute")
def execute_custom_sql(req: QueryRequest):
    """Safely executes authorized SELECT, SHOW, or CALL statements for live UI demonstrations."""
    query = req.sql.strip()
    first_word = query.split()[0].upper() if query else ""
    if first_word not in ["SELECT", "SHOW", "DESCRIBE", "EXPLAIN", "CALL"]:
        raise HTTPException(
            status_code=400,
            detail="Interactive runner only accepts SELECT, SHOW, DESCRIBE, EXPLAIN, and CALL queries for safety."
        )

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        start_time = datetime.datetime.now()
        cursor.execute(query)
        if first_word == "CALL":
            rows = []
            for res in cursor.stored_results():
                rows.extend(res.fetchall())
        else:
            rows = cursor.fetchall()
        elapsed_ms = (datetime.datetime.now() - start_time).total_seconds() * 1000
        columns = list(rows[0].keys()) if rows else []
        return {
            "status": "success",
            "execution_time_ms": round(elapsed_ms, 2),
            "row_count": len(rows),
            "columns": columns,
            "data": serialize_data(rows)
        }
    except mysql.connector.Error as err:
        raise HTTPException(status_code=400, detail=str(err))
    finally:
        cursor.close()
        conn.close()

# ============================================================================
# Static Files & Frontend Serving
# ============================================================================
frontend_path = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "frontend")
if os.path.exists(frontend_path):
    app.mount("/", StaticFiles(directory=frontend_path, html=True), name="frontend")