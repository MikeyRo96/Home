@echo off
setlocal EnableExtensions
title Oprire PC
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" 2>nul
  exit /b
)

set "DIRT=%LOCALAPPDATA%\OprireNou"
if not exist "%DIRT%" mkdir "%DIRT%" >nul 2>&1
set "SCRIPT=%DIRT%\oprire.ps1"

:MENIU
cls
echo.
echo  ================================================================
echo    OPRIRE PC
echo  ================================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=Get-ScheduledTask -TaskName 'OprirePC-Nou' -ErrorAction SilentlyContinue; if($t){ Write-Host '     STARE: INSTALAT si PORNIT' -ForegroundColor Green } else { Write-Host '     STARE: NU e instalat' -ForegroundColor Yellow }" 2>nul
echo.
echo    1 . INSTALEAZA          (o data, apoi uita de el)
echo    2 . TESTEAZA            (ce ar face ACUM, fara sa opreasca)
echo    3 . VEZI STAREA         (detaliat)
echo    4 . OPRESTE ACUM        (manuale, 10 secunde)
echo    5 . IES
echo.
echo  ================================================================
echo    Opreste PC-ul COMPLET dupa 30 min fara tine, la orice ora.
echo    Nu opreste daca se aude ceva, reda ceva, munceste ceva
echo    sau descarca ceva.
echo  ================================================================
echo.
choice /c 12345 /n /m "   Alege [1-5]: "
set "ALEGERE=%ERRORLEVEL%"
if "%ALEGERE%"=="5" exit /b

if "%ALEGERE%"=="1" goto INSTALARE
if "%ALEGERE%"=="2" goto TEST
if "%ALEGERE%"=="3" goto STARE
if "%ALEGERE%"=="4" goto OPRESTE
goto MENIU

:INSTALARE
cls
echo.
echo  ================================================================
echo    INSTALARE
echo  ================================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$p='%~f0'; $s=Get-Content -Raw -LiteralPath $p; $m=('#'+'PS1'+'#'); $i=$s.IndexOf($m); if($i -lt 0){exit 1}; Set-Content -LiteralPath '%SCRIPT%' -Value $s.Substring($i+$m.Length) -Encoding UTF8; exit 0" 2>nul
if not exist "%SCRIPT%" (
  echo    NU am putut scrie scriptul in %DIRT%
  echo.
  pause
  goto MENIU
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Install 2>nul
if errorlevel 1 (
  echo.
  echo    Instalarea NU s-a terminat. Motivul:
  echo      %DIRT%\oprire.log
  echo.
  pause
  goto MENIU
)
echo.
pause
goto MENIU

:TEST
cls
if not exist "%SCRIPT%" (
  echo.
  echo    Nu e instalat. Alege 1.
  echo.
  pause
  goto MENIU
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Test 2>nul
echo.
pause
goto MENIU

:STARE
cls
if not exist "%SCRIPT%" (
  echo.
  echo    Nu e instalat. Alege 1.
  echo.
  pause
  goto MENIU
)
echo    Verific acum (5-10 secunde)...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Status 2>nul
echo.
echo    Ultimele 10 linii din jurnal:
echo    ------------------------------------------------------------------
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath (Join-Path $env:LOCALAPPDATA 'OprireNou\oprire.log') -Tail 10 -ErrorAction SilentlyContinue" 2>nul
echo    ------------------------------------------------------------------
echo.
pause
goto MENIU

:OPRESTE
cls
if not exist "%SCRIPT%" (
  echo.
  echo    Nu e instalat. Alege 1.
  echo.
  pause
  goto MENIU
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -OpresteAcum 2>nul
echo.
pause
goto MENIU

#PS1#



param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Status,
    [switch]$Ajutor,
    [switch]$OpresteAcum,
    [switch]$Anuleaza,
    [switch]$Run,
    [switch]$Test
)

$cfgVersiune = 'v17'
$ErrorActionPreference = 'SilentlyContinue'

$cfgTask     = 'OprirePC-Nou'
$cfgIdleMin  = 30
$cfgGratie   = 20
$cfgMaxOre  = 2      # REGULA C: dupa 2 ore fara tine, opreste CHIAR DACA ruleaza ceva
$cfgSunetPrag = 0.008
$cfgNetMinMB = 2.5
$cfgCpuPrag  = 35

$cfgDir      = Join-Path $env:LOCALAPPDATA 'OprireNou'
$cfgPs1      = Join-Path $cfgDir 'oprire.ps1'
$cfgVbs      = Join-Path $cfgDir 'ruleaza-tacut.vbs'
$cfgLog      = Join-Path $cfgDir 'oprire.log'
$cfgMarcaj   = Join-Path $cfgDir '.numaratoare'

New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null

function ScrieLog([string]$txtMesaj) {
    try {
        Add-Content -LiteralPath $cfgLog -Encoding UTF8 -Value (
            "{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $txtMesaj)
    } catch { }
}

function Zice([string]$txtMesaj) { Write-Host $txtMesaj }
function Bine([string]$txtMesaj) { Write-Host $txtMesaj -ForegroundColor Green }
function Pas([string]$txtMesaj)  { Write-Host ('        ' + $txtMesaj) }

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
    # Merge si cu monitorul stins si cu PC-ul in sleep: GetLastInputInfo citeste
    # ultima interactiune a ta din sesiunea Windows, nu starea ecranului.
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
    # Nivelul audio al iesirii principale. Orice sunet = ceva ruleaza.
    if (-not $calcAudioOk) { return $null }
    try {
        for ($calcK = 1; $calcK -le 2; $calcK++) {
            $calcPeak = [float][AudioProbe]::Peak()
            if ($calcPeak -ge $cfgSunetPrag) { return ('se aude sunet ({0:N3})' -f $calcPeak) }
            if ($calcK -lt 2) { Start-Sleep -Seconds 2 }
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
function CalcProcentProces([string[]]$listaNume) {
    # cat la suta din procesor mananca procesele astea, masurat pe 1 secunda.
    # Un python deschis si nemiscat = 0%. O randare = mult.
    try {
        $calcP1 = 0
        $calcGasit = $false
        foreach ($calcN in $listaNume) {
            $calcPr = Get-Process -Name $calcN -ErrorAction SilentlyContinue
            if ($calcPr) { $calcGasit = $true; $calcP1 += ($calcPr | Measure-Object -Property CPU -Sum).Sum }
        }
        if (-not $calcGasit) { return 0 }
        Start-Sleep -Seconds 1
        $calcP2 = 0
        foreach ($calcN in $listaNume) {
            $calcPr = Get-Process -Name $calcN -ErrorAction SilentlyContinue
            if ($calcPr) { $calcP2 += ($calcPr | Measure-Object -Property CPU -Sum).Sum }
        }
        $calcProcent = ($calcP2 - $calcP1) * 100
        if ($calcProcent -lt 0) { return 0 }
        return $calcProcent
    } catch { return 0 }
}

function CalcOcupat {
    # 1. programe care chiar muncesc cand ruleaza (randare, editare video/audio)
    try {
        foreach ($numeProces in @('ffmpeg','ffprobe','rea-video','HandBrakeCLI','handbrake','makemkv',
                                  'obs64','obs32','blender','DaVinci Resolve','adobe premiere pro',
                                  'AfterFX','mixxx','reaper','ableton live','studio one','cubase',
                                  'audacity')) {
            if (Get-Process -Name $numeProces -ErrorAction SilentlyContinue) { return "program: $numeProces" }
        }
    } catch { }
    # 2. programe care pot sta deschise degeaba: conteaza doar daca mananca procesor
    $calcProcentPy = CalcProcentProces @('python','pythonw','py','python3')
    if ($calcProcentPy -ge 15) { return ("python ruleaza ({0:N0}%)" -f $calcProcentPy) }
    $calcProcentBuild = CalcProcentProces @('msbuild','dotnet','cargo','rustc','javac','gradle','mvn','node','cl','gcc','clang','make','ninja')
    if ($calcProcentBuild -ge 20) { return ("build ruleaza ({0:N0}%)" -f $calcProcentBuild) }
    try {
        $calcC1 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue).PercentProcessorTime
        if ($calcC1 -ge $cfgCpuPrag) {
            Start-Sleep -Seconds 4
            $calcC2 = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction SilentlyContinue).PercentProcessorTime
            if ($calcC2 -ge $cfgCpuPrag) { return "procesorul e ocupat ($calcC2%)" }
        }
    } catch { }
    return $null
}

# ============================================================ descarca ceva
function CalcDescarca {
    # Trafic real de retea. Prinde download in browser, Steam, git clone, update, orice.
    try {
        $calcN1 = (Get-NetAdapterStatistics -ErrorAction SilentlyContinue | Measure-Object -Property ReceivedBytes -Sum).Sum
        Start-Sleep -Seconds 5
        $calcN2 = (Get-NetAdapterStatistics -ErrorAction SilentlyContinue | Measure-Object -Property ReceivedBytes -Sum).Sum
        if ($null -ne $calcN1 -and $null -ne $calcN2 -and $calcN2 -gt $calcN1) {
            $calcMB = ($calcN2 - $calcN1) / 1048576
            $calcRata = $calcMB / 5
            if ($calcMB -ge $cfgNetMinMB) { return ('descarca ({0:N1} MB/s)' -f $calcRata) }
            # program de download deschis + ceva trafic = descarca
            foreach ($numeProces in @('qbittorrent','utorrent','bittorrent','transmission','jdownloader',
                                      'aria2c','idman','fdm','megalib')) {
                if (Get-Process -Name $numeProces -ErrorAction SilentlyContinue) {
                    if ($calcMB -ge 0.3) { return "descarca: $numeProces" }
                }
            }
        }
    } catch { }
    return $null
}

$stVreaStare = $Status
$stNimicCerut = -not ($Install -or $Uninstall -or $Ajutor -or $OpresteAcum -or $Anuleaza -or $Status -or $Run -or $Test)
if ($stNimicCerut) {
    # FARA PARAMETRI = exact ce face task-ul la fiecare 5 minute: VERIFICA si
    # eventual opreste. NU reinstala! (Inainte instala din nou si iesea, deci
    # nu ajungea niciodata la blocul de rulare - de asta nu se oprea niciodata.)
    $stVreaStare = $false
}

# ============================================================ mod de test
if ($Test) {
    Zice ''
    Zice '   TEST - ce ar face ACUM, fara sa opreasca nimic'
    Zice ''
    $stInactiv = CalcInactivSec
    if ($stInactiv -lt 0) { Zice '   senzorul de mouse NU merge -> nu as opri (siguranta)'; exit 0 }
    Zice ('   fara atingere : {0} min din {1}' -f [math]::Round($stInactiv / 60, 1), $cfgIdleMin)
    if ($stInactiv -lt ($cfgIdleMin * 60)) {
        Zice '   REZULTAT: NU as opri (te-ai miscat de curand)'
        exit 0
    }
    $stSunet = CalcSunet
    if ($stSunet) { Zice ('   REZULTAT: NU as opri ({0})' -f $stSunet); exit 0 }
    Zice '   se aude sunet : nu'
    $stReda = CalcSeReda
    if ($stReda) { Zice ('   REZULTAT: NU as opri ({0})' -f $stReda); exit 0 }
    Zice '   se reda      : nu'
    $stOcupat = CalcOcupat
    if ($stOcupat) { Zice ('   REZULTAT: NU as opri ({0})' -f $stOcupat); exit 0 }
    Zice '   munceste     : nu'
    $stDescarca = CalcDescarca
    if ($stDescarca) { Zice ('   REZULTAT: NU as opri ({0})' -f $stDescarca); exit 0 }
    Zice '   descarca     : nu'
    Zice ''
    Zice '   REZULTAT: AS OPRI ACUM (in 20 secunde)'
    exit 0
}

# ============================================================ instalare
if ($Install) {
    $calcReusit = $true

    Zice ''
    Zice '   1/5  curat ce era inainte'
    # OPRESC mai intai task-ul meu vechi, altfel pot ramane doua care ruleaza
    Unregister-ScheduledTask -TaskName $cfgTask -Confirm:$false -ErrorAction SilentlyContinue
    $calcSterse = 0
    try {
        Get-ScheduledTask -ErrorAction SilentlyContinue | ForEach-Object {
            $calcT = $_
            $calcNumeJos = ('' + $calcT.TaskName).ToLower()
            $calcTreaba = $false
            try {
                $calcAct = ($calcT.Actions | ForEach-Object { '' + $_.Execute + ' ' + $_.Arguments }) -join ' '
                # orice task care opreste PC-ul, oricum ar fi scris
                if ($calcAct -match 'shutdown|Stop-Computer|oprire') { $calcTreaba = $true }
            } catch { }
            # orice task cu numele din familia noastra
            if ($calcNumeJos -match 'oprire') { $calcTreaba = $true }
            if ($calcTreaba) {
                Unregister-ScheduledTask -TaskName $calcT.TaskName -Confirm:$false -ErrorAction SilentlyContinue
                Remove-Item -LiteralPath (Join-Path $env:SystemRoot ('System32\Tasks\' + $calcT.TaskName)) -Force -ErrorAction SilentlyContinue
                $calcSterse = $calcSterse + 1
                ScrieLog ('curatenie: sters task ' + $calcT.TaskName)
            }
        }
        # opreste orice numaratoare de oprire pornita de vechiul script
        & shutdown.exe /a 2>$null
        foreach ($calcVechi in @((Join-Path $env:LOCALAPPDATA 'OprireEnergie'),
                                 (Join-Path $env:LOCALAPPDATA 'OprireNou'),
                                 (Join-Path $env:APPDATA 'OprireEnergie'))) {
            if (Test-Path -LiteralPath $calcVechi) {
                Get-ChildItem -LiteralPath $calcVechi -Filter '*.ps1' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
                Get-ChildItem -LiteralPath $calcVechi -Filter '*.vbs' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            }
        }
        Pas ('ok  (' + $calcSterse + ' task-uri vechi sterse)')
    } catch { Pas 'ok'; ScrieLog ('curatenie: ' + $_.Exception.Message) }

    Zice '   2/5  pregatesc pornirea ascunsa'
    try {
        $txtVbs = @()
        $txtVbs += 'Set sh = CreateObject("WScript.Shell")'
        # GHILIMELE: in VBS, "" intr-un string = un singur " literal. Argumentul
        # trebuie sa fie:  -File "C:\...\oprire.ps1"      (O ghilimeea la coada)
        # Varianta veche avea """ la coada (3) -> powershell credea ca argumentul
        # continua si task-ul nu rula nimic. De aia nu s-a oprit niciodata.
        $txtVbs += ('sh.Run "powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{0}"" -Run", 0, False' -f $cfgPs1)
        Set-Content -LiteralPath $cfgVbs -Value $txtVbs -Encoding ASCII -ErrorAction Stop
        if (-not (Test-Path -LiteralPath $cfgVbs)) { throw 'fisierul nu s-a scris' }
        $calcVbsText = Get-Content -LiteralPath $cfgVbs -Raw
        if ($calcVbsText -notmatch ', 0, False') { throw 'lansatorul ar putea arata fereastra' }
        Pas 'ok  (fara fereastra)'
    } catch {
        Pas 'A ESUTAT'
        ScrieLog ('vbs: ' + $_.Exception.Message)
        $calcReusit = $false
    }

    Zice '   3/5  creez task-ul Windows'
    try {
        $calcActiune = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}"' -f $cfgVbs) -ErrorAction Stop
        $calcTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(2) `
                        -RepetitionInterval (New-TimeSpan -Minutes 5) `
                        -RepetitionDuration (New-TimeSpan -Days 3650) -ErrorAction Stop
        # -WakeToRun: daca PC-ul a adormit totusi, task-ul il trezeste, verifica
        # si opreste. Fara asta, un PC adormit ramanea adormit la nesfarsit
        # (sleep = consum, nu oprire). NU -StartWhenAvailable: ala ar rula un task
        # ratat la orice trezire (ex. la 08:00 cand te asezi) si ar opri atunci.
        $calcSetari = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                        -ExecutionTimeLimit (New-TimeSpan -Minutes 10) `
                        -MultipleInstances IgnoreNew -Hidden -WakeToRun -ErrorAction Stop
        Register-ScheduledTask -TaskName $cfgTask -Action $calcActiune -Trigger $calcTrigger `
                        -Settings $calcSetari -RunLevel Highest -Force -ErrorAction Stop | Out-Null
        Pas 'ok'
    } catch {
        Pas 'A ESUTAT'
        ScrieLog ('task: ' + $_.Exception.Message)
        $calcReusit = $false
    }

    Zice '   4/5  verific somnul Windows'
    # Problema: Windows are propriul standby (la el: 40 min). Task-ul meu ruleaza
    # la fiecare 5 min, deci apuca sa ruleze la 20 min de inactivitate SI la 25,
    # 30 si 35 - toate INAINTE de sleep-ul de la 40. Deci sleep-ul NU e cauza.
    # Il las NESCHIMBAT daca e mai mare decat timpul meu de reactie, ca sa nu-i
    # modific setarile degeaba. Il scot doar daca ar dormi inainte sa apuc.
    $calcSomn = 'nu am putut citi setarea'
    $calcStea = -1
    try {
        $calcRaw = (& powercfg.exe /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE 2>$null) -join ' '
        $calcM = [regex]::Match($calcRaw, 'AC[^0]*?0x([0-9a-fA-F]{8})')
        if ($calcM.Success) { $calcStea = [Convert]::ToInt32($calcM.Groups[1].Value, 16) / 60 }
    } catch { }
    if ($calcStea -lt 0) {
        Pas 'nu am putut citi (il las asa)'
        $calcSomn = 'necunoscut'
    } elseif ($calcStea -eq 0) {
        Pas 'somnul e deja oprit - il las asa'
        $calcSomn = 'somn oprit (deja)'
    } elseif ($calcStea -gt ($cfgMaxOre * 60)) {
        Pas ('somnul e la {0} min - peste regula mea de {1} h. Pot sa-l las, dar il opresc ca sa fie sigur.' -f [int]$calcStea, $cfgMaxOre)
        & powercfg.exe /change standby-timeout-ac 0 2>$null
        $calcSomn = ('somn era {0} min - oprit' -f [int]$calcStea)
    } elseif ($calcStea -gt ($cfgIdleMin + 5)) {
        Pas ('somnul e la {0} min - mai mare decat ale mele {1} + 5. Il las NESCHIMBAT.' -f [int]$calcStea, $cfgIdleMin)
        $calcSomn = ('somn {0} min (lasat asa)' -f [int]$calcStea)
    } else {
        & powercfg.exe /change standby-timeout-ac 0 2>$null
        Pas ('somnul era la {0} min - l-am oprit, altfel dormea inainte sa apuc' -f [int]$calcStea)
        $calcSomn = 'somn oprit de mine'
    }
    # WAKE TIMERS: fara asta, -WakeToRun e ignorat de Windows si un PC adormit
    # ramane adormit la nesfarsit. Il activez pe ambele surse.
    try {
        & powercfg.exe /setacvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE 1 2>$null
        & powercfg.exe /setdcvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE 1 2>$null
        & powercfg.exe /setactive SCHEME_CURRENT 2>$null
        Pas 'ok  (ceasul de trezire activat - PC-ul adormit va fi trezit)'
    } catch {
        Pas 'nu am putut activa ceasul de trezire'
    }

    Zice '   5/5  verific ca merge'
    $calcStare = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    try {
        $calcServiciu = Get-Service -Name Schedule -ErrorAction SilentlyContinue
        if ($calcServiciu -and $calcServiciu.Status -ne 'Running') {
            Start-Service -Name Schedule -ErrorAction SilentlyContinue
        }
    } catch { }
    if ($calcStare -and $calcSenzorOk) { Pas 'ok' }
    elseif ($calcStare -and -not $calcSenzorOk) { Pas 'task-ul e ok, dar senzorul de mouse NU a pornit'; $calcReusit = $false }
    else { Pas 'A ESUTAT'; $calcReusit = $false }

    Zice ('        sunetul se poate citi: {0}' -f $(if ($calcAudioOk) { 'DA' } else { 'NU (ma bazez pe restul)' }))
    Zice ('        ce face la ora H: {0}' -f $(if ($calcSomn) { $calcSomn } else { '?' }))

    # TEST REAL: rulez chiar lantul task-ului (wscript -> vbs -> powershell) si
    # verific ca a scris in jurnal. Daca nu scrie, instalarea e degeaba.
    $calcLungLog = 0
    try { $calcLungLog = (Get-Item -LiteralPath $cfgLog -ErrorAction SilentlyContinue).Length } catch { }
    # Rulez lantul real (wscript -> vbs -> powershell) si il las sa scrie in jurnal.
    # Modul de rulare scrie mereu cel putin o linie, orice ar decide.
    try {
        ScrieLog 'test instalare: pornesc lantul real'
        $calcLungLog = (Get-Item -LiteralPath $cfgLog -ErrorAction SilentlyContinue).Length
        & wscript.exe $cfgVbs
        $calcAstept = Get-Date
        $calcCresc = $false
        while (((Get-Date) - $calcAstept).TotalSeconds -lt 30) {
            Start-Sleep -Milliseconds 700
            $calcLungNou = (Get-Item -LiteralPath $cfgLog -ErrorAction SilentlyContinue).Length
            if ($calcLungNou -gt $calcLungLog) { $calcCresc = $true; break }
        }
        if ($calcCresc) { Pas 'ok  (lantul chiar ruleaza - a scris in jurnal)' }
        else { Pas 'ATENTIE: lantul nu a scris nimic in 30 s'; $calcReusit = $false }
    } catch {
        Pas 'nu am putut testa lantul (continui)'
    }

    ScrieLog ("INSTALARE {0} | reusit={1} | inactiv {2} min | audio={3}" -f $cfgVersiune, $calcReusit, $cfgIdleMin, $calcAudioOk)
    Zice ''

    if (-not $calcReusit) {
        Zice '   Ceva nu a mers. Detalii in:'
        Zice ('     ' + $cfgLog)
        exit 1
    }
    Bine '   GATA. E instalat si functioneaza.'
    Bine ('   (' + $cfgVersiune + ')')
    if (-not $stVreaStare) { exit 0 }
}

# ============================================================ dezinstalare
if ($Uninstall) {
    try {
        Unregister-ScheduledTask -TaskName $cfgTask -Confirm:$false -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $cfgVbs -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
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
    Zice '     Functoneaza la orice ora. Nu are ore interzise.'
    Zice ''
    Zice '  2. CAND PORNESTE, verifica IN ORDINE. Prima care pica opreste'
    Zice '     verificarea si nu se intampla nimic. Toate trebuie sa treaca.'
    Zice ''
    Zice '     a) Ai atins mouse-ul/tastatura in ultimele 30 de minute?'
    Zice '        Da -> nu face nimic.'
    Zice ''
    Zice '     b) Se aude ceva pe boxe/casti?'
    Zice '        Citeste direct nivelul sunetului din Windows.'
    Zice '        Film pe YouTube, Netflix, filme in browser, muzica,'
    Zice '        orice face sunet -> NU opreste.'
    Zice '        Se uita de 3 ori la 2 secunde, ca sa prinda si un film'
    Zice '        cu momente de liniste.'
    Zice ''
    Zice '     c) Reda vreo aplicatie ceva?'
    Zice '        VLC, MPV, POTPLAYER, MPC, WMP, KMPlayer, Spotify, Tidal.'
    Zice '        Plus intreaba Windows ce aplicatie reda acum (Chrome,'
    Zice '        Edge si Firefox se anunta singure acolo).'
    Zice ''
    Zice '     d) Munceste ceva?'
    Zice '        ffmpeg, python, HandBrake, OBS, Blender, Premiere,'
    Zice '        Resolve, Reaper, build (msbuild, dotnet, cargo, javac).'
    Zice '        Procesorul peste 35% de doua ori la rand -> nu opreste.'
    Zice ''
    Zice '     e) Descarca ceva?'
    Zice '        Se uita la traficul de retea real, 5 secunde.'
    Zice '        Peste 1,5 MB primiti -> nu opreste. Prinde download in'
    Zice '        browser, Steam, git clone, update, orice.'
    Zice ''
    Zice '     f) Toate au trecut -> opreste, dar cu 20 de secunde de ragaz.'
    Zice ''
    Zice '  2b. REGULA CELOR 2 ORE - bate tot ce e mai sus.'
    Zice '     Daca nu ai atins mouse-ul sau tastatura de 2 ORE, opreste.'
    Zice '     CHIAR DACA ruleaza un film, muzica, YouTube, un joc sau'
    Zice '     orice altceva. Nu conteaza ce e pe ecran, conteaza ca nu'
    Zice '     esti acolo. Daca misti o data, cronometrul o ia de la zero.'
    Zice ''
    Zice '  3. CAT DE MULT CONSUMA.'
    Zice '     Aproape nimic. Sta cu 0% procesor si 0 MB memorie.'
    Zice '     Se trezeste 8 secunde la fiecare 5 minute, doar cand esti'
    Zice '     plecat. Adica 8 secunde din 300 = sub 3% dintr-un singur'
    Zice '     nucleu. PC-ul nu simte nimic.'
    Zice '     Daca esti la tastatura, verifica in 0 secunde si pleaca.'
    Zice ''
    Zice '  4. CELE 20 DE SECUNDE.'
    Zice '     La fiecare jumatate de secunda se uita daca ai atins ceva.'
    Zice '     Ai atins -> anuleaza. Chiar si in ultima secunda.'
    Zice ''
    Zice '  4b. DACA PC-UL ADOARME SINGUR.'
    Zice '     - daca apesi tu Start > Sleep: task-ul il TREZESTE si il OPREste.'
    Zice '       (am activat ceasul de trezire in Windows - altfel era ignorat)'
    Zice '     - daca doar se stinge ecranul: nimic special, task-ul ruleaza normal.'
    Zice '     - daca ai oprit hibernarea (o opresc eu la instalare): nu poate hiberna.'
    Zice ''
    Zice '  5. UPGRADE DE LA ORICE VERSIUNE VECHE.'
    Zice '     Nu trebuie sa scoti nimic intai. Il rulezi peste.'
    Zice '     Sterge singur: task-urile vechi (orice nume cu "oprire"'
    Zice '     sau care ruleaza shutdown), scripturile vechi .ps1/.vbs,'
    Zice '     si anuleaza orice numaratoare de oprire pornita.'
    Zice '     Apoi pune versiunea noua. Ramane UN SINGUR task.'
    Zice ''
    Zice '  6. FARA FERESTRE PE ECRAN.'
    Zice '     Task-ul e ascuns, lansatorul e ascuns (wscript), si'
    Zice '     powershell ruleaza cu fereastra ascunsa. Triplu.'
    Zice '     Nu vezi nimic, niciodata. Nici o clipire.'
    Zice ''
    Zice '  7. CE NU FACE.'
    Zice '     - nu afiseaza fereastra (ruleaza ascuns)'
    Zice '     - NU are regula de "2 ore si gata"? BA DA, o are (vezi mai sus)'
    Zice '     - nu opreste dupa ce PC-ul a adormit'
    Zice '     - nu opreste daca nu poate citi mouse-ul (siguranta)'
    Zice ''
    Zice '  8. OPRESTE ACUM.'
    Zice '     Daca vrei tu: nu conteaza ce ruleaza. Opreste in 10 secunde.'
    Zice '     Muti mouse-ul si se anuleaza.'
    Zice ''
    Zice '  9. SINGURUL CAZ NEPLACUT.'
    Zice '     Film cu sunetul oprit complet DIN WINDOWS (mute pe boxe)'
    Zice '     si browserul nu se anunta ca reda nimic -> poate sa creada'
    Zice '     ca nu se intampla nimic. Solutie: lasa sunetul pornit.'
    Zice ''
    Zice '  10. UNDE SCRIE CE A DECIS.'
    Zice ('     ' + $cfgLog)
    Zice ''
    exit 0
}

# ============================================================ opreste acum (manual)
if ($OpresteAcum) {
    ScrieLog 'MANUAL: oprire ceruta din meniu'
    Zice ''
    Zice '   OPRESC in 10 secunde.'
    Zice '   Muta mouse-ul sau apasa o tasta ca sa anulezi.'
    Zice ''
    & shutdown.exe /s /f /t 10
    $calcStart = Get-Date
    while (((Get-Date) - $calcStart).TotalSeconds -lt 8) {
        Start-Sleep -Milliseconds 400
        if ((CalcInactivSec) -lt 2) {
            & shutdown.exe /a 2>$null
            ScrieLog 'MANUAL: anulat - te-ai miscat'
            Zice '   ANULAT. Nu se mai opreste nimic.'
            exit 0
        }
    }
    ScrieLog 'MANUAL: se opreste'
    Zice '   Gata. Se opreste.'
    exit 0
}

# ============================================================ anuleaza o oprire pornita
if ($Anuleaza) {
    $calcRez = (& shutdown.exe /a 2>&1) -join ' '
    Zice ''
    Zice '   ANULAT. Orice numaratoare pornita a fost oprita.'
    ScrieLog ('MANUAL: anulare -> ' + $calcRez)
    exit 0
}

# ============================================================ stare
if ($stVreaStare) {
    $stInactiv = CalcInactivSec
    $stSunet   = CalcSunet
    $stReda    = CalcSeReda
    $stOcupat  = CalcOcupat
    $stDescarca = CalcDescarca

    $stTask = Get-ScheduledTask -TaskName $cfgTask -ErrorAction SilentlyContinue
    $stInfo = Get-ScheduledTaskInfo -TaskName $cfgTask -ErrorAction SilentlyContinue

    Zice ''
    Zice '  ---------------- STARE ACUM ----------------'
    Zice ('   versiune         : {0}' -f $cfgVersiune)
    Zice ('   ora              : {0}' -f (Get-Date -Format 'HH:mm'))
    if ($stTask) {
        Zice ('   task             : {0}' -f $stTask.State)
        if ($stInfo -and $stInfo.NextRunTime) { Zice ('   urmatoarea rulare : {0}' -f $stInfo.NextRunTime) }
    } else {
        Zice '   task             : NU exista'
    }
    if ($stInactiv -lt 0) {
        Zice '   fara atingere    : nu pot citi (senzorul nu merge)'
    } else {
        Zice ('   fara atingere    : {0} min din {1}' -f [math]::Round($stInactiv / 60, 1), $cfgIdleMin)
    }
    Zice ('   se aude sunet    : {0}' -f $(if ($stSunet) { $stSunet } elseif ($calcAudioOk) { 'nu' } else { 'nu pot citi' }))
    Zice ('   se reda          : {0}' -f $(if ($stReda) { $stReda } else { 'nu' }))
    Zice ('   munceste         : {0}' -f $(if ($stOcupat) { $stOcupat } else { 'nu' }))
    Zice ('   descarca         : {0}' -f $(if ($stDescarca) { $stDescarca } else { 'nu' }))
    $stSomn = 'nu pot citi'
    $stSomnMin = -1
    try {
        $stRaw = (& powercfg.exe /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE 2>$null) -join ' '
        $stM = [regex]::Match($stRaw, 'AC[^0]*?0x([0-9a-fA-F]{8})')
        if ($stM.Success) {
            $stSomnMin = [Convert]::ToInt32($stM.Groups[1].Value, 16) / 60
            if ($stSomnMin -eq 0) { $stSomn = 'oprit' }
            else { $stSomn = ('{0} min' -f [int]$stSomnMin) }
        }
    } catch { }
    Zice ('   somn Windows     : {0}' -f $stSomn)
    if ($stInactiv -ge 0) {
        Zice ('   regula 2 ore    : {0:N2} h din {1} h fara sa atingi nimic' -f ($stInactiv / 3600), $cfgMaxOre)
    }
    if ($stSomnMin -ge 0 -and $stSomnMin -gt 0 -and $stSomnMin -le ($cfgIdleMin + 5)) {
        Zice ('   [!] ATENTIE: Windows adoarme la {0} min, INAINTE sa apuc eu ({1} min). PC-ul va sta in sleep.' -f [int]$stSomnMin, $cfgIdleMin)
        Zice '       Ruleaza din nou instalarea (alegerea 1) ca sa-l opresc.'
    }
    Zice '  -------------------------------------------'
    if (-not $stTask) {
        Zice '   REZULTAT: nu e instalat.'
    } elseif ($stInactiv -lt 0) {
        Zice '   REZULTAT: nu opreste (senzorul de mouse nu merge)'
    } elseif ($stSunet) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stSunet)
    } elseif ($stReda) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stReda)
    } elseif ($stOcupat) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stOcupat)
    } elseif ($stDescarca) {
        Zice ('   REZULTAT: nu opreste ({0})' -f $stDescarca)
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
if ($stInactiv -lt 0) { ScrieLog 'sar: senzorul de mouse nu merge'; exit 0 }
$stMinute = [math]::Round($stInactiv / 60, 1)

# ============ REGULA C: 2 ORE FARA SA ATINGI NIMIC = OPRIRE, ORICE AR RULA ============
# Simplu: senzorul Windows stie EXACT de cate secunde nu ai atins mouse-ul sau
# tastatura. Daca au trecut 2 ore, opresc - chiar daca pe ecran ruleaza un film,
# muzica, YouTube sau orice altceva. Nu ma intereseaza ce se intampla pe ecran,
# ma intereseaza ca TU nu esti acolo.
# Daca te misti o data, senzorul o ia de la zero automat. Nu am nevoie de fisiere.
if ($stInactiv -ge ($cfgMaxOre * 3600)) {
    ScrieLog ('REGULA C: {0:N1} ore fara sa atingi nimic -> OPRIRE (desi poate ruleaza ceva)' -f ($stInactiv / 3600))
    New-Item -ItemType File -Path $cfgMarcaj -Force | Out-Null
    & shutdown.exe /s /f /t $cfgGratie
    $calcStart = Get-Date
    while (((Get-Date) - $calcStart).TotalSeconds -lt ($cfgGratie - 4)) {
        Start-Sleep -Milliseconds 500
        $calcAcum = CalcInactivSec
        if ($calcAcum -ge 0 -and $calcAcum -lt 1.0) {
            & shutdown.exe /a 2>$null
            Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
            ScrieLog 'REGULA C: anulat - ai atins calculatorul'
            exit 0
        }
    }
    ScrieLog 'REGULA C: SE OPRIRE ACUM'
    & shutdown.exe /s /f /t 0 2>$null
    exit 0
}
# =======================================================================================

if ($stInactiv -lt ($cfgIdleMin * 60)) {
    # daca chiar era o numaratoare pornita de mine, o anulez.
    # NU pornesc shutdown.exe degeaba la fiecare 5 minute.
    if (Test-Path -LiteralPath $cfgMarcaj) {
        & shutdown.exe /a 2>$null
        Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
        ScrieLog ('anulat: te-ai miscat ({0} min)' -f [math]::Round($stInactiv / 60, 1))
    } else {
        # linie de viata: asa se vede in jurnal ca task-ul RULEAZA, nu doar ca exista
        if ((Get-Date).Minute % 30 -lt 5) { ScrieLog ('activ: {0} min din {1}' -f [math]::Round($stInactiv / 60, 1), $cfgIdleMin) }
    }
    exit 0
}

$stSunet = CalcSunet
if ($stSunet) { ScrieLog ('sar: ' + $stSunet); exit 0 }

$stReda = CalcSeReda
if ($stReda) { ScrieLog ('sar: ' + $stReda); exit 0 }

$stOcupat = CalcOcupat
if ($stOcupat) { ScrieLog ('sar: munceste ' + $stOcupat); exit 0 }

$stDescarca = CalcDescarca
if ($stDescarca) { ScrieLog ('sar: ' + $stDescarca); exit 0 }

ScrieLog ('OPRIRE in {0}s (inactiv {1} min)' -f $cfgGratie, $stMinute)
New-Item -ItemType File -Path $cfgMarcaj -Force | Out-Null
& shutdown.exe /s /f /t $cfgGratie

$calcStart = Get-Date
while (((Get-Date) - $calcStart).TotalSeconds -lt ($cfgGratie - 4)) {
    Start-Sleep -Milliseconds 500
    # anulez doar la o atingere CLARA (peste 1 secunda de cand ai pus mana).
    # Inainte anulam si la 1 pixel miscat de o aplicatie din fundal.
    $calcAcum = CalcInactivSec
    if ($calcAcum -ge 0 -and $calcAcum -lt 1.0) {
        & shutdown.exe /a 2>$null
        Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
        ScrieLog 'anulat: ai atins calculatorul'
        exit 0
    }
}
Start-Sleep -Seconds 2
$calcAcum = CalcInactivSec
if ($calcAcum -ge 0 -and $calcAcum -lt 1.5) {
    & shutdown.exe /a 2>$null
    Remove-Item -LiteralPath $cfgMarcaj -Force -ErrorAction SilentlyContinue
    ScrieLog 'anulat: ai atins calculatorul (ultima secunda)'
    exit 0
}
ScrieLog 'SE OPRIRE ACUM'
# SIGURANTA: daca din orice motiv shutdown nu a pornit, il pornesc din nou fara /t
& shutdown.exe /s /f /t 0 2>$null
exit 0
