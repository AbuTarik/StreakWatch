@echo off
cd /d "%~dp0src\StreakWatch"
call make-release.bat
exit /b %errorlevel%
