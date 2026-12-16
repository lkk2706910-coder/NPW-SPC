@echo off
rem Same as Probe-IautoBackground.cmd but with -AllowAdd: also tests Query ADD, double-click to open the item detail page and CANCEL.
rem Leaves one row in Create NC Action: press RESET in iAUTO afterwards. Never SUBMITs.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Probe-IautoBackground.ps1" -AllowAdd %*
pause
