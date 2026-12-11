@echo off
rem NPW iAUTO worker (per-user). UI Automation needs STA.
cd /d "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0NpwIautoWorker.ps1" %*
pause
