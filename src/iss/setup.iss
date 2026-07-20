; Installer script for "Angualr+Tauri Sample".
; See .claude/rules/installer-spec.md for the application/installer
; specification this script implements.

#define MyAppName "Angualr+Tauri Sample"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "Mitsuru Takahashi"
#define MyAppExeName "angular_tauri_sample.exe"

[Setup]
AppId={{5C6B6E9C-6E9D-4E8B-9F6F-8B7B8E9B6B01}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
; The payload is a 64-bit application; install it as a native 64-bit app
; so {autopf} resolves to "Program Files" rather than "Program Files (x86)".
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DefaultDirName={autopf}\mitsu\angular_tauri_sample
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=..\..\output
OutputBaseFilename=AngularTauriSampleInstaller
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Signing the generated installer is out of scope for this POC; see README.md.

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"; LicenseFile: "..\eula\eula_en.txt"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"; LicenseFile: "..\eula\eula_ja.txt"
Name: "chinesesimplified"; MessagesFile: "compiler:Default.isl,..\lang\ChineseSimplified.isl"; LicenseFile: "..\eula\eula_zh.txt"

[Files]
Source: "..\..\payload\angular_tauri_sample.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
