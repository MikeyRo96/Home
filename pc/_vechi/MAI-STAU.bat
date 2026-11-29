@echo off
REM ============================================================
REM  MAI STAU - anuleaza oprirea de la 00:00 si o muta mai tarziu
REM  Ruleaza-l DUPA ce apare avertizarea de la 00:00.
REM  Ca administrator (o singura data, ca sa mearga /ru SYSTEM).
REM ============================================================
echo.
echo  ================================================
echo    MAI STAU - oprirea se muta, nu se anuleaza
echo  ================================================
echo.
set /p ORE="Cate ore mai stai? Scrie 1, 2 sau 3: "
if "%ORE%"=="" (
  echo.
  echo  Nu ai scris nimic. Ies.
  pause
  exit /b
)
echo.
echo  [1/2] Anulez oprirea care urma...
shutdown /a >nul 2>&1

echo  [2/2] Programez oprirea peste %ORE% ora(e)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d=(Get-Date).AddHours(%ORE%); schtasks /create /tn 'OprirePC-Azi' /tr 'shutdown /s /f /t 600' /sc once /st $d.ToString('HH:mm') /ru SYSTEM /rl HIGHEST /f | Out-Null; Write-Host ''; Write-Host ('   Oprire noua: ' + $d.ToString('HH:mm'))"

echo.
echo  GATA. Avertizarea apare cu 10 min inainte.
echo.
echo  ATENTIE: daca ai rulat asta INAINTE de 00:00,
echo  oprirea de la 00:00 e inca activa. Ruleaza din nou dupa 00:00.
echo.
pause
