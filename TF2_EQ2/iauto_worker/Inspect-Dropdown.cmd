@echo off
rem Dump controls 10 seconds after start: use the delay to click the AREA dropdown arrow in iAUTO and leave the list open.
rem No pushd (see Start-NpwWorker.cmd): %~dp0 is this folder, UNC paths work as-is.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Inspect-IautoUi.ps1" -DelaySeconds 10 -Out "%~dp0iauto_ui_dropdown.txt"
pause
