@echo off
rem Dump controls 10 seconds after start: use the delay to click the AREA dropdown arrow in iAUTO and leave the list open.
pushd "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%CD%\Inspect-IautoUi.ps1" -DelaySeconds 10 -Out "%CD%\iauto_ui_dropdown.txt"
popd
pause
