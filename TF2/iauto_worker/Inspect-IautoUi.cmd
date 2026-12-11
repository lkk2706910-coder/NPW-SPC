@echo off
rem Dump all controls of the iAUTO window to iauto_ui_dump.txt (open the target screen in iAUTO first).
rem pushd also works for UNC paths (maps a temporary drive letter); cd /d does not.
pushd "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%CD%\Inspect-IautoUi.ps1" %*
popd
pause
