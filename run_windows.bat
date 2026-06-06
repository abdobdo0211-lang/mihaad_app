@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\run_windows.ps1"
exit /b %ERRORLEVEL%
