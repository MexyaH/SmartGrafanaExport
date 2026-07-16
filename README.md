# Grafana Dashboard Exporter — Context Menu Edition

Right-click any folder in Windows Explorer → **"Export Grafana Dashboards Here"**

A GUI window pops up asking for your Grafana IP, port, and credentials,
then exports all dashboards as JSON files into the selected folder.

## Setup

1. **Install Python 3.6+** (make sure "Add to PATH" is checked during install)
2. Place this folder somewhere permanent (e.g. `C:\Tools\grafana_export`)
3. **Right-click `install.bat` → Run as administrator**
4. Done!

## Usage

1. Right-click on any folder (or inside any folder) in Windows Explorer
2. Click **"Export Grafana Dashboards Here"**
3. Enter your Grafana connection details in the window that appears
4. Click **Export**

Dashboards are saved as `.json` files, organized by Grafana folder.

## Uninstall

Right-click `uninstall.bat` → **Run as administrator**

## Install on Another PC (No Python Needed)

On your PC (the one with Python), run:

1. **Double-click `build.bat`** — this creates a standalone `.exe` using PyInstaller
2. A `dist` folder appears with 3 files:
   - `grafana_export.exe`
   - `install.bat`
   - `uninstall.bat`
3. **Copy the `dist` folder** to the other PC (USB, network share, etc.)
4. On the other PC, right-click `install.bat` → **Run as administrator**
5. Done — no Python needed on the target PC!

## Files

| File                  | Purpose                                       |
|-----------------------|-----------------------------------------------|
| `grafana_export.py`   | Main exporter script with GUI                 |
| `install.bat`         | Adds context menu (Python version)            |
| `uninstall.bat`       | Removes the context menu                      |
| `build.bat`           | Builds a portable .exe for other PCs          |

## Notes

- No external Python packages needed — uses only the standard library
- Supports API token or username/password authentication
- Works with HTTP and HTTPS (self-signed certs OK)
- Optionally exports datasource configurations too
