@echo off
setlocal
cd /d "%~dp0"

echo ==========================================================
echo   Voronoi Sketch Generator - Autodesk Fusion Installer
echo ==========================================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set SCRIPT_EXIT=%ERRORLEVEL%

if %SCRIPT_EXIT% NEQ 0 (
    echo.
    echo [ERROR] Installation failed with exit code %SCRIPT_EXIT%.
    echo.
)

if "%~1"=="" (
    pause
)
exit /b %SCRIPT_EXIT%
