# Relatório de testes (Fase 4) e critérios de conclusão (item 18)

Versão 0.11.0. Os testes rodam automaticamente a cada alteração no GitHub
Actions ("Testes (núcleo e aplicativo)"); uma versão só gera instalador se
todos passarem.

- **Núcleo** (`packages/aquaplin_core/test`): 157 testes — regras, cálculos,
  permissões, banco, migrações, backup e sincronização (com um servidor real
  na própria máquina).
- **Aplicativo** (`apps/aquaplin/test/widget_test.dart`): 32 testes de tela
  — o programa é aberto, clicado e conferido como um usuário faria, no
  computador e no celular.

## Fase 4 — itens pedidos no documento principal

| Item | Onde é testado | Resultado |
|---|---|---|
| Cadastro de cliente fixo | `clientes_test`: gera código sequencial e grava o endereço; tela: "cadastra cliente fixo com endereço pelo CEP" | ✔ |
| Cadastro de cliente temporário | `clientes_test`: contagem na temporada; temporário fora da temporada entra na próxima | ✔ |
| Arquivamento e restauração de temporários | `clientes_test`: "fim da temporada: arquiva com confirmação e reativa o mesmo cadastro" (mesmo código, mesma pessoa, nova temporada) | ✔ |
| Cadastro de cliente avulso | `clientes_test`: avulso cadastrado e fora da contagem de ativos | ✔ |
| Cálculos de piscinas | `piscinas_test`: retangular (8 × 4 × 1,40 = 44,80 m³), quadrada, circular, oval, média manual, medidas inválidas | ✔ |
| Cadastro de múltiplos motores | `equipamentos_test`: "vários motores no mesmo cliente, cada um com seu consumo"; tela: cadastrar e substituir motor | ✔ |
| Cálculo de consumo elétrico | `equipamentos_test`: 1.000 W × 8 h × 30 dias = 240 kWh; kW e CV; quantidade | ✔ |
| Importação de produtos | `produtos_test`: planilha oficial (196 produtos, 9 marcas, 15 categorias), reimportar sem duplicar, nada apagado; tela: prévia e confirmação | ✔ |
| Compra de produtos | `estoque_test`; tela: "estoque inicial e compra somam: 2 kg + 10 kg = 12 kg" | ✔ |
| Aplicação de produtos | `servicos_test`: serviço com produto aplicado desconta o estoque uma vez | ✔ |
| Atualização de estoque | `estoque_test`: FIFO por validade, saldo nunca negativo (pendência), estorno e correção | ✔ |
| Histórico de compras | `estoque_test`: compras listadas e preservadas; valores ocultos para quem não pode ver | ✔ |
| Cálculo da duração dos produtos | `estoque_test`: "média mensal, saldo em meses e situação do estoque" | ✔ |
| Comparação de consumo | `relatorios_test`: comparativo, ranking, média, variação, reposição, "dados insuficientes" | ✔ |
| Permissões dos usuários | `nucleo_test` e `seguranca_test`: perfis, exceções individuais, bloqueios no núcleo; relatórios só do administrador | ✔ |
| Sincronização repetida | `sincronizacao_test`: o mesmo serviço reenviado 5 vezes chega uma só vez | ✔ |
| Funcionamento offline | `sincronizacao_test`: "sem rede: trabalha no celular e envia tudo depois, sem duplicar"; tela: celular aplica produto sem rede e sincroniza | ✔ |
| Ausência de duplicidade | IDs únicos (`nucleo_test`), movimentação com o mesmo ID não desconta duas vezes (`estoque_test`), reimportação (`produtos_test`), CPF repetido recusado (`clientes_test`), anexos pelo conteúdo (`servicos_test`) | ✔ |

Integridade também testada: chaves estrangeiras ativas, migração de cada
versão anterior do banco sem perda de dados (esquemas 1 → 8), backup
verificado, arquivo corrompido não é restaurado.

## Item 18 — critérios de conclusão da 1ª etapa

| Critério | Situação |
|---|---|
| Cadastro de clientes funcional | ✔ |
| Os três tipos de clientes implementados corretamente | ✔ fixo, temporário (temporadas) e avulso |
| Cadastro de piscinas funcional | ✔ |
| Cálculos de volume corretos | ✔ |
| Cadastro de equipamentos com múltiplos equipamentos | ✔ |
| Consumo elétrico calculando corretamente | ✔ |
| Banco de produtos importável | ✔ |
| Estoque dos clientes funcionando | ✔ |
| Compras e aplicações gerando movimentações | ✔ |
| Histórico de compras preservado | ✔ |
| Cálculo de duração dos produtos | ✔ |
| Relatórios de consumo restritos ao administrador | ✔ (no núcleo, na tela e nos dados do celular) |
| Histórico organizado por abas na ficha do cliente | ✔ 10 abas |
| Acessos protegidos por permissões | ✔ |
| Estrutura permite integração com módulos futuros | ✔ módulos futuros registrados, banco único |
| Testes de integridade e duplicidade aprovados | ✔ |

Teste real feito pelo Emerson em 09/12/2026: celular conectado ao computador
pelo Wi-Fi do escritório, login do técnico e sincronização funcionando.

## Financeiro — Entrega F1 (versão 0.14.0)

Testes novos: `packages/aquaplin_core/test/financeiro_test.dart` (17) e
`apps/aquaplin/test/financeiro_widget_test.dart` (6 telas). Ao todo: núcleo
185 testes, aplicativo 40 testes, todos passando.

| Teste do pedido (item 15) | Onde é testado | Resultado |
|---|---|---|
| 3 — despesa manual de R$ 250,00 aparece sem extrato | `financeiro_test`: "TESTE 3"; tela: "lança despesa manual: aparece na coluna Saídas" | ✔ |
| 4 (parte da F1) — R$ 1.200,00 em 3×: dez/jan/fev, R$ 400,00 cada, todas ligadas ao mesmo lançamento e cliente | `financeiro_test`: "compra de R$ 1.200,00 em 3x" (o cartão de crédito e a OS entram na F2 e F3) | ✔ |

Também testado: centavos na última parcela (R$ 1.000,00 em 3× = 333,33 +
333,33 + 333,34), modo "tudo no mês da compra", pagamento parcial, total e
estorno (o estorno fica guardado), cancelamento só sem pagamentos e com
motivo, classificação obrigatória, permissões (técnico não vê; gestor não
aprova nem cancela; gestor não corrige lançamento de outra pessoa),
recorrência, despesa aguardando aprovação fora dos totais mas visível,
mensalidades do mês (dia de vencimento, dia 31 em fevereiro, reajuste no
meio do mês, sem duplicar), comprovantes e histórico, fornecedores
(documento único, arquivar) e atualização de um banco da versão 0.13 sem
perder dados.

## Financeiro — Entrega F2 (versão 0.15.0): cartões e faturas

Testes novos: `packages/aquaplin_core/test/cartoes_test.dart` (10) e 3 testes
de tela em `financeiro_widget_test.dart`. Ao todo: núcleo 214 testes,
aplicativo 50 testes, todos passando.

| Teste do pedido (item 15) | Onde é testado | Resultado |
|---|---|---|
| 4 — R$ 1.200,00 em 3× no cartão: dez/jan/fev, R$ 400,00 cada, todas ligadas à mesma compra, cliente e finalidade (OS) | `cartoes_test`: "TESTE 4"; tela: "cartão: cadastro, compra em 3x, fatura e pagamento" | ✔ |
| 5 — pagamento da fatura liquida as parcelas sem gerar despesa nova | `cartoes_test`: "TESTE 5" (despesa do mês continua R$ 400,00; saída do banco no dia do pagamento; nenhum lançamento novo) | ✔ |

Também testado: em que fatura cai a compra (antes e depois do fechamento;
vencimento no mesmo mês ou no seguinte; dia 31 em mês curto), só os 4
últimos números do cartão, parcela do cartão não é paga avulsa (só pela
fatura), pagamento parcial da fatura das compras mais antigas para as mais
novas, estorno do pagamento da fatura, compra cancelada sai da fatura e do
limite, mudar parcela de fatura, limite comprometido e disponível, situação
das faturas (aberta, futura, fechada, vencida, paga em parte, paga), oferta
das mensalidades uma vez por mês, "Lançar parecido", "Pagar" direto na lista
e atualização de um banco da versão 0.14.1 sem perder dados.

## Financeiro — Entrega F3 (versão 0.16.0): OS e despesas do técnico

Testes novos: `packages/aquaplin_core/test/os_financeiro_test.dart` (8),
`leitor_cupom_test.dart` (3), 1 teste em `sincronizacao_test.dart`, 1 teste de
tela em `financeiro_widget_test.dart` e o teste do celular em
`widget_test.dart` ampliado. Ao todo: núcleo 226 testes, aplicativo 51
testes, todos passando.

| Teste do pedido (item 15) | Onde é testado | Resultado |
|---|---|---|
| 1 — técnico registra R$ 100,00 ligada à OS: aparece como custo direto daquela OS | `os_financeiro_test`: "TESTE 1 e 2" | ✔ |
| 2 — técnico registra almoço de R$ 35,00 sem OS: custo indireto | `os_financeiro_test`: "TESTE 1 e 2" | ✔ |
| 11 — despesa offline no Android, sincronizada depois: lançamento, comprovante e responsável preservados | `sincronizacao_test`: "despesa do técnico com cupom chega ao PC para aprovar"; tela: "celular conecta ao PC…" (foto do cupom, OS de hoje, sincronizar) | ✔ |
| 12 — OS com despesas diretas e receitas: resultado correto e rastreável | `os_financeiro_test`: "TESTE 12" e "rateio: validações e financeiro de cada OS" | ✔ |

Também testado: número de OS único e crescente (só o computador numera; o
celular mostra "a definir" até sincronizar), numeração dos serviços antigos
pela data ao atualizar um banco da versão 0.15, busca da OS por número ou
cliente, OS do dia com as do próprio técnico primeiro, rateio (soma igual ao
total, pelo menos 2 OS, sem repetir, divisão igual com centavos na última),
despesa aguardando fora do resultado até aprovar, reenvio sem duplicar,
despesas do escritório não vão para o celular, passar despesa do técnico
para as faturas do cartão (só administrador) e leitura do valor do cupom
(TOTAL e "VALOR A PAGAR", ignora subtotal, troco e tributos; sem "total",
o maior valor).

## Financeiro — Entrega F4 (versão 0.17.0): Agenda e Painel

Testes novos: `packages/aquaplin_core/test/agenda_test.dart` (5), 1 teste em
`sincronizacao_test.dart` ("agenda: check-in e conclusão no celular chegam ao
PC"), 1 teste em `financeiro_test.dart` ("painel: mês a mês e resumo por
categoria"), o teste de tela `apps/aquaplin/test/agenda_widget_test.dart` e o
teste do Painel em `financeiro_widget_test.dart` ampliado. Ao todo: núcleo
233 testes, aplicativo 52 testes, todos passando.

Testado: agendar, reagendar (só o que ainda está agendado, com auditoria) e
cancelar com motivo; **gerar as visitas do mês** pelos dias de atendimento e
pela frequência de cada cliente, sem duplicar (rodar de novo não cria outra
visita; visita cancelada não volta); frequência **semanal, quinzenal** (a cada
14 dias, contando da data de referência) e **mensal** (mesma semana do mês);
"Cheguei" (check-in) e "Concluir" no celular sem rede, com produto aplicado
saindo do estoque uma vez só, e chegada ao PC na sincronização sem duplicar;
atualização de um banco da versão 0.16 (esquema 13 → 14) sem perder dados;
gráfico mês a mês (competência e caixa) e resumo por categoria com
subcategorias e comparação com o período anterior.

### Versão 0.17.1: arrastar visita e aviso de visita sem concluir

Testes novos: "aviso: visitas de dias anteriores que ficaram sem concluir"
(`agenda_test.dart`), "celular avisa a visita de ontem que ficou sem
concluir" e o arrastar/Desfazer em "agenda: gerar visitas do mês…"
(`agenda_widget_test.dart`). Testado: arrastar muda o dia e mantém a hora,
Desfazer devolve; o aviso mostra só as visitas do próprio técnico (ou as sem
técnico em que ele marcou "Cheguei"), não mostra as de hoje, e concluir pelo
aviso conclui a visita daquele dia sem criar outro serviço.

## Financeiro — Entrega F5 (versão 0.18.0): extratos e conciliação

Testes novos: `packages/aquaplin_core/test/extratos_test.dart` (12) e o
teste de tela `apps/aquaplin/test/extratos_widget_test.dart`.

| Teste do pedido (item 15) | Onde é testado | Resultado |
|---|---|---|
| 6 — extrato com entrada de R$ 500,00 e saída de R$ 250,00: valores em colunas separadas | `extratos_test`: "TESTE 6 e 7"; tela: "extrato: importar, colunas separadas…" | ✔ |
| 7 — importar de novo o mesmo extrato: sem duplicidade | `extratos_test`: "TESTE 6 e 7" (mesmo arquivo recusado; arquivo com o mesmo período só traz a linha nova) | ✔ |
| 8 — despesa manual e depois a transação do banco: identifica e permite conciliar | `extratos_test`: "TESTE 8"; tela: confirmar a sugestão | ✔ |
| 10 — receita de serviço: relação com cliente, OS e extrato | `extratos_test`: "TESTE 10" (a sugestão mostra cliente e OS; conciliada, a receita continua ligada a eles e mostra o extrato) | ✔ |

Também testado: leitura de OFX (SGML) e de CSV com ponto e vírgula/vírgula
decimal/"Saldo anterior", com colunas Crédito e Débito e ordem do mais novo
ao mais antigo; aviso de arquivo de outra conta; só o administrador importa;
receita em aberto recebida pela conciliação (sem receita duplicada); pagamento
de fatura sugerido para a saída do banco (sem despesa nova); lançar a partir
do extrato (valor, data e conta do banco; tipo coerente com entrada/saída);
sem efeito e voltar para conferência; desfazer com motivo guardado; saldo do
banco igual ao do sistema; atualização de um banco da versão 0.17 (esquema
14 → 15).

## Financeiro — Entrega F6 (versão 0.19.0): estoque da empresa e compras

Testes novos: `packages/aquaplin_core/test/estoque_empresa_test.dart` (12) e
o teste de tela `apps/aquaplin/test/estoque_empresa_widget_test.dart` (2).

| Teste do pedido (item 15) | Onde é testado | Resultado |
|---|---|---|
| 9 — compra de produtos para uma OS: integração fornecedor, estoque e financeiro | `estoque_empresa_test`: "TESTE 9" (despesa de custo direto na OS, do fornecedor e do cliente da OS; produtos entram e saem do depósito para a OS sem criar saldo no estoque do cliente; rastreável pela compra; cancelar devolve tudo) | ✔ |

Também testado: exemplo da Decisão 2 do pedido (20 kg comprados, 5 kg para
o cliente: uma despesa só, 15 kg no depósito, 5 kg no estoque do cliente);
custo médio ponderado; saldo nunca negativo; perda e ajuste com motivo;
técnico sem acesso; compra parcelada em boletos com total diferente da soma
(frete); cancelar compra (exige estornar o pagamento e que os produtos ainda
estejam no depósito); leitura do XML da NF-e (chave, número, emissão,
fornecedor, itens, total, boletos) e arquivo que não é NF-e; prévia com
produto sugerido pelo nome e, na segunda vez, pelo histórico; fornecedor
criado pelo CNPJ e reaproveitado; a mesma nota recusada; aplicar do
depósito na OS sem despesa nova; compras antigas dos clientes (uma a uma,
em lote, sem valor pede o valor, o cliente pagou, não lança duas vezes);
quem pagou não vai para o celular; atualização de um banco da versão 0.18
(esquema 15 → 16).

## Orçamentos — Entrega F7 (versão 0.20.0)

Testes novos: `packages/aquaplin_core/test/orcamentos_test.dart` (13) e o
teste de tela `apps/aquaplin/test/orcamentos_widget_test.dart` (3).

Testado: número ORC-0001 sequencial e **continuar a numeração do papel**
(próximo número definido pelo administrador, sem repetir); piscina do
serviço (a única do cliente entra sozinha; piscina de outro cliente é
recusada); nome do arquivo `Orcam_0017_Ana_Castro.pdf` e mensagem pronta do
WhatsApp; textos padrão do orçamento novo (validade 7 dias, prazo,
condições); **modelos prontos** (salvar, mesmo nome atualiza, usar,
excluir; técnico sem acesso); **aviso de vencendo** (só em aberto, até 3
dias); PDF no modelo da AquaPlin (Space Grotesk, logo, assinatura); subtotal, desconto, total, custo e
resultado previstos; vencido pela validade; regras (título, itens,
desconto maior que o total, validade antes da data, técnico sem acesso);
enviar, alterar antes da decisão (itens antigos não aparecem), recusar com
motivo e não alterar depois; duplicar como rascunho com a mesma validade
em dias; itens já usados com o último preço e custo; **aprovar** cria a OS
agendada (tipo sugerido pelo tipo do orçamento, materiais copiados) e a
receita a receber (origem Orçamento, cliente e OS, parcelas), aparece no
Financeiro da OS com o previsto × realizado, não aprova duas vezes; aprovar
sem receita com tipo e técnico escolhidos; cancelar; orçamentos não vão
para o celular; PDF gerado com os dados da empresa; atualização de um banco
da versão 0.19 (esquema 16 → 17). Na tela: gerar o PDF marca como enviado,
aprovar cria a OS e a receita, editar a quantidade recalcula, duplicar,
aviso de vencendo, enviar pelo WhatsApp (abre a conversa com a mensagem e
guarda o PDF) e novo orçamento a partir de um modelo.

## Relatórios financeiros — Entrega F8 (versão 0.21.0)

Testes novos: `packages/aquaplin_core/test/relatorios_financeiros_test.dart`
(6) e o teste de tela `apps/aquaplin/test/relatorios_financeiros_widget_test.dart` (1).

Testado: entradas e saídas por grupo (mensalidades, serviços extras,
orçamentos executados; custos diretos, indiretos, investimentos, despesas
administrativas, despesas dos técnicos), cada despesa em um grupo só,
comparação com o mês anterior, competência × caixa (receita em aberto não
entra no caixa); despesa do técnico aguardando aprovação fica à parte e
não some; resultado por OS (custos indiretos fora do resultado, OS com
prejuízo); despesas por técnico (técnico da OS, senão quem gastou), por
cliente (resultado), por fornecedor e por categoria; parcelas futuras
(compra de R$ 1.200,00 em 3× aparece R$ 400,00 em cada mês) e vencidas;
fluxo de caixa com saldo inicial, saldo dia a dia e previsto à parte;
comparativo do ano com o anterior; planilha CSV com ";" e vírgula
decimal; técnico sem acesso. Na tela: totais, troca para a visão de
caixa, exportar planilha e as abas por cliente, parcelas, fluxo de caixa e
comparar anos. O gestor passa a ver o menu Relatórios só com o
Financeiro (consumo continua só do administrador).


## Parâmetros da água — Entrega T1 (versão 0.22.0)

Testes novos: `packages/aquaplin_core/test/agua_test.dart` (10) e o teste
de tela `apps/aquaplin/test/agua_widget_test.dart` (1); o teste do celular
em `widget_test.dart` ganhou a medição da água.

Testado: cores verde/amarelo/vermelho pelas faixas; cloro combinado; faixas
padrão e alteração só pelo administrador; pH e cloro livre obrigatórios e
valores impossíveis recusados; última medição e histórico; reenviar com o
mesmo número não duplica; exclusão guardada; sugestão de produto pelo
volume (40 m³, pH 7,0 → 7,4 = 0,8 kg ou 1,6 kg conforme a dose), primeiro o
que o cliente tem em casa, produto que só baixa não é sugerido para subir;
correção do produto validada; medição feita no celular sem rede chega ao PC
uma vez só e a faixa ajustada no PC chega ao celular; atualização de um
banco da versão 0.21 (esquema 17 → 18). Na tela: repetir a última, cores e
cloro combinado na hora, sugestão de 1,2 kg com *Aplicar* já preenchido
(saldo 3 → 1,8 kg); no celular, botões + e − e envio ao PC.


## Equipamentos no celular, tarefas e avisos — Entrega T2 (versão 0.23.0)

Testes novos: `packages/aquaplin_core/test/tecnico_t2_test.dart` (5) e o
teste de tela `apps/aquaplin/test/tecnico_t2_widget_test.dart` (2).

Testado: lista de tarefas (espaços, repetidas, vazia); tarefas padrão da
*Limpeza*, o serviço guarda as tarefas feitas e uma lista apagada continua
vazia; aviso de produto acabando não se repete para o mesmo produto e só
quem compra pode marcar como resolvido; manutenção com foto, serviço com
tarefas e aviso feitos no celular sem rede chegam ao PC uma vez só;
atualização de um banco da versão 0.22 (esquema 18 → 19). Na tela: no
celular, quadro *Equipamentos* com a última manutenção, página do
equipamento, manutenção com foto da galeria, aviso ao escritório com recado
e "escritório avisado", tarefas marcadas com um toque (2 de 7) e envio ao
PC; no PC, o sino mostra o aviso e *Resolvido* tira da lista; o escritório
muda as tarefas do tipo e *Marcar todas* marca as 3.
Corrigido junto: a etiqueta de situação do serviço ocupava a linha toda na
lista do celular.


## Corrigir registros e visita mais rápida — Entrega T3 (versão 0.24.0)

Testes novos: `packages/aquaplin_core/test/tecnico_t3_test.dart` (3) e o
teste de tela `apps/aquaplin/test/tecnico_t3_widget_test.dart` (1); o teste
da T2 passou a esperar as tarefas já marcadas.

Testado: serviço, produto aplicado, medição, manutenção e despesa
corrigidos no celular antes de enviar chegam ao PC já corrigidos, sem
conflito (o produto aplicado tem o mesmo número no PC e no celular; o
estoque fica 8,5 kg depois de corrigir 2 → 1,5 kg; a despesa vira 2
parcelas somando R$ 40,00); correção depois de enviada fica no histórico de
alterações; se o escritório mudou o serviço ou já aprovou a despesa, a
correção do celular é recusada com o aviso "O escritório também alterou…"
e o celular volta a mostrar o que está no PC; o técnico só corrige a saída
de estoque que ele lançou e reenviar não corrige duas vezes. Na tela:
registro já com Limpeza, 7 de 7 tarefas e a linha "Hoje · Concluído ·
técnico"; *Salvar e medir água*; *Corrigir* na medição, no serviço, na
manutenção (pelo histórico do equipamento) e na despesa aguardando
aprovação; botão de um toque com a despesa mais lançada; tudo enviado ao
PC sem recusas.


## Fotos antigas do PC no celular — Entrega T4 (versão 0.25.0)

Testes novos: `packages/aquaplin_core/test/tecnico_t4_test.dart` (4) e o
teste de tela `apps/aquaplin/test/tecnico_t4_widget_test.dart` (1); o teste
da T2 passou a rolar a tela até *Registrar serviço* (a ficha ficou maior
com o quadro Fotos).

Testado: a foto anexada no PC é baixada pelo celular com o mesmo conteúdo,
conta no espaço usado e não é baixada de novo; arquivo que o PC não tem
devolve "não tem"; a rota não responde sem um celular autorizado; com o
limite de espaço, saem só as fotos baixadas abertas há mais tempo (a que
foi aberta por último fica, a foto tirada no celular fica, e no PC nada é
apagado); ao sincronizar, vêm as fotos do cliente com serviço hoje e não as
de outro cliente; com a opção desligada, nada é baixado. Na tela: *Ver
foto* no quadro Fotos, a foto abre com a legenda e passa a aparecer em
miniatura; aplicar 0,5 kg sem serviço aparece em "Aplicado hoje" e
*Corrigir* para 0,3 kg chega ao PC com uma única saída de 0,3 kg; menu
*Fotos do escritório* mostra o espaço e desliga a opção da agenda.


## Banco do celular cifrado — Entrega T5 (versão 0.26.0)

Teste novo: `packages/aquaplin_core/test/cifra_banco_test.dart` (5). Os
testes do núcleo passaram a rodar com o SQLite com cifra (o mesmo do
celular), e todos passam com ele.

Testado: o SQLite tem cifra; a chave tem 64 caracteres e muda a cada
geração; chave fora do formato é recusada; banco novo nasce cifrado, o
conteúdo não aparece no arquivo e só abre com a chave; banco antigo sem
cifra é cifrado sem perder usuários nem a fila de envio (e a cópia
temporária é apagada); banco que não abre com a chave é posto de lado e o
celular começa vazio; a cópia antes da atualização lê o banco cifrado e
continua cifrada. O APK só pode ser montado pelo GitHub (parado pela
cobrança da conta): conferir no celular depois da atualização.


## Composições de preço e Custos da empresa (versão 0.27.0)

Testes novos: `packages/aquaplin_core/test/precos_test.dart` (12),
1 teste novo em `orcamentos_test.dart` e
`apps/aquaplin/test/precos_widget_test.dart` (3). Esquema 20
(`orcamento_itens.composicao_id`).

Testado: com os valores da planilha CPU o programa chega aos mesmos
números (custo/hora R$ 31,68, hora técnica R$ 37,95, km R$ 0,7919,
produtos R$ 1,3675/m³, visita R$ 87,04, mensal R$ 348,15, custos fixos
R$ 4.106,05 e o aviso do teto do MEI com a agenda cheia em R$ 7.659,32);
o modelo é salvo e lido igual; médias de 12 meses do Financeiro; preço
do último abastecimento pelos litros escritos na despesa; ocupação real
da Agenda; custos pelas últimas compras (g/mL e kg/L); visitas por mês
pela frequência da ficha; mensalidade sugerida pelas visitas do
orçamento; prévia de quanto muda cada preço; aprovar com valor de receita
menor lança só o resto, e zero não lança. Na tela: abas, campo amarelo
muda o resultado na hora, "Não salvo" e Desfazer, prévia ao salvar,
inserir a composição num orçamento novo com valor e custo, e o aviso de
atualizar a mensalidade ao aprovar.


## Ajuda do App Sistema (versão 0.28.0)

Testes novos: `apps/aquaplin/test/ajuda_widget_test.dart` (4).

Testado: todo item dos menus tem um assunto na ajuda (nenhum cai no
assunto genérico); ids sem repetição; pesquisa sem acentos ("orcamento"
acha "Orçamento"); Ajuda › App Sistema abre no assunto da tela atual;
pesquisar "fatura" deixa só Cartões; "Abrir esta tela" leva à tela; F1 na
Agenda abre a ajuda da Agenda e Voltar retorna à Agenda.


## Inverno: frequência e mensalidade (versão 0.29.0)

Testes novos: `packages/aquaplin_core/test/inverno_test.dart` (6), um em
`apps/aquaplin/test/widget_test.dart` e um em
`apps/aquaplin/test/agenda_widget_test.dart`.

Testado: período padrão (abril a setembro), período que vira o ano
(novembro a fevereiro), gravar o período (técnico não pode; mês 0 não
vale); cliente semanal com quinzenal no inverno gera toda segunda em maio
e setembro e segunda sim, segunda não em junho; a data de referência
escolhe a semana; "igual ao resto do ano" grava nulo e importação não
mexe; mensalidade de inverno cobrada de abril a setembro e a normal nos
outros meses, com "(inverno)" na descrição; 0 no inverno volta ao normal;
reajuste em lote inclui o valor de inverno. Na tela: escolher
"No inverno: quinzenal" na ficha e salvar, informar a mensalidade de
inverno, e alterar os meses do inverno na janela Gerar visitas.


## Lembrar pagamento por WhatsApp (versão 0.30.0)

Testes novos: `packages/aquaplin_core/test/lembretes_test.dart` (3) e
`apps/aquaplin/test/lembrar_pagamento_widget_test.dart` (2).

Testado: texto da mensagem (atrasada, vence hoje, vence depois, empresa e
paga em parte); só entram mensalidades do mês com valor em aberto (pagas e
canceladas ficam fora; paga em parte mostra o que falta; a que vence hoje
não é atrasada); o lembrete fica no histórico sem mudar valor nem situação;
o técnico não tem acesso. Na tela: lembrar todos os atrasados abre um
cliente por vez no número certo, cliente sem telefone é avisado, e se o
WhatsApp não abre nada é anotado.

### Chave Pix no lembrete (versão 0.33.1)

Testado: a mensagem leva a chave só quando informada; só o administrador
muda (gestor consulta, técnico não vê); troca e retirada ficam na auditoria;
chave com espaço é recusada; salvar os dados da empresa do PDF não apaga a
chave. Na tela: informar a chave na janela dos lembretes e ela sair na
mensagem do WhatsApp.

## Rolagem, teclado e sugestões seguras (versão 0.31.0)

Testes novos: `apps/aquaplin/test/rolagem_widget_test.dart` (5) e dois em
`packages/aquaplin_core/test/extratos_test.dart`.

Testado: as 24 páginas do menu e as 11 abas da ficha, em 1366x768 e 1024x600,
com 40 clientes e 40 lançamentos: nenhuma passa do limite da tela, toda área
com rolagem tem barra sempre visível, e Page Down, Page Up, End e Home
funcionam onde há o que rolar. Home e End continuam movendo o cursor no campo
de texto; Page Down rola a tela sem mudar o texto; campo de várias linhas fica
com as teclas. Com duas áreas, move a clicada; com janela aberta, só a janela.
Cabeçalho da tabela fixo e alinhado. Na conciliação, mesmo valor e data sem o
nome do cliente não é mais confirmado em lote.

Corrigido: em janela pequena, o cabeçalho de Clientes e o campo da chave em
Atualização do sistema passavam da borda.

## Faturas de clientes (versão 0.32.0)

Testes novos: `packages/aquaplin_core/test/faturas_test.dart` e
`apps/aquaplin/test/faturas_widget_test.dart` (2).

Testado: fatura de R$ 350,00 com desconto de R$ 30,00 vira R$ 320,00 e **uma**
receita de R$ 320,00; histórico do ajuste com data, usuário, antes, depois e
motivo; mensalidade do cadastro e valor original não mudam; sem justificativa
não salva; só o administrador ajusta. Receber R$ 200,00 deixa parcialmente
paga, faltando R$ 120,00. Gerar duas vezes não repete; cancelar libera o mês;
rascunho não entra nas contas a receber; o mês da fatura não muda com a data
do pagamento. Atualização do banco 21 → 22: as mensalidades já geradas ganham
fatura e nenhum lançamento, parcela ou recebimento muda. Na tela: gerar,
ajustar, emitir uma e todas, receber, PDF e filtro por cliente.

## Conciliação de faturas (versão 0.33.0)

Testes novos: `packages/aquaplin_core/test/conciliacao_faturas_test.dart` (15)
e `apps/aquaplin/test/conciliacao_widget_test.dart`.

Testado: **a comparação é com o valor final da fatura, não com a mensalidade**
(mensalidade 350, fatura ajustada para 320: o PIX de 320 é seguro; sem o
ajuste, 320 é divergente). Conciliar e desfazer (só administrador, com motivo;
a fatura reabre e a história fica). R$ 200,00 + R$ 120,00 quitam a fatura de
R$ 320,00. Fatura de novembro paga em dezembro: competência em novembro, caixa
em dezembro. Um pagamento para duas faturas. Sobra vira crédito, abate a
próxima, volta se a fatura for cancelada e some se a conciliação for desfeita.
Pagador conhecido. Recebimento lançado à mão só é ligado. Em dúvida nada é
confirmado em lote. OFX e CSV do mesmo período não duplicam. Atualização do
banco 22 → 23 sem mudar lançamentos, parcelas, recebimentos nem faturas.

Corrigido: desfazer deixava a conta como paga; estornar deixava o extrato como
conciliado; OFX e CSV repetiam linhas; pagamento com mais de 15 dias de atraso
não era sugerido; código do banco repetido impedia a importação; lançar receita
pelo extrato podia contar duas vezes uma fatura em aberto.

## Conferência final das faturas e da conciliação (versão 0.34.0)

Teste novo: `packages/aquaplin_core/test/aceitacao_faturas_test.dart` (7), que
percorre num mesmo banco os 7 critérios do item 9.7 do pedido, começando pela
atualização de um banco da 0.31. O dinheiro recebido é conferido a cada passo
no painel, em entradas e saídas e no fluxo de caixa. Na tela: histórico em
português e envio da fatura pelo WhatsApp com o valor final (rascunho não é
enviado). Relatório completo em `15-RELATORIO-FATURAS-E-CONCILIACAO.md`.

## Fatura avulsa (versão 0.35.0)

Testes novos: `packages/aquaplin_core/test/fatura_avulsa_test.dart` (7) e um em
`apps/aquaplin/test/faturas_widget_test.dart`.

Testado: rascunho, ajuste e emissão para cliente avulso; várias no mês sem
impedir a fatura da mensalidade; cobrança que já existe ganha fatura sem criar
outra receita, e cancelar a fatura mantém a cobrança; conciliação com o extrato
pelo valor final; técnico não cria; cobrança parcelada é recusada; banco 23 →
24 sem mudar faturas, lançamentos nem recebimentos.

## Fatura para pessoa sem cadastro (versão 0.36.0)

Testes novos: 7 em `fatura_avulsa_test.dart` e um em
`faturas_widget_test.dart`.

Testado: não cria cliente; nome na conta a receber, no PDF e na mensagem;
ordem e busca na lista; alterar os dados e cancelar; conciliação pelo nome;
sobra nunca vira crédito; dados inválidos são recusados; nome de cliente
existente precisa ser escolhido na lista; banco 24 → 25 com faturas, ajustes,
lançamentos e parcelas iguais, índices mantidos e ligações íntegras.
