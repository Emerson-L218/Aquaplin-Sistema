# AquaPlin Sistemas — Fase 1 (Diagnóstico) e Fase 2 (Planejamento)

Data: 24/11/2026 · Situação: **aguardando aprovação do Emerson** antes de qualquer código de implementação.
Documento de referência: [`00-DOCUMENTO-PRINCIPAL.md`](00-DOCUMENTO-PRINCIPAL.md).

---

## FASE 1 — DIAGNÓSTICO

### 1.1 Estado atual do repositório

| Item analisado | Resultado |
|---|---|
| Repositório `Emerson-L218/Aquaplin-Sistema` | Existe, mas está **vazio** (nenhum commit, nenhuma branch publicada). |
| Código existente | Nenhum. |
| Banco de dados existente | Nenhum. |
| Dependências / tecnologias já adotadas | Nenhuma. |
| Pastas compartilhadas do projeto | Apenas o print de referência da tela. |
| Referência visual | Print "AquaPlin GESTÃO" (salvo em `docs/referencias/layout-referencia.png`). |

**Conclusão:** não há nada a preservar ou migrar em código. O projeto começa do zero por necessidade
(não por escolha), então a primeira entrega é a fundação técnica. O que existe e deve ser preservado é
o **layout aprovado no print**, que vira a especificação visual da tela principal.

### 1.2 Leitura do print de referência

O print mostra uma janela de programa Windows (barra de título própria, minimizar/maximizar/fechar),
com estes elementos, que serão mantidos:

- **Barra de título azul** com logotipo "AquaPlin GESTÃO" e o slogan "Cuidando da sua piscina o ano todo!".
- **Barra de menus superior**: Cadastro ▾ (Cadastrar Cliente, Histórico), Financeiro, Relatórios,
  Configurações, Ajuda.
- **Barra lateral esquerda**: logotipo, contador "Clientes Cadastrados", status "Sistema Online" e versão
  "v1.0.0". **A foto da piscina será removida**, conforme pedido.
- **Área central dividida em painéis**: "Dados do Cliente", "Piscina" (formato, medidas, volume
  calculado), "Equipamentos do Cliente", com botões "Salvar Cliente" e "Limpar".
- **Histórico do Cliente em abas** (Compras de Produtos, Serviços Extras, Serviços Realizados) com
  lista de compras à esquerda, detalhe da compra no centro e "Serviços e Ocorrências" + "Observações" à direita.

Ajustes necessários para cumprir o documento principal (sem mudar o visual):

1. **Equipamentos**: no print são caixas de seleção (Aquecedor, Gerador de Cloro…). O documento exige
   um registro completo por equipamento (marca, modelo, potência, vários motores etc.). O painel passa a
   ser uma **lista compacta de equipamentos com botão "+ Adicionar"**, mantendo o mesmo lugar e tamanho.
2. **Piscina**: o desenho decorativo da piscina dentro do painel também sai; no lugar entra o
   **seletor de piscina** (quando o cliente tiver mais de uma) e a **memória de cálculo do volume**
   (ex.: `8,00 × 4,00 × 1,40 = 44,80 m³`), que o documento exige que o usuário possa conferir.
3. **Abas do histórico**: ampliadas para as 10 abas do item 10 do documento (as que ainda não têm dados
   mostram lista vazia, nunca dados fictícios).
4. **Menus Financeiro/Agenda/etc.**: o documento proíbe funcionalidades fictícias. Por isso, módulos
   futuros **não aparecem** no menu até existirem (ficam apenas registrados na estrutura interna).
   Nesta etapa o menu terá: **Cadastro** (Clientes, Histórico), **Produtos** (importação/consulta da
   base oficial, só administrador), **Relatórios** (consumo, só administrador), **Configurações**
   (usuários, permissões, backup, sincronização) e **Ajuda** (sobre/versão/manual).
5. **Barra lateral sem a foto**: fica mais estreita e passa a ter **pesquisa rápida de clientes** e a
   lista de resultados, além dos indicadores (clientes ativos por tipo), status de sincronização,
   usuário conectado e versão. Com isso a área de trabalho ganha cerca de 25% de largura útil.

### 1.3 Avaliação de tecnologias (Windows + Android, gratuitas)

Critérios obrigatórios do documento: programa realmente instalável no Windows; app Android offline-first;
**mesma estrutura de dados e mesmos identificadores**; regras de permissão aplicadas na camada de dados;
gratuito/open-source; sem servidor pago obrigatório.

| Opção | Windows instalável | Android offline | Código compartilhado | Observações |
|---|---|---|---|---|
| **Tauri 2 + Rust + React/TypeScript + SQLite** | Sim (instalador .msi/.exe ~10 MB) | Sim (Tauri 2 gera APK) | **Núcleo Rust único** (banco, regras, cálculos, permissões, sincronização) + interface React única com layouts desktop/celular | Interface tipo Word/Excel fácil de fazer com tecnologia web; app leve; tudo open-source (MIT/Apache). Suporte Android mais novo que o do Flutter. |
| **Flutter + Dart + SQLite (drift) — ESCOLHIDO** | Sim | Sim, muito maduro | Um código Dart para tudo | Ótimo no celular; tabelas/grades densas de desktop exigem mais trabalho ou componentes pagos. |
| Electron + React | Sim (instalador ~100 MB) | **Não** (exigiria um 2º app separado) | Parcial | Duplicaria regras de negócio entre duas bases de código. Descartado. |
| .NET MAUI / WinUI | Sim | Sim (MAUI) | C# | Ecossistema de grades desktop forte só em componentes pagos; MAUI Android é menos estável. |
| Página web + servidor | **Não atende** ("não pode ser página no navegador") | — | — | Descartado. |

**Decisão do Emerson (24/11/2026): Flutter (Dart) + SQLite.**
Um único código Dart gera o programa instalado no Windows e o app Android. Toda a lógica fica num
**pacote de núcleo em Dart puro (`aquaplin_core`)**, que é a única porta de acesso ao banco nas duas
plataformas: regras de permissão, cálculos (volume, consumo elétrico, estoque FIFO, duração) e
sincronização são escritos e testados uma vez. A tela nunca acessa o banco diretamente, então esconder
um botão não é a única proteção — o núcleo recusa a operação.

Componentes escolhidos (todos gratuitos/open-source):

| Necessidade | Pacote |
|---|---|
| Banco SQLite tipado, migrações, consultas reativas | `drift` + `sqlite3` |
| Banco criptografado no celular | `sqlcipher_flutter_libs` |
| Janela Windows própria (barra de título azul do print) | `window_manager` |
| Tabelas tipo Excel (ordenar, filtrar, paginar) | `trina_grid` (sucessor open-source do PlutoGrid) |
| Gráficos dos relatórios | `fl_chart` |
| Servidor de sincronização embutido no PC | `shelf` (HTTP/HTTPS em Dart) |
| Hash de senha Argon2id | `cryptography` |
| IDs UUID v7 | `uuid` |
| Importação da planilha .xlsx/.csv | `excel` / `csv` |
| Fotos no celular | `image_picker` |
| Estado e injeção de dependências | `flutter_riverpod` |
| Instalador Windows | Inno Setup (gratuito) gerando `AquaPlin-Setup.exe` |

---

## FASE 2 — PLANEJAMENTO

### 2.1 Arquitetura recomendada

```
┌───────────────────────── PC da empresa (Windows) ──────────────────────────┐
│  AquaPlin Sistemas (app Flutter instalado)                                  │
│  ┌──────────────── Interface Flutter (layout desktop) ───────────────────┐ │
│  │ Menus · Ficha do cliente · Abas · Relatórios · Configurações          │ │
│  └───────────────▲──────────────────────────────────────────────────────┘ │
│                  │ serviços do núcleo (nunca SQL na tela)                   │
│  ┌───────────────┴──────────── Núcleo Dart (aquaplin_core) ──────────────┐ │
│  │ Autenticação/sessões · Permissões · Validação · Auditoria             │ │
│  │ Domínio: clientes, piscinas, equipamentos, produtos, estoque, serviços│ │
│  │ Cálculos: volume, kWh, FIFO, duração, comparativos                    │ │
│  │ Sincronização (servidor) · Backup/restauração · Registro de módulos   │ │
│  └───────────────┬──────────────────────────────────────────────────────┘ │
│        SQLite central (WAL) + pasta de fotos/documentos + backups           │
│                  │  Servidor de sincronização embutido (HTTPS, porta local) │
└──────────────────┼──────────────────────────────────────────────────────────┘
                   │ Wi-Fi da empresa  ou  internet via túnel gratuito (opcional)
┌──────────────────┼──────── Celular do técnico (Android) ───────────────────┐
│  Mesmo núcleo Dart (modo "nó técnico") + interface Flutter (layout celular) │
│  SQLite local criptografado · fila de envio (outbox) · fotos pendentes     │
└────────────────────────────────────────────────────────────────────────────┘
```

Princípios:

- **Um só banco lógico, um só cadastro, um só ID.** Todo registro tem ID universal (UUID v7) gerado onde
  nasce (PC ou celular). O PC é a **fonte oficial**; o celular guarda uma cópia parcial (só clientes
  autorizados ao técnico, sem dados restritos).
- **Sem servidor pago.** O próprio programa no PC da empresa é o servidor de sincronização.
  Fora da rede da empresa, a sincronização pela internet pode usar um túnel/VPN gratuito (ex.: Tailscale
  plano pessoal ou WireGuard). Se no futuro houver necessidade, o mesmo servidor pode rodar numa VPS
  barata sem mudar o app.
- **Módulos plugáveis.** Cada módulo (Cadastro, Produtos, Estoque, Relatórios, e no futuro Agenda,
  Orçamentos, Financeiro…) é uma pasta própria no núcleo e na interface, que se registra em um
  **registro de módulos** (menu, permissões, migrações de banco). Adicionar um módulo = adicionar a pasta
  + migrações novas; nenhum módulo existente é reescrito.
- **Migrações versionadas** do banco: cada versão do programa aplica só as migrações novas, com backup
  automático antes. Nunca se recria o banco.

### 2.2 Organização do código (monorepo)

```
Aquaplin-Sistema/
├─ docs/                      documento principal, planejamento, manuais
├─ packages/
│  ├─ aquaplin_core/          núcleo Dart puro: domínio, regras, cálculos, permissões, auditoria
│  │  ├─ lib/src/banco/       tabelas drift + migrações versionadas
│  │  ├─ lib/src/modulos/cadastro/ (clientes, piscinas, equipamentos)
│  │  ├─ lib/src/modulos/produtos/ (base oficial, importação)
│  │  ├─ lib/src/modulos/estoque/  (compras, lotes, movimentações, FIFO, indicadores)
│  │  ├─ lib/src/modulos/servicos/ (serviços, manutenções)
│  │  ├─ lib/src/modulos/relatorios/
│  │  ├─ lib/src/seguranca/  auditoria/  backup/
│  │  └─ test/                testes unitários dos cálculos e regras
│  └─ aquaplin_sync/          protocolo de sincronização (servidor shelf no PC, cliente no celular)
├─ apps/
│  └─ aquaplin/               app Flutter único (alvos Windows e Android)
│     ├─ lib/shell/           janela, barra de título, menus, barra lateral, barra de status
│     ├─ lib/modulos/cadastro/ …  telas por módulo (layout desktop e layout celular)
│     ├─ lib/ui/              componentes (tabela tipo Excel, campos, abas, alertas)
│     ├─ windows/  android/   projetos nativos gerados pelo Flutter
│     └─ instalador/          script Inno Setup
└─ test_integracao/           testes de sincronização, duplicidade e permissões
```

### 2.3 Estrutura do banco de dados (SQLite, relacional)

**Colunas comuns a toda tabela sincronizável:** `id` (UUID v7), `criado_em`, `criado_por`,
`atualizado_em`, `atualizado_por`, `arquivado_em`, `excluido_em` (exclusão lógica — "lápide"),
`versao` (inteiro incrementado a cada alteração), `dispositivo_origem`, `seq_servidor` (ordem de
gravação no PC, usada na sincronização).
Arquivado ≠ excluído: arquivado continua visível em pesquisas com filtro; excluído só existe para
sincronização/auditoria e só pode ser marcado por quem tem permissão e quando não há dependências.

**Segurança e usuários**
- `usuarios` (nome, login, hash_senha, perfil_id, ativo, ultimo_acesso)
- `perfis` (ADMINISTRADOR, GESTOR, TECNICO) · `permissoes` (código, ex.: `relatorios.consumo.ver`)
- `perfil_permissoes` · `usuario_permissoes` (concessão/negação individual, sobrepõe o perfil)
- `sessoes` (usuário, dispositivo, início, expira_em, encerrada_em)
- `dispositivos` (PC/celular, nome, técnico, chave de pareamento, última sincronização)
- `tecnico_clientes` (quais clientes cada técnico pode ver)

**Clientes**
- `clientes` (codigo **sequencial legível** `CLI-000123`, nome_razao, cpf_cnpj único quando informado,
  telefones, whatsapp, email, tipo_cliente `FIXO|TEMPORARIO|AVULSO`, situacao `ATIVO|ARQUIVADO|ENCERRADO`,
  data_cadastro, observacoes)
- `enderecos` (cliente_id, cep, logradouro, numero, complemento, bairro, cidade, uf, referencia,
  principal) — permite cliente com piscina em outro endereço (ex.: casa de praia)
- `temporadas` (ex.: "2026/2027", início 01/11, fim 30/04 — configurável)
- `cliente_temporadas` (cliente, temporada, ativado_em, arquivado_em, arquivado_por) — histórico de
  cada temporada do mesmo cliente, **mesmo código** sempre

**Piscinas**
- `piscinas` (cliente_id, endereco_id, identificacao, tipo, fabricante, material, formato
  `RETANGULAR|QUADRADA|CIRCULAR|OVAL`, comprimento, largura, diametro, prof_min, prof_max,
  prof_media, prof_media_manual (sim/não), volume_m3, memoria_calculo, sistema_tratamento,
  revestimento, tipo_agua, filtragem, cloracao, aquecimento, hidromassagem, cascata, iluminacao,
  gerador, outros_acessorios, observacoes)

**Equipamentos e energia**
- `categorias_equipamento` (grupo `HIDRAULICO|ELETRICO|TRATAMENTO|ACESSORIO`, nome, padrão do sistema ou criada pelo usuário)
- `equipamentos` (cliente_id, piscina_id, categoria_id, identificacao ex. "Motor da cascata", nome,
  marca, modelo, numero_serie, potencia_valor, potencia_unidade `W|kW|CV`, tensao, data_instalacao,
  estado_conservacao, situacao `EM_USO|RETIRADO|SUBSTITUIDO`, substituido_por_id, observacoes)
- `regimes_funcionamento` (equipamento_id, quantidade, horas_dia, dias_mes, vigente_desde, vigente_ate)
  — **alterar o horário cria um novo regime**; o anterior fica no histórico
- `tarifas_energia` (cliente_id, valor_kwh, vigente_desde)

**Produtos (base oficial única)**
- `categorias_produto` · `produtos` (marca, categoria_id, nome, classificacao, finalidade, teor_cloro,
  unidade_medida, caracteristicas (JSON com colunas extras da planilha), ativo, importacao_id)
- `importacoes_produtos` (arquivo, hash, data, usuário, linhas lidas/criadas/atualizadas/rejeitadas,
  relatório de divergências) — reimportar a mesma planilha não duplica; nomes/marcas nunca são
  alterados sem confirmação

**Estoque por cliente**
- `compras` (cliente_id, data, fornecedor_texto, valor_total, observacoes)
- `compra_itens` (compra_id, produto_id, quantidade, unidade, valor_unitario, validade)
- `lotes` (cliente_id, produto_id, origem `ESTOQUE_INICIAL|COMPRA|AJUSTE`, compra_item_id,
  quantidade_inicial, data_entrada, validade)
- `movimentacoes_estoque` (**somente inclusão**, nunca editadas: cliente_id, produto_id, tipo
  `ENTRADA|SAIDA`, motivo `COMPRA|REPOSICAO|AJUSTE_POSITIVO|APLICACAO|PERDA|VENCIDO|AJUSTE_NEGATIVO`,
  quantidade, data, origem_tipo, origem_id, usuario_id, dispositivo_id, situacao
  `CONFIRMADA|AGUARDANDO_AUTORIZACAO|ESTORNADA`, observacoes). Correção = estorno + novo lançamento.
- `movimentacao_lotes` (movimentacao_id, lote_id, quantidade) — alocação FIFO (validade primeiro quando informada)
- `saldos_estoque` (cliente_id, produto_id, saldo, atualizado_em) — **apenas cache**; pode ser recalculado
  a qualquer momento a partir das movimentações (rotina de conferência incluída)
- `pendencias_estoque` (aplicação maior que o saldo: registro preservado, alerta, resolução autorizada)

**Serviços e histórico**
- `tipos_servico` (padrões + criados pelo usuário) · `servicos` (cliente_id, piscina_id, tipo_id,
  natureza `ROTINA|EXTRA`, data, descricao, tecnico_id, situacao, observacoes)
- `servico_equipamentos` · `servico_materiais`
- `aplicacoes_produto` (servico_id, cliente_id, produto_id, quantidade, data, tecnico_id, movimentacao_id)
- `manutencoes` (equipamento_id, servico_id, data, tipo `MANUTENCAO|TROCA_PECA|REPARO|SUBSTITUICAO`,
  descricao, observacoes) — continua ligada ao equipamento mesmo depois de retirado
- `anexos` (entidade, entidade_id, tipo foto/documento, arquivo por hash SHA-256, legenda)
- `auditoria` (tabela, registro_id, campo, valor_anterior, valor_novo, usuário, dispositivo, data) —
  somente inclusão

**Sincronização e estrutura**
- `sync_saida` (fila local: op_id, tabela, registro_id, operação, dados, versao_base, situação)
- `sync_recebidas` (no PC: op_id **único**, dispositivo, recebido_em, resultado) — garante idempotência
- `sync_cursores` (por dispositivo: último `seq_servidor` recebido) · `sync_conflitos` (para revisão)
- `modulos` (módulos instalados/habilitados e versão de esquema de cada um)

Ganchos já previstos para módulos futuros (sem criar telas): `servicos` vira a base das Ordens de Serviço
e da Agenda; `compras`/`valor` alimentam o Financeiro; `produtos` atende Orçamentos e Técnico;
`usuarios` vira base de Equipe.

### 2.4 Regras de negócio e cálculos (no núcleo, com testes)

- **Volume:** retangular `C×L×Pm`; quadrada `L×L×Pm`; circular `π×D²/4×Pm`; oval `π×C×L/4×Pm`.
  `Pm = (Pmin+Pmax)/2` ou valor manual (marcado como manual). Mostra a memória de cálculo e o volume
  também em litros. Ex. do print: 8,00 × 4,00 × 1,40 = **44,80 m³** (44.800 L).
- **Energia:** `kWh/mês = (potência em kW) × quantidade × horas/dia × dias/mês`; W→kW ÷1000;
  CV→kW ×0,7355 (melhoria proposta, pois motores de piscina costumam vir em CV). Custo =
  kWh × tarifa. Sempre rotulado **"estimativa"**, potência nominal ≠ consumo medido.
- **Estoque:** `atual = inicial + entradas − saídas`, sempre recalculável. Nova compra cria lote novo e
  soma ao saldo (2 kg + 10 kg = 12 kg), sem tocar nos lotes anteriores.
- **Duração de um lote/compra:** com FIFO, um lote "durou" da data de entrada até a data da saída que o
  zerou → "Este produto durou X meses". Lote ainda não consumido → **"Duração ainda não determinada"**
  (opcionalmente, uma previsão explicitamente rotulada como estimativa, baseada na média real).
- **Comparativos de consumo:** mês atual, anterior, 3, 6 e 12 meses, diferença e %; só exibidos quando há
  meses completos suficientes de dados — caso contrário, "dados insuficientes".
- **Aplicação maior que o saldo:** a aplicação é gravada, o saldo **não** fica negativo silenciosamente:
  gera alerta + pendência para o administrador decidir (ajuste/compra não registrada/erro de digitação).
- **Clientes temporários:** ao fim da temporada (30/04), o sistema lista os temporários ativos e pede
  **confirmação do administrador** para arquivá-los em lote (recomendado em vez de automático, para
  evitar arquivar quem renovou). Reativar = mesmo cadastro, mesmo código, nova linha em
  `cliente_temporadas`.
- **Contagem de clientes ativos:** fixos ativos + temporários com temporada ativa; avulsos nunca entram.
- **Duplicidade de cliente:** aviso ao cadastrar CPF/CNPJ, telefone ou nome muito parecidos já existentes.

### 2.5 Fluxo de navegação (Windows)

```
Login ─► Tela principal
         ├─ Menu Cadastro
         │   ├─ Clientes ─► lista (pesquisa, filtros por tipo/situação, ordenação, paginação)
         │   │              └─ Ficha do cliente (layout do print)
         │   │                  painéis: Dados do Cliente | Piscina(s) | Equipamentos
         │   │                  abas: Dados gerais · Piscinas · Equipamentos · Estoque · Compras ·
         │   │                        Serviços realizados · Serviços extras · Manutenções ·
         │   │                        Histórico de alterações · Documentos e fotos
         │   └─ Histórico ─► escolhe o cliente ─► abre a mesma ficha já na área de abas
         ├─ Produtos (admin) ─► base oficial · importar planilha · cadastro autorizado
         ├─ Relatórios (admin) ─► consumo por cliente/produto/período, gráficos
         ├─ Configurações ─► usuários · permissões · temporadas · tarifas · dispositivos/sincronização · backup
         └─ Ajuda ─► manual · sobre/versão
Barra lateral: pesquisa rápida · resultados · indicadores · sincronização · usuário · versão
Barra de status: notificações (pendências de estoque, conflitos, backup) · última sincronização
```

**Android (técnico):** Login → Meus clientes (pesquisa grande, com uma mão) → Ficha resumida
(piscinas, equipamentos, estoque) → **Registrar visita/serviço** → **Aplicar produto** (lista pesquisável,
teclado numérico, alerta de saldo) → Fotos → Botão grande **Sincronizar** com contador de pendências.

### 2.6 Estratégia de sincronização

1. **Pareamento:** no PC, o administrador gera um QR Code (endereço + token + impressão digital do
   certificado). O celular lê uma vez e fica vinculado ao técnico.
2. **Gravação local sempre:** toda ação no celular grava no SQLite local e, na mesma transação, cria uma
   operação na fila `sync_saida` com `op_id` único.
3. **Envio (push):** o celular envia as operações pendentes em lotes. O PC grava cada lote numa
   transação, registra o `op_id` em `sync_recebidas` e só então responde "confirmado". **Só com essa
   confirmação** o celular marca a operação como sincronizada. Reenvio do mesmo `op_id` é reconhecido e
   ignorado → **impossível descontar estoque duas vezes**.
4. **Recebimento (pull):** o celular pede "tudo depois do `seq_servidor` X", filtrado pelas permissões do
   técnico (só clientes autorizados, sem relatórios/valores restritos). Inclui lápides de exclusão.
5. **Conflitos:** movimentações, aplicações, serviços e auditoria são **somente inclusão** → não conflitam.
   Para cadastros editáveis, comparação por campo com `versao_base`: campos alterados só de um lado são
   mesclados; mesmo campo alterado nos dois lados → prevalece o PC e o valor do celular vai para
   `sync_conflitos` para o administrador revisar (nada se perde).
6. **Estoque central:** ao receber a aplicação, o PC gera/confirma a movimentação com o **mesmo ID** e
   recalcula o saldo do cliente; o resultado volta ao celular no próximo pull.
7. **Fotos:** enviadas separadamente, por hash (retomável; não reenvia o que já chegou).
8. **Indicadores:** contador de pendências, data/hora da última sincronização confirmada, status
   (sincronizado / pendente / erro / conflito para revisar), automático ao detectar a rede da empresa e
   botão manual.
9. Ordem baseada no contador do servidor, não no relógio do celular (evita erro com hora errada).

### 2.7 Estratégia de segurança

- Senhas com **Argon2id**; bloqueio temporário após tentativas erradas; troca de senha obrigatória no
  primeiro acesso do administrador.
- Sessões com expiração por inatividade; celular com sessão longa offline, mas revogável pelo PC na
  próxima sincronização.
- **Permissões verificadas no núcleo Dart** em todo comando (ex.: `relatorios.consumo.ver` só
  administrador). A interface apenas reflete isso. No celular, dados restritos **nem são enviados**.
- Banco do celular criptografado (SQLCipher, open-source); comunicação HTTPS com certificado fixado no
  pareamento; dispositivo perdido pode ser revogado.
- Validações (CPF/CNPJ, CEP, e-mail, números positivos, unidades) no núcleo.
- **Backup:** automático diário + antes de cada atualização/migração, com rotação (ex.: 7 diários,
  4 semanais, 12 mensais), cópia opcional para pen drive ou pasta do Google Drive/OneDrive já existente
  (sem custo novo), verificação de integridade. **Restauração** guiada que valida o arquivo antes de
  substituir e guarda o banco atual.
- Auditoria de alterações em todos os cadastros; nada histórico é apagado por atualização.

### 2.8 Plano de implementação (Fase 3, incremental)

Cada entrega termina com testes automáticos passando e uma versão instalável para o Emerson testar.

| Entrega | Conteúdo (itens da ordem recomendada) | Critério de pronto |
|---|---|---|
| **E1 – Fundação** | Monorepo Flutter, núcleo Dart, migrações drift, IDs, auditoria, instalador Windows, janela no layout do print (sem a foto), menus, barra lateral, status, versão (1, 2) | Instalador gera o programa e abre a tela principal |
| **E2 – Acesso** | Login, usuários, perfis, permissões individuais, sessões, backup/restauração (3) | Testes de permissão no núcleo |
| **E3 – Clientes** | Cadastro completo, ViaCEP com modo manual, tipos Fixo/Temporário/Avulso, temporadas, arquivar/reativar, pesquisa, duplicidade (4) | Testes dos 3 tipos e arquivamento/restauração |
| **E4 – Piscinas** | Múltiplas piscinas, 4 formatos, profundidade média, memória de cálculo (5, 6) | Testes de todos os cálculos |
| **E5 – Equipamentos** | Categorias, múltiplos motores, regimes de funcionamento, kWh, tarifa, resumo (7, 8) | Testes de consumo e histórico de regimes |
| **E6 – Produtos** | Importação da planilha oficial, relatório de divergências, seleção pesquisável (9) | Reimportação sem duplicar |
| **E7 – Estoque** | Estoque inicial, compras, lotes, movimentações, FIFO, pendências, indicadores, histórico de compras, duração (10, 11) | Teste "2 kg + 10 kg = 12 kg", FIFO, duração, sem negativo silencioso |
| **E8 – Ficha completa** | As 10 abas, serviços, manutenções por equipamento, fotos/documentos, histórico de alterações (12) | Histórico preservado após substituições |
| **E9 – Relatórios** | Comparativos e relatórios de consumo com gráficos, só administrador (13) | Gestor/técnico recebem "sem permissão" do núcleo |
| **E10 – Android + Sync** | App do técnico, pareamento, outbox, push/pull, conflitos, fotos (14) | Sincronizar 5× não duplica; offline 100% |
| **E11 – Testes e documentação** | Bateria completa da Fase 4 e manuais da Fase 5 (15) | Todos os critérios do item 18 atendidos |

### 2.9 Riscos técnicos identificados

| Risco | Impacto | Mitigação |
|---|---|---|
| Tabelas densas e aparência de "programa Windows" exigem mais trabalho no Flutter | Médio | Componentes próprios em `lib/ui/` (grade tipo Excel sobre `trina_grid`, menus e barra de título no estilo do print) feitos já na E1 e reaproveitados em todas as telas. |
| Teclado/atalhos e acessibilidade de desktop no Flutter | Baixo | Atalhos (Ctrl+S, Ctrl+F, Esc, Tab) definidos no shell; teste em resolução 1366×768 como a do print. |
| PC da empresa desligado = celular não sincroniza | Médio | Celular trabalha offline sem limite de tempo; sincroniza quando o PC voltar. Opção futura de servidor na nuvem sem mudar o app. |
| Sincronização fora do Wi-Fi da empresa | Médio | Túnel/VPN gratuito (Tailscale/WireGuard) ou sincronizar ao voltar à empresa. |
| Perda/defeito do PC central | Alto | Backups automáticos com cópia externa; restauração testada. |
| Instalador sem assinatura digital gera aviso "SmartScreen" no Windows | Baixo | Instruções de instalação; certificado de assinatura é pago e opcional. |
| Formato da planilha de produtos ainda desconhecido | Médio | Importador com mapeamento de colunas configurável e relatório de divergências; preciso da planilha real. |
| ViaCEP fora do ar/sem internet | Baixo | Preenchimento manual sempre permitido. |
| Relógio errado no celular | Baixo | Ordenação por contador do servidor; datas do celular só como informação. |
| Volume de fotos | Baixo | Compressão no celular, envio por hash, armazenamento em pasta fora do banco. |

### 2.10 Informações que preciso do Emerson

1. **Planilha de produtos** (a base oficial) — para desenhar o importador sobre o formato real.
2. **Logotipo e cores institucionais** (se houver arquivo); senão uso os azuis do print.
3. O **gestor usará o mesmo computador** do administrador ou outro PC? (Se outro, ele vira um "nó" que
   sincroniza como o celular — já previsto.)
4. O **técnico pode cadastrar cliente novo** pelo celular, ou só o escritório cadastra?
5. Quantos técnicos/celulares, e a empresa tem Wi-Fi onde o PC fica ligado?
6. Arquivamento dos temporários ao fim de abril: **confirmação do administrador** (recomendado) ou automático?

### 2.11 Respostas do Emerson (24/11/2026) e impacto no plano

| # | Pergunta | Resposta | Impacto |
|---|---|---|---|
| 1 | Planilha de produtos | `referencias/AquaPlin_Produtos_Marcas.xlsx`, aba **Produtos**; usar **apenas Marca, Categoria, Produto e Função** | Importador lê só essas 4 colunas. Análise: 196 produtos, 9 marcas (Hidroazul 29, Domclor 28, Blue Pool 27, Neoclor 25, Atcllor 25, Hidroall 22, HTH 19, Suall 14, Pace 7), 15 categorias, 42 funções, nenhuma linha sem categoria/função e nenhum par Marca+Produto repetido. Chave de reimportação = Marca + Produto. As demais abas e colunas (teor, embalagens, doses, Estoque_Compras) são ignoradas. |
| 1a | Unidade de medida | Não vem da planilha | A unidade (kg, g, L, mL, un) é definida pelo administrador como complemento do produto, na primeira vez que ele entra no estoque de um cliente — sem alterar os 4 campos oficiais. |
| 2 | Logotipo e cores | Arquivos enviados → `referencias/marca/` | Cores institucionais: **azul-marinho #183769** (logo, títulos, barra de título) e **azul-claro #A9C1E8** (onda do logo, destaques). Logo branco na barra de título; ícone "ap" como ícone do programa e do app Android. A imagem de assinatura recebida **não** foi colocada no repositório (dado pessoal); será usada só quando houver geração de PDF (Orçamentos), guardada nas configurações locais. |
| 3 | Gestor no mesmo PC? | Sim, com senhas diferentes | Um único PC central; troca de usuário (Arquivo → Trocar usuário) sem fechar o programa. Nó Windows secundário fica fora desta etapa. |
| 4 | Técnico cadastra cliente? | Não, só o escritório | App Android **não** tem cadastro de cliente; o técnico só consulta clientes autorizados e registra serviços/aplicações. O código `CLI-000123` é sempre gerado no PC. |
| 5 | Técnicos e Wi-Fi | 1 técnico; Wi-Fi na empresa para sincronizar | Sincronização pela rede local da empresa; túnel pela internet fica como opção futura, não implementado agora. |
| 6 | Arquivamento dos temporários | "Sim" (lido como: com confirmação do administrador, a opção recomendada) | Em 30/04 o sistema lista os temporários ativos e o administrador confirma o arquivamento. |
