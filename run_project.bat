@echo off
title ApexBank - Banking Management System
color 0A

echo ======================================================================
echo           APEXBANK - BANKING MANAGEMENT SYSTEM
echo ======================================================================
echo.

cd /d "%~dp0"

echo [1/3] Checking port 8000...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :8000 ^| findstr LISTENING') do (
    echo Port 8000 is in use by PID %%a. Freeing port...
    taskkill /f /pid %%a >nul 2>&1
)

echo.
echo [2/3] Verifying MySQL connection and database schema...
backend\venv\Scripts\python.exe backend\run_setup.py
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERROR] Failed to run database setup. Please make sure MySQL service is running.
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo [3/3] Launching web browser and starting backend server...
start http://localhost:8000/

echo.
echo ======================================================================
echo   SERVER STATUS: ACTIVE AND LISTENING FOR REQUESTS
echo   URL: http://localhost:8000
echo   API Docs: http://localhost:8000/docs
echo ======================================================================
echo.
echo NOTE: The window will stay open here. This is NORMAL because the web server
echo is running in the background. DO NOT CLOSE this window while using the website!
echo (Press CTRL+C anytime to stop the server)
echo.

backend\venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000

pause
