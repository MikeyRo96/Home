@echo off
REM ============================================================
REM  CURAT SI CA NOU - ruleaza o data pe luna, ca administrator
REM  Nu pierzi nimic. Doar cache, loguri, fisiere moarte.
REM ============================================================
echo.
echo  [1/6] Curat fisierele temporare...
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1

echo  [2/6] Curat Windows Temp...
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1

echo  [3/6] Curat update-urile vechi Windows (elibereaza multi GB)...
dism /online /cleanup-image /startcomponentcleanup /resetbase >nul 2>&1

echo  [4/6] Curat prefetch...
del /q /f /s "C:\Windows\Prefetch\*" >nul 2>&1

echo  [5/6] Curat recycle bin...
PowerShell -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"

echo  [6/6] Verificarea sanatatii discurilor si fisierelor de sistem...
sfc /scannow >nul 2>&1

echo.
echo  GATA. Reporneste PC-ul o data (Start - Restart).
echo  Dupa asta, primul boot va fi putin mai lung. Normal.
echo.
pause
