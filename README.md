# 🏦 ApexBank - Banking Management System

An end-to-end, production-grade **Banking Management System** engineered exactly to the specifications provided in the project document. Features a complete **MySQL 8.0 relational database**, a high-performance **FastAPI backend (Python)**, and a modern, responsive **Executive Banking Web Dashboard** with real-time analytics, procedure invocation, and an interactive SQL query terminal.

---

## ⚡ 1-Click Launch (Quick Start)

To start the complete project (database verification + backend + browser dashboard):

1. **Option A (Double-Click Batch File):**
   * Double-click [`run_project.bat`](file:///c:/Users/DELL/OneDrive/Desktop/BANKING-MANAGEMENT-SYSTEM/run_project.bat) in the project folder.
2. **Option B (PowerShell):**
   ```powershell
   .\run_project.ps1
   ```
3. **Option C (Manual Terminal):**
   ```bash
   # Run DB setup & seed verification:
   backend\venv\Scripts\python.exe backend\run_setup.py

   # Start backend & dashboard server:
   backend\venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000 --reload
   ```
4. Open your browser at **[http://localhost:8000](http://localhost:8000)** (Interactive Swagger API docs at **[http://localhost:8000/docs](http://localhost:8000/docs)**).

---

## 🏛 System Architecture & ER Diagram

```mermaid
erDiagram
    BRANCHES ||--o{ EMPLOYEES : employs
    BRANCHES ||--o{ ACCOUNTS : manages
    CUSTOMERS ||--o{ ACCOUNTS : owns
    CUSTOMERS ||--o{ LOANS : borrows
    ACCOUNTS ||--o{ TRANSACTIONS : logs

    BRANCHES {
        int branch_id PK
        varchar branch_name
        varchar location
    }

    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar email UK
        varchar phone
        varchar address
        date registration_date
    }

    ACCOUNTS {
        int account_id PK
        int customer_id FK
        int branch_id FK
        varchar account_type
        decimal balance
        date opening_date
    }

    TRANSACTIONS {
        int transaction_id PK
        int account_id FK
        varchar transaction_type
        decimal amount
        date transaction_date
    }

    LOANS {
        int loan_id PK
        int customer_id FK
        decimal loan_amount
        decimal interest_rate
        date loan_date
    }

    EMPLOYEES {
        int employee_id PK
        int branch_id FK
        varchar employee_name
        varchar position
        decimal salary
        date joining_date
    }
```

---

## 📂 Project Directory Structure

```
BANKING-MANAGEMENT-SYSTEM/
│
├── run_project.bat                  # 1-Click Windows Batch Launcher
├── run_project.ps1                  # PowerShell Launcher Script
├── README.md                        # Master Project Documentation & Specification Guide
├── schema.sql                       # DDL creating all 6 tables with primary & foreign keys
├── seed_data.sql                    # Carefully crafted sample data for all requirements
├── queries.sql                      # Solved Basic Queries, Joins, Aggregates, Subqueries, Updates
├── views.sql                        # All 5 Database Views requested in document
├── stored_procedures.sql            # All 5 Stored Procedures with execution calls
├── reports_and_analysis.sql         # 6 Analytical Queries & Business Reports
├── all_in_one_solution.sql          # Unified SQL script for MySQL Workbench / CLI
│
├── database/                        # Database scripts copy for clean directory separation
│   ├── schema.sql
│   ├── seed_data.sql
│   ├── views.sql
│   ├── stored_procedures.sql
│   ├── queries.sql
│   └── reports_and_analysis.sql
│
├── backend/                         # FastAPI Python Backend
│   ├── main.py                      # REST API with 49 endpoints matching document specs
│   ├── run_setup.py                 # Automated SQL schema & seed loader
│   ├── test_api.py                  # Automated backend API verification suite
│   └── venv/                        # Python virtual environment (FastAPI, MySQL Connector, Uvicorn)
│
└── frontend/                        # Modern Web Dashboard (Vanilla JS + CSS + HTML5)
    ├── index.html                   # Responsive SPA layout with 9 functional views
    ├── style.css                    # Professional fintech dark/light UI design
    └── app.js                       # Asynchronous client routing, Chart.js integrations & modals
```

---

## 📋 Complete Solutions to Project Specifications

Every single requirement from the specification document is implemented in SQL, exposed via the REST API, and demonstrated in the interactive Web Dashboard.

### 1. Database Tables (DDL)
1. **Customers:** `customer_id (PK)`, `name`, `email (UK)`, `phone`, `address`, `registration_date`.
2. **Accounts:** `account_id (PK)`, `customer_id (FK)`, `branch_id (FK)`, `account_type`, `balance`, `opening_date`.
3. **Transactions:** `transaction_id (PK)`, `account_id (FK)`, `transaction_type`, `amount`, `transaction_date`.
4. **Loans:** `loan_id (PK)`, `customer_id (FK)`, `loan_amount`, `interest_rate`, `loan_date`.
5. **Employees:** `employee_id (PK)`, `employee_name`, `branch_id (FK)`, `position`, `salary`, `joining_date`.
6. **Branches:** `branch_id (PK)`, `branch_name`, `location`.

---

### 2. Basic Queries
* **Display accounts with balance greater than 50,000:**
  ```sql
  SELECT * FROM Accounts WHERE balance > 50000.00 ORDER BY balance DESC;
  ```
* **Show all customers from Hyderabad:**
  ```sql
  SELECT * FROM Customers WHERE address LIKE '%Hyderabad%';
  ```
* **List savings accounts:**
  ```sql
  SELECT * FROM Accounts WHERE account_type = 'Savings';
  ```
* **Display employees joined after 2022:**
  ```sql
  SELECT * FROM Employees WHERE joining_date > '2022-12-31';
  ```

---

### 3. Joins
* **Show customer name with their accounts:**
  ```sql
  SELECT c.customer_id, c.name, a.account_id, a.account_type, a.balance
  FROM Customers c
  JOIN Accounts a ON c.customer_id = a.customer_id;
  ```
* **Display account with transaction details:**
  ```sql
  SELECT a.account_id, a.account_type, t.transaction_id, t.transaction_type, t.amount, t.transaction_date
  FROM Accounts a
  JOIN Transactions t ON a.account_id = t.account_id
  ORDER BY t.transaction_date DESC;
  ```
* **Show loan details with customer information:**
  ```sql
  SELECT l.loan_id, l.loan_amount, l.interest_rate, c.customer_id, c.name, c.phone
  FROM Loans l
  JOIN Customers c ON l.customer_id = c.customer_id;
  ```
* **List employees with their branch:**
  ```sql
  SELECT e.employee_id, e.employee_name, e.position, b.branch_name, b.location
  FROM Employees e
  LEFT JOIN Branches b ON e.branch_id = b.branch_id;
  ```
* **Show customers with their transactions:**
  ```sql
  SELECT c.name, a.account_id, t.transaction_id, t.transaction_type, t.amount, t.transaction_date
  FROM Customers c
  JOIN Accounts a ON c.customer_id = a.customer_id
  JOIN Transactions t ON a.account_id = t.account_id;
  ```

---

### 4. Aggregate Functions
* **Count total number of customers:**
  ```sql
  SELECT COUNT(*) AS total_customers FROM Customers;
  ```
* **Find average account balance:**
  ```sql
  SELECT ROUND(AVG(balance), 2) AS average_balance FROM Accounts;
  ```
* **Calculate total loan amount:**
  ```sql
  SELECT SUM(loan_amount) AS total_loans FROM Loans;
  ```
* **Count total transactions:**
  ```sql
  SELECT COUNT(*) AS total_transactions FROM Transactions;
  ```
* **Find highest account balance:**
  ```sql
  SELECT MAX(balance) AS highest_balance FROM Accounts;
  ```

---

### 5. Subqueries
* **Find customers who have no accounts:**
  ```sql
  SELECT * FROM Customers 
  WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Accounts WHERE customer_id IS NOT NULL);
  ```
* **Find accounts with no transactions:**
  ```sql
  SELECT * FROM Accounts 
  WHERE account_id NOT IN (SELECT DISTINCT account_id FROM Transactions WHERE account_id IS NOT NULL);
  ```
* **Show accounts with balance greater than average:**
  ```sql
  SELECT * FROM Accounts WHERE balance > (SELECT AVG(balance) FROM Accounts);
  ```
* **Find customers with loan amount above average:**
  ```sql
  SELECT c.name, l.loan_amount FROM Customers c
  JOIN Loans l ON c.customer_id = l.customer_id
  WHERE l.loan_amount > (SELECT AVG(loan_amount) FROM Loans);
  ```
* **Show transactions above average amount:**
  ```sql
  SELECT * FROM Transactions WHERE amount > (SELECT AVG(amount) FROM Transactions);
  ```

---

### 6. Updates & Deletes
* **Update account balance:**
  ```sql
  UPDATE Accounts SET balance = balance + 1500.00 WHERE account_id = 101;
  ```
* **Change customer email:**
  ```sql
  UPDATE Customers SET email = 'rahul.new@example.com' WHERE customer_id = 1;
  ```
* **Update branch location:**
  ```sql
  UPDATE Branches SET location = 'Cyberabad, Hyderabad' WHERE branch_id = 1;
  ```
* **Delete inactive accounts (zero balance & no transactions):**
  ```sql
  DELETE FROM Accounts WHERE balance = 0.00 AND account_id NOT IN (SELECT DISTINCT account_id FROM Transactions);
  ```
* **Delete customers with no accounts:**
  ```sql
  DELETE FROM Customers WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Accounts WHERE customer_id IS NOT NULL);
  ```

---

### 7. Views
1. **`vw_customer_accounts`:** Customer details combined with their accounts and branch.
2. **`vw_transaction_details`:** Transaction ledger with account and customer names.
3. **`vw_customer_loans`:** Loan records joined with customer contact data.
4. **`vw_total_balance_per_customer`:** Total accounts and collective balance per customer.
5. **`vw_high_value_transactions`:** Transactions $\ge$ ₹25,000 for compliance tracking.

---

### 8. Stored Procedures
1. **`sp_insert_customer`:**
   ```sql
   CALL sp_insert_customer(9, 'Manoj Kumar', 'manoj.k@example.com', '9876543299', 'Hyderabad', '2024-01-10');
   ```
2. **`sp_update_account_balance`:**
   ```sql
   CALL sp_update_account_balance(101, 80000.00);
   ```
3. **`sp_display_account_transactions`:**
   ```sql
   CALL sp_display_account_transactions(101);
   ```
4. **`sp_calculate_total_bank_balance`:**
   ```sql
   CALL sp_calculate_total_bank_balance(@total);
   ```
5. **`sp_list_customer_accounts`:**
   ```sql
   CALL sp_list_customer_accounts(1);
   ```

---

### 9. Reports / Analysis
* **Top 5 customers with highest balance:**
  ```sql
  SELECT c.customer_id, c.name, SUM(a.balance) AS total_balance
  FROM Customers c JOIN Accounts a ON c.customer_id = a.customer_id
  GROUP BY c.customer_id, c.name ORDER BY total_balance DESC LIMIT 5;
  ```
* **Most active customers by transaction count:**
  ```sql
  SELECT c.name, COUNT(t.transaction_id) AS tx_count
  FROM Customers c JOIN Accounts a ON c.customer_id = a.customer_id JOIN Transactions t ON a.account_id = t.account_id
  GROUP BY c.customer_id, c.name ORDER BY tx_count DESC;
  ```
* **Monthly transaction report:**
  ```sql
  SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month, transaction_type, COUNT(*), SUM(amount)
  FROM Transactions GROUP BY month, transaction_type ORDER BY month DESC;
  ```
* **Branch with highest deposits:**
  ```sql
  SELECT b.branch_name, b.location, SUM(a.balance) AS total_deposits
  FROM Branches b JOIN Accounts a ON b.branch_id = a.branch_id GROUP BY b.branch_id ORDER BY total_deposits DESC;
  ```
* **Customer transaction analysis (Deposits vs Withdrawals):**
  ```sql
  SELECT c.name, SUM(CASE WHEN t.transaction_type='Deposit' THEN t.amount ELSE 0 END) AS deposits,
                 SUM(CASE WHEN t.transaction_type='Withdrawal' THEN t.amount ELSE 0 END) AS withdrawals
  FROM Customers c JOIN Accounts a ON c.customer_id = a.customer_id JOIN Transactions t ON a.account_id = t.account_id
  GROUP BY c.customer_id, c.name;
  ```
* **Highest loan customers:**
  ```sql
  SELECT c.name, SUM(l.loan_amount) AS total_borrowed
  FROM Customers c JOIN Loans l ON c.customer_id = l.customer_id GROUP BY c.customer_id ORDER BY total_borrowed DESC;
  ```

---

## 💻 Web Dashboard Views Walkthrough

The web dashboard is an interactive single-page application built with modern HTML5, CSS3, and JavaScript that directly queries the live database:

1. **Executive Dashboard (`#dashboard`):** Real-time KPI summary (Customers, Deposits, Loans, Transactions), interactive Chart.js graphs for branch deposits and monthly cash flow, recent ledger, and 1-click Stored Procedure launchers.
2. **Customers (`#customers`):** Full client directory with filter chips for *Hyderabad Only* and *Customers with No Accounts*, action buttons to view accounts (via Stored Procedure 5) or update email, modal to register new customer (via Stored Procedure 1), and button to delete inactive customers.
3. **Accounts (`#accounts`):** View balances, filter by *Balance > 50k*, *Savings*, *No Transactions*, and *Above Average Balance*, plus balance update modal (via Stored Procedure 2) and delete zero-balance accounts.
4. **Transactions Ledger (`#transactions`):** Complete transaction history, filter *High-Value* and *Above Average*, filter by account ID (via Stored Procedure 3), and record new transaction modal.
5. **Loans Portfolio (`#loans`):** Active loans, interest rate indicators, *Above Average Loans* subquery, and *Highest Borrowers* ranking.
6. **Staff & Branches (`#employees`):** Employee directory, *Joined After 2022* filter, branch deposit leaderboard, and branch location editor.
7. **Database Views (`#views`):** Tabbed visual explorer for all 5 database views with full schema inspection.
8. **SQL Query Console (`#sql-runner`):** Built-in SQL terminal with pre-loaded library of all document queries. Click any query to load and execute with live runtime performance metrics.
9. **Reports & Analytics (`#reports`):** Business intelligence tables for Top 5 customers, Most Active, Highest Loans, and Monthly Volume breakdown.
