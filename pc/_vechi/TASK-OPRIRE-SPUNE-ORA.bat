@echo off
REM ============================================================
REM  ITI INTREABA ORA, apoi creeaza task-ul de oprire zilnica
REM  Ruleaza ca administrator.
REM ============================================================
echo.
set /p ORA="La ce ora sa se opreasca? (format HH:MM, ex 23:30): "
if "%ORA%"=="" (
  echo Nu ai scris nimic. Ies.
  pause
  exit /b
)
echo.
echo  Creez oprire zilnica la %ORA% ...
schtasks /create /tn "OprirePC" /tr "shutdown /s /f /t 60" /sc daily /st %ORA% /ru SYSTEM /rl HIGHEST /f
echo.
echo  GATA. Oprire fortata la %ORA% in fiecare zi.
echo  Ultimele 60 s: anulezi cu  shutdown /a
echo  Stergi task-ul:  schtasks /delete /tn "OprirePC" /f
echo.
pause
