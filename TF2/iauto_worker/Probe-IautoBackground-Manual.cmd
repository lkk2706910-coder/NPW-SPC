@echo off
rem Probe with -ManualOpen -AllowAdd: after a 10-second countdown you click the Query-area EQPID dropdown arrow yourself and leave
rem the list open; the probe then dumps how UI Automation sees the open list (and saves screenshots to probe_shots\) before running
rem the normal background tests. Leaves one row in Create NC Action: press RESET in iAUTO afterwards. Never SUBMITs.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Probe-IautoBackground.ps1" -ManualOpen -AllowAdd %*
pause
