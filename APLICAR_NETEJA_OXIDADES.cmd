@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0APLICAR_NETEJA_OXIDADES.ps1"
if errorlevel 1 echo ERROR: No s ha completat la neteja.
pause
