@echo off
rem Merge the test site sched_checks.json into the live site file (live file is backed up first).
rem Preview without writing: Merge-SchedChecks.cmd -WhatIf
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Merge-SchedChecks.ps1" %*
pause
