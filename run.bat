@echo off
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0subtitle.ps1"
pause
