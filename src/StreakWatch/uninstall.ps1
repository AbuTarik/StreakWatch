$ErrorActionPreference = "SilentlyContinue"
Stop-Process -Name StreakWatch -Force
Remove-Item "HKCU:\Software\Mozilla\NativeMessagingHosts\com.streakwatch.bridge" -Recurse -Force
Remove-Item (Join-Path $env:APPDATA "StreakWatch\NativeMessaging") -Recurse -Force
Remove-Item (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\StreakWatch.lnk") -Force
Remove-Item (Join-Path $env:LOCALAPPDATA "StreakWatch") -Recurse -Force
Write-Host "StreakWatch application files removed."
Write-Host "Your settings/log history in %APPDATA%\StreakWatch were kept."
