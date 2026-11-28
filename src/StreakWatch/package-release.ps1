param(
    [string]$Version = "10.2.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$publish = Join-Path $root "publish"
$dist = Join-Path $root "dist"
$folderName = "StreakWatch-v$Version-win-x64"
$stage = Join-Path $dist $folderName
$zipPath = Join-Path $dist ($folderName + ".zip")

if (-not (Test-Path (Join-Path $publish "StreakWatch.exe"))) {
    throw "publish\StreakWatch.exe was not found. Run publish-win-x64.bat first."
}

if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
New-Item -ItemType Directory -Force -Path $stage | Out-Null

Copy-Item (Join-Path $publish "*") $stage -Recurse -Force

Copy-Item (Join-Path $root "release-install.ps1") (Join-Path $stage "install.ps1") -Force
Copy-Item (Join-Path $root "release-uninstall.ps1") (Join-Path $stage "uninstall.ps1") -Force

@"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
pause
"@ | Set-Content -Path (Join-Path $stage "INSTALL.bat") -Encoding ASCII

@"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
pause
"@ | Set-Content -Path (Join-Path $stage "UNINSTALL.bat") -Encoding ASCII

# Generate checksums for the complete public package, PowerShell 5.1 compatible.
$checksumPath = Join-Path $stage "SHA256SUMS.txt"
if (Test-Path $checksumPath) { Remove-Item $checksumPath -Force }

$basePath = (Resolve-Path $stage).Path.TrimEnd([char[]]"\/")
$lines = Get-ChildItem -LiteralPath $stage -File -Recurse | Sort-Object FullName | ForEach-Object {
    $relative = $_.FullName.Substring($basePath.Length).TrimStart([char[]]"\/")
    $hash = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $relative"
}
$lines | Set-Content -Path $checksumPath -Encoding ASCII

Compress-Archive -Path $stage -DestinationPath $zipPath -CompressionLevel Optimal

$zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()

Write-Host ""
Write-Host "Public release package created:"
Write-Host $zipPath
Write-Host ""
Write-Host "ZIP SHA256:"
Write-Host $zipHash
