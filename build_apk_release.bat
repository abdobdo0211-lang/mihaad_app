@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\build_android_release.ps1"
exit /b %ERRORLEVEL%
