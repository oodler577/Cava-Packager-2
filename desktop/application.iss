[Setup]
AppId={#ProjectId}
AppName={#ProjectName}
AppVersion={#ProjectVersion}
DefaultDirName={localappdata}\Programs\{#ProjectName}
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\perl\bin\{#EntryName}.exe
OutputBaseFilename={#EntryName}-Setup
Compression=lzma2
SolidCompression=yes

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#ProjectName}"; Filename: "{app}\perl\bin\{#EntryName}.exe"; WorkingDir: "{app}"
