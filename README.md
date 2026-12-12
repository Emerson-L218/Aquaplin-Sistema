# AquaPlin Sistemas

Plataforma de gestão da AquaPlin Serviços em Piscinas: programa instalado no Windows (central do
escritório) e aplicativo Android do técnico, com o mesmo banco de dados, os mesmos cadastros e os
mesmos identificadores.

- Documento principal do projeto: [docs/00-DOCUMENTO-PRINCIPAL.md](docs/00-DOCUMENTO-PRINCIPAL.md)
- Diagnóstico e planejamento da 1ª etapa: [docs/01-DIAGNOSTICO-E-PLANEJAMENTO.md](docs/01-DIAGNOSTICO-E-PLANEJAMENTO.md)
- Layout de referência: [docs/referencias/layout-referencia.png](docs/referencias/layout-referencia.png) (sem a imagem da piscina)

## Situação

Versão 0.14.1: dosagem pelo volume da piscina (dose do produto sugere a quantidade no serviço); na 0.14.0, base do Financeiro; na 0.13.3, CNPJ preenche o cadastro, sugestões ao digitar, atalhos de teclado e reajuste de mensalidades em lote; na 0.13.2, rota do dia no celular (botão Atendido), repetir último serviço e botões Ligar/WhatsApp/Mapa; na 0.13.1, atualização do sistema com um clique; na 0.13.0, dias de atendimento e mensalidade com histórico na ficha do cliente (após a Entrega 11, que concluiu a 1ª etapa) — a documentação completa está em [docs/](docs/).

## Estrutura

```
packages/aquaplin_core/   núcleo em Dart: banco (drift/SQLite), permissões, auditoria, módulos
apps/aquaplin/            aplicativo Flutter (Windows = central; Android = técnico)
  instalador/             script do instalador Windows (Inno Setup)
docs/                     documentação e referências (planilha de produtos, logotipos)
.github/workflows/        testes automáticos e geração do instalador e do APK
```

## Documentação

| Documento | Conteúdo |
|---|---|
| [02-PENDENCIAS](docs/02-PENDENCIAS.md) | Pendências e melhorias futuras |
| [03-RELATORIO-DE-TESTES](docs/03-RELATORIO-DE-TESTES.md) | Testes da Fase 4 e critérios de conclusão |
| [04-ARQUITETURA](docs/04-ARQUITETURA.md) | Arquitetura implementada |
| [05-BANCO-DE-DADOS](docs/05-BANCO-DE-DADOS.md) | Estrutura do banco (gerada do banco real) |
| [06-FUNCIONALIDADES](docs/06-FUNCIONALIDADES.md) | Funcionalidades e permissões |
| [07-INSTALACAO-WINDOWS](docs/07-INSTALACAO-WINDOWS.md) | Instalar e atualizar no computador |
| [08-INSTALACAO-ANDROID](docs/08-INSTALACAO-ANDROID.md) | Instalar e atualizar no celular |
| [09-BACKUP-E-RESTAURACAO](docs/09-BACKUP-E-RESTAURACAO.md) | Backup e restauração |
| [10-SINCRONIZACAO](docs/10-SINCRONIZACAO.md) | Procedimento de sincronização |
| [11-MANUAL-DE-USO](docs/11-MANUAL-DE-USO.md) | Manual básico de utilização |

Os instaladores (`AquaPlin-Sistemas-Setup-<versão>.exe` e
`AquaPlin-Tecnico-<versão>.apk`) são publicados na aba **Releases** a cada
versão.

## Desenvolvimento

Requer Flutter 3.50 (Dart 3.14).

```bash
cd packages/aquaplin_core
dart pub get
dart run build_runner build   # após alterar tabelas do banco
dart run tool/gerar_doc_banco.dart > ../../docs/05-BANCO-DE-DADOS.md
dart test

cd ../../apps/aquaplin
flutter test
flutter run -d windows        # ou: flutter build windows --release
```
