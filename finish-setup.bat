@echo off
setlocal
cd /d "%~dp0"
echo Applying disabled-extension state (VS Code must be closed)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\apply-disabled-extensions.ps1" %*
echo.
echo Done. Press any key to close.
pause >nul
endlocal
