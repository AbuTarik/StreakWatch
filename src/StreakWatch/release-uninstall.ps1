$ErrorActionPreference = "Stop"

$installDir = Join-Path $env:LOCALAPPDATA "StreakWatch"
$hostDir = Join-Path $env:APPDATA "StreakWatch\NativeMessaging"
$reg = "HKCU:\Software\Mozilla\NativeMessagingHosts\com.streakwatch.bridge"

Get-Process StreakWatch -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 500

Remove-Item $reg -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item $hostDir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue

Remove-Item (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\StreakWatch.lnk") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path ([Environment]::GetFolderPath("Desktop")) "StreakWatch.lnk") -Force -ErrorAction SilentlyContinue

Write-Host "StreakWatch was uninstalled."
