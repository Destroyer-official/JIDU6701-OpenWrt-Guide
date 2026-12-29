@echo off
setlocal
cd /d "%~dp0"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\StockInstall.ps1"
if errorlevel 1 echo Open GUIDE.html for manual steps. No need to lower Windows security.
pause
