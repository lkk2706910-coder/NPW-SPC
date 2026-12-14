@echo off
rem Dump all controls of the iAUTO window to iauto_ui_dump.txt (open the target screen in iAUTO first).
rem No pushd (see Start-NpwWorker.cmd): %~dp0 is this folder, UNC paths work as-is.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Inspect-IautoUi.ps1" %*
pause
