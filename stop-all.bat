@echo off
title PlayXera - Stopping Services...
echo ===================================================
echo           Stopping PlayXera Services
echo ===================================================
echo.
echo Stopping PlayXera Backend & Admin Panel processes...

taskkill /FI "WINDOWTITLE eq PlayXera Backend (Port 3000)*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq PlayXera Admin Panel (Port 5173)*" /T /F >nul 2>&1

echo Done! All services stopped.
timeout /t 2 >nul
