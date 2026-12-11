@echo off
rem DryRun: open the form, locate every control, print found / not found. Types nothing, submits nothing. Handles one job then exits.
cd /d "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0NpwIautoWorker.ps1" -DryRun -Once
pause
