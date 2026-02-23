@echo off
:: ──────────────────────────────────────────────
::  Grafana Dashboard Exporter — Uninstaller
::  Run this as Administrator
:: ──────────────────────────────────────────────

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  ERROR: Please run this script as Administrator.
    echo.
    pause
    exit /b 1
)

echo.
echo  Grafana Dashboard Exporter — Uninstaller
echo  ────────────────────────────────────────
echo.

reg delete "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /f >nul 2>&1
reg delete "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /f >nul 2>&1

echo  ✓  Context menu removed successfully.
echo.
pause