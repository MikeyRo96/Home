@echo off
setlocal EnableExtensions
title Scot oprirea
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo.
echo  Scot oprirea automata...
echo.

REM anulez orice numaratoare pornita
shutdown /a >nul 2>&1

REM scot task-urile mele
schtasks /delete /tn "OprirePC-Nou" /f >nul 2>&1
schtasks /delete /tn "OprirePC-Nou-fix" /f >nul 2>&1

REM scot si orice alt task vechi care inchide PC-ul
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "Get-ScheduledTask | ForEach-Object { $t=$_; $a=($t.Actions | ForEach-Object { '' + $_.Execute + ' ' + $_.Arguments }) -join ' '; if ($a.Contains('shutdown')) { Unregister-ScheduledTask -TaskName $t.TaskName -Confirm:$false -ErrorAction SilentlyContinue; Write-Host ('   sters: ' + $t.TaskName) } }"

REM sterg fisierele
if exist "%LOCALAPPDATA%\OprireNou" rd /s /q "%LOCALAPPDATA%\OprireNou" >nul 2>&1
if exist "%LOCALAPPDATA%\OprireEnergie" rd /s /q "%LOCALAPPDATA%\OprireEnergie" >nul 2>&1

echo.
echo  GATA. Nu mai opreste nimic, la nicio ora.
echo.
pause
