@echo off
setlocal
cd /d "%~dp0"

echo Publishing StreakWatch V10.2.0...
echo.

if exist publish rmdir /s /q publish
dotnet publish StreakWatchV10.2.0.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o publish

if errorlevel 1 (
    echo.
    echo Publish failed.
    pause
    exit /b 1
)

echo.
if exist "%~dp0FirefoxExtension" (
    if exist "%~dp0publish\FirefoxExtension" rmdir /s /q "%~dp0publish\FirefoxExtension"
    xcopy "%~dp0FirefoxExtension" "%~dp0publish\FirefoxExtension\" /E /I /Y >nul
)

echo Done.
echo Your app is here:
echo %~dp0publish\StreakWatch.exe
echo Firefox extension files:
echo %~dp0publish\FirefoxExtension
echo.
echo This build is self-contained, so the other user does not need to install .NET.
pause
