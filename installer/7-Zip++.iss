; ---------------------------------------------------------------------------
;  7-Zip++ installer  (K-CORP)
;
;  Build order:
;     build-kpp.cmd x64 all
;     powershell -ExecutionPolicy Bypass -File installer\build-msix.ps1
;     "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\7-Zip++.iss
;
;  7-Zip++ is a fork of 7-Zip by Igor Pavlov.
;  Dark mode is from Dark7zip / darkmodelib by ozone10.
;  The fork's changes are by K-CORP.
;
;  Everything here is namespaced to "7-Zip++" so the fork can be installed
;  next to a stock 7-Zip: its own directory, registry key, shell extension
;  CLSID and file-type ProgIDs.
; ---------------------------------------------------------------------------

#define AppName        "7-Zip++"
#define AppVersion     "1.1"
#define BaseVersion    "26.02"
#define AppPublisher   "K-CORP"
#define AppURL         "https://www.7-zip.org/"
#define AppId          "{{B4E4A1F2-9C3D-4F87-A6E1-2D5C8B7F4A93}"

; Must match CLSID_CZipContextMenu in CPP\7zip\UI\Explorer\DllExportsExplorer.cpp
; and the Clsid in installer\msix\AppxManifest.xml.
#define ShellExtClsid  "{{6FD0440C-DCCF-453C-914B-0A5FCEFECA83}"
#define ShellExtName   "7-Zip++ Shell Extension"

#define SrcRoot        ".."
#define BinDir         SrcRoot + "\build\x64"
#define DocDir         SrcRoot + "\DOC"
#define OutDir         "out"

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion} ({#BaseVersion})
AppPublisher={#AppPublisher}
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}
AppUpdatesURL={#AppURL}
VersionInfoVersion=1.1.0.0
VersionInfoCompany={#AppPublisher}
VersionInfoDescription={#AppName} Setup
VersionInfoCopyright=7-Zip (c) 1999-2026 Igor Pavlov. Dark mode (c) 2024-2026 ozone10. Fork changes (c) 2026 K-CORP.

DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
AllowNoIcons=yes
LicenseFile={#DocDir}\License.txt
InfoAfterFile={#DocDir}\7-Zip++.txt

; Program Files and the machine-wide shell registration both need elevation.
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

OutputDir={#OutDir}
OutputBaseFilename=7-Zip++-{#AppVersion}-x64-setup
SetupIconFile={#SrcRoot}\CPP\7zip\UI\FileManager\7zipLogo.ico
UninstallDisplayIcon={app}\7zFM.exe
UninstallDisplayName={#AppName} {#AppVersion}

; Notify the shell that file associations may have changed on install/uninstall.
ChangesAssociations=yes

Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
DisableWelcomePage=no
ShowLanguageDialog=no

; Offer to close 7-Zip++'s own programs on upgrade, but only those: the filter
; deliberately excludes DLLs, because Explorer holds 7-zip.dll and Restart
; Manager would otherwise offer to shut the desktop down. Locked DLLs are
; handled by the restartreplace flag on those files instead.
CloseApplications=yes
CloseApplicationsFilter=*.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
WelcomeLabel2=This will install [name/ver] on your computer.%n%n7-Zip++ is a fork of 7-Zip by Igor Pavlov, with the dark theme from Dark7zip by ozone10. The fork's changes are by K-CORP.%n%nIt installs separately from any existing 7-Zip, which can stay where it is.

[Types]
Name: "full";   Description: "Full installation"
Name: "custom"; Description: "Custom installation"; Flags: iscustom

[Components]
Name: "core";  Description: "{#AppName} program files"; Types: full custom; Flags: fixed
Name: "sfx";   Description: "Self-extracting archive modules (7z.sfx, 7zCon.sfx)"; Types: full

[Tasks]
; --- shell integration ---
Name: "ctxlegacy"; Description: "Add {#AppName} to the classic context menu"; GroupDescription: "Explorer integration:"
Name: "ctxwin11";  Description: "Add {#AppName} to the Windows 11 context menu"; GroupDescription: "Explorer integration:"; Check: IsWindows11

; --- shortcuts ---
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

; --- file associations ---
Name: "assoc";       Description: "Associate archive files with {#AppName}"; GroupDescription: "File associations:"; Flags: checkablealone
Name: "assoc\c7z";   Description: ".7z"
Name: "assoc\czip";  Description: ".zip"
Name: "assoc\crar";  Description: ".rar"
Name: "assoc\ctar";  Description: "Tarballs and streams (.tar, .gz, .tgz, .bz2, .tbz2, .xz, .txz, .zst, .tzst, .lzma)"
Name: "assoc\cmore"; Description: "Other supported types (.cab, .iso, .arj, .lzh, .wim, .rpm, .deb, .cpio, .z, ...)"; Flags: unchecked

[Files]
; --- program ---
Source: "{#BinDir}\7zFM.exe";    DestDir: "{app}"; Flags: ignoreversion; Components: core
Source: "{#BinDir}\7zG.exe";     DestDir: "{app}"; Flags: ignoreversion; Components: core
Source: "{#BinDir}\7z.exe";      DestDir: "{app}"; Flags: ignoreversion; Components: core
Source: "{#BinDir}\7z.dll";      DestDir: "{app}"; Flags: ignoreversion; Components: core
Source: "{#BinDir}\7-zip.dll";   DestDir: "{app}"; Flags: ignoreversion restartreplace uninsrestartdelete; Components: core
Source: "{#BinDir}\7-zip32.dll"; DestDir: "{app}"; Flags: ignoreversion restartreplace uninsrestartdelete; Components: core

; --- self-extracting modules ---
Source: "{#BinDir}\7z.sfx";      DestDir: "{app}"; Flags: ignoreversion; Components: sfx
Source: "{#BinDir}\7zCon.sfx";   DestDir: "{app}"; Flags: ignoreversion; Components: sfx

; --- documentation and licences ---
Source: "{#DocDir}\7-Zip++.txt";      DestDir: "{app}"; Flags: ignoreversion
Source: "{#DocDir}\License.txt";      DestDir: "{app}"; Flags: ignoreversion
Source: "{#DocDir}\copying.txt";      DestDir: "{app}"; Flags: ignoreversion
Source: "{#DocDir}\unRarLicense.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#DocDir}\readme.txt";       DestDir: "{app}"; Flags: ignoreversion
Source: "{#SrcRoot}\LICENSE.md";      DestDir: "{app}"; DestName: "License-darkmodelib.md"; Flags: ignoreversion

; --- Windows 11 sparse package (only extracted when that task is selected) ---
Source: "{#OutDir}\7-Zip++.msix"; DestDir: "{app}"; Flags: ignoreversion; Tasks: ctxwin11
Source: "{#OutDir}\7-Zip++.cer";  DestDir: "{app}"; Flags: ignoreversion; Tasks: ctxwin11

[Icons]
Name: "{group}\{#AppName}";         Filename: "{app}\7zFM.exe"
Name: "{group}\{#AppName} Read Me"; Filename: "{app}\7-Zip++.txt"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}";        Filename: "{app}\7zFM.exe"; Tasks: desktopicon

[Registry]
; --- where the other components look for 7z.dll ---
Root: HKLM; Subkey: "Software\{#AppName}"; ValueType: string; ValueName: "Path";   ValueData: "{app}\"; Flags: uninsdeletevalue
Root: HKLM; Subkey: "Software\{#AppName}"; ValueType: string; ValueName: "Path64"; ValueData: "{app}\"; Flags: uninsdeletevalue uninsdeletekeyifempty

Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\7zFM.exe"; ValueType: string; ValueName: ""; ValueData: "{app}\7zFM.exe"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\App Paths\7zFM.exe"; ValueType: string; ValueName: "Path"; ValueData: "{app}\"

; --- COM registration of the shell extension, 64-bit and 32-bit views ---
Root: HKLM; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}"; ValueType: string; ValueName: ""; ValueData: "{#ShellExtName}"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}\InprocServer32"; ValueType: string; ValueName: ""; ValueData: "{app}\7-zip.dll"
Root: HKLM; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}\InprocServer32"; ValueType: string; ValueName: "ThreadingModel"; ValueData: "Apartment"

Root: HKLM32; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}"; ValueType: string; ValueName: ""; ValueData: "{#ShellExtName}"; Flags: uninsdeletekey
Root: HKLM32; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}\InprocServer32"; ValueType: string; ValueName: ""; ValueData: "{app}\7-zip32.dll"
Root: HKLM32; Subkey: "Software\Classes\CLSID\{#ShellExtClsid}\InprocServer32"; ValueType: string; ValueName: "ThreadingModel"; ValueData: "Apartment"

; --- classic ("Show more options") context menu handlers ---
; Key names match k_KeyPostfix_* in CPP\7zip\UI\Explorer\RegistryContextMenu.cpp,
; so the file manager's Options > 7-Zip++ page stays in sync with what is here.
Root: HKLM; Subkey: "Software\Classes\*\shellex\ContextMenuHandlers\{#AppName}";         ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM; Subkey: "Software\Classes\Directory\shellex\ContextMenuHandlers\{#AppName}"; ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM; Subkey: "Software\Classes\Folder\shellex\ContextMenuHandlers\{#AppName}";    ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM; Subkey: "Software\Classes\Directory\shellex\DragDropHandlers\{#AppName}";    ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM; Subkey: "Software\Classes\Drive\shellex\DragDropHandlers\{#AppName}";        ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy

Root: HKLM32; Subkey: "Software\Classes\*\shellex\ContextMenuHandlers\{#AppName}";         ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM32; Subkey: "Software\Classes\Directory\shellex\ContextMenuHandlers\{#AppName}"; ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM32; Subkey: "Software\Classes\Folder\shellex\ContextMenuHandlers\{#AppName}";    ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM32; Subkey: "Software\Classes\Directory\shellex\DragDropHandlers\{#AppName}";    ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy
Root: HKLM32; Subkey: "Software\Classes\Drive\shellex\DragDropHandlers\{#AppName}";        ValueType: string; ValueName: ""; ValueData: "{#ShellExtClsid}"; Flags: uninsdeletekey; Tasks: ctxlegacy

; --- approved shell extensions ---
Root: HKLM;   Subkey: "Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved"; ValueType: string; ValueName: "{#ShellExtClsid}"; ValueData: "{#ShellExtName}"; Flags: uninsdeletevalue; Tasks: ctxlegacy
Root: HKLM32; Subkey: "Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved"; ValueType: string; ValueName: "{#ShellExtClsid}"; ValueData: "{#ShellExtName}"; Flags: uninsdeletevalue; Tasks: ctxlegacy

[Run]
; Trust the sparse package's signing certificate, then register the package.
; Sideloaded MSIX packages must be signed by a certificate the machine trusts;
; TrustedPeople is the store Windows documents for this.
Filename: "{sys}\certutil.exe"; Parameters: "-addstore TrustedPeople ""{app}\7-Zip++.cer"""; \
    StatusMsg: "Trusting the {#AppName} package certificate..."; \
    Flags: runhidden waituntilterminated; Tasks: ctxwin11

Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; \
    Parameters: "-NoProfile -ExecutionPolicy Bypass -Command ""Add-AppxPackage -Path '{app}\7-Zip++.msix' -ExternalLocation '{app}'"""; \
    StatusMsg: "Registering the Windows 11 context menu..."; \
    Flags: runhidden waituntilterminated; Tasks: ctxwin11

; Windows does not allow an installer to silently seize a file type that the
; user has already assigned to another program (the protected UserChoice). The
; ProgIDs and Capabilities registered above make {#AppName} a candidate; this
; opens the Default Apps page so the user can finish the job in the system UI.
; Launched through explorer.exe so Settings opens de-elevated, in the user's
; own context where the default actually lives.
Filename: "{win}\explorer.exe"; Parameters: "ms-settings:defaultapps"; \
    Description: "Set {#AppName} as the default archive handler (opens Windows Default Apps)"; \
    Flags: nowait postinstall skipifsilent; Check: AnyAssocSelected

Filename: "{app}\7zFM.exe"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Remove the sparse package registration before the files go away.
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; \
    Parameters: "-NoProfile -ExecutionPolicy Bypass -Command ""Get-AppxPackage -Name 'KCORP.7ZipPlusPlus' | Remove-AppxPackage"""; \
    Flags: runhidden waituntilterminated; RunOnceId: "RemoveSparsePackage"

[Code]
const
  SHCNE_ASSOCCHANGED = $08000000;
  SHCNF_IDLIST       = $0000;

procedure SHChangeNotify(wEventId: Integer; uFlags: Cardinal; dwItem1, dwItem2: Cardinal);
  external 'SHChangeNotify@shell32.dll stdcall';

function IsWindows11: Boolean;
var
  V: TWindowsVersion;
begin
  GetWindowsVersionEx(V);
  { Windows 11 reports 10.0 with a build number of 22000 or higher. The modern
    context menu extension point does not exist before that. }
  Result := (V.Major > 10) or ((V.Major = 10) and (V.Build >= 22000));
end;

{ Writes the application-capabilities header once: the RegisteredApplications
  pointer and the human-readable name Windows shows in Default Apps. Per
  extension entries are added by AssociateExt. This is the modern registration
  that makes {#AppName} show up as a choosable default. }
procedure RegisterCapabilitiesHeader;
begin
  RegWriteStringValue(HKEY_LOCAL_MACHINE, 'Software\{#AppName}\Capabilities',
      'ApplicationName', '{#AppName}');
  RegWriteStringValue(HKEY_LOCAL_MACHINE, 'Software\{#AppName}\Capabilities',
      'ApplicationDescription', '{#AppName} - a 7-Zip fork with a built-in dark theme.');
  RegWriteStringValue(HKEY_LOCAL_MACHINE, 'Software\RegisteredApplications',
      '{#AppName}', 'Software\{#AppName}\Capabilities');
end;

{ Registers one extension for 7-Zip++:
    - the ProgID and its open command + icon (Software\Classes),
    - the .ext -> ProgID default (takes effect only where the user has no
      existing default for that type), and
    - the Capabilities\FileAssociations entry that lists the type under this
      application in the Default Apps UI.
  Mirrors what NRegistryAssoc::AddShellExtensionInfo writes from
  Tools > Options > System. }
procedure AssociateExt(const Ext: String; IconIndex: Integer);
var
  ProgId, ClassesKey, ProgKey: String;
begin
  ProgId := '7-ZipPP.' + Ext;
  ClassesKey := 'Software\Classes';
  ProgKey := ClassesKey + '\' + ProgId;

  RegWriteStringValue(HKEY_LOCAL_MACHINE, ProgKey, '', Uppercase(Ext) + ' Archive');
  RegWriteStringValue(HKEY_LOCAL_MACHINE, ProgKey + '\DefaultIcon', '',
      ExpandConstant('{app}\7z.dll') + ',' + IntToStr(IconIndex));
  RegWriteStringValue(HKEY_LOCAL_MACHINE, ProgKey + '\shell', '', '');
  RegWriteStringValue(HKEY_LOCAL_MACHINE, ProgKey + '\shell\open', '', '');
  RegWriteStringValue(HKEY_LOCAL_MACHINE, ProgKey + '\shell\open\command', '',
      '"' + ExpandConstant('{app}\7zFM.exe') + '" "%1"');

  { .ext -> ProgID: honoured on systems with no existing user choice. }
  RegWriteStringValue(HKEY_LOCAL_MACHINE, ClassesKey + '\.' + Ext, '', ProgId);

  { Capabilities entry: makes the type selectable under {#AppName} in Default Apps. }
  RegWriteStringValue(HKEY_LOCAL_MACHINE, 'Software\{#AppName}\Capabilities\FileAssociations',
      '.' + Ext, ProgId);
end;

{ Removes an association, but only if it still points at us - if the user has
  since pointed the extension somewhere else, leave their choice alone. }
procedure UnassociateExt(const Ext: String);
var
  ProgId, ClassesKey, Current: String;
begin
  ProgId := '7-ZipPP.' + Ext;
  ClassesKey := 'Software\Classes';

  if RegQueryStringValue(HKEY_LOCAL_MACHINE, ClassesKey + '\.' + Ext, '', Current) then
    if CompareText(Current, ProgId) = 0 then
      RegDeleteKeyIncludingSubkeys(HKEY_LOCAL_MACHINE, ClassesKey + '\.' + Ext);

  RegDeleteKeyIncludingSubkeys(HKEY_LOCAL_MACHINE, ClassesKey + '\' + ProgId);
  RegDeleteValue(HKEY_LOCAL_MACHINE, 'Software\{#AppName}\Capabilities\FileAssociations', '.' + Ext);
end;

procedure AssociateGroup(const Exts: String; const Indices: String);
var
  ExtList, IdxList: TStringList;
  I: Integer;
begin
  ExtList := TStringList.Create;
  IdxList := TStringList.Create;
  try
    ExtList.CommaText := Exts;
    IdxList.CommaText := Indices;
    for I := 0 to ExtList.Count - 1 do
      AssociateExt(ExtList[I], StrToInt(IdxList[I]));
  finally
    IdxList.Free;
    ExtList.Free;
  end;
end;

procedure UnassociateGroup(const Exts: String);
var
  ExtList: TStringList;
  I: Integer;
begin
  ExtList := TStringList.Create;
  try
    ExtList.CommaText := Exts;
    for I := 0 to ExtList.Count - 1 do
      UnassociateExt(ExtList[I]);
  finally
    ExtList.Free;
  end;
end;

{ The extension groups offered on the Tasks page. The icon index of each
  extension is the one 7-Zip itself uses, taken from resource 100 of 7z.dll. }
function TarExts: String;  begin Result := 'tar,gz,tgz,tpz,bz2,bzip2,tbz2,tbz,xz,txz,zst,tzst,lzma'; end;
function TarIdx:  String;  begin Result := '13,14,14,14,2,2,2,2,23,23,26,26,16'; end;

function MoreExts: String; begin Result := 'cab,iso,arj,lzh,lha,z,taz,rpm,deb,cpio,wim,swm,esd,001,vhd,vhdx,dmg,hfs,xar,squashfs,apfs,fat,ntfs'; end;
function MoreIdx:  String; begin Result := '7,8,4,6,6,5,5,10,11,12,15,15,15,9,20,20,17,18,19,24,25,21,22'; end;

{ True if the user asked to associate any archive type. Gates the Default Apps
  prompt on the final page. }
function AnyAssocSelected: Boolean;
begin
  Result :=
    WizardIsTaskSelected('assoc\c7z')  or
    WizardIsTaskSelected('assoc\czip') or
    WizardIsTaskSelected('assoc\crar') or
    WizardIsTaskSelected('assoc\ctar') or
    WizardIsTaskSelected('assoc\cmore');
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Changed: Boolean;
begin
  if CurStep <> ssPostInstall then
    Exit;

  Changed := False;

  if WizardIsTaskSelected('assoc\c7z')  then begin AssociateExt('7z', 0);   Changed := True; end;
  if WizardIsTaskSelected('assoc\czip') then begin AssociateExt('zip', 1);  Changed := True; end;
  if WizardIsTaskSelected('assoc\crar') then begin AssociateExt('rar', 3);  Changed := True; end;
  if WizardIsTaskSelected('assoc\ctar') then begin AssociateGroup(TarExts, TarIdx);   Changed := True; end;
  if WizardIsTaskSelected('assoc\cmore') then begin AssociateGroup(MoreExts, MoreIdx); Changed := True; end;

  if Changed then
  begin
    RegisterCapabilitiesHeader;
    SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, 0, 0);
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usUninstall then
    Exit;

  UnassociateExt('7z');
  UnassociateExt('zip');
  UnassociateExt('rar');
  UnassociateGroup(TarExts);
  UnassociateGroup(MoreExts);

  { Drop the application-capabilities registration. }
  RegDeleteValue(HKEY_LOCAL_MACHINE, 'Software\RegisteredApplications', '{#AppName}');
  RegDeleteKeyIncludingSubkeys(HKEY_LOCAL_MACHINE, 'Software\{#AppName}\Capabilities');

  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, 0, 0);
end;
