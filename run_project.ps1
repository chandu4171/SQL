# ==============================================================================
# ApexBank - Banking Management System Launcher (PowerShell)
# ==============================================================================

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "          APEXBANK - BANKING MANAGEMENT SYSTEM" -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

$PSScriptRoot = Split-Path -Parent -Path $MyInvocation.MyCommand.Definition
Set-Location $PSScriptRoot

Write-Host "[1/3] Checking port 8000..." -ForegroundColor Green
$connections = Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue
if ($connections) {
    foreach ($conn in $connections) {
        Write-Host "Freeing existing process on port 8000 (PID: $($conn.OwningProcess))..." -ForegroundColor Yellow
        Stop-Process -Id $conn.OwningProcess -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "[2/3] Verifying MySQL connection and database tables..." -ForegroundColor Green
& "backend\venv\Scripts\python.exe" backend\run_setup.py

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[ERROR] Failed to run database setup. Please make sure MySQL is running." -ForegroundColor Red
    Read-Host "Press Enter to exit..."
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "[3/3] Launching web browser at http://localhost:8000/ ..." -ForegroundColor Green
Start-Process "http://localhost:8000/"

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  SERVER IS RUNNING! (Normal behavior: waiting for web requests)" -ForegroundColor Green
Write-Host "  Dashboard: http://localhost:8000" -ForegroundColor Yellow
Write-Host "  API Docs:  http://localhost:8000/docs" -ForegroundColor Yellow
Write-Host "  Press Ctrl+C anytime to stop the server" -ForegroundColor Gray
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

& "backend\venv\Scripts\python.exe" -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
