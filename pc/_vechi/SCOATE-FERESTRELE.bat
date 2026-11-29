@echo off
REM Deblocheaza scripturile si sterge task-urile vechi care apar pe ecran.
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo.
echo  Curat task-urile vechi...
schtasks /delete /tn "OprireEnergie" /f >nul 2>&1
schtasks /delete /tn "OprireEnergie-0200" /f >nul 2>&1
schtasks /delete /tn "OprireCandNuEsti" /f >nul 2>&1
schtasks /delete /tn "OprireEnergie-0200 " /f >nul 2>&1
schtasks /delete /tn "OprirePC" /f >nul 2>&1
schtasks /delete /tn "OprirePC-1200" /f >nul 2>&1
schtasks /delete /tn "OprirePC-Azi" /f >nul 2>&1
echo  Gata.
echo.
echo  Acum instaleaza versiunea tacuta: INSTALEAZA-ACUM.bat
echo.
pause
