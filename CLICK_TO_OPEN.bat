@echo off
title Launch ApexBank
cd /d "%~dp0"

netstat -ano | findstr :8000 | findstr LISTENING >nul
if %ERRORLEVEL% NEQ 0 (
    echo Starting server...
    start /min "" backend\venv\Scripts\python.exe -m uvicorn backend.main:app --host 0.0.0.0 --port 8000
    timeout /t 2 /nobreak >nul
)

start http://127.0.0.1:8000/
exit
