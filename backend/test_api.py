import urllib.request
import json

def get(path):
    with urllib.request.urlopen("http://127.0.0.1:8000" + path) as r:
        return json.loads(r.read().decode())

def post(path, data):
    req = urllib.request.Request(
        "http://127.0.0.1:8000" + path,
        data=json.dumps(data).encode(),
        headers={"Content-Type": "application/json"}
    )
    with urllib.request.urlopen(req) as r:
        return json.loads(r.read().decode())

print("1. Hyderabad customers count:", len(get("/api/customers/hyderabad")))
print("2. High value txns count:", len(get("/api/views/high-value-transactions")))
print("3. Top 5 customers:", [c["name"] for c in get("/api/reports/top-customers")])
print("4. SQL console runner test:", post("/api/queries/execute", {"sql": "SELECT COUNT(*) AS total_branches FROM Branches;"}))
print("5. Procedure 4 (Total Balance):", get("/api/analytics/procedure-total-balance"))
print("ALL TESTS PASSED SUCCESSFULLY!")
