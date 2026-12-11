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
; O programa vai sempre para Arquivos de Programas. Pastas sincronizadas
; (OneDrive, Google Drive) travam arquivos e impedem a atualização.
DisableDirPage=yes
UsePreviousAppDir=no
; O AquaPlin aberto é fechado antes de copiar os arquivos (ver [Code]).
CloseApplications=yes
RestartApplications=no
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
; Os dados (banco e backups) ficam em %APPDATA%\br.com.aquaplin e NÃO são
; removidos ao desinstalar, atualizar ou mudar a pasta do programa.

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
; Libera a sincronização dos celulares no firewall do Windows: só este
; programa, só a porta 47321 e só aparelhos da rede local (Wi-Fi do escritório).
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""AquaPlin Sincronizacao"""; Flags: runhidden; StatusMsg: "Configurando a sincronização com os celulares..."
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""AquaPlin Sincronizacao"" dir=in action=allow program=""{app}\aquaplin.exe"" protocol=TCP localport=47321 remoteip=localsubnet profile=any"; Flags: runhidden
Filename: "{app}\aquaplin.exe"; Description: "Abrir o AquaPlin Sistemas"; Flags: nowait postinstall skipifsilent
; Atualização pelo botão do programa (instalação silenciosa): abre o
; programa de novo sozinho, já na versão nova, como o usuário normal.
Filename: "{app}\aquaplin.exe"; Flags: nowait runasoriginaluser; Check: WizardSilent

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""AquaPlin Sincronizacao"""; Flags: runhidden; RunOnceId: "RemoverFirewall"

[Code]
const
  ChaveDesinstalacao =
    'Software\Microsoft\Windows\CurrentVersion\Uninstall\{B5CDFA5F-E5B7-422F-AA8C-08E9412FA468}_is1';

function SemBarraFinal(const Pasta: String): String;
begin
  Result := RemoveBackslashUnlessRoot(Lowercase(Trim(Pasta)));
end;

{ Fecha o AquaPlin, se ainda estiver aberto. Os dados já gravados ficam
  no banco; nada é perdido. }
procedure FecharAquaplin;
var
  Codigo: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM aquaplin.exe /T', '',
    SW_HIDE, ewWaitUntilTerminated, Codigo);
  Sleep(1500);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM aquaplin.exe /T', '',
    SW_HIDE, ewWaitUntilTerminated, Codigo);
end;

{ Versões antigas podiam ter sido instaladas em outra pasta (por exemplo,
  dentro do OneDrive). Nesse caso, o desinstalador antigo remove somente os
  arquivos do programa que ele mesmo instalou; outros arquivos da pasta e
  os dados em %APPDATA% não são tocados. }
procedure RemoverInstalacaoEmOutraPasta;
var
  PastaAntiga, Desinstalador: String;
  Codigo, Espera: Integer;
begin
  if not RegQueryStringValue(HKLM64, ChaveDesinstalacao, 'InstallLocation', PastaAntiga) then
    exit;
  if SemBarraFinal(PastaAntiga) = SemBarraFinal(ExpandConstant('{app}')) then
    exit;
  if not RegQueryStringValue(HKLM64, ChaveDesinstalacao, 'UninstallString', Desinstalador) then
    exit;
  Desinstalador := RemoveQuotes(Desinstalador);
  if not FileExists(Desinstalador) then
    exit;
  Log('Removendo a instalação antiga em ' + PastaAntiga);
  Exec(Desinstalador, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '',
    SW_HIDE, ewWaitUntilTerminated, Codigo);
  { O desinstalador continua rodando em segundo plano; espera terminar. }
  Espera := 0;
  while RegKeyExists(HKLM64, ChaveDesinstalacao) and (Espera < 60) do
  begin
    Sleep(500);
    Espera := Espera + 1;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  FecharAquaplin;
  RemoverInstalacaoEmOutraPasta;
  Result := '';
end;
