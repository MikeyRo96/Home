@echo off
setlocal
title Instalez protectia

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

set "DIR=%LOCALAPPDATA%\OprireEnergie"
if not exist "%DIR%" mkdir "%DIR%" >nul 2>&1
set "PS1=%DIR%\oprire.ps1"

REM --- extrag scriptul din acest fisier ---
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$p='%~f0'; $s=Get-Content -Raw -LiteralPath $p; $m=('#'+'PS1'+'#'); $i=$s.IndexOf($m); if($i -lt 0){exit 1}; Set-Content -LiteralPath '%PS1%' -Value $s.Substring($i+$m.Length) -Encoding UTF8; exit 0"
if errorlevel 1 ( echo Eroare. & pause & exit /b )

set "OPRIRE_MODE=install"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Show

echo.
echo  GATA. Inchide fereastra. Nu va mai aparea nimic pe ecran.
timeout /t 10 >nul
exit /b

#PS1#
param([switch]$Show, [string]$Mode = $env:OPRIRE_MODE)

$ErrorActionPreference = 'SilentlyContinue'
if (-not $Mode) { $Mode = 'run' }

$Dir        = Join-Path $env:LOCALAPPDATA 'OprireEnergie'
$LogFile    = Join-Path $Dir 'oprire.log'
$Marker     = Join-Path $Dir '.programata'
$MediaStart = Join-Path $Dir '.media-inceput'
$VbsFile    = Join-Path $Dir 'ruleaza-tacut.vbs'
$Ps1File    = Join-Path $Dir 'oprire.ps1'

$IdleMinutes   = 20
$GraceSeconds  = 300
$MaxMediaHours = 2
$HardStop      = '02:00'
$TaskName      = 'OprireEnergie'
$TaskHard      = 'OprireEnergie-0200'

function Say([string]$m) { if ($Show) { Write-Host $m } }
function Log([string]$m) {
    try { ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) | Add-Content -LiteralPath $LogFile -Encoding UTF8 } catch { }
}

try {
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
        return (now - li.dwTime) / 1000.0;
    }
}
"@ -ErrorAction Stop
} catch { }

function Get-IdleSeconds { try { return [double][IdleProbe]::Seconds() } catch { return 0 } }

function Get-MediaState {
    $t = $null
    try { $t = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime] }
    catch { return 'unknown' }
    try { Add-Type -AssemblyName System.Runtime.WindowsRuntime -ErrorAction Stop } catch { return 'unknown' }
    try {
        $asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
        $op   = $t::RequestAsync()
        $task = $asTask.MakeGenericMethod($t).Invoke($null, @($op))
        if (-not $task.Wait(6000)) { return 'unknown' }
        $mgr = $task.Result
        if (-not $mgr) { return 'unknown' }
        $sessions = $mgr.GetSessions()
        if (-not $sessions -or $sessions.Count -eq 0) { return 'none' }
        $paused = $false
        foreach ($s in $sessions) {
            $st = [int]$s.GetPlaybackInfo().PlaybackStatus
            if ($st -eq 4) { return 'playing' }
            if ($st -eq 5) { $paused = $true }
        }
        if ($paused) { return 'paused' }
        return 'stopped'
    } catch { return 'unknown' }
}

function Get-MediaProcess {
    $play = @('vlc','mpv','potplayer','mpc-hc','mpc-hc64','mpc-be','mpc-be64','wmplayer','kmplayer','gom','spotify')
    foreach ($n in $play) { if (Get-Process -Name $n -ErrorAction SilentlyContinue) { return $n } }
    return $null
}

if ($Mode -eq 'install') {
    $vbs = 'Set sh = CreateObject("WScript.Shell")' + "`r`n" +
           ('sh.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{0}"" -Mode run", 0, False' -f $Ps1File)
    Set-Content -LiteralPath $VbsFile -Value $vbs -Encoding ASCII

    $act = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}"' -f $VbsFile)
    $trg = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) `
           -RepetitionInterval (New-TimeSpan -Minutes 5) `
           -RepetitionDuration (New-TimeSpan -Days 3650)
    $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
           -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 5) `
           -MultipleInstances IgnoreNew -Hidden
    Register-ScheduledTask -TaskName $TaskName -Action $act -Trigger $trg -Settings $set -RunLevel Highest -Force | Out-Null

    Register-ScheduledTask -TaskName $TaskHard `
        -Action (New-ScheduledTaskAction -Execute 'shutdown.exe' -Argument '/s /f /t 120') `
        -Trigger (New-ScheduledTaskTrigger -Daily -At $HardStop) `
        -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -Hidden) `
        -RunLevel Highest -Force | Out-Null

    Say ''
    Say '  ============================================'
    Say '   INSTALAT. Ruleaza in fundal, FARA ferestre.'
    Say '  ============================================'
    Say ''
    Say ('   A. {0} min fara mouse, nimic nu se reda   -> oprire' -f $IdleMinutes)
    Say  '   B. daca se reda (video, film, MUZICA)     -> NU opreste'
    Say ('   C. {0} h de redare fara sa atingi nimic   -> oprire' -f $MaxMediaHours)
    Say ('   D. {0} noaptea, zilnic                    -> oprire orice' -f $HardStop)
    Say ''
    Say ('   anulezi: shutdown /a  (ai {0} min)' -f [int]($GraceSeconds/60))
    Log 'INSTALARE'
    exit 0
}

# ---- rulare
$idleSec = Get-IdleSeconds
$idleMin = [math]::Round($idleSec / 60, 0)
$media   = Get-MediaState
$proc    = Get-MediaProcess
$seReda  = ($media -eq 'playing') -or [bool]$proc

$mediaRun = 0
if (Test-Path -LiteralPath $MediaStart) {
    $mediaRun = ((Get-Date) - (Get-Item -LiteralPath $MediaStart).LastWriteTime).TotalHours
}

if ($seReda) {
    if (-not (Test-Path -LiteralPath $MediaStart)) { New-Item -ItemType File -Path $MediaStart -Force | Out-Null }
    if ($idleSec -lt 120) { (Get-Item -LiteralPath $MediaStart).LastWriteTime = Get-Date }
    if ($mediaRun -ge $MaxMediaHours) {
        Log ('OPRIRE (C): media {0:N1} h fara atingere' -f $mediaRun)
        New-Item -ItemType File -Path $Marker -Force | Out-Null
        & shutdown.exe /s /f /t $GraceSeconds
    } else {
        Log ('sar (B): {0} / {1} | inactiv {2} min | {3:N1} h' -f $media, $proc, $idleMin, $mediaRun)
    }
    exit 0
}

Remove-Item -LiteralPath $MediaStart -Force -ErrorAction SilentlyContinue

if ($idleSec -ge ($IdleMinutes * 60)) {
    if (Test-Path -LiteralPath $Marker) {
        $age = ((Get-Date) - (Get-Item -LiteralPath $Marker).LastWriteTime).TotalMinutes
        if ($age -lt 40) { exit 0 }
    }
    Log ('OPRIRE (A): inactiv {0} min, nimic nu se reda' -f $idleMin)
    New-Item -ItemType File -Path $Marker -Force | Out-Null
    & shutdown.exe /s /f /t $GraceSeconds
}
