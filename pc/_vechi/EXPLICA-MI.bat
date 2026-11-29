@echo off
setlocal
title Explicatie - ce face oprirea
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

set "SCRIPT=%LOCALAPPDATA%\OprireNou\oprire.ps1"
if not exist "%SCRIPT%" (
  echo.
  echo   Nu e instalat. Ruleaza mai intai OPRIRE-PC-v7.bat
  echo.
  pause
  exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Ajutor 2>nul
pause
exit /b
