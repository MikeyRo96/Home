@echo off
REM ==========================================================
REM  RULEAZA ASTA O SINGURA DATA, CA ADMINISTRATOR
REM  Click dreapta -> "Run as administrator"
REM ==========================================================
echo.
echo  1. Hibernate dupa 15 min de inactivitate
powercfg /change standby-timeout-ac 15
powercfg /change hibernate-timeout-ac 15

echo  2. Opreste discurile dupa 10 min
powercfg /change disk-timeout-ac 10

echo  3. Hibernate DUBLA CLICK pe butonul Power (nu shutdown)
powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS PBUTTONACTION 2

echo  4. Hibernate DUBLA CLICK pe Capac (laptop)
powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 2

echo  5. Opreste Fast Startup (ca sa nu mai fie "shutdown" fals)
powercfg /hibernate on
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f

echo  6. Opreste trezirea din mouse/tastatura cand e hibernat
powercfg /setacvalueindex SCHEME_CURRENT SUB_SLEEP WAKEONMOUSE 0
powercfg /setacvalueindex SCHEME_CURRENT SUB_SLEEP WAKEONKEYBOARD 0

powercfg /setactive SCHEME_CURRENT
echo.
echo GATA. Verifica cu:  powercfg /query
echo.
pause
