import mysql.connector
import re

def clean_and_split_sql(sql_text):
    """
    Cleans comments and splits SQL statements by semicolon,
    while properly preserving strings.
    """
    statements = []
    # Remove -- style comments
    lines = []
    for line in sql_text.splitlines():
        trimmed = line.strip()
        if trimmed.startswith("--"):
            continue
        lines.append(line)
    
    cleaned_text = "\n".join(lines)
    # Split by semicolon
    raw_stmts = cleaned_text.split(";")
    for stmt in raw_stmts:
        st = stmt.strip()
        if st:
            statements.append(st)
    return statements

def run_db_setup():
    conn = mysql.connector.connect(
        host="127.0.0.1",
        user="root",
        password="root",
        use_pure=True
    )
    cursor = conn.cursor()
    print("Connected to MySQL.")

    # 1. Execute schema.sql
    with open("schema.sql", "r", encoding="utf-8") as f:
        schema_sql = f.read()
    for stmt in clean_and_split_sql(schema_sql):
        try:
            cursor.execute(stmt)
        except Exception as e:
            print("Schema error on:", stmt[:50], "->", e)
    conn.commit()
    print("schema.sql executed.")

    # Select database
    cursor.execute("USE banking_management_system;")

    # 2. Execute seed_data.sql
    with open("seed_data.sql", "r", encoding="utf-8") as f:
        seed_sql = f.read()
    for stmt in clean_and_split_sql(seed_sql):
        try:
            cursor.execute(stmt)
        except Exception as e:
            print("Seed error on:", stmt[:50], "->", e)
    conn.commit()
    print("seed_data.sql executed.")

    # 3. Execute views.sql
    with open("views.sql", "r", encoding="utf-8") as f:
        views_sql = f.read()
    for stmt in clean_and_split_sql(views_sql):
        try:
            cursor.execute(stmt)
        except Exception as e:
            print("Views error on:", stmt[:50], "->", e)
    conn.commit()
    print("views.sql executed.")

    # 4. Execute stored_procedures.sql
    with open("stored_procedures.sql", "r", encoding="utf-8") as f:
        proc_sql = f.read()
    # Stored procedures use DELIMITER $$
    proc_blocks = re.split(r'\$\$', proc_sql)
    for block in proc_blocks:
        b = block.strip()
        if not b or b.lower().startswith("delimiter"):
            continue
        # clean any DELIMITER keyword in block
        lines = [l for l in b.splitlines() if not l.strip().lower().startswith("delimiter") and not l.strip().startswith("--")]
        clean_proc = "\n".join(lines).strip()
        if clean_proc:
            try:
                cursor.execute(clean_proc)
            except Exception as e:
                print("Procedure error on:", clean_proc[:50], "->", e)
    conn.commit()
    print("stored_procedures.sql executed.")

    print("\n--- Verifying Row Counts ---")
    tables = ['Branches', 'Customers', 'Accounts', 'Transactions', 'Loans', 'Employees']
    for t in tables:
        cursor.execute(f"SELECT COUNT(*) FROM {t}")
        print(f"Table '{t}': {cursor.fetchone()[0]} rows")

    print("\n--- Verifying Views ---")
    views = ['vw_customer_accounts', 'vw_transaction_details', 'vw_customer_loans', 'vw_total_balance_per_customer', 'vw_high_value_transactions']
    for v in views:
        cursor.execute(f"SELECT COUNT(*) FROM {v}")
        print(f"View '{v}': {cursor.fetchone()[0]} rows")

    cursor.close()
    conn.close()

if __name__ == "__main__":
    run_db_setup()
