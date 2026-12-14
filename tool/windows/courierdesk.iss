; CourierDesk Windows installer (Inno Setup 6) — D5.4.
; Build via tool/build_windows_packages.ps1 (or ISCC directly after
; `flutter build windows --release`). Per-user install: no admin rights
; needed, data stays in %LOCALAPPDATA% via path_provider.

#define MyAppName "CourierDesk"
#define MyAppVersion "2.0.0"
#define MyAppExeName "courierdesk.exe"

[Setup]
AppId={{0A702878-51D7-457F-BAE2-9C1D8FD3BE94}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=PC-4 Courier Desk
AppPublisherURL=https://github.com/VahithHasanS/CourierDesk
DefaultDirName={localappdata}\Programs\CourierDesk
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\build\windows-packages
OutputBaseFilename=CourierDesk-Setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
