# Liest URLs aus einer Textdatei (eine pro Zeile) und speichert jede Seite
# als PDF. Der Dateiname entspricht dem <title> der Seite. Benoetigt keine
# Zusatzinstallation, nur Microsoft Edge oder Google Chrome.

param(
    [string]$UrlListPath = "urls.txt",
    [string]$OutputDir = "pdf",
    [string]$BrowserPath,
    [int]$VirtualTimeBudgetMs = 8000
)

function Get-BrowserExe {
    param([string]$OverridePath)

    if ($OverridePath) {
        if (Test-Path $OverridePath) { return $OverridePath }
        throw "Der angegebene BrowserPath '$OverridePath' existiert nicht."
    }

    $candidates = @(
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
    )
    foreach ($path in $candidates) {
        if (Test-Path $path) { return $path }
    }
    throw "Weder Edge noch Chrome gefunden. Bitte Pfad ueber -BrowserPath angeben."
}

function Get-SafeFileName {
    param([string]$Name)

    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars() -join ''
    $pattern = "[{0}]" -f [System.Text.RegularExpressions.Regex]::Escape($invalidChars)
    $safe = ($Name -replace $pattern, '_').Trim()
    $safe = $safe.TrimEnd('.', ' ')
    if ([string]::IsNullOrWhiteSpace($safe)) { $safe = "seite" }
    if ($safe.Length -gt 150) { $safe = $safe.Substring(0, 150) }
    return $safe
}

function Get-UniquePath {
    param([string]$Dir, [string]$BaseName, [string]$Ext)

    $path = Join-Path $Dir "$BaseName.$Ext"
    $i = 2
    while (Test-Path $path) {
        $path = Join-Path $Dir "$BaseName ($i).$Ext"
        $i++
    }
    return $path
}

$browser = Get-BrowserExe -OverridePath $BrowserPath

if (-not (Test-Path $UrlListPath)) {
    throw "Datei '$UrlListPath' wurde nicht gefunden."
}

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$urls = Get-Content -Path $UrlListPath | Where-Object { $_.Trim() -ne "" -and -not $_.Trim().StartsWith("#") }
$total = $urls.Count
$index = 0

foreach ($url in $urls) {
    $index++
    $url = $url.Trim()
    Write-Host "[$index/$total] $url"

    $domFile = New-TemporaryFile
    $profileDir = Join-Path $env:TEMP ("UrlsToPdf_" + [guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null

    # Frisches, temporaeres Profil pro URL - es wird nichts dauerhaft gespeichert
    # (Verlauf, Cookies, Cache landen nur in $profileDir und werden danach geloescht).
    $commonArgs = @(
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--incognito",
        "--no-first-run",
        "--disable-sync",
        "--disable-extensions",
        "--disable-default-apps",
        "--disable-background-networking",
        "--disable-client-side-phishing-detection",
        "--user-data-dir=$profileDir",
        "--virtual-time-budget=$VirtualTimeBudgetMs"
    )

    try {
        & $browser @commonArgs --dump-dom $url 2>$null |
            Out-File -FilePath $domFile -Encoding utf8

        $title = $null
        $domContent = Get-Content -Path $domFile -Raw -ErrorAction SilentlyContinue
        if ($domContent -match "<title[^>]*>(.*?)</title>") {
            $title = [System.Net.WebUtility]::HtmlDecode($matches[1]).Trim()
        }
        if ([string]::IsNullOrWhiteSpace($title)) {
            $title = ([Uri]$url).Host
        }

        $safeName = Get-SafeFileName -Name $title
        $finalPath = Get-UniquePath -Dir $OutputDir -BaseName $safeName -Ext "pdf"

        & $browser @commonArgs --print-to-pdf="$finalPath" --print-to-pdf-no-header $url 2>$null | Out-Null

        if (Test-Path $finalPath) {
            Write-Host "  -> $finalPath"
        } else {
            Write-Warning "  PDF wurde nicht erzeugt fuer $url"
        }
    }
    catch {
        Write-Warning "  Fehler bei ${url}: $_"
    }
    finally {
        Remove-Item $domFile -ErrorAction SilentlyContinue
        Remove-Item $profileDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "Fertig. $total URL(s) verarbeitet."
