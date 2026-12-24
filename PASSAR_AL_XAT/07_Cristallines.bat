@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Exporta.ps1" -Bloc Cristallines
set "rc=%ERRORLEVEL%"
if not "%rc%"=="0" echo Error durant l'exportacio. Revisa el missatge anterior.
if /I not "%~1"=="auto" pause
exit /b %rc%
