@echo off
REM ============================================================
REM  OPRire FIXA LA 00:00 (12 noaptea), IN FIECARE ZI
REM  Rulezi O SINGURA DATA, ca administrator.
REM  Are 10 minute de preaviz - timp sa rulezi MAI-STAU.bat
REM ============================================================
echo.
echo  Creez oprirea zilnica fixa la 00:00 ...
echo.
schtasks /create /tn "OprirePC-1200" /tr "shutdown /s /f /t 600" /sc daily /st 00:00 /ru SYSTEM /rl HIGHEST /f

if %ERRORLEVEL%==0 (
  echo.
  echo  GATA. In fiecare zi la 00:00 apare avertizarea,
  echo  iar PC-ul se opreste la 00:10.
  echo.
  echo  Vrei sa mai stai? Rulezi  MAI-STAU.bat  (in acele 10 min)
  echo  Anulezi o singura data:   ANULEAZA-inchiderea.bat
  echo  Stergi de tot:            STERGE-OPRIREA-AUTOMATA.bat
) else (
  echo.
  echo  EROARE - ruleaza din nou cu click dreapta, "Run as administrator".
)
echo.
pause
