@echo off
setlocal EnableExtensions
title Monitor Algoritm YouTube
cd /d "%~dp0"

set "DIRT=%LOCALAPPDATA%\AlgoritmMonitor"
if not exist "%DIRT%" mkdir "%DIRT%" >nul 2>&1
set "SCRIPT=%DIRT%\monitor.ps1"

:MENIU
cls
echo.
echo  ================================================================
echo    MONITOR ALGORITM YOUTUBE
echo  ================================================================
echo.
if exist "%SCRIPT%" (
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f=Join-Path $env:LOCALAPPDATA 'AlgoritmMonitor\RAPORT.md'; if(Test-Path $f){ $n=(Select-String -LiteralPath $f -Pattern '^\- \[' -AllMatches).Count; Write-Host ('     STARE: INSTALAT - ' + $n + ' lucruri strinse') -ForegroundColor Green } else { Write-Host '     STARE: INSTALAT - nimic strins inca' -ForegroundColor Yellow }" 2>nul
) else (
echo      STARE: NU e instalat
)
echo.
echo    1 . INSTALEAZA         (o data, apoi uita de el)  [primul scan ~1 min]
echo    2 . VERIFICA ACUM      (scaneaza acum, arata ce e NOU)
echo    3 . VEZI STAREA        (ultimele 20 + jurnal)
echo    4 . DESCHIDE RAPORTUL  (tot, de la inceput)
echo    5 . DEZINSTALEAZA
echo    6 . IES
echo.
echo  ================================================================
echo    Strange TOT ce apare despre algoritmul YouTube:
echo    Reddit, GitHub, Hacker News, arXiv, Telegram, RSS oficial.
echo    Nu filtreaza nimic. Doar eticheteaza ce e suspect.
echo  ================================================================
echo.
choice /c 123456 /n /m "   Alege [1-6]: "
set "ALEGERE=%ERRORLEVEL%"
if "%ALEGERE%"=="6" exit /b
if "%ALEGERE%"=="1" goto INSTALARE
if "%ALEGERE%"=="2" goto SCAN
if "%ALEGERE%"=="3" goto STARE
if "%ALEGERE%"=="4" goto RAPORT
if "%ALEGERE%"=="5" goto STERGE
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
  echo      %DIRT%\monitor.log
  echo.
  pause
  goto MENIU
)
echo.
pause
goto MENIU

:SCAN
cls
if not exist "%SCRIPT%" (
  echo.
  echo    Nu e instalat. Alege 1.
  echo.
  pause
  goto MENIU
)
echo    Verific acum (10-30 secunde)...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Scan 2>nul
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
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Status 2>nul
echo.
pause
goto MENIU

:RAPORT
cls
if not exist "%DIRT%\RAPORT.md" (
  echo.
  echo    Nu exista raport inca. Alege 2 mai intai.
  echo.
  pause
  goto MENIU
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Deschide 2>nul
echo    L-am deschis in Notepad.
echo.
pause
goto MENIU

:STERGE
cls
echo.
echo    Sigur scot monitorul? (raportul ramane pe disc)
echo.
choice /c YN /n /m "   [Y/N]: "
if errorlevel 2 goto MENIU
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Uninstall 2>nul
echo.
pause
goto MENIU

#PS1#


param(
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Scan,
    [switch]$Notifica,
    [switch]$Status,
    [switch]$Deschide
)

$ErrorActionPreference = 'Stop'
$cfgVersiune = 'v1'
$cfgDir      = Join-Path $env:LOCALAPPDATA 'AlgoritmMonitor'
$cfgRaport   = Join-Path $cfgDir 'RAPORT.md'
$cfgLog      = Join-Path $cfgDir 'monitor.log'
$cfgStare    = Join-Path $cfgDir 'vazute.txt'
$cfgVbs      = Join-Path $cfgDir 'monitor.vbs'
$cfgPs1      = Join-Path $cfgDir 'monitor.ps1'
$cfgNumeTask = 'AlgoritmYouTube-Monitor'

New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null

function Scrie-Log {
    param([string]$txt)
    try {
        $linie = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $txt
        Add-Content -LiteralPath $cfgLog -Value $linie -Encoding UTF8
    } catch { }
}

# ---------------------------------------------------------------- SURSE
$cfgSurse = @(
    # --- REDDIT (JSON public, fara cheie)
    @{ N='r/NewTubers';          T='reddit'; U='https://www.reddit.com/r/NewTubers/new.json?limit=60' }
    @{ N='r/PartneredYoutube';   T='reddit'; U='https://www.reddit.com/r/PartneredYoutube/new.json?limit=60' }
    @{ N='r/youtubers';          T='reddit'; U='https://www.reddit.com/r/youtubers/new.json?limit=50' }
    @{ N='r/youtube';            T='reddit'; U='https://www.reddit.com/r/youtube/new.json?limit=50' }
    @{ N='r/YTuniversity';       T='reddit'; U='https://www.reddit.com/r/YTuniversity/new.json?limit=40' }
    @{ N='r/SmallYoutubers';     T='reddit'; U='https://www.reddit.com/r/SmallYoutubers/new.json?limit=40' }
    @{ N='r/VideoEditing';       T='reddit'; U='https://www.reddit.com/r/VideoEditing/new.json?limit=30' }
    @{ N='r/YoutubeAlgorithm';   T='reddit'; U='https://www.reddit.com/r/YoutubeAlgorithm/new.json?limit=25' }
    @{ N='r/NewTubers top';      T='reddit'; U='https://www.reddit.com/r/NewTubers/top.json?limit=30&t=week' }
    @{ N='r/PartneredYoutube top';T='reddit'; U='https://www.reddit.com/r/PartneredYoutube/top.json?limit=30&t=week' }

    # --- REDDIT cautare (prinde fire din orice subreddit)
    @{ N='cautare shadowban';    T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20shadowban&sort=new&limit=50&t=month' }
    @{ N='cautare algoritm';     T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20algorithm%20change&sort=new&limit=50&t=month' }
    @{ N='cautare impresii';     T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20impressions%20dropped&sort=new&limit=50&t=month' }
    @{ N='cautare scurgere';     T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20algorithm%20leak&sort=new&limit=50&t=year' }
    @{ N='cautare secret';       T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20algorithm%20secret&sort=new&limit=50&t=year' }
    @{ N='cautare test';         T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20algorithm%20test%20experiment&sort=new&limit=50&t=year' }
    @{ N='cautare innertube';    T='reddit'; U='https://www.reddit.com/search.json?q=youtube%20innertube%20api&sort=new&limit=40&t=year' }

    # --- GITHUB (API public, fara cheie)
    @{ N='GitHub youtube-algorithm';  T='github'; U='https://api.github.com/search/repositories?q=youtube+algorithm&sort=updated&order=desc&per_page=40' }
    @{ N='GitHub yt-reverse';         T='github'; U='https://api.github.com/search/repositories?q=youtube+reverse+engineering&sort=updated&order=desc&per_page=30' }
    @{ N='GitHub yt-recommender';     T='github'; U='https://api.github.com/search/repositories?q=youtube+recommendation+algorithm&sort=updated&order=desc&per_page=30' }
    @{ N='GitHub yt-scraper';         T='github'; U='https://api.github.com/search/repositories?q=youtube+recommendation+scraper&sort=updated&order=desc&per_page=30' }
    @{ N='GitHub innertube';          T='github'; U='https://api.github.com/search/repositories?q=innertube&sort=updated&order=desc&per_page=30' }
    @{ N='GitHub yt-signature';       T='github'; U='https://api.github.com/search/repositories?q=youtube+signature+decipher&sort=updated&order=desc&per_page=25' }

    # --- HACKER NEWS (API Algolia, fara cheie)
    @{ N='HN youtube algorithm';  T='hn'; U='https://hn.algolia.com/api/v1/search_by_date?query=youtube%20algorithm&tags=story&hitsPerPage=50' }
    @{ N='HN youtube recommend';  T='hn'; U='https://hn.algolia.com/api/v1/search_by_date?query=youtube%20recommendation&tags=story&hitsPerPage=50' }
    @{ N='HN youtube reverse';    T='hn'; U='https://hn.algolia.com/api/v1/search_by_date?query=youtube%20reverse%20engineering&tags=story&hitsPerPage=40' }
    @{ N='HN innertube';          T='hn'; U='https://hn.algolia.com/api/v1/search_by_date?query=innertube&tags=story&hitsPerPage=30' }
    @{ N='HN shadowban';          T='hn'; U='https://hn.algolia.com/api/v1/search_by_date?query=youtube%20shadowban&tags=story&hitsPerPage=30' }

    # --- ARXIV (API public)
    @{ N='arXiv youtube recsys';  T='arxiv'; U='http://export.arxiv.org/api/query?search_query=all:%22youtube%22+AND+all:%22recommendation%22&sortBy=submittedDate&sortOrder=descending&max_results=40' }
    @{ N='arXiv yt algorithm';    T='arxiv'; U='http://export.arxiv.org/api/query?search_query=all:%22youtube%22+AND+all:%22algorithm%22&sortBy=submittedDate&sortOrder=descending&max_results=40' }
    @{ N='arXiv recommender bias';T='arxiv'; U='http://export.arxiv.org/api/query?search_query=all:%22recommender%22+AND+all:%22audit%22&sortBy=submittedDate&sortOrder=descending&max_results=30' }

    # --- ANUNTURI OFICIALE (RSS)
    @{ N='Blog YouTube';          T='rss'; U='https://blog.youtube/rss/' }
    @{ N='SearchEngineJournal';   T='rss'; U='https://www.searchenginejournal.com/feed/' }

    # --- TELEGRAM canale publice (se pot citi prin preview-ul t.me/s/)
    @{ N='TG algrowww';        T='tg'; U='https://t.me/s/algrowww_official' }
    @{ N='TG TubeCrack';       T='tg'; U='https://t.me/s/TubeCrack8' }
    @{ N='TG technicalisrar';  T='tg'; U='https://t.me/s/technicalisrar' }
    @{ N='TG YouTubegrowthtips'; T='tg'; U='https://t.me/s/YouTubegrowthtips' }
)

$cfgCheie = @(
    'algorithm','algoritm','shadowban','shadow ban','demonetiz','impressions','impresii',
    'reach','distribut','recommend','recomand','suggested','browsing','home feed','feed',
    'leak','scurgere','internal','whistleblower','patent','brevet','reverse engineer',
    'innertube','api','retention','watch time','ctr','satisfaction','satisfactie',
    'update','schimbare','change','a/b','experiment','suppress','throttl','limit',
    'gating','flag','strike','appeal','bug','glitch','outage','broken',
    'youtube','yt','shorts','studio','analytics','deleted',
    'terminated','banned','ban','suspended','restricted','age restrict','coppa'
)

# semnale de hype / reclama / posibil minciuna
$cfgSuspect = @(
    'secret','secrete','nobody tells','they dont want','hidden','truth','exposed',
    'guaranteed','100%','insane','shocking','you wont believe','must know','hack',
    'trick','loophole','explode','viral','overnight','instantly',
    'course','mentorship','dm me','link in bio','join my','free guide','ebook',
    'consult','agency','done for you','limited spots','only 5','last chance',
    'monetiz','cpm','rpm','earnings','revenue','sponsor','brand deal'
)

function Get-Eticheta {
    param([string]$titlu)
    $t = $titlu.ToLowerInvariant()
    $hits = @()
    foreach ($c in $cfgSuspect) { if ($t.Contains($c)) { $hits += $c } }
    if ($hits.Count -ge 1) { return 'poate fi reclama/minciuna: ' + ($hits -join ', ') }
    return ''
}

function Get-Scor {
    param([string]$titlu)
    $t = $titlu.ToLowerInvariant()
    $n = 0
    foreach ($c in $cfgCheie) { if ($t.Contains($c)) { $n++ } }
    return $n
}

function Curata-Text {
    param([string]$s)
    if ([string]::IsNullOrWhiteSpace($s)) { return '' }
    $s = $s -replace '<[^>]+>', ' '
    $s = $s -replace '&amp;', '&'
    $s = $s -replace '&#8217;', "'"
    $s = $s -replace '&quot;', '"'
    $s = $s -replace '\s+', ' '
    $s = $s.Replace('|', '/').Replace('[', '(').Replace(']', ')').Replace('*', '')
    $s = $s.Trim()
    if ($s.Length -gt 190) { $s = $s.Substring(0, 190) + '...' }
    return $s
}

$calcNou  = New-Object System.Collections.ArrayList
$calcVazut = New-Object 'System.Collections.Generic.HashSet[string]'

function Incarca-Vazute {
    $calcVazut.Clear()
    if (Test-Path -LiteralPath $cfgStare) {
        foreach ($l in [System.IO.File]::ReadAllLines($cfgStare)) {
            if ($l -and -not $l.StartsWith('#')) { [void]$calcVazut.Add($l.Trim()) }
        }
    }
}

function Salveaza-Vazute {
    param($lista)
    if ($lista.Count -eq 0) { return }
    $sb = New-Object System.Text.StringBuilder
    foreach ($x in $lista) { [void]$sb.AppendLine($x) }
    [System.IO.File]::AppendAllText($cfgStare, $sb.ToString(), [System.Text.Encoding]::UTF8)
}

function Adauga {
    param($sursa, $titlu, $url, $data, $extra)
    $titlu = Curata-Text $titlu
    if ([string]::IsNullOrWhiteSpace($titlu)) { return }
    if ([string]::IsNullOrWhiteSpace($url)) { return }
    if ($calcVazut.Contains($url)) { return }
    [void]$calcVazut.Add($url)
    $obj = [pscustomobject]@{
        Sursa    = $sursa
        Titlu    = $titlu
        Url      = $url
        Data     = $data
        Scor     = (Get-Scor $titlu)
        Eticheta = (Get-Eticheta $titlu)
        Extra    = $extra
    }
    [void]$calcNou.Add($obj)
}

function Ia-Reddit {
    param($sursa)
    $antet = @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) monitor-algoritm/1.0' }
    $r = $null
    foreach ($varianta in @($sursa.U, ($sursa.U -replace 'www\.reddit\.com', 'old.reddit.com'))) {
        try { $r = Invoke-RestMethod -Uri $varianta -Headers $antet -TimeoutSec 25; break } catch { }
    }
    try {
        if (-not $r) { throw 'fara raspuns' }
        $cati = 0
        foreach ($c in $r.data.children) {
            $d = $c.data
            if (-not $d) { continue }
            $data = [datetimeOffset]::FromUnixTimeSeconds([int64]$d.created_utc).ToString('yyyy-MM-dd')
            $extra = 'upvotes {0} / comentarii {1}' -f $d.score, $d.num_comments
            $u = 'https://www.reddit.com' + $d.permalink
            Adauga $sursa.N $d.title $u $data $extra
            $cati++
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $cati)
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
}

function Ia-GitHub {
    param($sursa)
    try {
        $r = Invoke-RestMethod -Uri $sursa.U -Headers @{ 'User-Agent' = 'monitor-algoritm'; 'Accept' = 'application/vnd.github+json' } -TimeoutSec 25
        foreach ($item in $r.items) {
            $data = ([datetime]$item.updated_at).ToString('yyyy-MM-dd')
            $extra = '{0} stele / {1} forks / {2}' -f $item.stargazers_count, $item.forks_count, $item.language
            $titlu = $item.full_name + ' - ' + $item.description
            Adauga $sursa.N $titlu $item.html_url $data $extra
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $r.items.Count)
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
}

function Ia-HN {
    param($sursa)
    try {
        $r = Invoke-RestMethod -Uri $sursa.U -TimeoutSec 25
        foreach ($h in $r.hits) {
            $data = ([datetime]$h.created_at).ToString('yyyy-MM-dd')
            $extra = '{0} puncte / {1} comentarii' -f $h.points, $h.num_comments
            $url = $h.url
            if (-not $url) { $url = 'https://news.ycombinator.com/item?id=' + $h.objectID }
            Adauga $sursa.N $h.title $url $data $extra
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $r.hits.Count)
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
}

function Ia-Arxiv {
    param($sursa)
    try {
        $resp = Invoke-WebRequest -Uri $sursa.U -TimeoutSec 40 -UseBasicParsing
        [xml]$doc = $resp.Content
        $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
        $ns.AddNamespace('a', 'http://www.w3.org/2005/Atom')
        $intrari = $doc.SelectNodes('//a:entry', $ns)
        foreach ($e in $intrari) {
            $titlu = $e.SelectSingleNode('a:title', $ns).InnerText
            $link  = $e.SelectSingleNode('a:id', $ns).InnerText
            $data  = ([datetime]$e.SelectSingleNode('a:published', $ns).InnerText).ToString('yyyy-MM-dd')
            $autori = @($e.SelectNodes('a:author/a:name', $ns) | ForEach-Object { $_.InnerText })
            $extra = 'autori: ' + ($autori -join ', ')
            Adauga $sursa.N $titlu $link $data $extra
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $intrari.Count)
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
    Start-Sleep -Seconds 3
}

function Ia-Telegram {
    param($sursa)
    try {
        $resp = Invoke-WebRequest -Uri $sursa.U -TimeoutSec 30 -UseBasicParsing
        $html = $resp.Content

        # semn clar ca e canal privat / inexistent
        if ($html -match 'tgme_page_context_link|"tgme_page_extra"') {
            Scrie-Log ('TGP  ' + $sursa.N + ' :: canal fara preview public (privat)')
            return
        }

        # fiecare mesaj are un div cu data-post="nume/123"
        $bucati = [regex]::Matches($html, 'data-post="([^"]+)"[\s\S]{0,4000}?<div class="tgme_widget_message_text[^"]*"[^>]*>([\s\S]{0,3000}?)</div>')
        if ($bucati.Count -eq 0) {
            Scrie-Log ('TGP  ' + $sursa.N + ' :: 0 postari (pagina goala sau alt format)')
            return
        }
        $cate = 0
        foreach ($m in $bucati) {
            $postId = $m.Groups[1].Value
            $text   = $m.Groups[2].Value
            $text   = [regex]::Replace($text, '<br\s*/?>', ' ')
            $text   = [regex]::Replace($text, '<[^>]+>', ' ')
            $text   = [System.Net.WebUtility]::HtmlDecode($text)
            $text   = Curata-Text $text
            if ([string]::IsNullOrWhiteSpace($text)) { continue }
            if ($text.Length -lt 25) { continue }
            $url  = 'https://t.me/' + $postId
            $data = (Get-Date).ToString('yyyy-MM-dd')
            Adauga $sursa.N $text $url $data 'postare Telegram'
            $cate++
            if ($cate -ge 25) { break }
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $cate + ' postari')
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
}

function Ia-Rss {
    param($sursa)
    try {
        $resp = Invoke-WebRequest -Uri $sursa.U -TimeoutSec 30 -UseBasicParsing
        [xml]$doc = $resp.Content
        $items = $doc.SelectNodes('//item')
        if (-not $items -or $items.Count -eq 0) { throw 'RSS gol sau alt format' }
        foreach ($it in $items) {
            $titlu = $it.SelectSingleNode('title').InnerText
            $link  = $it.SelectSingleNode('link').InnerText
            $pd    = $it.SelectSingleNode('pubDate')
            $data  = (Get-Date).ToString('yyyy-MM-dd')
            if ($pd) { try { $data = ([datetime]$pd.InnerText).ToString('yyyy-MM-dd') } catch { } }
            Adauga $sursa.N $titlu $link $data 'anunt oficial'
        }
        Scrie-Log ('OK   ' + $sursa.N + ' :: ' + $items.Count)
    } catch {
        Scrie-Log ('FAIL ' + $sursa.N + ' :: ' + $_.Exception.Message)
    }
}

# ---------------------------------------------------------------- RAPORT
function Scrie-Raport {
    param($noutati)

    if (-not (Test-Path -LiteralPath $cfgRaport)) {
        $cap = New-Object System.Text.StringBuilder
        [void]$cap.AppendLine('# MONITOR ALGORITM YOUTUBE')
        [void]$cap.AppendLine('')
        [void]$cap.AppendLine('Strange automat tot ce apare public despre cum functioneaza algoritmul YouTube.')
        [void]$cap.AppendLine('**Nu filtreaza nimic.** Orice titlu intra. Cuvintele cheie doar dau un punctaj, nu taie.')
        [void]$cap.AppendLine('')
        [void]$cap.AppendLine('- Creat: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm'))
        [void]$cap.AppendLine('- `scor N` = cate cuvinte cheie s-au potrivit. `scor 0` = probabil zgomot, dar ramane in lista.')
        [void]$cap.AppendLine('- `poate fi reclama/minciuna` = titlul contine semnale de hype sau vanzare. Ramane in lista, doar e marcat.')
        [void]$cap.AppendLine('- Sursa fiecarei linii e scrisa inaintea titlului.')
        [void]$cap.AppendLine('')
        [void]$cap.AppendLine('---')
        [void]$cap.AppendLine('')
        [void]$cap.AppendLine('## Ce a aparut nou')
        [System.IO.File]::WriteAllText($cfgRaport, $cap.ToString(), (New-Object System.Text.UTF8Encoding($true)))
    }

    if ($noutati.Count -eq 0) { return }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('### Scan ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') + ' - ' + $noutati.Count + ' lucruri noi')
    [void]$sb.AppendLine('')
    foreach ($g in ($noutati | Group-Object -Property Sursa | Sort-Object Name)) {
        [void]$sb.AppendLine('#### ' + $g.Name)
        [void]$sb.AppendLine('')
        $sortat = $g.Group | Sort-Object -Property @{Expression='Scor';Descending=$true}, @{Expression='Data';Descending=$true}
        foreach ($o in $sortat) {
            $marca = ''
            if ($o.Eticheta) { $marca = '  [' + $o.Eticheta + ']' }
            [void]$sb.AppendLine('- [' + $o.Data + '] [' + $o.Titlu + '](' + $o.Url + ')  (scor ' + $o.Scor + ')' + $marca)
            if ($o.Extra) { [void]$sb.AppendLine('  - ' + $o.Extra) }
        }
        [void]$sb.AppendLine('')
    }
    [System.IO.File]::AppendAllText($cfgRaport, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
    Scrie-Log ('RAPORT +' + $noutati.Count)
}

function Arata-Notificare {
    param([int]$cate, [string]$exemplu)
    try {
        Add-Type -AssemblyName System.Windows.Forms
        Add-Type -AssemblyName System.Drawing
        $ico = New-Object System.Windows.Forms.NotifyIcon
        $ico.Icon = [System.Drawing.SystemIcons]::Information
        $ico.Visible = $true
        $text = "$cate lucruri noi despre algoritmul YouTube.`n$exemplu"
        if ($text.Length -gt 250) { $text = $text.Substring(0, 250) + '...' }
        $ico.ShowBalloonTip(12000, 'Monitor Algoritm YouTube', $text, [System.Windows.Forms.ToolTipIcon]::Info)
        Start-Sleep -Seconds 9
        $ico.Dispose()
    } catch { }
}

# ---------------------------------------------------------------- SCAN
function Fa-Scan {
    $calcNou.Clear()
    Incarca-Vazute
    Scrie-Log '=== SCAN START ==='
    foreach ($s in $cfgSurse) {
        switch ($s.T) {
            'reddit' { Ia-Reddit $s }
            'github' { Ia-GitHub $s }
            'hn'     { Ia-HN $s }
            'arxiv'  { Ia-Arxiv $s }
            'rss'    { Ia-Rss $s }
            'tg'     { Ia-Telegram $s }
            default  { Scrie-Log ('SKIP ' + $s.N) }
        }
        Start-Sleep -Milliseconds 1200
    }
    # scrie intai in raport, apoi marcheaza ca vazut (ca sa nu pierdem nimic la crash)
    Scrie-Raport $calcNou
    Salveaza-Vazute @($calcNou | ForEach-Object { $_.Url })
    Scrie-Log ('=== SCAN GATA :: ' + $calcNou.Count + ' noi ===')
    return $calcNou.Count
}

# ---------------------------------------------------------------- COMENZI
if ($Install) {
    try {
        Scrie-Log ('INSTALL ' + $cfgVersiune)

        if (-not (Test-Path -LiteralPath $cfgStare)) {
            [System.IO.File]::WriteAllText($cfgStare, '# url-uri deja vazute' + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))
        }

        # lansator fara fereastra
        $vbsText = 'Set s = CreateObject("WScript.Shell")' + [Environment]::NewLine +
                   's.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""' + $cfgPs1 + '"" -Scan -Notifica", 0, False' + [Environment]::NewLine
        [System.IO.File]::WriteAllText($cfgVbs, $vbsText, (New-Object System.Text.ASCIIEncoding))

        Write-Host ''
        Write-Host '  Primul scan (30-90 secunde, se blocheaza putin)...' -ForegroundColor Cyan
        $n = Fa-Scan
        Write-Host ('  Strins: ' + $n + ' lucruri.')

        $act = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"' + $cfgVbs + '"')
        $trg = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(10) `
            -RepetitionInterval (New-TimeSpan -Hours 6) `
            -RepetitionDuration (New-TimeSpan -Days 3650)
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 40) `
            -MultipleInstances IgnoreNew -Hidden
        $prc = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited

        Unregister-ScheduledTask -TaskName $cfgNumeTask -Confirm:$false -ErrorAction SilentlyContinue
        Register-ScheduledTask -TaskName $cfgNumeTask -Action $act -Trigger $trg -Settings $set -Principal $prc -Force | Out-Null

        $t = Get-ScheduledTask -TaskName $cfgNumeTask -ErrorAction SilentlyContinue
        if (-not $t) {
            Scrie-Log 'EROARE: task-ul nu s-a inregistrat'
            Write-Host '  Task-ul NU s-a inregistrat.' -ForegroundColor Red
            exit 1
        }

        Write-Host ''
        Write-Host '  INSTALAT si PORNIT.' -ForegroundColor Green
        Write-Host '  Scaneaza la fiecare 6 ore, in fundal, fara nicio fereastra.'
        Write-Host ('  Raport : ' + $cfgRaport)
        Write-Host ('  Jurnal : ' + $cfgLog)
        Write-Host ''
        Scrie-Log 'INSTALL OK'
        exit 0
    } catch {
        Scrie-Log ('INSTALL FAIL :: ' + $_.Exception.Message)
        Write-Host ('  Eroare: ' + $_.Exception.Message) -ForegroundColor Red
        exit 1
    }
}

if ($Uninstall) {
    Unregister-ScheduledTask -TaskName $cfgNumeTask -Confirm:$false -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $cfgVbs -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $cfgPs1 -Force -ErrorAction SilentlyContinue
    Scrie-Log 'UNINSTALL'
    Write-Host '  Monitorul a fost scos.' -ForegroundColor Yellow
    Write-Host ('  Raportul a ramas: ' + $cfgRaport)
    exit 0
}

if ($Scan) {
    $n = Fa-Scan
    Write-Host ''
    Write-Host ('  Gata. ' + $n + ' lucruri noi.') -ForegroundColor Green
    if ($n -gt 0) {
        Write-Host ''
        Write-Host '  Primele 15, dupa relevanta:' -ForegroundColor Cyan
        $calcNou | Sort-Object -Property @{Expression='Scor';Descending=$true}, @{Expression='Data';Descending=$true} |
            Select-Object -First 15 | ForEach-Object {
                $mark = ''
                if ($_.Eticheta) { $mark = '  << ' + $_.Eticheta }
                Write-Host ('    [' + $_.Sursa + '] ' + $_.Titlu + $mark)
            }
        Write-Host ''
        Write-Host ('  Vezi: ' + $cfgRaport)
        if ($Notifica) {
            $prim = $calcNou | Sort-Object -Property Scor -Descending | Select-Object -First 1
            $ex = ''
            if ($prim) { $ex = $prim.Titlu }
            Arata-Notificare $n $ex
        }
    } else {
        Write-Host '  Nimic nou.'
    }
    exit 0
}

if ($Status) {
    Write-Host ''
    Write-Host '  ================================================================' -ForegroundColor Cyan
    Write-Host '    STARE MONITOR' -ForegroundColor Cyan
    Write-Host '  ================================================================' -ForegroundColor Cyan
    $t = Get-ScheduledTask -TaskName $cfgNumeTask -ErrorAction SilentlyContinue
    if ($t) {
        $i = Get-ScheduledTaskInfo -TaskName $cfgNumeTask -ErrorAction SilentlyContinue
        Write-Host '    Task           : INSTALAT'
        Write-Host ('    Ultima rulare  : ' + $i.LastRunTime)
        Write-Host ('    Rezultat       : ' + $i.LastTaskResult)
        Write-Host ('    Urmatoarea     : ' + $i.NextRunTime)
    } else {
        Write-Host '    Task           : NU e instalat'
    }
    Write-Host ''
    if (Test-Path -LiteralPath $cfgStare) {
        $c = @([System.IO.File]::ReadAllLines($cfgStare) | Where-Object { $_ -and -not $_.StartsWith('#') }).Count
        Write-Host ('    URL-uri vazute : ' + $c)
    } else {
        Write-Host '    URL-uri vazute : 0'
    }
    if (Test-Path -LiteralPath $cfgRaport) {
        $sz = (Get-Item -LiteralPath $cfgRaport).Length
        $n  = @(Select-String -LiteralPath $cfgRaport -Pattern '^\- \[').Count
        Write-Host ('    Lucruri strinse: ' + $n)
        Write-Host ('    Raport         : ' + $cfgRaport + '  (' + $sz + ' bytes)')
    } else {
        Write-Host '    Raport         : nu exista inca'
    }
    Write-Host ''
    if (Test-Path -LiteralPath $cfgLog) {
        Write-Host '    Ultimele 12 linii din jurnal (FAIL = sursa nu a raspuns, restul merg):' -ForegroundColor DarkGray
        Get-Content -LiteralPath $cfgLog -Tail 12 | ForEach-Object { Write-Host ('      ' + $_) -ForegroundColor DarkGray }
    }
    Write-Host ''
    if (Test-Path -LiteralPath $cfgRaport) {
        Write-Host '    Ultimele 20 de lucruri strinse:' -ForegroundColor DarkGray
        @(Select-String -LiteralPath $cfgRaport -Pattern '^\- \[') |
            Select-Object -Last 20 | ForEach-Object {
                $t = $_.Line
                if ($t.Length -gt 150) { $t = $t.Substring(0,150) + '...' }
                Write-Host ('      ' + $t)
            }
        Write-Host ''
    }
    Write-Host ('    Surse monitorizate: ' + $cfgSurse.Count)
    Write-Host ('    Din care Telegram  : ' + @($cfgSurse | Where-Object { $_.T -eq 'tg' }).Count + ' canale publice')
    Write-Host ('    Versiune          : ' + $cfgVersiune)
    Write-Host ''
    exit 0
}

if ($Deschide) {
    if (Test-Path -LiteralPath $cfgRaport) {
        Start-Process notepad.exe -ArgumentList ('"' + $cfgRaport + '"')
    } else {
        Write-Host '  Nu exista raport inca. Ruleaza un scan.'
    }
    exit 0
}

# fara parametri = scan (prinde si dublu-click pe .ps1)
$n = Fa-Scan
Write-Host ('  Gata. ' + $n + ' lucruri noi.')
exit 0
