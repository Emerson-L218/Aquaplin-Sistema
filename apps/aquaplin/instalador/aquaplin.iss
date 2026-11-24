; Instalador Windows do AquaPlin Sistemas (Inno Setup 6 — gratuito).
; Gerado pelo GitHub Actions; para gerar localmente:
;   flutter build windows --release
;   iscc /DVersao=0.1.0 instalador\aquaplin.iss

#ifndef Versao
  #define Versao "0.1.0"
#endif

[Setup]
AppId={{B5CDFA5F-E5B7-422F-AA8C-08E9412FA468}
AppName=AquaPlin Sistemas
AppVersion={#Versao}
AppVerName=AquaPlin Sistemas {#Versao}
AppPublisher=AquaPlin Serviços em Piscinas
DefaultDirName={autopf}\AquaPlin Sistemas
DefaultGroupName=AquaPlin Sistemas
DisableProgramGroupPage=yes
OutputDir=..\build\instalador
OutputBaseFilename=AquaPlin-Sistemas-Setup-{#Versao}
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\aquaplin.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
; Os dados ficam em %APPDATA% e NÃO são removidos ao desinstalar ou atualizar.

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na área de trabalho"; GroupDescription: "Atalhos:"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\AquaPlin Sistemas"; Filename: "{app}\aquaplin.exe"
Name: "{autodesktop}\AquaPlin Sistemas"; Filename: "{app}\aquaplin.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\aquaplin.exe"; Description: "Abrir o AquaPlin Sistemas"; Flags: nowait postinstall skipifsilent
