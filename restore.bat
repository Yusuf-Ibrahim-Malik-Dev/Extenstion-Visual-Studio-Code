@echo off
setlocal
cd /d "%~dp0"
echo Restoring settings/keybindings/snippets (extensions untouched)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" -NoExtensions %*
echo.
echo Done. Press any key to close.
pause >nul
endlocal
