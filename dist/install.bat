@echo off
:: Grafana Exporter — Installer (Standalone .exe)
:: Run as Administrator

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  ERROR: Please run as Administrator.
    pause
    exit /b 1
)

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
set "EXE_PATH=%SCRIPT_DIR%\grafana_export.exe"

if not exist "%EXE_PATH%" (
    echo  ERROR: grafana_export.exe not found in this folder.
    pause
    exit /b 1
)

echo.
echo  Grafana Dashboard Exporter — Installer
echo  ----------------------------------------
echo.

reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport\command" /ve /d "\"%EXE_PATH%\" \"%%V\"" /f >nul

reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f >nul
reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport\command" /ve /d "\"%EXE_PATH%\" \"%%V\"" /f >nul

echo  Done! Right-click any folder to use.
pause
