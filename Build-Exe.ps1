# Verpackt UrlsToPdf.ps1 mit dem ps2exe-Modul in eine ausfuehrbare Datei.

param(
    [string]$InputScript = "UrlsToPdf.ps1",
    [string]$OutputExe = "UrlsToPdf.exe"
)

if (-not (Get-Module -ListAvailable -Name ps2exe)) {
    Write-Host "Modul 'ps2exe' wird installiert..."
    Install-Module -Name ps2exe -Scope CurrentUser -Force
}

Invoke-ps2exe -inputFile $InputScript -outputFile $OutputExe -noConsole:$false

Write-Host "Fertig: $OutputExe"
