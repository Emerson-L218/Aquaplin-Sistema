# AquaPlin Sistemas

Plataforma de gestão da AquaPlin Serviços em Piscinas: programa instalado no Windows (central do
escritório) e aplicativo Android do técnico, com o mesmo banco de dados, os mesmos cadastros e os
mesmos identificadores.

- Documento principal do projeto: [docs/00-DOCUMENTO-PRINCIPAL.md](docs/00-DOCUMENTO-PRINCIPAL.md)
- Diagnóstico e planejamento da 1ª etapa: [docs/01-DIAGNOSTICO-E-PLANEJAMENTO.md](docs/01-DIAGNOSTICO-E-PLANEJAMENTO.md)
- Layout de referência: [docs/referencias/layout-referencia.png](docs/referencias/layout-referencia.png) (sem a imagem da piscina)

## Situação

Entrega 10 (aplicativo Android do técnico e sincronização pelo Wi-Fi do escritório) — veja a seção 2.8 do planejamento para as próximas entregas.

## Estrutura

```
packages/aquaplin_core/   núcleo em Dart: banco (drift/SQLite), permissões, auditoria, módulos
apps/aquaplin/            aplicativo Flutter (Windows = central; Android = técnico)
  instalador/             script do instalador Windows (Inno Setup)
docs/                     documentação e referências (planilha de produtos, logotipos)
.github/workflows/        testes automáticos e geração do instalador e do APK
```

## Instalação (usuário)

Cada execução do GitHub Actions (aba **Actions** → "Testes e builds") gera:

- `AquaPlin-Sistemas-Windows-<versão>` → `AquaPlin-Sistemas-Setup-<versão>.exe` (instalador Windows);
- `AquaPlin-Tecnico-Android` → `app-release.apk`.

O instalador ainda não é assinado digitalmente, então o Windows pode mostrar o aviso do SmartScreen:
clique em **Mais informações → Executar assim mesmo**. Os dados ficam em
`%APPDATA%\br.com.aquaplin\aquaplin\aquaplin.sqlite` e não são apagados ao atualizar ou desinstalar.

O programa é instalado sempre em `C:\Arquivos de Programas\AquaPlin Sistemas` (fora de pastas
sincronizadas como o OneDrive, que travam arquivos durante a atualização). Para atualizar, basta
executar o instalador novo: ele fecha o AquaPlin, se estiver aberto, e remove a cópia antiga que
tenha sido instalada em outra pasta, sem tocar nos dados nem nos outros arquivos dessa pasta.

## Desenvolvimento

Requer Flutter 3.50 (Dart 3.14).

```bash
cd packages/aquaplin_core
dart pub get
dart run build_runner build   # após alterar tabelas do banco
dart test

cd ../../apps/aquaplin
flutter test
flutter run -d windows        # ou: flutter build windows --release
```
