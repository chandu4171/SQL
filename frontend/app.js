// ============================================================================
// ApexBank Management Suite - Frontend Client Logic
// ============================================================================

const API_BASE = window.location.protocol.startsWith('http')
  ? `${window.location.origin}/api`
  : 'http://127.0.0.1:8000/api';

let branchChartInstance = null;
let monthlyChartInstance = null;

// ============================================================================
// Notification Utility
// ============================================================================
function showToast(message, type = 'info') {
  const container = document.getElementById('toastContainer');
  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;
  
  const icon = type === 'success' ? 'fa-circle-check text-success' :
               type === 'error' ? 'fa-circle-xmark text-danger' : 'fa-circle-info text-primary';
  
  toast.innerHTML = `<i class="fa-solid ${icon}"></i> <span>${message}</span>`;
  container.appendChild(toast);

  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateX(100%)';
    setTimeout(() => toast.remove(), 300);
  }, 4000);
}

// Format currency
function formatINR(val) {
  if (val === null || val === undefined) return '₹0.00';
  return '₹' + Number(val).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

// ============================================================================
// View Navigation Routing
// ============================================================================
const viewMeta = {
  dashboard: { title: 'Executive Dashboard', subtitle: 'Real-time overview of customers, deposits, loans & transactions' },
  customers: { title: 'Customer Management', subtitle: 'Directory of registered bank clients & accounts mapping' },
  accounts: { title: 'Accounts & Balances', subtitle: 'Savings, Current, Salary, and Fixed Deposit portfolios' },
  transactions: { title: 'Transaction Ledger', subtitle: 'Audit log of customer deposits, transfers, and withdrawals' },
  loans: { title: 'Loan Portfolios', subtitle: 'Disbursed credit contracts, interest rates & active borrower analysis' },
  employees: { title: 'Staff & Branch Operations', subtitle: 'Employee records, branch locations & deposit balances' },
  views: { title: 'Database Views', subtitle: 'Materialized and dynamic relational views defined in MySQL' },
  'sql-runner': { title: 'SQL Query Console', subtitle: 'Execute raw SQL queries or test predefined document requirements live' },
  reports: { title: 'Analytical Reports', subtitle: 'Executive business intelligence, monthly activity & customer rankings' }
};

function switchView(viewName) {
  document.querySelectorAll('.nav-item').forEach(el => {
    el.classList.toggle('active', el.dataset.view === viewName);
  });

  document.querySelectorAll('.content-view').forEach(el => {
    el.classList.remove('active');
  });

  const targetView = document.getElementById(`view-${viewName}`);
  if (targetView) {
    targetView.classList.add('active');
  }

  const meta = viewMeta[viewName] || { title: 'Banking Management System', subtitle: '' };
  document.getElementById('pageTitle').textContent = meta.title;
  document.getElementById('pageSubtitle').textContent = meta.subtitle;

  // Load specific view data
  if (viewName === 'dashboard') loadDashboard();
  if (viewName === 'customers') loadCustomers('all');
  if (viewName === 'accounts') loadAccounts('all');
  if (viewName === 'transactions') loadTransactions('all');
  if (viewName === 'loans') loadLoans('all');
  if (viewName === 'employees') loadEmployeesAndBranches();
  if (viewName === 'views') loadDbView('vw_customer_accounts');
  if (viewName === 'reports') loadReports();
}

// ============================================================================
// Data Loaders
// ============================================================================

// 1. Dashboard
async function loadDashboard() {
  try {
    // Status check
    const statusRes = await fetch(`${API_BASE}/status`);
    if (statusRes.ok) {
      document.getElementById('dbStatusDot').className = 'status-indicator online';
      document.getElementById('dbStatusText').textContent = 'Connected';
    } else {
      document.getElementById('dbStatusDot').className = 'status-indicator offline';
      document.getElementById('dbStatusText').textContent = 'Offline';
    }

    // Aggregates
    const aggRes = await fetch(`${API_BASE}/analytics/aggregates`);
    if (aggRes.ok) {
      const agg = await aggRes.json();
      document.getElementById('kpiTotalCustomers').textContent = agg.total_customers;
      document.getElementById('kpiTotalLoans').textContent = formatINR(agg.total_loan_amount);
      document.getElementById('kpiTotalTransactions').textContent = agg.total_transactions;
    }

    // Total Bank Balance (Procedure 4)
    const procBalRes = await fetch(`${API_BASE}/analytics/procedure-total-balance`);
    if (procBalRes.ok) {
      const pbal = await procBalRes.json();
      const val = pbal.total_bank_balance || pbal.total_bank_balance_held || 0;
      document.getElementById('kpiTotalBalance').textContent = formatINR(val);
    }

    // Recent Transactions
    const txRes = await fetch(`${API_BASE}/transactions`);
    if (txRes.ok) {
      const txs = await txRes.json();
      const tbody = document.querySelector('#dashboardTxTable tbody');
      tbody.innerHTML = '';
      txs.slice(0, 5).forEach(tx => {
        const badgeClass = tx.transaction_type === 'Deposit' ? 'badge-success' : 'badge-warning';
        const row = `
          <tr>
            <td class="font-mono">#${tx.transaction_id}</td>
            <td><strong>${tx.customer_name}</strong></td>
            <td class="font-mono">ACC-${tx.account_id}</td>
            <td><span class="badge ${badgeClass}">${tx.transaction_type}</span></td>
            <td><strong>${formatINR(tx.amount)}</strong></td>
            <td>${tx.transaction_date}</td>
          </tr>
        `;
        tbody.insertAdjacentHTML('beforeend', row);
      });
    }

    // Charts
    loadDashboardCharts();
  } catch (err) {
    console.error('Error loading dashboard:', err);
  }
}

async function loadDashboardCharts() {
  try {
    // Branch deposits
    const branchRes = await fetch(`${API_BASE}/branches/highest-deposits`);
    if (branchRes.ok) {
      const branchData = await branchRes.json();
      const labels = branchData.map(b => b.branch_name.replace(' Branch', ''));
      const deposits = branchData.map(b => b.total_deposits);

      const ctx = document.getElementById('branchChart').getContext('2d');
      if (branchChartInstance) branchChartInstance.destroy();
      branchChartInstance = new Chart(ctx, {
        type: 'bar',
        data: {
          labels: labels,
          datasets: [{
            label: 'Total Deposits (₹)',
            data: deposits,
            backgroundColor: '#2563eb',
            borderRadius: 6
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: { legend: { display: false } },
          scales: {
            y: {
              ticks: { callback: v => '₹' + (v / 1000) + 'k' }
            }
          }
        }
      });
    }

    // Monthly cash flow
    const monthlyRes = await fetch(`${API_BASE}/reports/monthly-transactions`);
    if (monthlyRes.ok) {
      const data = await monthlyRes.json();
      const months = [...new Set(data.map(d => d.month))].sort();
      const deposits = months.map(m => {
        const item = data.find(d => d.month === m && d.transaction_type === 'Deposit');
        return item ? item.total_volume : 0;
      });
      const withdrawals = months.map(m => {
        const item = data.find(d => d.month === m && d.transaction_type === 'Withdrawal');
        return item ? item.total_volume : 0;
      });

      const ctx2 = document.getElementById('monthlyChart').getContext('2d');
      if (monthlyChartInstance) monthlyChartInstance.destroy();
      monthlyChartInstance = new Chart(ctx2, {
        type: 'bar',
        data: {
          labels: months,
          datasets: [
            { label: 'Deposits', data: deposits, backgroundColor: '#10b981', borderRadius: 4 },
            { label: 'Withdrawals', data: withdrawals, backgroundColor: '#f59e0b', borderRadius: 4 }
          ]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          scales: {
            y: { ticks: { callback: v => '₹' + (v / 1000) + 'k' } }
          }
        }
      });
    }
  } catch (err) {
    console.error('Error loading charts:', err);
  }
}

// 2. Customers
async function loadCustomers(filter = 'all') {
  let endpoint = `${API_BASE}/customers`;
  if (filter === 'hyderabad') endpoint = `${API_BASE}/customers/hyderabad`;
  if (filter === 'no-accounts') endpoint = `${API_BASE}/customers/no-accounts`;

  const tbody = document.querySelector('#customersTable tbody');
  tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4">Loading customer data...</td></tr>';

  try {
    const res = await fetch(endpoint);
    const data = await res.json();
    tbody.innerHTML = '';
    if (!data.length) {
      tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4 text-muted">No customers found for this filter.</td></tr>';
      return;
    }

    data.forEach(c => {
      const row = `
        <tr>
          <td class="font-mono">#${c.customer_id}</td>
          <td><strong>${c.name}</strong></td>
          <td>${c.email}</td>
          <td>${c.phone || '--'}</td>
          <td>${c.address || '--'}</td>
          <td>${c.registration_date || '--'}</td>
          <td>
            <div class="flex items-center gap-2">
              <button class="btn btn-sm btn-outline" onclick="viewCustomerAccounts(${c.customer_id})">
                <i class="fa-solid fa-folder-open"></i> Accounts (Proc 5)
              </button>
              <button class="btn btn-sm btn-secondary" onclick="openChangeEmailModal(${c.customer_id}, '${c.email}')">
                <i class="fa-solid fa-envelope"></i> Change Email
              </button>
            </div>
          </td>
        </tr>
      `;
      tbody.insertAdjacentHTML('beforeend', row);
    });
  } catch (err) {
    showToast('Failed to fetch customers: ' + err.message, 'error');
  }
}

// 3. Accounts
async function loadAccounts(filter = 'all') {
  let endpoint = `${API_BASE}/accounts`;
  if (filter === 'gt-50000') endpoint = `${API_BASE}/accounts/gt-50000`;
  if (filter === 'savings') endpoint = `${API_BASE}/accounts/savings`;
  if (filter === 'no-transactions') endpoint = `${API_BASE}/accounts/no-transactions`;
  if (filter === 'above-avg') endpoint = `${API_BASE}/accounts/above-average`;

  const tbody = document.querySelector('#accountsTable tbody');
  tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4">Loading account data...</td></tr>';

  try {
    const res = await fetch(endpoint);
    const data = await res.json();
    tbody.innerHTML = '';
    if (!data.length) {
      tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4 text-muted">No accounts match this filter.</td></tr>';
      return;
    }

    data.forEach(a => {
      const typeBadge = a.account_type === 'Savings' ? 'badge-primary' :
                        a.account_type === 'Current' ? 'badge-success' : 'badge-warning';
      const row = `
        <tr>
          <td class="font-mono">ACC-${a.account_id}</td>
          <td><strong>${a.customer_name || 'Customer #' + a.customer_id}</strong></td>
          <td>${a.branch_name || 'Main Branch'}</td>
          <td><span class="badge ${typeBadge}">${a.account_type}</span></td>
          <td><strong>${formatINR(a.balance)}</strong></td>
          <td>${a.opening_date || '--'}</td>
          <td>
            <button class="btn btn-sm btn-outline" onclick="openUpdateBalanceModal(${a.account_id}, ${a.balance})">
              <i class="fa-solid fa-pen"></i> Update Balance (Proc 2)
            </button>
          </td>
        </tr>
      `;
      tbody.insertAdjacentHTML('beforeend', row);
    });
  } catch (err) {
    showToast('Failed to load accounts: ' + err.message, 'error');
  }
}

// 4. Transactions
async function loadTransactions(filter = 'all') {
  let endpoint = `${API_BASE}/transactions`;
  if (filter === 'high-value') endpoint = `${API_BASE}/transactions/high-value`;
  if (filter === 'above-avg') endpoint = `${API_BASE}/transactions/above-average`;

  const tbody = document.querySelector('#transactionsTable tbody');
  tbody.innerHTML = '<tr><td colspan="6" class="text-center py-4">Loading transactions...</td></tr>';

  try {
    const res = await fetch(endpoint);
    const data = await res.json();
    tbody.innerHTML = '';
    if (!data.length) {
      tbody.innerHTML = '<tr><td colspan="6" class="text-center py-4 text-muted">No transactions found.</td></tr>';
      return;
    }

    data.forEach(tx => {
      const badge = tx.transaction_type === 'Deposit' ? 'badge-success' : 'badge-warning';
      const row = `
        <tr>
          <td class="font-mono">#${tx.transaction_id}</td>
          <td class="font-mono">ACC-${tx.account_id}</td>
          <td><strong>${tx.customer_name || '--'}</strong></td>
          <td><span class="badge ${badge}">${tx.transaction_type}</span></td>
          <td><strong>${formatINR(tx.amount)}</strong></td>
          <td>${tx.transaction_date}</td>
        </tr>
      `;
      tbody.insertAdjacentHTML('beforeend', row);
    });
  } catch (err) {
    showToast('Failed to load transactions: ' + err.message, 'error');
  }
}

// 5. Loans
async function loadLoans(filter = 'all') {
  let endpoint = `${API_BASE}/loans`;
  if (filter === 'above-avg') endpoint = `${API_BASE}/loans/above-average`;
  if (filter === 'highest') endpoint = `${API_BASE}/loans/highest`;

  const thead = document.querySelector('#loansTable thead');
  const tbody = document.querySelector('#loansTable tbody');

  if (filter === 'highest') {
    thead.innerHTML = `
      <tr>
        <th>Customer ID</th>
        <th>Customer Name</th>
        <th>Total Loan Contracts</th>
        <th>Total Borrowed Principal (₹)</th>
      </tr>
    `;
  } else {
    thead.innerHTML = `
      <tr>
        <th>Loan ID</th>
        <th>Customer ID</th>
        <th>Customer Name</th>
        <th>Contact Phone</th>
        <th>Loan Amount (₹)</th>
        <th>Interest Rate (%)</th>
        <th>Loan Date</th>
      </tr>
    `;
  }

  tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4">Loading loans...</td></tr>';

  try {
    const res = await fetch(endpoint);
    const data = await res.json();
    tbody.innerHTML = '';

    if (!data.length) {
      tbody.innerHTML = '<tr><td colspan="7" class="text-center py-4 text-muted">No loans found.</td></tr>';
      return;
    }

    if (filter === 'highest') {
      data.forEach(l => {
        const row = `
          <tr>
            <td class="font-mono">#${l.customer_id}</td>
            <td><strong>${l.name}</strong></td>
            <td><span class="badge badge-primary">${l.total_loans} Loans</span></td>
            <td><strong class="text-emerald">${formatINR(l.total_borrowed)}</strong></td>
          </tr>
        `;
        tbody.insertAdjacentHTML('beforeend', row);
      });
    } else {
      data.forEach(l => {
        const row = `
          <tr>
            <td class="font-mono">#${l.loan_id}</td>
            <td class="font-mono">#${l.customer_id}</td>
            <td><strong>${l.customer_name || l.name}</strong></td>
            <td>${l.phone || '--'}</td>
            <td><strong>${formatINR(l.loan_amount)}</strong></td>
            <td><span class="badge badge-warning">${l.interest_rate}% p.a.</span></td>
            <td>${l.loan_date}</td>
          </tr>
        `;
        tbody.insertAdjacentHTML('beforeend', row);
      });
    }
  } catch (err) {
    showToast('Failed to load loans: ' + err.message, 'error');
  }
}

// 6. Employees & Branches
async function loadEmployeesAndBranches() {
  const empTbody = document.querySelector('#employeesTable tbody');
  const branchTbody = document.querySelector('#branchesTable tbody');
  empTbody.innerHTML = '<tr><td colspan="6" class="text-center py-4">Loading employees...</td></tr>';
  branchTbody.innerHTML = '<tr><td colspan="5" class="text-center py-4">Loading branches...</td></tr>';

  try {
    // Employees
    const empRes = await fetch(`${API_BASE}/employees`);
    const employees = await empRes.json();
    empTbody.innerHTML = '';
    employees.forEach(e => {
      const row = `
        <tr>
          <td class="font-mono">#${e.employee_id}</td>
          <td><strong>${e.employee_name}</strong></td>
          <td><span class="badge badge-primary">${e.position}</span></td>
          <td>${e.branch_name || 'Unassigned'}</td>
          <td>${formatINR(e.salary)}</td>
          <td>${e.joining_date}</td>
        </tr>
      `;
      empTbody.insertAdjacentHTML('beforeend', row);
    });

    // Branches
    const branchRes = await fetch(`${API_BASE}/branches/highest-deposits`);
    const branches = await branchRes.json();
    branchTbody.innerHTML = '';
    branches.forEach(b => {
      const row = `
        <tr>
          <td class="font-mono">#${b.branch_id}</td>
          <td><strong>${b.branch_name}</strong></td>
          <td><i class="fa-solid fa-location-dot text-muted"></i> ${b.location}</td>
          <td><strong>${formatINR(b.total_deposits)}</strong></td>
          <td>
            <button class="btn btn-sm btn-outline" onclick="openUpdateBranchModal(${b.branch_id}, '${b.location}')">
              <i class="fa-solid fa-location-pen"></i> Edit
            </button>
          </td>
        </tr>
      `;
      branchTbody.insertAdjacentHTML('beforeend', row);
    });
  } catch (err) {
    showToast('Error loading staff/branches: ' + err.message, 'error');
  }
}

// 7. Database Views
const viewDescriptions = {
  vw_customer_accounts: {
    title: 'vw_customer_accounts (View 1)',
    desc: 'Combines customer personal info with their accounts, balance, and assigned branch.'
  },
  vw_transaction_details: {
    title: 'vw_transaction_details (View 2)',
    desc: 'Full transaction ledger enriched with account IDs and account holder names.'
  },
  vw_customer_loans: {
    title: 'vw_customer_loans (View 3)',
    desc: 'Loan principal amounts and interest rates mapped to customer contact records.'
  },
  vw_total_balance_per_customer: {
    title: 'vw_total_balance_per_customer (View 4)',
    desc: 'Aggregated total accounts and collective balance per customer.'
  },
  vw_high_value_transactions: {
    title: 'vw_high_value_transactions (View 5)',
    desc: 'Transactions exceeding ₹25,000 threshold for compliance and audit.'
  }
};

async function loadDbView(viewName) {
  const meta = viewDescriptions[viewName] || { title: viewName, desc: '' };
  document.getElementById('viewTitleText').textContent = meta.title;
  document.getElementById('viewDescText').textContent = meta.desc;

  const endpointMap = {
    vw_customer_accounts: `${API_BASE}/views/customer-accounts`,
    vw_transaction_details: `${API_BASE}/views/transaction-details`,
    vw_customer_loans: `${API_BASE}/views/customer-loans`,
    vw_total_balance_per_customer: `${API_BASE}/views/total-balance-per-customer`,
    vw_high_value_transactions: `${API_BASE}/views/high-value-transactions`
  };

  const thead = document.getElementById('dbViewsThead');
  const tbody = document.getElementById('dbViewsTbody');
  thead.innerHTML = '';
  tbody.innerHTML = '<tr><td class="text-center py-4">Querying database view...</td></tr>';

  try {
    const res = await fetch(endpointMap[viewName]);
    const data = await res.json();
    if (!data.length) {
      tbody.innerHTML = '<tr><td class="text-center py-4 text-muted">No records in this view.</td></tr>';
      return;
    }

    const cols = Object.keys(data[0]);
    thead.innerHTML = cols.map(c => `<th>${c.replace(/_/g, ' ').toUpperCase()}</th>`).join('');

    tbody.innerHTML = data.map(row => {
      return `<tr>` + cols.map(c => {
        let val = row[c];
        if (typeof val === 'number' && (c.includes('balance') || c.includes('amount') || c.includes('salary'))) {
          val = formatINR(val);
        }
        return `<td>${val ?? '--'}</td>`;
      }).join('') + `</tr>`;
    }).join('');
  } catch (err) {
    showToast('Failed to load view: ' + err.message, 'error');
  }
}

// 8. Reports
async function loadReports() {
  try {
    // Top 5 Customers
    const topRes = await fetch(`${API_BASE}/reports/top-customers`);
    const topCust = await topRes.json();
    const topTbody = document.querySelector('#reportTopCustomersTable tbody');
    topTbody.innerHTML = topCust.map((c, i) => `
      <tr>
        <td><strong>#${i + 1}</strong></td>
        <td><strong>${c.name}</strong></td>
        <td>${c.email}</td>
        <td><span class="badge badge-primary">${c.total_accounts}</span></td>
        <td><strong class="text-emerald">${formatINR(c.total_balance)}</strong></td>
      </tr>
    `).join('');

    // Most Active Customers
    const actRes = await fetch(`${API_BASE}/reports/most-active`);
    const actCust = await actRes.json();
    const actTbody = document.querySelector('#reportActiveCustomersTable tbody');
    actTbody.innerHTML = actCust.map(c => `
      <tr>
        <td><strong>${c.name}</strong></td>
        <td><span class="badge badge-primary">${c.transaction_count} Txns</span></td>
        <td class="text-success">${formatINR(c.total_deposited)}</td>
        <td class="text-warning">${formatINR(c.total_withdrawn)}</td>
      </tr>
    `).join('');

    // Highest Loans
    const loanRes = await fetch(`${API_BASE}/loans/highest`);
    const loans = await loanRes.json();
    const loanTbody = document.querySelector('#reportHighestLoansTable tbody');
    loanTbody.innerHTML = loans.map(l => `
      <tr>
        <td><strong>${l.name}</strong></td>
        <td><span class="badge badge-primary">${l.total_loans}</span></td>
        <td><strong class="text-emerald">${formatINR(l.total_borrowed)}</strong></td>
      </tr>
    `).join('');

    // Monthly Tx
    const mRes = await fetch(`${API_BASE}/reports/monthly-transactions`);
    const monthly = await mRes.json();
    const mTbody = document.querySelector('#reportMonthlyTxTable tbody');
    mTbody.innerHTML = monthly.map(m => `
      <tr>
        <td class="font-mono">${m.month}</td>
        <td><span class="badge ${m.transaction_type === 'Deposit' ? 'badge-success' : 'badge-warning'}">${m.transaction_type}</span></td>
        <td>${m.total_transactions}</td>
        <td><strong>${formatINR(m.total_volume)}</strong></td>
        <td>${formatINR(m.average_amount)}</td>
      </tr>
    `).join('');
  } catch (err) {
    showToast('Failed to load reports: ' + err.message, 'error');
  }
}

// ============================================================================
// SQL Runner
// ============================================================================
async function executeSql(sqlText) {
  const query = sqlText || document.getElementById('sqlInput').value.trim();
  if (!query) {
    showToast('Please enter an SQL query to execute.', 'warning');
    return;
  }

  const metaEl = document.getElementById('sqlExecutionMeta');
  const thead = document.getElementById('sqlResultsThead');
  const tbody = document.getElementById('sqlResultsTbody');

  metaEl.textContent = 'Executing query...';
  thead.innerHTML = '';
  tbody.innerHTML = '<tr><td class="text-center py-6">Running query on MySQL...</td></tr>';

  try {
    const res = await fetch(`${API_BASE}/queries/execute`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sql: query })
    });

    const data = await res.json();
    if (!res.ok) {
      metaEl.textContent = 'Query failed';
      thead.innerHTML = '';
      tbody.innerHTML = `<tr><td class="text-danger py-4 text-center"><strong>SQL Error:</strong> ${data.detail}</td></tr>`;
      showToast(data.detail, 'error');
      return;
    }

    metaEl.innerHTML = `<span class="text-success"><i class="fa-solid fa-check"></i> ${data.row_count} rows retrieved</span> in ${data.execution_time_ms} ms`;
    showToast(`Query completed: ${data.row_count} rows in ${data.execution_time_ms}ms`, 'success');

    if (!data.columns.length) {
      tbody.innerHTML = '<tr><td class="text-muted text-center py-4">Statement executed successfully with no returned rows.</td></tr>';
      return;
    }

    thead.innerHTML = data.columns.map(c => `<th>${c}</th>`).join('');
    tbody.innerHTML = data.data.map(row => {
      return `<tr>` + data.columns.map(col => {
        let val = row[col];
        if (typeof val === 'number' && (col.includes('balance') || col.includes('amount') || col.includes('salary'))) {
          val = formatINR(val);
        }
        return `<td>${val ?? '--'}</td>`;
      }).join('') + `</tr>`;
    }).join('');
  } catch (err) {
    metaEl.textContent = 'Network or server error';
    tbody.innerHTML = `<tr><td class="text-danger py-4 text-center">${err.message}</td></tr>`;
    showToast('Query error: ' + err.message, 'error');
  }
}

// ============================================================================
// Modal Actions & Stored Procedures Handlers
// ============================================================================
function openModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.add('active');
}

function closeModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.remove('active');
}

// View Customer Accounts (sp_list_customer_accounts)
async function viewCustomerAccounts(customerId) {
  openModal('modalCustomerAccounts');
  const tbody = document.querySelector('#custAccountsProcTable tbody');
  tbody.innerHTML = '<tr><td colspan="5" class="text-center py-4">Executing Stored Procedure...</td></tr>';

  try {
    const res = await fetch(`${API_BASE}/accounts/customer/${customerId}/procedure-list`);
    const data = await res.json();
    tbody.innerHTML = '';
    if (!data.length) {
      tbody.innerHTML = '<tr><td colspan="5" class="text-center py-4 text-muted">No accounts found for Customer #' + customerId + '</td></tr>';
      return;
    }

    data.forEach(a => {
      tbody.insertAdjacentHTML('beforeend', `
        <tr>
          <td class="font-mono">ACC-${a.account_id}</td>
          <td><span class="badge badge-primary">${a.account_type}</span></td>
          <td><strong>${formatINR(a.balance)}</strong></td>
          <td>${a.opening_date || '--'}</td>
          <td>${a.branch_name || 'Main Branch'}</td>
        </tr>
      `);
    });
  } catch (err) {
    tbody.innerHTML = `<tr><td colspan="5" class="text-danger text-center">${err.message}</td></tr>`;
  }
}

// Open Update Balance Modal
function openUpdateBalanceModal(accountId, currentBal) {
  document.getElementById('balModalAccountId').value = accountId;
  document.getElementById('balModalAmount').value = currentBal;
  openModal('modalUpdateBalance');
}

// Open Change Email Modal
function openChangeEmailModal(customerId, currentEmail) {
  document.getElementById('emailModalCustId').value = customerId;
  document.getElementById('emailModalCustIdDisplay').value = `Customer #${customerId}`;
  document.getElementById('emailModalInput').value = currentEmail;
  openModal('modalChangeEmail');
}

// Open Update Branch Location Modal
function openUpdateBranchModal(branchId, currentLocation) {
  document.getElementById('branchModalId').value = branchId;
  document.getElementById('branchModalIdDisplay').value = `Branch #${branchId}`;
  document.getElementById('branchModalLocation').value = currentLocation;
  openModal('modalUpdateBranch');
}

// ============================================================================
// Event Listeners Initialization
// ============================================================================
document.addEventListener('DOMContentLoaded', () => {
  // Navigation
  document.querySelectorAll('.nav-item').forEach(item => {
    item.addEventListener('click', (e) => {
      e.preventDefault();
      const view = item.dataset.view;
      if (view) {
        window.location.hash = view;
        switchView(view);
      }
    });
  });

  // Modal Closers
  document.querySelectorAll('[data-close]').forEach(btn => {
    btn.addEventListener('click', () => closeModal(btn.dataset.close));
  });

  // Refresh Button
  document.getElementById('btnRefreshData').addEventListener('click', () => {
    const activeNav = document.querySelector('.nav-item.active');
    const view = activeNav ? activeNav.dataset.view : 'dashboard';
    switchView(view);
    showToast('Data refreshed successfully', 'success');
  });

  // Top New Transaction Button
  document.getElementById('btnNewTransactionModal').addEventListener('click', () => {
    document.getElementById('txModalId').value = Math.floor(1000 + Math.random() * 9000);
    document.getElementById('txModalDate').value = new Date().toISOString().split('T')[0];
    openModal('modalNewTransaction');
  });

  // Customer Filter Pills
  document.getElementById('customerFilters').addEventListener('click', (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#customerFilters .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      loadCustomers(e.target.dataset.filter);
    }
  });

  // Account Filter Pills
  document.getElementById('accountFilters').addEventListener('click', (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#accountFilters .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      loadAccounts(e.target.dataset.filter);
    }
  });

  // Transaction Filter Pills
  document.getElementById('transactionFilters').addEventListener('click', (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#transactionFilters .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      loadTransactions(e.target.dataset.filter);
    }
  });

  // Filter Transaction by Account (Procedure 3)
  document.getElementById('btnProcAccountTx').addEventListener('click', async () => {
    const accId = document.getElementById('filterAccountInput').value.trim();
    if (!accId) {
      showToast('Enter an account ID to view transactions.', 'warning');
      return;
    }
    const tbody = document.querySelector('#transactionsTable tbody');
    tbody.innerHTML = '<tr><td colspan="6" class="text-center py-4">Calling Stored Procedure 3...</td></tr>';
    try {
      const res = await fetch(`${API_BASE}/transactions/account/${accId}/procedure`);
      const data = await res.json();
      tbody.innerHTML = '';
      if (!data.length) {
        tbody.innerHTML = `<tr><td colspan="6" class="text-center py-4 text-muted">No transactions found for Account #${accId}</td></tr>`;
        return;
      }
      data.forEach(tx => {
        const badge = tx.transaction_type === 'Deposit' ? 'badge-success' : 'badge-warning';
        tbody.insertAdjacentHTML('beforeend', `
          <tr>
            <td class="font-mono">#${tx.transaction_id}</td>
            <td class="font-mono">ACC-${tx.account_id}</td>
            <td>Account Holder</td>
            <td><span class="badge ${badge}">${tx.transaction_type}</span></td>
            <td><strong>${formatINR(tx.amount)}</strong></td>
            <td>${tx.transaction_date}</td>
          </tr>
        `);
      });
      showToast(`Loaded ${data.length} transactions for Account #${accId}`, 'success');
    } catch (err) {
      showToast('Error calling procedure: ' + err.message, 'error');
    }
  });

  // Loan Filter Pills
  document.getElementById('loanFilters').addEventListener('click', (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#loanFilters .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      loadLoans(e.target.dataset.filter);
    }
  });

  // Employee Filter Pills
  document.getElementById('employeeFilters').addEventListener('click', async (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#employeeFilters .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      const filter = e.target.dataset.filter;
      const endpoint = filter === 'post-2022' ? `${API_BASE}/employees/joined-after-2022` : `${API_BASE}/employees`;
      const empTbody = document.querySelector('#employeesTable tbody');
      empTbody.innerHTML = '<tr><td colspan="6" class="text-center py-4">Filtering employees...</td></tr>';
      try {
        const res = await fetch(endpoint);
        const data = await res.json();
        empTbody.innerHTML = '';
        data.forEach(e => {
          empTbody.insertAdjacentHTML('beforeend', `
            <tr>
              <td class="font-mono">#${e.employee_id}</td>
              <td><strong>${e.employee_name}</strong></td>
              <td><span class="badge badge-primary">${e.position}</span></td>
              <td>${e.branch_name || 'Main Branch'}</td>
              <td>${formatINR(e.salary)}</td>
              <td>${e.joining_date}</td>
            </tr>
          `);
        });
      } catch (err) {
        showToast('Filter error: ' + err.message, 'error');
      }
    }
  });

  // Database Views Tabs
  document.getElementById('dbViewsTabs').addEventListener('click', (e) => {
    if (e.target.classList.contains('pill')) {
      document.querySelectorAll('#dbViewsTabs .pill').forEach(p => p.classList.remove('active'));
      e.target.classList.add('active');
      loadDbView(e.target.dataset.target);
    }
  });

  // SQL Presets Clicks
  document.querySelectorAll('.sql-preset-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      const sql = btn.dataset.sql;
      document.getElementById('sqlInput').value = sql;
      executeSql(sql);
    });
  });

  // SQL Run Button & Keyboard Shortcut
  document.getElementById('btnRunSql').addEventListener('click', () => executeSql());
  document.getElementById('btnClearSql').addEventListener('click', () => {
    document.getElementById('sqlInput').value = '';
    document.getElementById('sqlInput').focus();
  });
  document.getElementById('sqlInput').addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      executeSql();
    }
  });

  // Quick Action Buttons on Dashboard
  document.getElementById('btnQuickInsertCustomer').addEventListener('click', () => {
    document.getElementById('custModalId').value = Math.floor(10 + Math.random() * 90);
    document.getElementById('custModalDate').value = new Date().toISOString().split('T')[0];
    openModal('modalAddCustomer');
  });

  document.getElementById('btnQuickUpdateBalance').addEventListener('click', () => {
    openModal('modalUpdateBalance');
  });

  document.getElementById('btnQuickCalcBankBalance').addEventListener('click', async () => {
    try {
      const res = await fetch(`${API_BASE}/analytics/procedure-total-balance`);
      const data = await res.json();
      const bal = data.total_bank_balance || data.total_bank_balance_held || 0;
      showToast(`Procedure 4 Output: Total Bank Balance = ${formatINR(bal)}`, 'success');
    } catch (err) {
      showToast('Procedure error: ' + err.message, 'error');
    }
  });

  document.getElementById('btnQuickListAccs').addEventListener('click', () => {
    const custId = prompt('Enter Customer ID to query accounts (e.g. 1):', '1');
    if (custId) viewCustomerAccounts(parseInt(custId));
  });

  // Open Add Customer Modal Button
  document.getElementById('btnOpenAddCustomerModal').addEventListener('click', () => {
    document.getElementById('custModalId').value = Math.floor(10 + Math.random() * 90);
    document.getElementById('custModalDate').value = new Date().toISOString().split('T')[0];
    openModal('modalAddCustomer');
  });

  // Delete Customers with No Accounts (Doc Delete Req)
  document.getElementById('btnDeleteCustomersNoAccounts').addEventListener('click', async () => {
    if (!confirm('Are you sure you want to execute: DELETE FROM Customers WHERE customer_id NOT IN (SELECT customer_id FROM Accounts)?')) return;
    try {
      const res = await fetch(`${API_BASE}/customers/no-accounts`, { method: 'DELETE' });
      const data = await res.json();
      showToast(data.message, 'success');
      loadCustomers('all');
    } catch (err) {
      showToast('Delete error: ' + err.message, 'error');
    }
  });

  // Delete Inactive Accounts (Doc Delete Req)
  document.getElementById('btnDeleteInactiveAccounts').addEventListener('click', async () => {
    if (!confirm('Are you sure you want to delete accounts with 0 balance and no transaction history?')) return;
    try {
      const res = await fetch(`${API_BASE}/accounts/inactive`, { method: 'DELETE' });
      const data = await res.json();
      showToast(data.message, 'success');
      loadAccounts('all');
    } catch (err) {
      showToast('Delete error: ' + err.message, 'error');
    }
  });

  // Form Submissions
  // 1. Add Customer (Stored Procedure 1)
  document.getElementById('formAddCustomer').addEventListener('submit', async (e) => {
    e.preventDefault();
    const payload = {
      customer_id: parseInt(document.getElementById('custModalId').value),
      name: document.getElementById('custModalName').value.trim(),
      email: document.getElementById('custModalEmail').value.trim(),
      phone: document.getElementById('custModalPhone').value.trim(),
      address: document.getElementById('custModalAddress').value.trim(),
      registration_date: document.getElementById('custModalDate').value
    };

    try {
      const res = await fetch(`${API_BASE}/customers/procedure-insert`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.detail || 'Failed');
      showToast(data.message, 'success');
      closeModal('modalAddCustomer');
      loadCustomers('all');
    } catch (err) {
      showToast('Error: ' + err.message, 'error');
    }
  });

  // 2. Update Balance (Stored Procedure 2)
  document.getElementById('formUpdateBalance').addEventListener('submit', async (e) => {
    e.preventDefault();
    const accId = parseInt(document.getElementById('balModalAccountId').value);
    const newBal = parseFloat(document.getElementById('balModalAmount').value);

    try {
      const res = await fetch(`${API_BASE}/accounts/${accId}/procedure-update-balance`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ balance: newBal })
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.detail || 'Failed');
      showToast(data.message, 'success');
      closeModal('modalUpdateBalance');
      loadAccounts('all');
      loadDashboard();
    } catch (err) {
      showToast('Error: ' + err.message, 'error');
    }
  });

  // 3. Change Customer Email (Doc Update Req)
  document.getElementById('formChangeEmail').addEventListener('submit', async (e) => {
    e.preventDefault();
    const custId = parseInt(document.getElementById('emailModalCustId').value);
    const newEmail = document.getElementById('emailModalInput').value.trim();

    try {
      const res = await fetch(`${API_BASE}/customers/${custId}/email`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: newEmail })
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.detail || 'Failed');
      showToast(data.message, 'success');
      closeModal('modalChangeEmail');
      loadCustomers('all');
    } catch (err) {
      showToast('Error: ' + err.message, 'error');
    }
  });

  // 4. Update Branch Location (Doc Update Req)
  document.getElementById('formUpdateBranch').addEventListener('submit', async (e) => {
    e.preventDefault();
    const branchId = parseInt(document.getElementById('branchModalId').value);
    const newLoc = document.getElementById('branchModalLocation').value.trim();

    try {
      const res = await fetch(`${API_BASE}/branches/${branchId}/location`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ location: newLoc })
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.detail || 'Failed');
      showToast(data.message, 'success');
      closeModal('modalUpdateBranch');
      loadEmployeesAndBranches();
    } catch (err) {
      showToast('Error: ' + err.message, 'error');
    }
  });

  // 5. New Transaction Form
  document.getElementById('formNewTransaction').addEventListener('submit', async (e) => {
    e.preventDefault();
    const payload = {
      transaction_id: parseInt(document.getElementById('txModalId').value),
      account_id: parseInt(document.getElementById('txModalAccountId').value),
      transaction_type: document.getElementById('txModalType').value,
      amount: parseFloat(document.getElementById('txModalAmount').value),
      transaction_date: document.getElementById('txModalDate').value || new Date().toISOString().split('T')[0]
    };

    try {
      const res = await fetch(`${API_BASE}/transactions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.detail || 'Failed');
      showToast(data.message, 'success');
      closeModal('modalNewTransaction');
      loadTransactions('all');
      loadDashboard();
    } catch (err) {
      showToast('Error: ' + err.message, 'error');
    }
  });

  // Initial Route
  const initialHash = window.location.hash.replace('#', '') || 'dashboard';
  switchView(initialHash);
});
