@echo off
REM ============================================================
REM  OPRESTE DE TOT - shutdown real, nu hibernate
REM  Scriptul dezactiveaza Fast Startup inainte, ca sa fie oprire
REM  curata: RAM-ul se goleste, Windows porneste de la zero.
REM ============================================================
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f >nul 2>&1
echo.
echo  PC-ul se opreste COMPLET in 15 secunde.
echo  RAM-ul se goleste. Pornirea urmatoare va fi curata.
echo  Anulezi:  shutdown /a
echo.
shutdown /s /f /t 15
pause
