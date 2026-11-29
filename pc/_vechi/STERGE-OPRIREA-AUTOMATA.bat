@echo off
echo.
echo  Sterg oprirea automate...
for %%T in ("OprirePC" "OprirePC-1200" "OprirePC-Azi" "OprirePC-02:00" "OprireCandNuEsti") do (
  schtasks /delete /tn %%T /f >nul 2>&1
)
del /q "%~dp0.oprire-programata" >nul 2>&1
shutdown /a >nul 2>&1
echo.
echo  GATA. Nu mai exista nicio oprire automata programata.
echo.
pause
