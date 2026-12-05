[Setup]
AppId=kr.ven0m.getcomicsdl
AppName=GetComicsDL
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\GetComicsDL
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\..\apps\getcomicsdl_app\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\GetComicsDL.exe
OutputBaseFilename={#InstallerName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ShowLanguageDialog=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"

[Files]
Source: "{#Bundle}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Crt}\*.dll"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\GetComicsDL"; Filename: "{app}\GetComicsDL.exe"

[Run]
Filename: "{app}\GetComicsDL.exe"; Description: "{cm:LaunchProgram,GetComicsDL}"; Flags: postinstall nowait skipifsilent; Check: not IsUpdate
Filename: "{app}\GetComicsDL.exe"; Flags: nowait; Check: IsUpdate

[Code]
function IsUpdate(): Boolean;
begin
  Result := ExpandConstant('{param:UPDATE|0}') = '1';
end;
