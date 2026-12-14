@echo off
rem DryRun: open the form, locate every control, print found / not found. Types nothing, submits nothing. Handles one job then exits.
rem No pushd (see Start-NpwWorker.cmd): %~dp0 is this folder, UNC paths work as-is.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0NpwIautoWorker.ps1" -DryRun -Once
pause
