@echo off
title PlayXera - Starting Services...

echo ===================================================
echo           Starting PlayXera Services
echo ===================================================
echo.

set ROOT_DIR=%~dp0

echo [1/2] Launching Backend Server (NestJS on Port 3000)...
start "PlayXera Backend (Port 3000)" cmd /k "cd /d "%ROOT_DIR%backend" && npm run start:dev"

echo [2/2] Launching Admin Panel (Vite on Port 5173)...
start "PlayXera Admin Panel (Port 5173)" cmd /k "cd /d "%ROOT_DIR%admin-panel" && npm run dev"

echo.
echo Forwarding port 3000 for connected Android devices...
adb reverse tcp:3000 tcp:3000 >nul 2>&1

echo Waiting for services to initialize...
timeout /t 4 /nobreak >nul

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
timeout /t 5
