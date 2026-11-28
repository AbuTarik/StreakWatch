$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$installDir = Join-Path $env:LOCALAPPDATA "StreakWatch"
$exeSource = Join-Path $root "StreakWatch.exe"

if (-not (Test-Path $exeSource)) {
    throw "StreakWatch.exe was not found next to INSTALL.bat. Extract the whole ZIP before installing."
}

$sum = Join-Path $root "SHA256SUMS.txt"
if (-not (Test-Path $sum)) { throw "Missing release checksums" }
foreach ($line in Get-Content $sum) {
    if ($line -notmatch '^([a-fA-F0-9]{64})  (.+)$') { throw "Invalid checksum entry" }
    $hash = $Matches[1]; $rel = $Matches[2]
    if ([IO.Path]::IsPathRooted($rel) -or $rel -match '(^|[\/])\.\.([\/]|$)') { throw "Unsafe checksum path" }
    if ((Get-FileHash -LiteralPath (Join-Path $root $rel) -Algorithm SHA256).Hash -ne $hash) { throw "Checksum mismatch: $rel" }
}
Write-Host "Installing StreakWatch V10.2.0 to $installDir ..."

if (Get-Process StreakWatch -ErrorAction SilentlyContinue) { throw "Close StreakWatch and Firefox before installing." }
Start-Sleep -Milliseconds 800

New-Item -ItemType Directory -Force -Path $installDir | Out-Null

# Copy release payload, but not installer-only helper files.
Get-ChildItem -LiteralPath $root -Force | Where-Object {
    $_.Name -notin @("INSTALL.bat", "install.ps1", "UNINSTALL.bat", "uninstall.ps1")
} | ForEach-Object {
    Copy-Item $_.FullName $installDir -Recurse -Force
}

$exe = Join-Path $installDir "StreakWatch.exe"
$hostDir = Join-Path $env:APPDATA "StreakWatch\NativeMessaging"
New-Item -ItemType Directory -Force -Path $hostDir | Out-Null

$cmdPath = Join-Path $hostDir "streakwatch-native-host.cmd"
"@echo off`r`n`"$exe`" --native-host" | Set-Content -Path $cmdPath -Encoding ASCII

$manifestPath = Join-Path $hostDir "com.streakwatch.bridge.json"
$escapedCmd = $cmdPath.Replace("\", "\\")
@"
{
  "name": "com.streakwatch.bridge",
  "description": "StreakWatch Firefox native messaging bridge",
  "path": "$escapedCmd",
  "type": "stdio",
  "allowed_extensions": ["streakwatch-bridge@local"]
}
"@ | Set-Content -Path $manifestPath -Encoding UTF8

$reg = "HKCU:\Software\Mozilla\NativeMessagingHosts\com.streakwatch.bridge"
New-Item -Force -Path $reg | Out-Null
Set-Item -Path $reg -Value $manifestPath

$ws = New-Object -ComObject WScript.Shell

$startMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$shortcutPath = Join-Path $startMenu "StreakWatch.lnk"
$sc = $ws.CreateShortcut($shortcutPath)
$sc.TargetPath = $exe
$sc.WorkingDirectory = $installDir
$sc.IconLocation = "$exe,0"
$sc.Save()

$desktop = [Environment]::GetFolderPath("Desktop")
$desktopShortcut = Join-Path $desktop "StreakWatch.lnk"
$dsc = $ws.CreateShortcut($desktopShortcut)
$dsc.TargetPath = $exe
$dsc.WorkingDirectory = $installDir
$dsc.IconLocation = "$exe,0"
$dsc.Save()

Write-Host ""
Write-Host "Installed successfully."
Write-Host "App: $exe"
Write-Host "Desktop shortcut: $desktopShortcut"
Write-Host ""
Write-Host "Install the Mozilla-signed Browser Bridge v1.0.6 from the official GitHub release."
Start-Sleep -Milliseconds 700
Start-Process $exe

