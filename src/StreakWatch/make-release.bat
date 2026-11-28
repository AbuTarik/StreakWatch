@echo off
setlocal
cd /d "%~dp0"

call publish-win-x64.bat
if errorlevel 1 exit /b 1

powershell -NoProfile -ExecutionPolicy Bypass -File ".\generate-sha256.ps1" -Path ".\publish"
if errorlevel 1 exit /b 1

powershell -NoProfile -ExecutionPolicy Bypass -File ".\package-release.ps1" -Version "10.2.0"
if errorlevel 1 exit /b 1

echo.
echo Release build complete.
echo Upload this file to GitHub Releases:
echo dist\StreakWatch-v10.2.0-win-x64.zip
echo.
pause
