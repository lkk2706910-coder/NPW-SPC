@echo off
rem DryRun: open the form, locate every control, print found / not found. Types nothing, submits nothing. Handles one job then exits.
rem pushd also works for UNC paths (maps a temporary drive letter); cd /d does not.
pushd "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%CD%\NpwIautoWorker.ps1" -DryRun -Once
popd
pause
