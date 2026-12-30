[Setup]
AppName=Mumble Media
AppVersion=1.5.939
DefaultDirName={autopf}\Mumble Media
DefaultGroupName=Mumble Media
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
OutputDir=..\out
OutputBaseFilename=mumble-media-setup-x64

[Files]
Source: "..\stage\*"; DestDir: "{app}"; Flags: recursesubdirs
Source: "..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"

[Icons]
Name: "{group}\Mumble Media"; Filename: "{app}\{#Exe}"
Name: "{autodesktop}\Mumble Media"; Filename: "{app}\{#Exe}"
