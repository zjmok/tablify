; Inno Setup 脚本 — md_tools Windows 安装包
;
; 使用方式:
;   iscc /dAppVersion=1.0.0 /dMySourcePath="build\windows\x64\runner\Release" tool\md_tools.iss
;
; 或在 release_installer.dart 中自动调用。

; ── 通过 iscc 命令行 /d 注入的值 ──
; AppVersion    : 版本号，如 1.0.0
; MySourcePath  : Flutter build 产物路径

#define MyAppName "md_tools"
#define MyAppExeName "md_tools.exe"
#define MyAppPublisher "md_tools"

[Setup]
AppName={#MyAppName}
AppVersion={#AppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir={#ProjectRoot}\release
OutputBaseFilename=md_tools-windows-x64-setup
SourceDir={#MySourcePath}
SetupIconFile={#ProjectRoot}\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma
SolidCompression=yes
DisableProgramGroupPage=yes

[Files]
; 递归包含构建产物目录下所有文件
Source: "*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"

[Run]
; 安装完成后可选启动程序
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
