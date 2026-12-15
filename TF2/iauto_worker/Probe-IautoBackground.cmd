@echo off
rem Background-input probe for iAUTO. Prepare: open Full Auto > NPW Customization extend page, press RESET then NEW, leave EQPID empty.
rem Runs every test including Query ADD / double-click (same as -Add): leaves one row in Create NC Action, press RESET afterwards. Never SUBMITs.
rem The probe moves the mouse for ~0.2 s a few times (real click on the EQPID dropdown button as control group) and restores it.
rem No pushd (see Start-NpwWorker.cmd): %~dp0 is this folder, UNC paths work as-is.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Probe-IautoBackground.ps1" -AllowAdd %*
pause
