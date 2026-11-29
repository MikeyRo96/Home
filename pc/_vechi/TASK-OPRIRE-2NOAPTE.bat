@echo off
REM ============================================================
REM  OPRESTE PC-UL LA O ORA FIXA, IN FIECARE ZI
REM  Ruleaza UNA SINGURA DATA, ca administrator.
REM  Default: 02:00 noaptea. Modifici ORA de mai jos.
REM ============================================================

set ORA=02:00

echo.
echo  Se creeaza task-ul zilnic la ora %ORA% ...
echo.

schtasks /create /tn "OprirePC-%ORA%" /tr "shutdown /s /f /t 60" /sc daily /st %ORA% /ru SYSTEM /rl HIGHEST /f

if %ERRORLEVEL%==0 (
  echo.
  echo  GATA. PC-ul se va opri fortat la %ORA% in fiecare zi.
  echo  In ultimele 60 de secunde poti anula cu:  shutdown /a
  echo.
  echo  VERIFICI:   schtasks /query /tn "OprirePC-%ORA%"
  echo  STERGI:     schtasks /delete /tn "OprirePC-%ORA%" /f
) else (
  echo.
  echo  EROARE. Ruleaza din nou cu click dreapta - "Run as administrator".
)
echo.
pause
