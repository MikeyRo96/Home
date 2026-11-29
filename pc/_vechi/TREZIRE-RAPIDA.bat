@echo off
REM ============================================================
REM  DEZACTIVEAZA programele care pornesc singure cu Windows
REM  Aici se pierde cel mai mult timp la boot. Ruleaza ca admin.
REM ============================================================
echo.
echo  Programe care pornesc automat acum:
echo.
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" 2>nul
reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" 2>nul
echo.
echo  -------------------------------------------------------
echo  Pentru a le opri: Task Manager (Ctrl+Shift+Esc)
echo  -> tab "Startup apps" -> click dreapta -> Disable
echo  -------------------------------------------------------
echo.
pause
