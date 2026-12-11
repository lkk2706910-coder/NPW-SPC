@echo off
rem NPW iAUTO worker (per-user). UI Automation needs STA.
rem pushd also works for UNC paths (maps a temporary drive letter); cd /d does not.
pushd "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%CD%\NpwIautoWorker.ps1" %*
popd
pause
