@echo off
rem NPW iAUTO 背景工具（個人版）啟動：UI Automation 需要 STA
cd /d "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0NpwIautoWorker.ps1" %*
pause
