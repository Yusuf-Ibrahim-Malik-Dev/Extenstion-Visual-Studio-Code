@echo off
setlocal
cd /d "%~dp0"
echo Backing up the current VS Code environment...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\backup.ps1" %*
echo.
echo Done. Press any key to close.
pause >nul
endlocal
