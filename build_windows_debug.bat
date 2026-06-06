@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\build_windows_debug.ps1"
exit /b %ERRORLEVEL%
