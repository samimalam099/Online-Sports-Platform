@echo off
title PlayXera - Starting Services...

echo ===================================================
echo           Starting PlayXera Services
echo ===================================================
echo.

set ROOT_DIR=%~dp0

netstat -ano | findstr /R /C:":3000 .*LISTENING" >nul
if errorlevel 1 goto start_backend
echo [1/2] Backend already listening on port 3000; skipping duplicate start.
goto backend_checked
:start_backend
echo [1/2] Launching Backend Server - NestJS on Port 3000...
start "PlayXera Backend" cmd /k "cd /d "%ROOT_DIR%backend" && npm run start:dev"
:backend_checked

netstat -ano | findstr /R /C:":5173 .*LISTENING" >nul
if errorlevel 1 goto start_admin
echo [2/2] Admin panel already listening on port 5173; skipping duplicate start.
goto admin_checked
:start_admin
echo [2/2] Launching Admin Panel - Vite on Port 5173...
start "PlayXera Admin Panel" cmd /k "cd /d "%ROOT_DIR%admin-panel" && npm run dev"
:admin_checked

echo.
echo Forwarding port 3000 for connected Android devices...
adb reverse tcp:3000 tcp:3000 >nul 2>&1

echo Waiting for services to initialize...
ping -n 5 127.0.0.1 >nul

echo Opening Admin Panel in default browser...
start http://localhost:5173

echo.
echo ===================================================
echo   Services are running!
echo   - Backend API: http://localhost:3000
echo   - Admin Panel: http://localhost:5173
echo.
echo   Keep the service console windows open while working.
echo ===================================================
