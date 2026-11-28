$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$project = Join-Path $root "StreakWatchV10.2.0.csproj"
$publish = Join-Path $root "publish"
$installDir = Join-Path $env:LOCALAPPDATA "StreakWatch"

Write-Host "Publishing StreakWatch V10.2.0..."
dotnet publish $project -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o $publish
if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed." }

Copy-Item (Join-Path $root "FirefoxExtension") $publish -Recurse -Force
Write-Host "Installing to $installDir ..."

# Stop an already-installed StreakWatch so Windows releases StreakWatch.exe
# before the updater replaces it.
if (Get-Process StreakWatch -ErrorAction SilentlyContinue) { throw "Close StreakWatch and Firefox before installing." }
Start-Sleep -Milliseconds 800

New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Copy-Item (Join-Path $publish "*") $installDir -Recurse -Force

$exe = Join-Path $installDir "StreakWatch.exe"
$extDir = Join-Path $installDir "FirefoxExtension"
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

$startMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$shortcutPath = Join-Path $startMenu "StreakWatch.lnk"
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($shortcutPath)
$sc.TargetPath = $exe
$sc.WorkingDirectory = $installDir
$sc.Save()

# Also place a normal StreakWatch shortcut on the current user's Desktop.
# This is a shortcut only; the installed application remains in LocalAppData.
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
Write-Host ""
Write-Host "Desktop shortcut: $desktopShortcut"
Write-Host ""
Write-Host "Load the bundled FirefoxExtension using about:debugging."
Start-Sleep -Milliseconds 700
Start-Process $exe
