; Inno Setup script for Baithak & Brews POS (Windows Direct Installer)
[Setup]
AppName=Baithak & Brews POS
AppVersion=1.0.0
AppPublisher=Baithak & Brews (Surat)
DefaultDirName={autopf}\Baithak and Brews POS
DefaultGroupName=Baithak & Brews POS
OutputDir=..\..\build\windows\installer
OutputBaseFilename=Baithak_and_Brews_POS_Windows_Setup
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest

[Tasks]
Name: "desktopicon"; Description: "Create a &Desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Baithak & Brews POS"; Filename: "{app}\baithak_brews_pos.exe"
Name: "{autodesktop}\Baithak & Brews POS"; Filename: "{app}\baithak_brews_pos.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\baithak_brews_pos.exe"; Description: "Launch Baithak & Brews POS"; Flags: nowait postinstall skipifsilent

