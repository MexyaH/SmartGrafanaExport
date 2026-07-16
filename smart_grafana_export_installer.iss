; =============================================================
;  Smart Grafana Export - Inno Setup Installer Script
; =============================================================

#define MyAppName      "Smart Grafana Export"
#define MyAppVersion   "0.1.0"
#define MyAppPublisher "Alessandro Bondani"
#define MyAppURL       "https://portfolio.bondani.org"
#define MyAppExeName   "grafana_export.exe"

[Setup]
; --- Identity ---
AppId={{248529D9-B67E-45E3-83E2-E7857DD9AA2C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}

; --- Install location ---
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=auto

; --- Output ---
OutputDir=installer_output
OutputBaseFilename={#MyAppName}_Setup_v{#MyAppVersion}
SetupIconFile=icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}

; --- Compression ---
Compression=lzma2
SolidCompression=yes

; --- Privileges & architecture ---
; admin is required here since the context menu entries are written to
; HKCR, which resolves to HKLM\Software\Classes when running elevated.
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible

; --- Appearance (plain/default, no custom theming) ---
WizardStyle=modern

; --- Versioning / upgrade behavior ---
CloseApplications=yes
RestartApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "contextmenu"; Description: "Add '{#MyAppName}' to folder right-click menu"; GroupDescription: "Shell integration:"
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "dist\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "icon.ico";             DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; --- Right-click ON a folder ---
Root: HKCR; Subkey: "Directory\shell\SmartGrafanaExport"; \
    ValueType: string; ValueName: ""; ValueData: "Export Grafana dashboards here"; \
    Flags: uninsdeletekey; Tasks: contextmenu
Root: HKCR; Subkey: "Directory\shell\SmartGrafanaExport"; \
    ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName},0"; \
    Tasks: contextmenu
Root: HKCR; Subkey: "Directory\shell\SmartGrafanaExport\command"; \
    ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""; \
    Tasks: contextmenu

; --- Right-click INSIDE a folder (empty space / background) ---
Root: HKCR; Subkey: "Directory\Background\shell\SmartGrafanaExport"; \
    ValueType: string; ValueName: ""; ValueData: "Export Grafana dashboards here"; \
    Flags: uninsdeletekey; Tasks: contextmenu
Root: HKCR; Subkey: "Directory\Background\shell\SmartGrafanaExport"; \
    ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName},0"; \
    Tasks: contextmenu
Root: HKCR; Subkey: "Directory\Background\shell\SmartGrafanaExport\command"; \
    ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%V"""; \
    Tasks: contextmenu

[Run]
Filename: "{app}\{#MyAppExeName}"; Parameters: "--help"; \
    Description: "Show {#MyAppName} help"; Flags: postinstall skipifsilent nowait unchecked

[UninstallDelete]
Type: filesandordirs; Name: "{app}"
