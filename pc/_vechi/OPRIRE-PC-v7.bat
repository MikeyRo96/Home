@echo off
setlocal EnableExtensions
title Oprire PC - v7
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo.
echo  ============================================================
echo    OPRIRE PC  -  versiunea 7
echo  ============================================================
echo.
echo   Instalez tot de la zero. Dureaza 10 secunde.
echo.

set "DIRT=%LOCALAPPDATA%\OprireNou"
if not exist "%DIRT%" mkdir "%DIRT%" >nul 2>&1
set "SCRIPT=%DIRT%\oprire.ps1"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$p='%~f0'; $s=Get-Content -Raw -LiteralPath $p; $m=('#'+'PS1'+'#'); $i=$s.IndexOf($m); if($i -lt 0){exit 1}; Set-Content -LiteralPath '%SCRIPT%' -Value $s.Substring($i+$m.Length) -Encoding UTF8; exit 0" 2>nul
if not exist "%SCRIPT%" (
  echo   NU am putut scrie scriptul.
  echo   Cauza: antivirusul poate bloca scrierea in %DIRT%
  echo.
  pause
  exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Install 2>nul
if errorlevel 1 (
  echo.
  echo   Instalarea NU s-a terminat. Motivul e scris in:
  echo     %DIRT%\oprire.log
  echo.
  pause
  exit /b
)

echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Status 2>nul

echo.
echo  ============================================================
echo    Ce face, pe scurt
echo  ============================================================
echo.
echo    Opreste PC-ul DOAR intre 02:00 si 04:00, si doar daca
echo    nu ai atins nimic de 30 de minute, nu se aude nimic
echo    si nimic nu munceste.
echo.
echo    Film in browser sau pe YouTube = NU se stinge.
echo.
echo    In restul zilei NU opreste NICIODATA.
echo.
echo    Detalii, pe inteles:  dublu-click pe EXPLICA-MI.bat
echo    Scoate tot:           SCOATE-OPRIREA-NOUA.bat
echo.
pause
exit /b

#PS1#
param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$Ajutor
)

$cfgVersiune = 'v7'
$ErrorActionPreference = 'SilentlyContinue'

$cfgTask     = 'OprirePC-Nou'
$cfgIdleMin  = 30
$cfgOraStart = 2
$cfgOraStop  = 4
$cfgGratie   = 20
$cfgSunetPrag = 0.002

$cfgDir      = Join-Path $env:LOCALAPPDATA 'OprireNou'
$cfgPs1      = Join-Path $cfgDir 'oprire.ps1'
$cfgVbs      = Join-Path $cfgDir 'ruleaza-tacut.vbs'
$cfgLog      = Join-Path $cfgDir 'oprire.log'

New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null

function ScrieLog([string]$txtMesaj) {
    try {
        Add-Content -LiteralPath $cfgLog -Encoding UTF8 -Value (
            "{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $txtMesaj)
    } catch { }
}

function Zice([string]$txtMesaj) { Write-Host $txtMesaj }
function Bine([string]$txtMesaj) { Write-Host $txtMesaj -ForegroundColor Green }
function Pas([string]$txtMesaj)  { Write-Host ('   ' + $txtMesaj) }

# ============================================================ senzor 1: mouse/tastatura
$calcSenzorOk = $false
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
        return ((uint)(now - li.dwTime)) / 1000.0;
    }
}
"@ -ErrorAction Stop
    $calcSenzorOk = $true
} catch {
    $calcSenzorOk = $false
}

function CalcInactivSec {
    if (-not $calcSenzorOk) { return -1 }
    try {
        $calcSec = [double][IdleProbe]::Seconds()
        if ($calcSec -lt 0) { return -1 }
        return $calcSec
    } catch { return -1 }
}

# ============================================================ senzor 2: se aude ceva
$calcAudioOk = $false
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class AudioProbe {
    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
    private class MMDeviceEnumeratorComObject { }

    [Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IMMDeviceEnumerator {
        [PreserveSig] int EnumAudioEndpoints(int dataFlow, int dwStateMask, out IntPtr ppDevices);
        [PreserveSig] int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice ppEndpoint);
        [PreserveSig] int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string pwstrId, out IMMDevice ppDevice);
        [PreserveSig] int RegisterEndpointNotificationCallback(IntPtr pClient);
        [PreserveSig] int UnregisterEndpointNotificationCallback(IntPtr pClient);
    }

    [Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IMMDevice {
        [PreserveSig] int Activate(ref Guid iid, int dwClsCtx, IntPtr pActivationParams,
                                   [MarshalAs(UnmanagedType.IUnknown)] out object ppInterface);
        [PreserveSig] int OpenPropertyStore(int stgmAccess, out IntPtr ppProperties);
        [PreserveSig] int GetId([MarshalAs(UnmanagedType.LPWStr)] out string ppstrId);
        [PreserveSig] int GetState(out int pdwState);
    }

    [Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IAudioMeterInformation {
        [PreserveSig] int GetPeakValue(out float pfPeak);
        [PreserveSig] int GetMeteringChannelCount(out int pnChannelCount);
        [PreserveSig] int GetChannelsPeakValues(int u32ChannelCount, [Out] float[] afPeakValues);
        [PreserveSig] int QueryHardwareSupport(out int pdwHardwareSupportMask);
    }

    public static float Peak() {
        try {
            IMMDeviceEnumerator en = (IMMDeviceEnumerator)(new MMDeviceEnumeratorComObject());
            IMMDevice dev;
            if (en.GetDefaultAudioEndpoint(0, 1, out dev) != 0) return -1f;
            Guid iid = typeof(IAudioMeterInformation).GUID;
            object obj;
            if (dev.Activate(ref iid, 0x17, IntPtr.Zero, out obj) != 0) return -1f;
            IAudioMeterInformation meter = (IAudioMeterInformation)obj;
            float peak;
            if (meter.GetPeakValue(out peak) != 0) return -1f;
            return peak;
        } catch { return -1f; }
    }
}
"@ -ErrorAction Stop
    $calcAudioOk = ([float][AudioProbe]::Peak()) -ge 0
} catch {
    $calcAudioOk = $false
}

function CalcSunet {
    # Citeste nivelul audio al iesirii principale. Orice sunet = ceva ruleaza.
    # 3 citiri la 2 secunde: prinde si un film cu pauze de liniste.
    if (-not $calcAudioOk) { return $null }
    try {
        for ($calcK = 1; $calcK -le 3; $calcK++) {
            $calcPeak = [float][AudioProbe]::Peak()
            if ($calcPeak -ge $cfgSunetPrag) { return ('se aude sunet ({0:N3})' -f $calcPeak) }
            if ($calcK -lt 3) { Start-Sleep -Seconds 2 }
        }
    } catch { }
    return $null
}

# ============================================================ ce se reda
function CalcSeReda {
    try {
        foreach ($numeProces in @('vlc','mpv','potplayer','mpc-hc','mpc-hc64','mpc-be','mpc-be64',
                                  'wmplayer','kmplayer','gom','spotify','tidal','musicbee','foobar2000')) {
            if (Get-Process -Name $numeProces -ErrorAction SilentlyContinue) { return "program: $numeProces" }
        }
    } catch { }
    try {
        $calcTip = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
        Add-Type -AssemblyName System.Runtime.WindowsRuntime -ErrorAction SilentlyContinue
        $calcMetoda = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
        $calcTaskO = $calcMetoda.MakeGenericMethod($calcTip).Invoke($null, @($calcTip::RequestAsync()))
        if (-not $calcTaskO.Wait(4000)) { return $null }
        $calcMgr = $calcTaskO.Result
        if ($null -eq $calcMgr) { return $null }
        foreach ($calcSesiune in $calcMgr.GetSessions()) {
            if ([int]$calcSesiune.GetPlaybackInfo().PlaybackStatus -eq 4) {
                $calcApp = ''
                try { $calcApp = [string]$calcSesiune.SourceAppUserModelId } catch { }
                return ('se reda: ' + $calcApp)
            }
        }
    } catch { }
    return $null
}

# ============================================================ ce munceste
function CalcOcupat {
    try {
        foreach ($numeProces in @('ffmpeg','ffprobe','rea-video','python','pythonw','HandBrakeCLI',
                                  'handbrake','makemkv','obs64','obs32','blender','DaVinci Resolve',
                                  'adobe premiere pro','AfterFX','mixxx','reaper','ableton live',
                                  'studio one','cubase','audacity','WinRAR','7zFM')) {
            if (Get-Process -Name $numeProces -ErrorAction SilentlyContinue) { return "program: $numeProces" }
        }
    } catch { }
    try {
        $calcC1 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue).PercentProcessorTime
        if ($calcC1 -ge 40) {
            Start-Sleep -Seconds 4
            $calcC2 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue).PercentProcessorTime
            if ($calcC2 -ge 40) { return "procesorul e ocupat ($calcC2%)" }
        }
    } catch { }
    return $null
}

# ============================================================ instalare
if ($Install) {
    $calcReusit = $true

    Zice ''
    Zice '   [1/4] curat ce era inainte'
    try {
        foreach ($numeVechi in @('OprireEnergie','OprireEnergie-0200','OprireCandNuEsti','OprirePC',
                                 'OprirePC-1200','OprirePC-Azi','OprirePC-Nou','OprirePC-Nou-fix',
                                 'OprirePC-02:00','OprirePC-12')) {
            schtasks /delete /tn $numeVechi /f 2>$null | Out-Null
        }
        Get-ScheduledTask -ErrorAction SilentlyContinue | ForEach-Object {
            $calcT = $_
            try {
                $calcAct = ($calcT.Actions | ForEach-Object { '' + $_.Execute + ' ' + $_.Arguments }) -join ' '
                if ($calcAct.Contains('shutdown')) {
                    Unregister-ScheduledTask -TaskName $calcT.TaskName -Confirm:$false -ErrorAction SilentlyContinue
                }
            } catch { }
        }
        & shutdown.exe /a 2>$null
        foreach ($calcVechi in @((Join-Path $env:LOCALAPPDATA 'OprireEnergie'),
                                 (Join-Path $cfgDir 'oprire-fixa.ps1'))) {
            if (Test-Path -LiteralPath $calcVechi) { Remove-Item -LiteralPath $calcVechi -Recurse -Force -ErrorAction SilentlyContinue }
        }
        Pas 'gata'
    } catch { Pas 'gata (cu mici scapari)'; ScrieLog ('curatenie: ' + $_.Exception.Message) }

    Zice '   [2/4] creez lansatorul fara fereastra'
    try {
        $txtVbs = @()
        $txtVbs += 'Set sh = CreateObject("WScript.Shell")'
        $txtVbs += ('sh.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{0}""", 0, False' -f $cfgPs1)
        Set-Content -LiteralPath $cfgVbs -Value $txtVbs -Encoding ASCII -ErrorAction Stop
        if (-not (Test-Path -LiteralPath $cfgVbs)) { throw 'fisierul nu s-a scris' }
        Pas 'gata'
    } catch {
        Pas 'NU A MERS'
        ScrieLog ('vbs: ' + $_.Exception.Message)
        $calcReusit = $false
    }

    Zice '   [3/4] creez task-ul Windows'
    try {
        $calcActiune = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}"' -f $cfgVbs) -ErrorAction Stop
        $calcTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(2) `
                        -RepetitionInterval (New-TimeSpan -Minutes 5) `
                        -RepetitionDuration (New-TimeSpan -Days 3650) -ErrorAction Stop
        $calcSetari = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                        -ExecutionTimeLimit (New-TimeSpan -Minutes 10) `
                        -MultipleInstances IgnoreNew -Hidden -ErrorAction Stop
        Register-ScheduledTask -TaskName $cfgTask -Action $calcActiune -Trigger $calcTrigger `
                        -Settings $calcSetari -RunLevel Highest -Force -ErrorAction Stop | Out-Null
        Pas 'gata'
    } catch {
        Pas 'NU A MERS'
        ScrieLog ('task: ' + $_.Exception.Message)
        $calcReusit = $false
    }

    Zice '   [4/4] verific ca merge'
    $calcStare = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    try {
        $calcServiciu = Get-Service -Name Schedule -ErrorAction SilentlyContinue
        if ($calcServiciu -and $calcServiciu.Status -ne 'Running') {
            Start-Service -Name Schedule -ErrorAction SilentlyContinue
        }
    } catch { }
    if ($calcStare -and $calcSenzorOk) { Pas 'gata' }
    elseif ($calcStare -and -not $calcSenzorOk) { Pas 'task-ul e ok, dar senzorul de mouse nu a pornit'; $calcReusit = $false }
    else { Pas 'NU A MERS'; $calcReusit = $false }

    Zice ('   sunetul se poate citi: {0}' -f $(if ($calcAudioOk) { 'DA' } else { 'NU (ma bazez pe restul)' }))

    ScrieLog ("INSTALARE {0} | reusit={1} | inactiv {2} min | fereastra {3}:00-{4}:00 | audio={5}" -f $cfgVersiune, $calcReusit, $cfgIdleMin, $cfgOraStart, $cfgOraStop, $calcAudioOk)
    Zice ''

    if (-not $calcReusit) {
        Zice '   Ceva nu a mers. Detalii in:'
        Zice ('     ' + $cfgLog)
        exit 1
    }
    Bine ('   GATA. Oprirea e instalata si pornita.  (' + $cfgVersiune + ')')
    exit 0
}

# ============================================================ dezinstalare
if ($Uninstall) {
    try {
        Unregister-ScheduledTask -TaskName $cfgTask -Confirm:$false -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $cfgVbs -Force -ErrorAction SilentlyContinue
        & shutdown.exe /a 2>$null
    } catch { }
    ScrieLog ("DEZINSTALARE {0}" -f $cfgVersiune)
    Bine '   GATA. Nu mai opreste nimic.'
    exit 0
}

# ============================================================ explicatie
if ($Ajutor) {
    Zice ''
    Zice '  ============================================================'
    Zice '   EXACT ce face fiecare lucru'
    Zice '  ============================================================'
    Zice ''
    Zice '  1. UN SINGUR TASK WINDOWS, numit OprirePC-Nou.'
    Zice '     Porneste la fiecare 5 minute, invizibil (fara fereastra).'
    Zice ''
    Zice '  2. CAND PORNESTE, verifica IN ORDINE. Prima care pica opreste'
    Zice '     verificarea si nu se intampla nimic. Toate trebuie sa treaca.'
    Zice ''
    Zice '     a) Ai atins mouse-ul/tastatura in ultimele 30 de minute?'
    Zice '        Da -> nu face nimic.'
    Zice ''
    Zice '     b) E intre 02:00 si 04:00?'
    Zice '        Nu -> nu face nimic. In restul zilei si al noptii e'
    Zice '        imposibil sa opreasca. Nu conteaza ce faci.'
    Zice ''
    Zice '     c) Se aude ceva pe boxe/casti?'
    Zice '        Citeste direct nivelul sunetului din Windows.'
    Zice '        Filme pe YouTube, Netflix, filme in browser, muzica,'
    Zice '        orice face sunet -> NU opreste. Asta prinde browserul.'
    Zice '        Se uita de 3 ori la 2 secunde, ca sa prinda si un film'
    Zice '        cu momente de liniste.'
    Zice ''
    Zice '     d) Reda vreo aplicatie ceva?'
    Zice '        VLC, MPV, POTPLAYER, MPC, WMP, KMPlayer, Spotify, Tidal.'
    Zice '        Plus intreaba Windows ce aplicatie reda acum (Chrome,'
    Zice '        Edge si Firefox se anunta singure acolo).'
    Zice ''
    Zice '     e) Munceste ceva?'
    Zice '        ffmpeg, python, HandBrake, OBS, Blender, Premiere,'
    Zice '        Resolve, Reaper, WinRAR -> nu opreste.'
    Zice '        Procesorul peste 40% de doua ori la rand -> nu opreste.'
    Zice ''
    Zice '     f) Toate au trecut -> opreste, dar cu 20 de secunde de ragaz.'
    Zice ''
    Zice '  3. CELE 20 DE SECUNDE.'
    Zice '     La fiecare jumatate de secunda se uita daca ai atins ceva.'
    Zice '     Ai atins -> anuleaza. Chiar si in ultima secunda.'
    Zice ''
    Zice '  4. CE NU FACE.'
    Zice '     - nu afiseaza fereastra (ruleaza ascuns)'
    Zice '     - nu are regula de "2 ore de film si gata" (asta te oprea)'
    Zice '     - nu opreste dupa ce PC-ul a adormit'
    Zice '     - nu opreste daca nu poate citi mouse-ul (siguranta)'
    Zice ''
    Zice '  5. SINGURUL CAZ NEPLACUT.'
    Zice '     Film cu sunetul oprit complet DIN WINDOWS (mute pe boxe)'
    Zice '     si browserul nu se anunta ca reda nimic -> poate sa creada'
    Zice '     ca nu se intampla nimic. Solutia: lasa sunetul pornit.'
    Zice ''
    Zice '  6. UNDE SCRIE CE A DECIS.'
    Zice ('     ' + $cfgLog)
    Zice ''
    exit 0
}

# ============================================================ stare
if ($Status) {
    $stInactiv = CalcInactivSec
    $stOra     = (Get-Date).Hour
    $stInFereastra = ($stOra -ge $cfgOraStart) -and ($stOra -lt $cfgOraStop)
    $stSunet   = CalcSunet
    $stReda    = CalcSeReda
    $stOcupat  = CalcOcupat

    $stTask = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    $stInfo = Get-ScheduledTaskInfo -TaskName $cfgTask -ErrorAction SilentlyContinue

    Zice ''
    Zice '  ---------------- STARE ACUM ----------------'
    Zice ('   versiune         : {0}' -f $cfgVersiune)
    Zice ('   ora              : {0}' -f (Get-Date -Format 'HH:mm'))
    Zice ('   instalat         : {0}' -f $(if ($stTask) { 'DA' } else { 'NU' }))
    if ($stTask) {
        Zice ('   task             : {0}' -f $stTask.State)
        if ($stInfo -and $stInfo.NextRunTime) { Zice ('   urmatoarea rulare : {0}' -f $stInfo.NextRunTime) }
        if ($stInfo -and $stInfo.LastRunTime) { Zice ('   ultima rulare    : {0}' -f $stInfo.LastRunTime) }
    }
    if ($stInactiv -lt 0) {
        Zice '   fara atingere    : nu pot citi (senzorul nu merge)'
    } else {
        Zice ('   fara atingere    : {0} min din {1}' -f [math]::Round($stInactiv / 60, 1), $cfgIdleMin)
    }
    Zice ('   se aude sunet    : {0}' -f $(if ($stSunet) { $stSunet } elseif ($calcAudioOk) { 'nu' } else { 'nu pot citi' }))
    Zice ('   se reda          : {0}' -f $(if ($stReda) { $stReda } else { 'nu' }))
    Zice ('   munceste         : {0}' -f $(if ($stOcupat) { $stOcupat } else { 'nu' }))
    Zice ('   fereastra orelor : {0}:00-{1}:00  (acum: {2})' -f $cfgOraStart, $cfgOraStop, $(if ($stInFereastra) { 'in fereastra' } else { 'in afara' }))
    Zice '  -------------------------------------------'
    if (-not $stTask) {
        Zice '   REZULTAT: nu e instalat. Ruleaza fisierul de instalare.'
    } elseif ($stInactiv -lt 0) {
        Zice '   REZULTAT: nu opreste (senzorul de mouse nu merge)'
    } elseif (-not $stInFereastra) {
        Zice '   REZULTAT: nu opreste acum (nu e intre 02:00 si 04:00)'
    } elseif ($stSunet) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stSunet)
    } elseif ($stReda) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stReda)
    } elseif ($stOcupat) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stOcupat)
    } elseif ($stInactiv -lt ($cfgIdleMin * 60)) {
        Zice '   REZULTAT: nu opreste (te-ai miscat de curand)'
    } else {
        Zice '   REZULTAT: AR OPRI ACUM'
    }
    Zice ''
    exit 0
}

# ============================================================ rulare
$stInactiv = CalcInactivSec
$stOra     = (Get-Date).Hour
$stInFereastra = ($stOra -ge $cfgOraStart) -and ($stOra -lt $cfgOraStop)
if ($stInactiv -lt 0) { ScrieLog 'sar: senzorul de mouse nu merge'; exit 0 }
$stMinute = [math]::Round($stInactiv / 60, 1)

if ($stInactiv -lt ($cfgIdleMin * 60)) {
    $calcRez = (& shutdown.exe /a 2>&1) -join ' '
    if ($calcRez -and $calcRez -notmatch 'no shutdown') { ScrieLog ('anulat: te-ai miscat (' + $calcRez + ')') }
    exit 0
}

if (-not $stInFereastra) { ScrieLog ('sar: ora ' + (Get-Date -Format 'HH:mm') + ' - in afara ferestrei'); exit 0 }

$stSunet = CalcSunet
if ($stSunet) { ScrieLog ('sar: ' + $stSunet); exit 0 }

$stReda = CalcSeReda
if ($stReda) { ScrieLog ('sar: ' + $stReda); exit 0 }

$stOcupat = CalcOcupat
if ($stOcupat) { ScrieLog ('sar: munceste ' + $stOcupat); exit 0 }

ScrieLog ('OPRIRE in {0}s (inactiv {1} min)' -f $cfgGratie, $stMinute)
& shutdown.exe /s /f /t $cfgGratie

$calcStart = Get-Date
while (((Get-Date) - $calcStart).TotalSeconds -lt ($cfgGratie - 5)) {
    Start-Sleep -Milliseconds 500
    if ((CalcInactivSec) -lt 2) { & shutdown.exe /a 2>$null; ScrieLog 'anulat: mouse miscat'; exit 0 }
}
Start-Sleep -Seconds 1
if ((CalcInactivSec) -lt 3) { & shutdown.exe /a 2>$null; ScrieLog 'anulat: mouse miscat (ultima secunda)'; exit 0 }
ScrieLog 'SE OPRIRE ACUM'
exit 0
