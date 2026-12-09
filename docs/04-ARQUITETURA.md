# Arquitetura implementada

Situação ao fim da 1ª etapa (versão 0.11.0, Entrega 11). Complementa o
`00-DOCUMENTO-PRINCIPAL.md` e o `01-DIAGNOSTICO-E-PLANEJAMENTO.md`, sem
mudar as decisões de lá.

## Visão geral

```
AquaPlin Sistemas
├── Programa do escritório (Windows, instalado)  ← central
│   ├── Banco de dados central: aquaplin.sqlite (SQLite) + pasta anexos\ + backups\
│   ├── Gestão: clientes, piscinas, equipamentos, produtos, estoque, serviços
│   ├── Relatórios de consumo (só administrador)
│   └── Servidor de sincronização (porta 47321, só rede local)
│            ▲  Wi-Fi do escritório (dados cifrados, sem internet)
│            ▼
└── Aplicativo do técnico (Android) ← trabalha sem rede
    └── Banco local com uma cópia dos dados + fila do que foi feito no celular
```

Os dois aplicativos são **o mesmo código** (Flutter) e usam o **mesmo núcleo**
(`packages/aquaplin_core`, em Dart puro). Não há um banco separado por
módulo: todos os módulos usam as mesmas tabelas, os mesmos cadastros e os
mesmos identificadores.

## Camadas

| Camada | Onde | O que faz |
|---|---|---|
| Banco | `aquaplin_core/lib/src/banco` | Tabelas (drift/SQLite), migrações numeradas (esquema 1 → 8), colunas padrão, catálogo de perfis/permissões/módulos |
| Regras (serviços do núcleo) | `aquaplin_core/lib/src/<módulo>` | Toda regra de negócio: validações, cálculos (volume, consumo elétrico, duração de estoque), permissões, auditoria. As telas nunca gravam direto no banco |
| Segurança | `aquaplin_core/lib/src/seguranca` | Senhas Argon2id, sessões, bloqueio após 5 tentativas, permissões por perfil + exceções por usuário (conferidas **no núcleo**, não só na tela) |
| Sincronização | `aquaplin_core/lib/src/sincronizacao` | Fila do celular, cifra AES-256-GCM, pareamento por código, servidor HTTP (shelf) no PC, cliente no celular |
| Telas | `apps/aquaplin/lib` | Flutter (Material). No Windows: janela no layout de referência. No Android: telas próprias do técnico |
| Instaladores | `apps/aquaplin/instalador`, `.github/workflows/build.yml` | Inno Setup (Windows) e APK assinado (Android), gerados automaticamente a cada versão |

## Decisões que garantem os critérios do documento

- **Identificador único (UUID v7)** em todo registro, criado no PC ou no
  celular. A mesma operação enviada duas vezes chega com o mesmo ID e é
  ignorada: não há lançamento duplicado.
- **Estoque por movimentações**: compras, aplicações, perdas e ajustes são
  lançamentos com lotes (FIFO por validade). O saldo é calculado, nunca
  digitado. Saída maior que o saldo não deixa o estoque negativo: vira uma
  pendência para o administrador.
- **Nada é apagado**: exclusão é lógica (`excluido_em`), clientes são
  arquivados e reativados com o mesmo código, compras antigas ficam
  preservadas, e a tabela `auditoria` guarda quem mudou o quê e quando.
- **Permissões no núcleo**: cada serviço confere a permissão de quem
  executa (`ServicoPermissoes.exigir`). Relatórios de consumo e valores de
  compra são bloqueados também nos dados enviados ao celular.
- **Módulos futuros**: o `registro_modulos.dart` já lista Agenda, Ordens de
  Serviço, Orçamentos, Financeiro etc. como "futuros". Um módulo novo entra
  acrescentando tabelas (nova migração) e telas, sem reconstruir o sistema.
- **Atualização segura**: antes de migrar o banco para um esquema novo, o
  programa guarda uma cópia (`backups\pre-migracao-…`).

## Tecnologias

Flutter 3.50 / Dart 3.14, drift (SQLite), Riverpod, shelf + http
(sincronização), cryptography (AES-GCM, PBKDF2), argon2 (senhas), Inno Setup
(instalador), GitHub Actions (testes e builds). Todas gratuitas.
