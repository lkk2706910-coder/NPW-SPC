@echo off
rem Dump all controls of the iAUTO window to iauto_ui_dump.txt (open the target screen in iAUTO first).
cd /d "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Inspect-IautoUi.ps1" %*
pause
