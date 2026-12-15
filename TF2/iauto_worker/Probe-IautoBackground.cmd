@echo off
rem Background-input experiment: which ways of filling / selecting still work while iAUTO is NOT the foreground window.
rem Open iAUTO on "NPW Customization extend", press NEW, keep Create NC Action empty, then run this.
rem Extra args are passed through, e.g.  Probe-IautoBackground.cmd -Eqpid NISACVD-B01 -Keyword _DAILY_ -AllowAdd
powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0Probe-IautoBackground.ps1" %*
pause
