@echo off
setlocal
cd /d "%~dp0"
echo Installing MY VS CODE ENVIRONMENT...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" %*
echo.
echo Done. Press any key to close.
pause >nul
endlocal
