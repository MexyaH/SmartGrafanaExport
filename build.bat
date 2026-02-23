@echo off
:: ──────────────────────────────────────────────
::  Grafana Dashboard Exporter — Build .exe
::  Run this on YOUR PC to create a portable .exe
::  that works on any Windows PC without Python.
:: ──────────────────────────────────────────────

echo.
echo  Grafana Dashboard Exporter — Build
echo  ────────────────────────────────────────
echo.

:: Change to the folder where this script lives
cd /d "%~dp0"

:: Check Python
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo  ERROR: Python not found. Install Python first.
    pause
    exit /b 1
)

:: Install PyInstaller if missing
pip show pyinstaller >nul 2>&1
if %errorlevel% neq 0 (
    echo  Installing PyInstaller...
    pip install pyinstaller
    echo.
)

:: Build the exe
echo  Building grafana_export.exe ...
echo.
pyinstaller --onefile --windowed --name "grafana_export" --icon=NONE grafana_export.py

if %errorlevel% neq 0 (
    echo.
    echo  ERROR: Build failed.
    pause
    exit /b 1
)

:: Copy install/uninstall scripts into dist folder and update them for .exe
echo.
echo  Creating portable package in dist\ ...

:: Create install_exe.bat for the .exe version
(
echo @echo off
echo :: Grafana Exporter — Installer ^(Standalone .exe^)
echo :: Run as Administrator
echo.
echo net session ^>nul 2^>^&1
echo if %%errorlevel%% neq 0 ^(
echo     echo  ERROR: Please run as Administrator.
echo     pause
echo     exit /b 1
echo ^)
echo.
echo set "SCRIPT_DIR=%%~dp0"
echo set "SCRIPT_DIR=%%SCRIPT_DIR:~0,-1%%"
echo set "EXE_PATH=%%SCRIPT_DIR%%\grafana_export.exe"
echo.
echo if not exist "%%EXE_PATH%%" ^(
echo     echo  ERROR: grafana_export.exe not found in this folder.
echo     pause
echo     exit /b 1
echo ^)
echo.
echo echo.
echo echo  Grafana Dashboard Exporter — Installer
echo echo  ----------------------------------------
echo echo.
echo.
echo reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f ^>nul
echo reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f ^>nul
echo reg add "HKEY_CLASSES_ROOT\Directory\shell\GrafanaExport\command" /ve /d "\"%%EXE_PATH%%\" \"%%%%V\"" /f ^>nul
echo.
echo reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /ve /d "Export Grafana Dashboards Here" /f ^>nul
echo reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport" /v "Icon" /d "shell32.dll,18" /f ^>nul
echo reg add "HKEY_CLASSES_ROOT\Directory\Background\shell\GrafanaExport\command" /ve /d "\"%%EXE_PATH%%\" \"%%%%V\"" /f ^>nul
echo.
echo echo  Done! Right-click any folder to use.
echo pause
) > dist\install.bat

:: Copy uninstall as-is
copy uninstall.bat dist\uninstall.bat >nul

echo.
echo  ──────────────────────────────────────────
echo  ✓  Build complete!
echo.
echo  Portable package is in the "dist" folder:
echo     dist\grafana_export.exe
echo     dist\install.bat
echo     dist\uninstall.bat
echo.
echo  Copy the "dist" folder to any Windows PC,
echo  then run install.bat as Administrator.
echo  No Python needed on the target PC!
echo  ──────────────────────────────────────────
echo.
pause