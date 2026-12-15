@echo off
rem NPW iAUTO worker (per-user). UI Automation needs STA.
rem No pushd here: when this folder is on a network share, pushd maps a temporary drive letter (Z:, Y:, ...)
rem and closing the window skips popd, so every start leaves one more mapped drive behind.
rem %~dp0 is this folder (works for UNC too); the script finds iauto.config.xml next to itself.
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0NpwIautoWorker.ps1" %*
pause
