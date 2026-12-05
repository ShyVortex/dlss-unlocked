#define MyAppName "DLSS Unlocked"
#define MyAppVersion "1.0.0.0"
#define MyAppPublisher "ShyVortex"
#define MyAppExeName "my-game.exe"

[Setup]
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName=c:\games\my-game\bin\x64
DisableProgramGroupPage=yes
DirExistsWarning=no
LicenseFile=DLSS for NVIDIA - License.rtf
; Remove the following line to run in administrative install mode (install for all users.)
PrivilegesRequired=lowest
OutputBaseFilename=dlss-unlocked-setup-1.0.0.0
AppendDefaultDirName=no
; -------------------------------------------------------------------------------------------------------------------------------------------------------------------------
; Compression type is very important here, bzip/9 is the safest one in regards to false positives, lzma2 on the other hand triggers some AVs, but reduce the file size by 50%
;Compression=bzip/9
Compression=lzma2
; -------------------------------------------------------------------------------------------------------------------------------------------------------------------------
InternalCompressLevel=ultra
LZMADictionarySize=231072
LZMAUseSeparateProcess=yes
LZMANumFastBytes=200
SolidCompression=no
WizardStyle=modern
UsePreviousAppDir=no
InfoBeforeFile=DLSS Unlocked Intro.rtf
EnableDirDoesntExistWarning=yes
Uninstallable=yes
RestartApplications=no
RestartIfNeededByRun=no
TerminalServicesAware=no
CreateUninstallRegKey=no
LanguageDetectionMethod=none
; -------------------------------------------------------------------------------------------------------------------------------------------------------------------------
; Some AVs do not like InnoSetup in x64 configuration...
;ArchitecturesAllowed=x64
;ArchitecturesInstallIn64BitMode=x64
; -------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CloseApplications=no

[Types]
Name: "full"; Description: "Preferred installation (dxgi.dll + OptiScaler + Frame Gen)"
Name: "custom"; Description: "Custom installation"; Flags: iscustom

[Components]
Name: mainfiles; Description: Main entry point proxy; Types: full custom
Name: mainfiles/dlldxgi; Description: Install as dxgi.dll (preferred for DirectX 11/12 & RE Engine); Types: full custom; Flags: exclusive
Name: mainfiles/dllversion; Description: Install as version.dll (alternative hook / ReShade compatible); Types: custom; Flags: exclusive
Name: mainfiles/dllwinmm; Description: Install as winmm.dll (alternative hook); Types: custom; Flags: exclusive
Name: mainfiles/asiversion; Description: Install as ASI plugin (in plugins/ folder); Types: custom; Flags: exclusive

Name: core; Description: Install OptiScaler-NR-PreSR-MFG core, upscaler and neural rendering components; Flags: fixed; Types: full custom
Name: streamline; Description: "NVIDIA Streamline 2.14.16 (recommended for DLSS 5 & MFG)"; Types: full custom; Flags: checkablealone
Name: sm86srrr; Description: "RTX 20/30 DLSS Super Resolution / Ray Reconstruction acceleration files (~186 MB, pick a mode in the OptiScaler menu)"
Name: optional; Description: Install optional troubleshooting files; Types: custom
Name: optional/regentries; Description: Signature check override registry scripts; Types: custom
Name: optional/fgdebug; Description: Debug INI configuration for DLSSG-to-FSR3; Types: custom
Name: optional/repatch; Description: "Patch REFramework (fixes XeFG issues)"; Types: custom; Flags: checkablealone dontinheritcheck

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]

[Files]
; 1. Root files ({app}): Proxy DLL, OptiScaler.ini, nvngx.dll_dlssnr.dll
Source: "Dll version\OptiScaler.dll"; DestDir: "{app}"; DestName: "version.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllversion
Source: "Dll version\dlss-unlocked-upscaler.dll"; DestDir: "{app}"; DestName: "version.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllversion
Source: "Dll version\version.dll"; DestDir: "{app}"; DestName: "version.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllversion

Source: "Dll version\OptiScaler.dll"; DestDir: "{app}"; DestName: "winmm.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllwinmm
Source: "Dll version\dlss-unlocked-upscaler.dll"; DestDir: "{app}"; DestName: "winmm.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllwinmm
Source: "Dll version\version.dll"; DestDir: "{app}"; DestName: "winmm.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dllwinmm

Source: "Dll version\OptiScaler.dll"; DestDir: "{app}"; DestName: "dxgi.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dlldxgi
Source: "Dll version\dlss-unlocked-upscaler.dll"; DestDir: "{app}"; DestName: "dxgi.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dlldxgi
Source: "Dll version\version.dll"; DestDir: "{app}"; DestName: "dxgi.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/dlldxgi

Source: "Dll version\OptiScaler.dll"; DestDir: "{app}\plugins"; DestName: "dlss-unlocked.asi"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/asiversion
Source: "Dll version\dlss-unlocked-upscaler.dll"; DestDir: "{app}\plugins"; DestName: "dlss-unlocked.asi"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/asiversion
Source: "Dll version\version.dll"; DestDir: "{app}\plugins"; DestName: "dlss-unlocked.asi"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: mainfiles/asiversion

Source: "Dll version\OptiScaler.ini"; DestDir: "{app}"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\nvngx.dll_dlssnr.dll"; DestDir: "{app}"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\nvngx_dlssnr.dll"; DestDir: "{app}"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core

; 2. OptiScaler subdirectory files ({app}\OptiScaler): DLSS Enabler Headless (MFG), DLSSG mod, upscalers, companion DLLs
Source: "Dll version\dlss-enabler.asi"; DestDir: "{app}\OptiScaler"; DestName: "dlss-enabler-headless.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "SM86\smooth-motion.asi"; DestDir: "{app}\OptiScaler"; DestName: "nvsmooth30.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\nvsmooth30.dll"; DestDir: "{app}\OptiScaler"; DestName: "nvsmooth30.dll"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "DLLSG mod\dlssg_to_fsr3_amd_is_better.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\nvngx.ini"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core

; Upscaler and runtime companion DLLs
Source: "Dll version\amd_fidelityfx_dx12.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\amd_fidelityfx_framegeneration_dx12.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\amd_fidelityfx_loader_dx12.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\amd_fidelityfx_upscaler_dx12.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\amd_fidelityfx_vk.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\libxess.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\libxess_dx11.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\libxess_fg.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\libxell.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\D3D12Core.dll"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\nvfp4\*"; DestDir: "{app}\OptiScaler\nvfp4"; Flags: ignoreversion overwritereadonly recursesubdirs skipifsourcedoesntexist; Components: core

; Signature check overrides and optional debug configs
Source: "DLLSG mod\DisableNvidiaSignatureChecks.reg"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core optional/regentries
Source: "DLLSG mod\RestoreNvidiaSignatureChecks.reg"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core optional/regentries
Source: "DLLSG mod\dlssg_to_fsr3.ini"; DestDir: "{app}\OptiScaler"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: optional/fgdebug

; Patched REFramework for XeFG ({app}\dinput8.dll)
Source: "REPatch\dinput8.dll"; DestDir: "{app}"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: optional/repatch

; Native Turing/Ampere MFG unlocker ({app}\OptiScaler\dlssg_sm86)
Source: "Dll version\dlssg_sm86\*"; DestDir: "{app}\OptiScaler\dlssg_sm86"; Flags: ignoreversion overwritereadonly recursesubdirs skipifsourcedoesntexist; Components: core
; Optional RTX 20/30 DLSS SR / RR acceleration files of dlssg_sm86 (sdli1995 0.4.3+): NVIDIA DLSS / DLSS-D snippets and INT8 kernels.
; OptiScaler (v0.10.5+) offers DLSS SR / RR Acceleration in its menu only when these are present.
Source: "Dll version\dlssg_sm86_srrr\*"; DestDir: "{app}\OptiScaler\dlssg_sm86\dlssg_sm86"; Flags: ignoreversion overwritereadonly recursesubdirs skipifsourcedoesntexist; Components: sm86srrr

; 3. NVIDIA Streamline ({app}\OptiScaler\streamline)
Source: "Dll version\streamline\*"; DestDir: "{app}\OptiScaler\streamline"; Excludes: "development\*"; Flags: ignoreversion overwritereadonly recursesubdirs skipifsourcedoesntexist; Components: streamline

; 4. Licenses ({app}\Licenses)
Source: "Licenses\*"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "DLLSG mod\READ ME.txt"; DestDir: "{app}\Licenses"; DestName: "READ ME (DLSSG to FSR3 mod).txt"; Flags: ignoreversion overwritereadonly; Components: core
Source: "Dll version\XeSS_LICENSE.txt"; DestDir: "{app}\Licenses"; DestName: "XESS LICENSE.txt"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\FidelityFX_LICENSE.md"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\FidelityFX_v2_LICENSE.md"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\DirectX_LICENSE.txt"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\RenoDX_ATTRIBUTION.txt"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\dlssg_sm86\THIRD_PARTY_NOTICES.txt"; DestDir: "{app}\Licenses"; DestName: "dlssg_sm86_THIRD_PARTY_NOTICES.txt"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Licenses\REFramework_LICENSE.txt"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core
Source: "Dll version\REFramework_LICENSE.txt"; DestDir: "{app}\Licenses"; Flags: ignoreversion overwritereadonly skipifsourcedoesntexist; Components: core

[InstallDelete]
; Ensure D3D12Core.dll is not duplicated in D3D12_OptiScaler subfolder
Type: files; Name: "{app}\OptiScaler\D3D12_OptiScaler\D3D12Core.dll"
Type: dirifempty; Name: "{app}\OptiScaler\D3D12_OptiScaler"

[Icons]

[Run]
Filename: "{app}\Licenses\DISCLAIMER.txt"; Description: "View the DLSS Unlocked Disclaimer and Licenses"; Flags: postinstall shellexec skipifsilent unchecked
Filename: "{app}\OptiScaler.ini"; Description: "Edit the configuration file (optional)"; Flags: postinstall shellexec skipifsilent unchecked

[Code]
procedure CleanAndConfigureOptiScalerIni(const FilePath: String);
var
  Lines, NewLines: TArrayOfString;
  I, Count: Integer;
  LineTrim, CurrentSection: String;
  Modified: Boolean;
begin
  if not FileExists(FilePath) then Exit;
  if not LoadStringsFromFile(FilePath, Lines) then Exit;
  Modified := False;
  CurrentSection := '';
  Count := 0;
  SetArrayLength(NewLines, GetArrayLength(Lines));

  for I := 0 to GetArrayLength(Lines) - 1 do
  begin
    LineTrim := Trim(Lines[I]);
    if (Length(LineTrim) > 2) and (LineTrim[1] = '[') and (LineTrim[Length(LineTrim)] = ']') then
    begin
      CurrentSection := Uppercase(Copy(LineTrim, 2, Length(LineTrim) - 2));
    end;

    // Remove rogue AmpereMfgUnlock placed outside [DLSSG] (e.g. from previous installer versions)
    if (Pos('AmpereMfgUnlock=', LineTrim) = 1) and (CurrentSection <> 'DLSSG') then
    begin
      Modified := True;
      Continue;
    end;

    // Ensure MfgUnlock=true under [DLSSG]. MfgUnlocker stays auto: OptiScaler picks the RTX 40 unlock
    // or the RTX 20/30 unlocker from the GPU and enters External FG mode by itself for RTX 20/30.
    // External= is left as shipped: forcing it true would stop the RTX 40 unlock.
    if (Pos('MfgUnlock=', LineTrim) = 1) and (CurrentSection = 'DLSSG') then
    begin
      if LineTrim <> 'MfgUnlock=true' then
      begin
        Lines[I] := 'MfgUnlock=true';
        Modified := True;
      end;
    end;

    NewLines[Count] := Lines[I];
    Count := Count + 1;
  end;

  if Modified then
  begin
    SetArrayLength(NewLines, Count);
    SaveStringsToFile(FilePath, NewLines, False);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  IniPath: String;
begin
  if CurStep = ssPostInstall then
  begin
    IniPath := ExpandConstant('{app}\OptiScaler.ini');
    CleanAndConfigureOptiScalerIni(IniPath);
  end;
end;
