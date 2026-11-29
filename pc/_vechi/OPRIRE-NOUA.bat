@echo off
setlocal EnableExtensions
title Oprire PC - v5 (26 nov 2026)
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo.
echo  ============================================================
echo    Scot TOT ce era inainte (task-uri vechi, scriptul rupt)
echo  ============================================================
echo.

REM ---- 1. task-uri vechi, dupa nume
for %%T in (
  "OprireEnergie" "OprireEnergie-0200" "OprireCandNuEsti"
  "OprirePC" "OprirePC-1200" "OprirePC-Azi" "OprirePC-02:00"
  "OprirePC-12" "OprirePC-0000" "OprirePC-0200"
  "OprirePC-Nou" "OprirePC-Nou-fix" "OprireEnergie-Nou"
) do schtasks /delete /tn %%T /f >nul 2>&1

REM ---- 2. anulez orice numaratoare pornita deja
shutdown /a >nul 2>&1

REM ---- 3. ORICE task, oricum s-ar numi, care ruleaza shutdown
REM      (prinde si task-uri pe care nu le stiu dupa nume)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "Get-ScheduledTask | ForEach-Object { $t=$_; $a=($t.Actions | ForEach-Object { '' + $_.Execute + ' ' + $_.Arguments }) -join ' '; if ($a.Contains('shutdown')) { Unregister-ScheduledTask -TaskName $t.TaskName -Confirm:$false -ErrorAction SilentlyContinue; Write-Host ('   sters task: ' + $t.TaskName) } }"

REM ---- 4. fisierele vechi
if exist "%LOCALAPPDATA%\OprireEnergie" rd /s /q "%LOCALAPPDATA%\OprireEnergie" >nul 2>&1

echo   Gata.
echo.

REM ---- 5. scriu scriptul nou
set "DIRT=%LOCALAPPDATA%\OprireNou"
if not exist "%DIRT%" mkdir "%DIRT%" >nul 2>&1
set "SCRIPT=%DIRT%\oprire.ps1"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$p='%~f0'; $s=Get-Content -Raw -LiteralPath $p; $m=('#'+'PS1'+'#'); $i=$s.IndexOf($m); if($i -lt 0){exit 1}; Set-Content -LiteralPath '%SCRIPT%' -Value $s.Substring($i+$m.Length) -Encoding UTF8; exit 0"
if errorlevel 1 ( echo EROARE: nu am putut scrie scriptul. & pause & exit /b )

echo  ============================================================
echo    INSTALARE  -  versiunea 5 (26 nov 2026)
echo  ============================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Install
if errorlevel 1 (
  echo.
  echo  [!] Instalarea a avut erori. Vezi ce scrie mai sus.
  pause
  exit /b
)

echo.
echo  ============================================================
echo    GATA. Trebuie sa scrie mai sus: INSTALAT si VERIFICAT
echo  ============================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Status

echo.
echo    Ce face:
echo      - opreste DUPA 02:00 ora Romaniei (fereastra 02:00-04:00)
echo      - opreste dupa 30 min fara tastatura/mouse, doar daca nu munceste nimic
echo      - nu opreste niciodata intre 06:00 si 02:00 (cand lucrezi)
echo      - 20 secunde de anulare: misti mouse-ul, se anuleaza
echo.
echo    Vezi starea oricand:   STARE-OPRIRE.bat
echo    Scoate tot:            SCOATE-OPRIREA-NOUA.bat
echo.
pause
exit /b

#PS1#
param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status
)

$ErrorActionPreference = 'Continue'
$cfgVersiune = 'v5'

# ============================================================ setari
# ATENTIE: PowerShell ignora majusculele la numele variabilelor.
# De aceea TOATE variabilele mele incep cu $cfg / $st / $calc / $txt = nu se pot ciocni.
$cfgTask     = 'OprirePC-Nou'
$cfgIdleMin  = 30
$cfgOraStart = 2      # ora Romaniei
$cfgOraStop  = 4
$cfgGratie   = 20     # secunde de anulare

$cfgDir      = Join-Path $env:LOCALAPPDATA 'OprireNou'
$cfgPs1      = Join-Path $cfgDir 'oprire.ps1'
$cfgVbs      = Join-Path $cfgDir 'ruleaza-tacut.vbs'
$cfgLog      = Join-Path $cfgDir 'oprire.log'
$cfgMarcaj   = Join-Path $cfgDir '.ultima-miscare'

New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null

function ScrieLog([string]$txtMesaj) {
    try {
        $txtLinie = "{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $txtMesaj
        Add-Content -LiteralPath $cfgLog -Value $txtLinie -Encoding UTF8
    } catch { }
}

# ============================================================ senzor mouse/tastatura
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class IdleProbe {
    [StructLayout(LayoutKind.Sequential)]
    private struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    [DllImport("user32.dll")]
    private static extern bool GetLastInputInfo(ref LASTINPUTINFO plii);
    public static double Seconds() {
        LASTINPUTINFO li = new LASTINPUTINFO();
        li.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
        if (!GetLastInputInfo(ref li)) return 0;
        uint now = unchecked((uint)Environment.TickCount);
        return ((uint)(now - li.dwTime)) / 1000.0;
    }
}
"@ -ErrorAction SilentlyContinue

if (-not ('IdleProbe' -as [type])) {
    Write-Host '  [!] Senzorul de mouse nu s-a putut incarca.' -ForegroundColor Red
    Write-Host '      Nu voi opri nimic din regula de inactivitate (siguranta).' -ForegroundColor Red
}

function CalcInactivSec {
    # -1 = nu stiu (senzor mort). Nu am voie sa ghicesc: as opri PC-ul pe nedrept.
    if (-not ('IdleProbe' -as [type])) { return -1 }
    try { $calcSec = [double][IdleProbe]::Seconds() } catch { return -1 }
    if ($calcSec -lt 0) { return -1 }
    return $calcSec
}

# ============================================================ ce se reda / ce munceste
function CalcSeReda {
    foreach ($numeProces in @('vlc','mpv','potplayer','mpc-hc','mpc-hc64','mpc-be','mpc-be64',
                              'wmplayer','kmplayer','gom','spotify','tidal','musicbee','foobar2000')) {
        $calcProces = Get-Process -Name $numeProces -ErrorAction SilentlyContinue
        if ($calcProces) { return "program: $numeProces" }
    }
    try {
        $null = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
        Add-Type -AssemblyName System.Runtime.WindowsRuntime -ErrorAction SilentlyContinue
        $calcTipT = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
        $calcMetoda = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
        $calcOp = $calcTipT::RequestAsync()
        $calcTask = $calcMetoda.MakeGenericMethod($calcTipT).Invoke($null, @($calcOp))
        if (-not $calcTask.Wait(5000)) { return $null }
        $calcMgr = $calcTask.Result
        if (-not $calcMgr) { return $null }
        foreach ($calcSesiune in $calcMgr.GetSessions()) {
            if ([int]$calcSesiune.GetPlaybackInfo().PlaybackStatus -eq 4) { return 'Windows: se reda' }
        }
    } catch { }
    return $null
}

function CalcOcupat {
    # 1. programe care chiar munceste
    foreach ($numeProces in @('ffmpeg','ffprobe','rea-video','python','pythonw','HandBrakeCLI',
                              'handbrake','makemkv','obs64','obs32','blender','DaVinci Resolve',
                              'adobe premiere pro','AfterFX','mixxx','reaper','ableton live',
                              'studio one','cubase','audacity','WinRAR','7zFM')) {
        $calcProces = Get-Process -Name $numeProces -ErrorAction SilentlyContinue
        if ($calcProces) { return "program: $numeProces" }
    }
    # 2. CPU mare, de doua ori la rand (o singura citire poate fi un varf de 1 secunda)
    try {
        $calcC1 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
        if ($calcC1 -ge 40) {
            Start-Sleep -Seconds 5
            $calcC2 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
            if ($calcC2 -ge 40) { return "CPU $calcC2%" }
        }
    } catch { }
    return $null
}

# ============================================================ instalare
if ($Install) {
    # lansatorul fara fereastra
    $txtVbs = @()
    $txtVbs += 'Set sh = CreateObject("WScript.Shell")'
    $txtVbs += ('sh.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{0}""", 0, False' -f $cfgPs1)
    Set-Content -LiteralPath $cfgVbs -Value $txtVbs -Encoding ASCII

    $calcActiune = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}"' -f $cfgVbs)
    $calcTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(2) `
                    -RepetitionInterval (New-TimeSpan -Minutes 5) `
                    -RepetitionDuration (New-TimeSpan -Days 3650)
    # FARA -StartWhenAvailable: altfel un task ratat (PC adormit la 03:00) ruleaza la
    # trezire si POATE OPRI PC-UL la 08:00, cand lucrezi. Fereastra se verifica oricum
    # in script, dar asta e a doua plasa de siguranta.
    $calcSetari = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                    -ExecutionTimeLimit (New-TimeSpan -Minutes 10) `
                    -MultipleInstances IgnoreNew -Hidden
    Register-ScheduledTask -TaskName $cfgTask -Action $calcActiune -Trigger $calcTrigger `
                    -Settings $calcSetari -RunLevel Highest -Force | Out-Null

    # NU mai creez un al doilea task pentru 02:00.
    # Motiv: New-ScheduledTaskTrigger nu accepta -Daily + -RepetitionInterval
    # (eroarea "Parameter set cannot be resolved"), si oricum task-ul de la 5 minute
    # trece prin fereastra 02:00-04:00 la fiecare 5 minute.
    # Un singur task = un singur lucru care poate merge prost.
    Unregister-ScheduledTask -TaskName ($cfgTask + '-fix') -Confirm:$false -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $cfgDir 'oprire-fixa.ps1') -Force -ErrorAction SilentlyContinue

    # verific ce am facut, nu ce cred ca am facut
    $calcGata = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    $calcInfo = Get-ScheduledTaskInfo -TaskName $cfgTask -ErrorAction SilentlyContinue
    if (-not $calcGata) {
        Write-Host '  [!!] NU s-a inregistrat task-ul. Instalarea a esuat.' -ForegroundColor Red
        exit 1
    }

    ScrieLog ("INSTALARE | inactiv {0} min | fereastra {1}:00-{2}:00 | gratie {3}s" -f $cfgIdleMin, $cfgOraStart, $cfgOraStop, $cfgGratie)
    Write-Host ''
    Write-Host ('  INSTALAT si VERIFICAT.  ({0})' -f $cfgVersiune) -ForegroundColor Green
    Write-Host ('   task        : {0}  ({1})' -f $calcGata.TaskName, $calcGata.State)
    Write-Host ('   ruleaza din 5 in 5 minute' )
    Write-Host ('   opreste    : dupa {0} min de inactivitate, doar intre {1}:00 si {2}:00' -f $cfgIdleMin, $cfgOraStart, $cfgOraStop)
    Write-Host ''
    Write-Host ('   test acum  : ruleaza STARE-OPRIRE.bat ca sa vezi ce ar decide')
    exit 0
}

# ============================================================ dezinstalare
if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $cfgTask -Confirm:$false -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName ($cfgTask + '-fix') -Confirm:$false -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $cfgVbs -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $cfgDir 'oprire-fixa.ps1') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
    & shutdown.exe /a 2>$null
    ScrieLog 'DEZINSTALARE'
    Write-Host '  DEZINSTALAT.' -ForegroundColor Green
    exit 0
}

# ============================================================ stare
$stInactiv = CalcInactivSec
$stReda    = CalcSeReda
$stOcupat  = CalcOcupat
$stOraAcum = (Get-Date).Hour
$stInFereastra = ($stOraAcum -ge $cfgOraStart) -and ($stOraAcum -lt $cfgOraStop)

if ($Status) {
    $stTask = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    Write-Host ''
    Write-Host '  ---------------- STARE ACUM ----------------'
    Write-Host ('   versiune        : {0}' -f $cfgVersiune)
    Write-Host ('   ora             : {0}' -f (Get-Date -Format 'HH:mm'))
    Write-Host ('   instalat        : {0}' -f $(if ($stTask) { 'DA' } else { 'NU' }))
    if ($stInactiv -lt 0) {
        Write-Host '   fara atingere   : NECUNOSCUT (senzorul nu merge)' -ForegroundColor Red
    } else {
        Write-Host ('   fara atingere   : {0} min (limita {1})' -f [math]::Round($stInactiv / 60, 1), $cfgIdleMin)
    }
    Write-Host ('   se reda         : {0}' -f $(if ($stReda) { $stReda } else { 'nu' }))
    Write-Host ('   ceva munceste   : {0}' -f $(if ($stOcupat) { $stOcupat } else { 'nu' }))
    Write-Host ('   fereastra       : {0}:00-{1}:00  ->  acum e {2}' -f $cfgOraStart, $cfgOraStop, $(if ($stInFereastra) { 'IN fereastra' } else { 'in afara' }))
    Write-Host '  -------------------------------------------'
    if ($stInactiv -lt 0) {
        Write-Host '   VERDICT: NU opreste (senzor mort)' -ForegroundColor Red
    } elseif (-not $stInFereastra) {
        Write-Host '   VERDICT: NU opreste (nu e intre 02:00 si 04:00)' -ForegroundColor Green
    } elseif ($stReda -or $stOcupat) {
        Write-Host ('   VERDICT: NU opreste ({0})' -f $(if ($stReda) { $stReda } else { $stOcupat })) -ForegroundColor Green
    } elseif ($stInactiv -lt ($cfgIdleMin * 60)) {
        Write-Host '   VERDICT: NU opreste (te-ai miscat de curand)' -ForegroundColor Green
    } else {
        Write-Host '   VERDICT: OPRIRE (fereastra + inactiv + nimic nu ruleaza)' -ForegroundColor Yellow
    }
    Write-Host ''
    exit 0
}

# ============================================================ rulare (la fiecare 5 min)
$stInactiv = CalcInactivSec
if ($stInactiv -lt 0) {
    ScrieLog 'sar: senzorul de mouse nu merge - NU opresc'
    exit 0
}
$stMinute = [math]::Round($stInactiv / 60, 1)

ScrieLog ('verific | inactiv {0} min | reda={1} | ocupat={2}' -f $stMinute, $stReda, $stOcupat)

# REGULA 1: orice atingere -> nu opresc, si anulez orice numaratoare pornita
if ($stInactiv -lt ($cfgIdleMin * 60)) {
    $calcRezultat = (& shutdown.exe /a 2>&1) -join ' '
    if ($calcRezultat -notmatch 'no shutdown') {
        ScrieLog ('ANULAT (te-ai miscat): {0}' -f $calcRezultat)
    }
    exit 0
}

# REGULA 2: ceva se reda sau munceste -> nu opresc
if ($stReda)   { ScrieLog ('sar: se reda {0}' -f $stReda); exit 0 }
if ($stOcupat) { ScrieLog ('sar: munceste {0}' -f $stOcupat); exit 0 }

# REGULA 3: doar intre 02:00 si 04:00
if (-not $stInFereastra) {
    ScrieLog ('sar: ora {0}:{1:00} - in afara ferestrei {2}:00-{3}:00' -f $stOraAcum, (Get-Date).Minute, $cfgOraStart, $cfgOraStop)
    exit 0
}

# REGULA 4: nu pornesc doua numaratori una peste alta
if (Test-Path -LiteralPath $cfgMarcaj) {
    $calcVechime = ((Get-Date) - (Get-Item -LiteralPath $cfgMarcaj).LastWriteTime).TotalMinutes
    if ($calcVechime -lt 30) { exit 0 }
}

ScrieLog ('OPRIRE in {0}s (inactiv {1} min, fereastra {2}:00-{3}:00)' -f $cfgGratie, $stMinute, $cfgOraStart, $cfgOraStop)
Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
& shutdown.exe /s /f /t $cfgGratie

# REGULA 5: in ultimele secunde, daca misti ceva, anulez
$calcStart = Get-Date
while (((Get-Date) - $calcStart).TotalSeconds -lt ($cfgGratie - 5)) {
    Start-Sleep -Milliseconds 500
    if ((CalcInactivSec) -lt 2) {
        & shutdown.exe /a 2>$null
        ScrieLog 'ANULAT: s-a miscat mouse-ul'
        exit 0
    }
}
Start-Sleep -Seconds 1
if ((CalcInactivSec) -lt 3) {
    & shutdown.exe /a 2>$null
    ScrieLog 'ANULAT (ultima secunda)'
    exit 0
}

ScrieLog 'SE OPRIRE ACUM'
exit 0
