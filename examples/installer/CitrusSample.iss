#ifndef StageDir
  #error Pass /DStageDir=... with the staged Citrus application folder.
#endif

[Setup]
AppId={{D01A3A46-8D9F-4026-AB31-E0E02C5D8947}
AppName=Citrus Sample
AppVersion=0.1.0
DefaultDirName={localappdata}\Programs\Citrus Sample
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\perl\bin\app.exe
OutputBaseFilename=CitrusSample-Setup
Compression=lzma2
SolidCompression=yes

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Citrus Sample"; Filename: "{app}\perl\bin\app.exe"; WorkingDir: "{app}"
