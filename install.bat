@echo off
:: ──────────────────────────────────────────────
::  Grafana Dashboard Exporter — Installer
::  Run this as Administrator
:: ──────────────────────────────────────────────

:: Check for admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  ERROR: Please run this script as Administrator.
    echo  Right-click install.bat → "Run as administrator"
    echo.
    pause
    exit /b 1
)

:: Get the directory where this script lives
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
set "PY_SCRIPT=%SCRIPT_DIR%\grafana_export.py"

:: Find python
where pythonw >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%i in ('where pythonw') do set "PYTHON=%%i"
) else (
    where python >nul 2>&1
    if %errorlevel% equ 0 (
        for /f "delims=" %%i in ('where python') do set "PYTHON=%%i"
    ) else (
        echo.
        echo  ERROR: Python not found in PATH.
        echo  Please install Python and make sure it's in your PATH.
        echo.
        pause
        exit /b 1
    )
)

echo.
echo  Grafana Dashboard Exporter — Installer
echo  ────────────────────────────────────────
echo.
echo  Python:  %PYTHON%
echo  Script:  %PY_SCRIPT%
echo.

:: Add context menu for folders (right-click ON a folder)
reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport\command" /ve /d "\"%PYTHON%\" \"%PY_SCRIPT%\" \"%%V\"" /f >nul

:: Add context menu for folder background (right-click INSIDE a folder)
reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport\command" /ve /d "\"%PYTHON%\" \"%PY_SCRIPT%\" \"%%V\"" /f >nul

echo  ✓  Context menu installed successfully!
echo.
echo  You can now right-click any folder (or inside a folder)
echo  and select "Export Grafana Dashboards Here".
echo.
pause