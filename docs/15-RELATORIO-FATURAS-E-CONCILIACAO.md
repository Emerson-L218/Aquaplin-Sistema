# Relatório técnico: faturas, conciliação e navegação

Atualização "Faturamento mensal, conciliação bancária e melhorias de
navegação", pedida em 21/12/2026. Versões 0.31.0 a 0.36.0. O plano aprovado
está em `14-PLANO-FATURAS-E-CONCILIACAO.md`.

**Resultado:** os 6 testes obrigatórios e os 7 critérios do item 9.7 foram
executados e passaram. Nenhum cadastro, lançamento ou recebimento anterior foi
alterado.

## 1. Funcionalidades atualizadas

| Pedido | Onde fica | Versão |
|---|---|---|
| Gerar faturas do mês, uma ou todas, sem repetir cliente e mês | Financeiro › Faturas de clientes | 0.32 |
| Ajustar o valor com justificativa e histórico, sem mudar a mensalidade | Dentro da fatura › Ajustar valor | 0.32 |
| Situações automáticas (Rascunho, Emitida, Parcialmente paga, Paga, Vencida, Cancelada) | Lista e detalhe da fatura | 0.32 |
| Fatura em PDF no modelo do orçamento | Dentro da fatura › Salvar PDF | 0.32 |
| Enviar a fatura pelo WhatsApp com a mensagem pronta e a chave Pix | Balão na lista e botão dentro da fatura | 0.34 |
| Fatura avulsa para qualquer cliente (pedida em 22/12) | Faturas de clientes › Nova fatura | 0.35 |
| Fatura para pessoa sem cadastro (pedida em 22/12) | Faturas de clientes › Nova fatura | 0.36 |
| Comparar extrato e fatura em três colunas, com resumo e filtros | Financeiro › Conciliação de faturas | 0.33 |
| Pagamento parcial, maior, menor, para várias faturas, atrasado ou sem dono | Conciliação › Resolver | 0.33 |
| Desfazer conciliação (só administrador, com motivo) | Conciliação › Desfazer | 0.33 |
| Reconhecer quem costuma pagar pelo cliente | Automático, depois da primeira confirmação | 0.33 |
| Barra de rolagem sempre visível; Page Up, Page Down, Home e End | Todas as telas | 0.31 |
| Histórico financeiro em português, com valores em reais | Fatura e lançamento | 0.34 |

**Regra central:** a comparação é sempre com o **valor final da fatura**, nunca
com a mensalidade do cadastro. A fatura é o valor a receber; só o recebimento
entra no caixa.

## 2. Arquivos e componentes modificados

Novos:

- `packages/aquaplin_core/lib/src/financeiro/`: `servico_faturas.dart`,
  `servico_conciliacao_faturas.dart`, `historico_legivel.dart`
- `packages/aquaplin_core/lib/src/orcamentos/pdf_fatura.dart`
- `apps/aquaplin/lib/financeiro/`: `tela_faturas_clientes.dart`,
  `detalhe_fatura_cliente.dart`, `tela_conciliacao.dart`,
  `dialogo_conciliar_faturas.dart`, `dialogo_nova_fatura.dart`
- `apps/aquaplin/lib/ui/rolagem.dart`

Modificados:

- Núcleo: `servico_extratos.dart`, `servico_financeiro.dart`,
  `servico_lembretes.dart`, `tabelas_financeiro.dart`, `banco.dart`,
  `pdf_orcamento.dart`, `registro_modulos.dart`
- Telas: Extratos, Lançamentos, Painel, Cartões, Orçamentos, Produtos,
  Estoque, Usuários, janela principal e Ajuda (F1)

Removido: `tela_mensalidades_mes.dart`, substituída por Faturas de clientes.

## 3. Alterações no banco de dados

Só acréscimos. Nenhuma tabela ou coluna anterior foi apagada.

| Novo | Para quê |
|---|---|
| Tabela `faturas` | Cliente, mês, valor original, valor final, emissão, vencimento, situação e ligação com a conta a receber |
| Tabela `fatura_ajustes` | Tipo, valor, justificativa, antes e depois |
| Tabela `pagadores_conhecidos` | Quem costuma pagar por um cliente |
| Tabela `creditos_clientes` | Sobra de pagamento que abate a próxima fatura |
| Coluna `faturas.tipo` | Separar a fatura mensal da avulsa |
| Colunas `faturas.pessoa_nome`, `pessoa_documento` e `pessoa_whatsapp` | Fatura para quem não está no cadastro |
| Coluna `conciliacoes.baixa_criada` | Saber se o recebimento nasceu da conciliação, para desfazer certo |
| Coluna `extrato_transacoes.duplicidade_de` | Marcar possível linha repetida |

## 4. Migrações

| Migração | Versão | O que faz |
|---|---|---|
| 21 → 22 | 0.32 | Cria as tabelas de fatura e dá uma fatura a cada mensalidade já gerada, sem mudar lançamento nem recebimento |
| 22 → 23 | 0.33 | Cria as tabelas e colunas da conciliação |
| 23 → 24 | 0.35 | Cria a coluna `tipo` nas faturas; as que existem ficam como mensais |
| 24 → 25 | 0.36 | Torna o cliente opcional na fatura e cria as colunas da pessoa; a tabela é recriada com todas as linhas copiadas |

Antes de cada migração o programa faz sozinho uma cópia do banco
(`pre-migracao-…`, em Configurações › Backup). Para voltar atrás, instale a
versão anterior e restaure essa cópia.

As migrações foram testadas em bancos no formato antigo criados para o teste,
não no banco real da empresa.

## 5. Testes e resultados

Executados em 22/12/2026, na versão 0.36.0:

| Conjunto | Testes | Falhas |
|---|---|---|
| Núcleo (regras, banco, migrações) | 373 | 0 |
| Telas do computador e do celular | 86 | 0 |
| **Total** | **459** | **0** |

A análise automática do código também não apontou problemas.

### Testes obrigatórios

| Teste do pedido | Resultado | Onde está |
|---|---|---|
| 1. Geração de fatura | Passou | `faturas_test.dart`, `faturas_widget_test.dart` |
| 2. Conciliação | Passou | `conciliacao_faturas_test.dart`, `conciliacao_widget_test.dart`, `aceitacao_faturas_test.dart` |
| 3. Divergências | Passou | `conciliacao_faturas_test.dart`, `aceitacao_faturas_test.dart` |
| 4. Duplicidade | Passou | `extratos_test.dart`, `conciliacao_faturas_test.dart`, `aceitacao_faturas_test.dart` |
| 5. Navegação | Passou | `rolagem_widget_test.dart`: todas as páginas do menu e as 11 abas da ficha, em 1366x768 e 1024x600 |
| 6. Integridade | Passou | `aceitacao_faturas_test.dart` compara as tabelas registro por registro antes e depois; todos os testes antigos continuam passando |

### Critérios do item 9.7

Verificados em sequência, num mesmo banco, por `aceitacao_faturas_test.dart`.
A cada passo, o total recebido é conferido no painel, no relatório de entradas
e saídas e no fluxo de caixa: os três precisam dar o mesmo valor.

| Critério | Resultado | O que o teste mostra |
|---|---|---|
| Fatura gerada não cria receita recebida | Passou | 3 faturas emitidas, R$ 1.020,00 a receber, R$ 0,00 no caixa |
| Um recebimento cria uma única entrada | Passou | Fatura 350 − 30 = 320: entra R$ 320,00 uma vez |
| A conciliação não duplica a entrada | Passou | Repetir o arquivo, as linhas ou a conciliação não muda o caixa |
| Parciais atualizam os saldos | Passou | 200 recebidos, faltam 150; depois 150, paga |
| Atrasado mantém a competência | Passou | Fatura de novembro, dinheiro no caixa de dezembro |
| Conciliação anterior pode ser consultada e corrigida | Passou | Desfeita com motivo e ligada à fatura certa; a linha do banco permanece |
| Histórico íntegro e auditável | Passou | Quem fez, quando, antes, depois e motivo; cada entrada do caixa ligada a uma só linha do banco |

## 6. Problemas encontrados e corrigidos

1. A conciliação podia confirmar em lote só por valor e data, sem conferir o
   nome. Agora exige o pagador reconhecido e nenhuma outra possibilidade.
2. Desfazer uma conciliação deixava a conta como paga.
3. Estornar um recebimento deixava o extrato como conciliado.
4. OFX e CSV do mesmo período repetiam as linhas.
5. Código do banco repetido impedia a importação do arquivo.
6. Pagamento com mais de 15 dias de atraso não era sugerido.
7. Lançar receita pelo extrato podia contar duas vezes uma fatura em aberto.
8. Em janela pequena, telas passavam da borda (Clientes e Atualização).
9. O histórico mostrava códigos internos e valores em centavos.

## 7. O que ainda precisa de ajuste ou conferência

- **Conferir com o extrato real do banco.** Os testes usam arquivos OFX e CSV
  de exemplo. Cada banco escreve o nome do pagador de um jeito; na primeira
  importação, confira as sugestões antes de confirmar.
- **Teclado e rolagem no computador da empresa.** Foram testados de forma
  automática, não em um monitor real.
- **WhatsApp:** o programa abre a conversa e a pasta com o PDF selecionado,
  mas o PDF precisa ser arrastado para a conversa. O WhatsApp não permite que
  outro programa anexe o arquivo sozinho.
- **Fatura avulsa de cobrança parcelada:** ainda não é possível; só de cobrança
  de uma parcela. O botão *Lembrar pagamentos* também só mostra mensalidades.
- **Desconto que se repete** por alguns meses: ideia guardada, só entra se for
  pedida.
