@echo off
rem 列出 iAUTO 畫面控制項（先把 iAUTO 開到延測 / 加測畫面再執行）
cd /d "%~dp0"
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Inspect-IautoUi.ps1" %*
pause
