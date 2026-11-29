@echo off
setlocal
title Stare oprire
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

set "SCRIPT=%LOCALAPPDATA%\OprireNou\oprire.ps1"
if not exist "%SCRIPT%" (
  echo.
  echo   Nu e instalat. Ruleaza OPRIRE-PC-v7.bat
  echo.
  pause
  exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Status 2>nul

echo   Ultimele 12 linii din jurnal (ce a vazut si ce a decis):
echo   ------------------------------------------------------------------
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath (Join-Path $env:LOCALAPPDATA 'OprireNou\oprire.log') -Tail 12 -ErrorAction SilentlyContinue" 2>nul
echo   ------------------------------------------------------------------
echo.
pause
exit /b
