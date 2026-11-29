@echo off
REM ============================================================
REM  PORNIRE RAPIDA - pentru zilele cand vrei 8 secunde, nu 25
REM  Activeaza Fast Startup. ATENTIE: oprirea devine "semi".
REM  Foloseste-l doar daca nu-ti pasa de curatenie.
REM ============================================================
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 1 /f >nul 2>&1
powercfg /hibernate on
echo.
echo  Fast Startup ACTIVAT. Pornirea va fi rapida (~10 s).
echo  Dezactivezi oricand cu OPRESTE-DE-TOT.bat
echo.
pause
