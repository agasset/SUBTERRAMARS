
@echo off
setlocal

set "PROJECT=C:\projectes\SubterraMars"
set "OUTPUT=C:\projectes\SubterraMars_BACKUP.zip"

echo ========================================
echo  SUBTERRA MARS - BACKUP DEL PROJECTE
echo ========================================

if not exist "%PROJECT%\project.godot" (
    echo ERROR: No es troba project.godot
    pause
    exit /b 1
)

if exist "%OUTPUT%" del "%OUTPUT%"

echo.
echo Comprimint projecte...
echo.

tar -a -c -f "%OUTPUT%" ^
 --exclude="SubterraMars/.godot" ^
 --exclude="SubterraMars/.git" ^
 -C "C:\projectes" "SubterraMars"

if errorlevel 1 (
    echo ERROR: No s'ha pogut comprimir.
) else (
    echo.
    echo BACKUP CREAT CORRECTAMENT!
    echo %OUTPUT%
)

echo.
pause
