# ATUALIZAÇÃO DO PROJETO AQUAPLIN SISTEMAS
## PRIORIDADE: FINANCEIRO, RASTREABILIDADE E INTEGRAÇÃO OPERACIONAL

> Prompt enviado pelo Emerson em 09/12/2026 para ser aplicado em outro dia. Guardado sem alterações.

Este documento complementa e atualiza o prompt principal de desenvolvimento do AquaPlin Sistemas.

As orientações abaixo deverão ser incorporadas ao projeto existente e prevalecer sobre eventuais orientações anteriores que sejam incompatíveis com elas.

Não criar outro aplicativo. Não reconstruir o sistema. Atualizar a estrutura existente, preservando os dados, funcionalidades e cadastros já desenvolvidos.

==================================================
1. NOVA PRIORIDADE DO PROJETO
==================================================

A prioridade desta versão será desenvolver um sistema financeiro integrado, preciso e rastreável.

O Financeiro deverá controlar todas as receitas e despesas da AquaPlin, independentemente de onde tenham sido originadas.

As movimentações poderão ter origem em:

- Lançamentos realizados pelo administrador;
- Lançamentos realizados pelo gestor;
- Despesas registradas pelo técnico no Android;
- Compras de produtos e materiais;
- Fornecedores;
- Ordens de Serviço;
- Orçamentos;
- Mensalidades;
- Serviços extras;
- Importação de extratos bancários;
- Importação de informações de cartões de crédito;
- Outras operações da empresa.

REGRA PRINCIPAL:

Toda entrada e toda saída financeira deverão possuir origem identificável, classificação, data, valor, responsável e histórico.

Quando uma movimentação estiver relacionada a uma OS, cliente, fornecedor, compra ou outra operação, essa relação deverá ser preservada.

O administrador deverá conseguir consultar uma despesa e identificar exatamente por que ela aconteceu.

==================================================
2. AS TRÊS DECISÕES ARQUITETURAIS FUNDAMENTAIS
==================================================

DECISÃO 1 — ORDEM DE SERVIÇO COMO ELO OPERACIONAL

A OS deverá ser o principal identificador para rastrear os custos diretamente relacionados à execução dos serviços.

Exemplo:

Uma OS exige a compra de conexões, tubos e produtos químicos.

O técnico ou administrador deverá conseguir vincular essas despesas à OS correspondente.

O sistema deverá apresentar:

- Número da OS;
- Cliente;
- Serviço realizado;
- Produtos e materiais utilizados;
- Despesas realizadas;
- Responsável pela despesa;
- Valor total dos custos;
- Receitas relacionadas;
- Resultado financeiro da OS, quando os dados necessários estiverem disponíveis.

Uma despesa poderá estar relacionada a mais de uma OS, desde que seja possível informar a distribuição dos valores.

A OS deverá ser integrada à agenda, ao estoque, ao financeiro e ao histórico do cliente.

Não obrigar o usuário a procurar a mesma informação em vários módulos.

DECISÃO 2 — ESTOQUE DA EMPRESA E ESTOQUE DO CLIENTE SEPARADOS, MAS INTEGRADOS

Manter dois controles independentes:

A) ESTOQUE DA EMPRESA:
Produtos, materiais, peças e equipamentos pertencentes à AquaPlin.

B) ESTOQUE DO CLIENTE:
Produtos disponíveis para utilização na piscina de cada cliente.

As movimentações deverão respeitar a origem e o destino.

Exemplo:

A AquaPlin compra 20 kg de cloro.

- Financeiro registra a despesa da compra;
- Fornecedor registra a venda;
- Estoque da empresa recebe 20 kg.

Posteriormente, 5 kg são retirados para um cliente.

- Estoque da empresa registra a saída;
- O sistema registra a transferência para o estoque do cliente, se o produto tiver sido entregue para armazenamento;
- Quando aplicado, o técnico registra o consumo efetivo.

Se o produto for comprado e aplicado diretamente durante o serviço, registrar a saída da empresa e a aplicação na OS sem criar saldo fictício no estoque do cliente.

Não registrar duas vezes o mesmo custo financeiro.

A transferência entre estoques não é uma nova despesa. A despesa é registrada na compra original.

DECISÃO 3 — FINANCEIRO COMO CENTRAL DE RASTREABILIDADE

O Financeiro deverá ser a central de consolidação de todas as receitas, despesas e movimentações econômicas da empresa.

Toda operação financeira deverá possuir:

- Identificador único;
- Tipo de movimentação;
- Categoria;
- Subcategoria;
- Origem;
- Responsável;
- Data da operação;
- Data de competência;
- Data de vencimento, quando aplicável;
- Data de pagamento ou recebimento;
- Valor;
- Forma de pagamento;
- Conta financeira;
- Cliente relacionado, quando aplicável;
- Fornecedor relacionado, quando aplicável;
- OS relacionada, quando aplicável;
- Documento comprobatório, quando disponível;
- Situação da conciliação;
- Histórico de alterações.

A rastreabilidade deverá funcionar nos dois sentidos:

Ao abrir uma OS, consultar seus custos e receitas.

Ao abrir uma despesa, identificar sua origem, responsável, OS, cliente ou finalidade.

Ao abrir um fornecedor, consultar suas compras e pagamentos.

Ao abrir uma movimentação bancária, identificar o lançamento correspondente no sistema.

Nenhuma operação deverá ficar sem origem identificável quando essa informação estiver disponível.

==================================================
3. CLASSIFICAÇÃO DAS DESPESAS
==================================================

Criar uma classificação obrigatória para todas as despesas:

A) CUSTOS DIRETOS

São despesas diretamente relacionadas à execução de determinado serviço ou OS.

Exemplos:

- Compra de produtos para uma OS;
- Compra de peças para consertar uma bomba;
- Compra de conexões hidráulicas;
- Compra de areia para filtro;
- Compra de materiais elétricos para instalação;
- Contratação de serviço terceirizado para uma OS;
- Deslocamento específico de um serviço, quando apropriado.

Essas despesas deverão ser vinculadas à OS correspondente.

Permitir também vincular o cliente relacionado.

B) CUSTOS INDIRETOS

São despesas necessárias para manter o funcionamento da empresa, mas que não pertencem diretamente a uma OS específica.

Exemplos:

- Almoço do técnico;
- Combustível de uso geral;
- Manutenção da motocicleta;
- Manutenção do veículo da empresa;
- Ferramentas de uso geral;
- Despesas administrativas;
- Telefonia;
- Internet;
- Energia elétrica da empresa;
- Aluguel;
- Materiais de escritório;
- Outras despesas operacionais.

Permitir informar uma finalidade ou centro de custo.

C) DESPESAS DE INVESTIMENTO

Criar uma classificação separada para aquisições de bens e investimentos, quando aplicável.

Exemplos:

- Compra de ferramentas duráveis;
- Equipamentos de trabalho;
- Computadores;
- Veículos;
- Equipamentos utilizados pela empresa.

Não misturar automaticamente investimentos com despesas operacionais comuns.

Permitir classificação e tratamento contábil adequado, conforme configuração.

D) OUTRAS CLASSIFICAÇÕES

Permitir cadastrar novas categorias e subcategorias pelo administrador.

Não limitar o sistema aos exemplos apresentados.

==================================================
4. DESPESAS NO APLICATIVO DO TÉCNICO
==================================================

Atualizar o aplicativo Android do técnico para possuir uma seção chamada:

DESPESAS DO TÉCNICO

O técnico deverá conseguir registrar despesas realizadas durante o trabalho, mesmo que não estejam relacionadas aos serviços agendados para aquele dia.

4.1 CAMPOS DO LANÇAMENTO

- Data da despesa;
- Horário;
- Descrição;
- Categoria;
- Valor;
- Forma de pagamento;
- Finalidade;
- Cliente relacionado, quando aplicável;
- OS relacionada, quando aplicável;
- Observações;
- Foto do comprovante ou nota fiscal;
- Responsável pelo lançamento.

4.2 CLASSIFICAÇÃO DA FINALIDADE

Criar uma seleção simples e intuitiva:

- Despesa de uma OS;
- Despesa de um cliente;
- Despesa operacional geral;
- Alimentação;
- Combustível;
- Manutenção de veículo;
- Manutenção de ferramentas;
- Compra de materiais;
- Compra de produtos;
- Outras despesas.

Quando o técnico selecionar "Despesa de uma OS", disponibilizar uma lista pesquisável das OS às quais ele possui acesso.

Ao selecionar a OS, preencher automaticamente:

- Número da OS;
- Cliente;
- Tipo de serviço.

Essa despesa deverá ser classificada automaticamente como custo direto.

Quando selecionar despesa operacional geral, alimentação, manutenção de veículo ou outra despesa sem relação direta com uma OS, classificar como custo indireto, salvo classificação autorizada diferente.

Quando selecionar um cliente sem indicar uma OS, permitir classificar como despesa relacionada ao cliente, mas não automaticamente como custo direto de uma OS.

4.3 FORMAS DE PAGAMENTO

Disponibilizar:

- Dinheiro;
- PIX;
- Cartão de débito;
- Cartão de crédito;
- Outros, configurável pelo administrador.

Quando selecionar cartão de crédito, abrir campos adicionais:

- Valor total;
- Quantidade de parcelas;
- Valor de cada parcela;
- Data da compra;
- Primeiro vencimento;
- Cartão utilizado, quando disponível;
- Identificação da fatura, quando disponível.

Quando houver parcelas, permitir vincular a finalidade, OS e cliente a todas as parcelas.

4.4 COMPROVANTES

Permitir fotografar ou anexar:

- Nota fiscal;
- Cupom fiscal;
- Comprovante PIX;
- Comprovante de cartão;
- Recibo.

O comprovante deverá acompanhar o lançamento durante a sincronização.

4.5 FUNCIONAMENTO OFFLINE

O técnico deverá conseguir registrar despesas sem internet.

Cada lançamento deverá receber identificador único local.

Na sincronização:
- Enviar a despesa;
- Confirmar o recebimento;
- Evitar duplicidade;
- Preservar os comprovantes;
- Atualizar o Financeiro;
- Manter a identificação do técnico responsável.

O técnico poderá consultar suas despesas registradas e suas situações de sincronização.

Não permitir que o técnico altere despesas já aprovadas sem autorização.

==================================================
5. LANÇAMENTOS MANUAIS NO AQUAPLIN SISTEMAS
==================================================

O módulo Financeiro deverá permitir lançamentos manuais independentemente da importação de extratos.

Criar duas opções principais:

1. LANÇAR RECEITA.
2. LANÇAR DESPESA.

5.1 LANÇAMENTO MANUAL DE DESPESA

Campos:

- Descrição;
- Categoria;
- Subcategoria;
- Classificação: direta, indireta ou investimento;
- Data da despesa;
- Data de competência;
- Valor;
- Forma de pagamento;
- Conta ou cartão;
- Fornecedor, quando aplicável;
- Cliente, quando aplicável;
- OS, quando aplicável;
- Finalidade;
- Responsável;
- Observações;
- Documento comprobatório.

Permitir lançamentos:
- Pagos;
- Pendentes;
- Parcelados;
- Recorrentes;
- Parciais.

5.2 LANÇAMENTO MANUAL DE RECEITA

Campos:

- Descrição;
- Categoria;
- Cliente;
- OS relacionada, quando aplicável;
- Orçamento relacionado, quando aplicável;
- Data da emissão;
- Data de competência;
- Vencimento;
- Valor;
- Forma de recebimento;
- Conta bancária;
- Situação;
- Data do recebimento;
- Observações;
- Comprovante.

Permitir receitas:
- Recebidas;
- Pendentes;
- Parceladas;
- Recorrentes;
- Recebidas parcialmente.

5.3 ORIGEM DOS LANÇAMENTOS

Todo lançamento deverá identificar sua origem:

- Manual;
- Técnico;
- Ordem de Serviço;
- Compra;
- Fornecedor;
- Mensalidade;
- Orçamento;
- Extrato bancário;
- Outros.

Não permitir que lançamentos manuais sejam considerados inexistentes apenas porque não constam em um extrato bancário.

==================================================
6. CONTROLE DE CARTÃO DE CRÉDITO E PARCELAMENTOS
==================================================

Este recurso é obrigatório e deverá ser desenvolvido com especial atenção.

Quando uma despesa for paga com cartão de crédito, o sistema deverá permitir parcelamento.

O valor de cada parcela deverá ser distribuído nos respectivos meses de competência e no fluxo financeiro, conforme as datas de vencimento.

6.1 EXEMPLO OBRIGATÓRIO

Uma compra realizada em dezembro:

Valor total: R$ 1.200,00.

Quantidade de parcelas: 3.

Finalidade: compra de material para a OS 00125.

Forma de pagamento: cartão de crédito.

O sistema deverá gerar automaticamente:

DEZEMBRO:
Parcela 1/3 — R$ 400,00.
Despesa vinculada à OS 00125.

JANEIRO:
Parcela 2/3 — R$ 400,00.
Despesa vinculada à OS 00125.

FEVEREIRO:
Parcela 3/3 — R$ 400,00.
Despesa vinculada à OS 00125.

A tabela de parcelas deverá preservar:
- Número da parcela;
- Quantidade total;
- Valor;
- Mês de referência;
- Data de vencimento;
- OS relacionada;
- Cliente relacionado;
- Categoria;
- Situação de pagamento.

6.2 REGRAS DE DISTRIBUIÇÃO

O sistema deverá:

- Dividir automaticamente o valor total;
- Distribuir as parcelas nos meses correspondentes;
- Considerar o primeiro vencimento;
- Permitir ajuste das datas de vencimento;
- Tratar diferenças de centavos na última parcela;
- Preservar o valor total da compra;
- Manter o vínculo de todas as parcelas com a despesa original.

Se a compra ocorrer em dezembro e tiver três parcelas mensais, utilizar dezembro, janeiro e fevereiro, conforme o exemplo.

Não concentrar o valor total da compra como despesa operacional de dezembro quando o controle gerencial estiver configurado para distribuição pelas parcelas.

6.3 IDENTIFICAÇÃO DA DESPESA

Todas as parcelas deverão manter a classificação e a finalidade da compra original.

Exemplo:

Uma compra de R$ 1.200,00 relacionada à OS 00125 deverá continuar vinculada à mesma OS nas três parcelas.

O administrador poderá abrir qualquer parcela e consultar:
- Compra original;
- Finalidade;
- OS;
- Cliente;
- Fornecedor;
- Responsável;
- Demais parcelas.

6.4 CONTROLE DE FATURAS

Criar controle de cartões de crédito e faturas.

Permitir cadastrar:
- Nome do cartão;
- Instituição financeira;
- Limite, quando informado;
- Dia de fechamento;
- Dia de vencimento;
- Conta de pagamento;
- Situação.

Permitir acompanhar:
- Compras realizadas;
- Parcelas futuras;
- Valor da fatura atual;
- Faturas anteriores;
- Faturas pendentes;
- Faturas pagas;
- Limite comprometido, quando informado.

6.5 EVITAR DUPLICIDADE NO PAGAMENTO DA FATURA

REGRA CRÍTICA:

A compra no cartão deverá gerar a despesa e suas parcelas.

O pagamento da fatura deverá ser registrado como liquidação de uma obrigação financeira, e não como uma nova despesa operacional.

Exemplo:

Compra de R$ 1.200,00 em três parcelas.

As despesas são registradas conforme as três parcelas.

Quando o pagamento da fatura ocorrer, o sistema deverá:
- Registrar a saída bancária;
- Baixar a obrigação correspondente;
- Vincular o pagamento à fatura;
- Não registrar novamente os R$ 400,00 ou R$ 1.200,00 como nova despesa.

O sistema deverá distinguir:
- Compra realizada;
- Parcela lançada;
- Fatura fechada;
- Fatura paga.

Não duplicar despesas entre cartão de crédito e extrato bancário.

==================================================
7. IMPORTAÇÃO E VISUALIZAÇÃO DE EXTRATOS BANCÁRIOS
==================================================

O Financeiro deverá permitir importar extratos de contas bancárias e cartões.

Priorizar:
- OFX;
- CSV;
- Outros formatos compatíveis.

Permitir importar vários arquivos no mesmo mês.

O sistema deverá identificar:
- Conta bancária;
- Data;
- Descrição;
- Valor;
- Tipo de movimentação;
- Identificação da transação;
- Saldo, quando fornecido.

7.1 APRESENTAÇÃO EM COLUNAS

Ao importar o extrato, apresentar uma tabela com as entradas e saídas em colunas separadas.

Modelo obrigatório:

| Data | Descrição | Identificação | Entradas (R$) | Saídas (R$) | Saldo (R$) | Situação |
|---|---|---|---:|---:|---:|---|
| 01/12 | Saldo anterior | Banco | — | — | 5.000,00 | Conferido |
| 03/12 | Recebimento cliente | PIX | 500,00 | — | 5.500,00 | Conciliado |
| 05/12 | Compra de material | Débito | — | 250,00 | 5.250,00 | Conciliado |
| 08/12 | Pagamento fornecedor | PIX | — | 800,00 | 4.450,00 | Pendente |

As entradas e saídas deverão estar visualmente separadas.

Utilizar apresentação clara e de fácil leitura.

Não misturar entradas e saídas em uma única coluna de valores com sinais positivos e negativos como única forma de visualização.

7.2 RESUMO DO EXTRATO

Acima da tabela, apresentar:

- Saldo inicial;
- Total de entradas;
- Total de saídas;
- Saldo final;
- Quantidade de transações;
- Transações conciliadas;
- Transações pendentes;
- Transações não identificadas.

Apresentar também filtros por:
- Período;
- Conta;
- Tipo de movimentação;
- Categoria;
- Cliente;
- Fornecedor;
- OS;
- Situação de conciliação.

7.3 CLASSIFICAÇÃO DAS MOVIMENTAÇÕES

Ao identificar uma entrada ou saída, permitir associar:

- Categoria;
- Origem;
- Cliente;
- Fornecedor;
- OS;
- Forma de pagamento;
- Responsável;
- Finalidade.

Quando o sistema não conseguir identificar automaticamente uma movimentação, solicitar classificação manual.

Não inventar a finalidade de uma transação.

==================================================
8. CONCILIAÇÃO FINANCEIRA E RASTREABILIDADE
==================================================

A conciliação deverá comparar os lançamentos internos com as transações dos extratos.

Exemplo:

O técnico registra uma despesa de R$ 250,00 com cartão de débito para uma OS.

Posteriormente, o extrato bancário apresenta uma saída de R$ 250,00.

O sistema deverá localizar o lançamento correspondente.

Se houver correspondência confiável:
- Apresentar a sugestão;
- Permitir confirmar;
- Marcar o lançamento como conciliado;
- Manter a ligação entre os registros;
- Não criar uma segunda despesa.

Quando houver divergência, permitir conferência manual.

Considerar:
- Valor;
- Data;
- Descrição;
- Conta;
- Identificação bancária;
- Forma de pagamento;
- OS;
- Fornecedor.

Permitir que o administrador consulte os lançamentos:
- Conciliados;
- Pendentes;
- Não identificados;
- Com divergência;
- Duplicados em análise.

A conciliação não deverá apagar o lançamento original.

==================================================
9. VISÃO FINANCEIRA: COMPETÊNCIA E FLUXO DE CAIXA
==================================================

O sistema deverá permitir duas formas complementares de análise:

A) VISÃO DE RESULTADO POR COMPETÊNCIA

Apresentar as despesas e receitas atribuídas aos respectivos períodos, conforme as regras de reconhecimento e a natureza da operação.

Para as compras parceladas no cartão, permitir visualizar os valores das parcelas nos meses correspondentes, conforme a configuração gerencial definida nesta versão.

B) VISÃO DE FLUXO DE CAIXA

Apresentar quando o dinheiro efetivamente entra ou sai das contas bancárias e do caixa.

Exemplo:

Compra parcelada:
- Dezembro: despesa de R$ 400,00 na visão mensal das parcelas;
- Janeiro: despesa de R$ 400,00;
- Fevereiro: despesa de R$ 400,00.

Pagamento da fatura:
- Registrar a saída bancária na data do pagamento;
- Liquidar as parcelas correspondentes;
- Não gerar nova despesa operacional.

Não confundir competência, vencimento e pagamento efetivo.

O sistema deverá permitir alternar essas visualizações sem duplicar valores.

==================================================
10. PAINEL FINANCEIRO COM ENTRADAS E SAÍDAS
==================================================

Reestruturar a visão geral do Financeiro.

Apresentar de maneira clara:

ENTRADAS:
- Mensalidades;
- Serviços extras;
- Orçamentos executados;
- Vendas;
- Outros recebimentos.

SAÍDAS:
- Custos diretos;
- Custos indiretos;
- Investimentos;
- Despesas administrativas;
- Compras;
- Despesas dos técnicos;
- Outras despesas.

Apresentar gráficos e indicadores de:

- Total de entradas;
- Total de saídas;
- Resultado do período;
- Custos diretos;
- Custos indiretos;
- Despesas por OS;
- Despesas por técnico;
- Despesas por fornecedor;
- Despesas por categoria;
- Valores parcelados futuros;
- Contas a pagar;
- Contas a receber;
- Saldo bancário conciliado;
- Fluxo de caixa.

Permitir comparar meses e anos.

Não apresentar valores estimados como valores efetivamente recebidos ou pagos.

==================================================
11. RASTREABILIDADE DAS OS
==================================================

Criar uma visão financeira dentro de cada OS.

Exibir:

- Receitas relacionadas;
- Produtos utilizados;
- Materiais utilizados;
- Compras realizadas;
- Despesas diretas;
- Despesas parceladas;
- Responsáveis;
- Valores pagos;
- Valores pendentes;
- Documentos comprobatórios.

Permitir calcular:

Receita da OS = soma das receitas relacionadas.

Custo direto da OS = soma das despesas diretas atribuídas à OS.

Resultado operacional estimado da OS = receita relacionada - custos diretos relacionados.

Quando existirem despesas compartilhadas entre várias OS, apresentar o critério de rateio.

Não incluir custos indiretos no resultado da OS sem que exista um critério de rateio configurado.

Não apresentar margem de lucro definitiva se ainda houver custos ou receitas pendentes de identificação.

==================================================
12. CONTROLE DE RECEITAS
==================================================

Aplicar o mesmo princípio de rastreabilidade às entradas.

Toda receita deverá identificar sua origem.

Exemplos:

- Mensalidade de cliente;
- Serviço extra;
- Instalação;
- Manutenção;
- Venda de produto;
- Serviço de orçamento aprovado;
- Outros.

Permitir relacionar a receita com:
- Cliente;
- OS;
- Orçamento;
- Contrato;
- Conta bancária;
- Forma de recebimento.

Ao importar o extrato, identificar os recebimentos já registrados no sistema.

Não duplicar a receita quando o recebimento aparecer posteriormente no extrato.

Quando a origem da entrada não for conhecida, classificar como não identificada até que o administrador faça a conferência.

==================================================
13. CONTROLES, PERMISSÕES E AUDITORIA
==================================================

ADMINISTRADOR:
- Acesso completo;
- Aprovação de despesas;
- Consulta de todas as movimentações;
- Alteração autorizada de classificações;
- Conciliação bancária;
- Controle de cartões;
- Relatórios financeiros;
- Gestão de usuários.

GESTOR:
- Acesso conforme permissões;
- Consulta e lançamento de despesas e receitas autorizadas;
- Acompanhamento das OS;
- Acompanhamento de despesas operacionais.

TÉCNICO:
- Registro de despesas;
- Indicação de finalidade;
- Vinculação a OS;
- Envio de comprovantes;
- Consulta dos próprios lançamentos;
- Sem acesso aos relatórios financeiros completos.

Toda alteração deverá registrar:
- Usuário;
- Data;
- Informação anterior;
- Informação nova;
- Justificativa, quando necessária.

Despesas pendentes de aprovação deverão permanecer identificadas e não poderão desaparecer dos relatórios de acompanhamento.

==================================================
14. NOVA ORDEM DE PRIORIDADE DO DESENVOLVIMENTO
==================================================

O Financeiro passa a ser prioridade desta versão.

Organizar o desenvolvimento da seguinte forma:

FASE 1 — ESTRUTURA FINANCEIRA E RASTREABILIDADE
- Banco de dados financeiro;
- Receitas;
- Despesas;
- Custos diretos e indiretos;
- Lançamentos manuais;
- Despesas do técnico;
- Parcelamentos;
- Cartões;
- Histórico e documentos;
- Rastreabilidade por OS e cliente.

FASE 2 — INTEGRAÇÃO COM AGENDA E ORDENS DE SERVIÇO
- Agenda;
- OS;
- Identificadores únicos;
- Vínculo das despesas;
- Receitas relacionadas;
- Resultado por OS;
- Sincronização Android.

FASE 3 — EXTRATOS E CONCILIAÇÃO
- Importação OFX e CSV;
- Entradas e saídas em colunas separadas;
- Identificação de duplicidades;
- Conciliação;
- Controle de saldos;
- Integração com cartões e faturas.

FASE 4 — ESTOQUE E FORNECEDORES
- Compras;
- Recebimentos;
- Movimentações;
- Despesas relacionadas;
- Integração com OS;
- Integração com Financeiro.

FASE 5 — ORÇAMENTOS
- Elaboração;
- Aprovação;
- Conversão em OS;
- Integração com receitas e custos.

FASE 6 — PAINÉIS E RELATÓRIOS
- Visão financeira;
- Resultado por OS;
- Custos por técnico;
- Custos por cliente;
- Custos por categoria;
- Fluxo de caixa;
- Comparativos mensais.

==================================================
15. TESTES OBRIGATÓRIOS
==================================================

Executar os seguintes cenários:

TESTE 1:
Técnico registra uma despesa de R$ 100,00 vinculada à OS 001.

Verificar se ela aparece no Financeiro como custo direto daquela OS.

TESTE 2:
Técnico registra almoço de R$ 35,00 sem OS.

Verificar se aparece como custo indireto.

TESTE 3:
Administrador registra manualmente uma despesa de R$ 250,00.

Verificar se aparece no Financeiro mesmo sem importação de extrato.

TESTE 4:
Compra de R$ 1.200,00 em três parcelas no cartão de crédito, vinculada à OS 00125.

Verificar:
- Dezembro: R$ 400,00, parcela 1/3;
- Janeiro: R$ 400,00, parcela 2/3;
- Fevereiro: R$ 400,00, parcela 3/3.

Verificar se todas as parcelas continuam vinculadas à mesma OS.

TESTE 5:
Pagamento da fatura do cartão.

Verificar se o pagamento liquida as obrigações sem gerar novas despesas duplicadas.

TESTE 6:
Importar um extrato com uma entrada de R$ 500,00 e uma saída de R$ 250,00.

Verificar se os valores aparecem em colunas separadas.

TESTE 7:
Importar novamente o mesmo extrato.

Verificar se não ocorre duplicidade.

TESTE 8:
Registrar uma despesa manual e posteriormente importar sua correspondente transação bancária.

Verificar se o sistema identifica a correspondência e permite conciliação.

TESTE 9:
Registrar uma compra de produtos para uma OS e verificar a integração entre fornecedor, estoque e financeiro.

TESTE 10:
Registrar uma receita de serviço e verificar sua relação com cliente, OS e extrato.

TESTE 11:
Registrar uma despesa offline no Android e sincronizar posteriormente.

Verificar se o lançamento, o comprovante e a identificação do responsável foram preservados.

TESTE 12:
Consultar uma OS com despesas diretas e receitas relacionadas.

Verificar se o resultado operacional apresentado está correto e rastreável.

==================================================
16. CRITÉRIOS DE ACEITAÇÃO
==================================================

Esta versão somente poderá ser considerada concluída quando:

- Todas as despesas possuírem classificação;
- Custos diretos puderem ser vinculados às OS;
- Custos indiretos puderem ser identificados;
- Técnicos puderem indicar a finalidade das despesas;
- Administrador puder realizar lançamentos manuais;
- Receitas puderem ser registradas manualmente;
- Parcelamentos forem distribuídos corretamente;
- Pagamento de fatura não duplicar despesas;
- Extratos apresentarem entradas e saídas em colunas separadas;
- Importações repetidas não duplicarem transações;
- Conciliação identificar correspondências;
- Despesas e receitas forem rastreáveis;
- Histórico de alterações estiver funcionando;
- Sincronização offline estiver validada;
- Relatórios apresentarem valores reais e conferíveis.

==================================================
17. INSTRUÇÃO FINAL
==================================================

A prioridade desta atualização é tornar o Financeiro do AquaPlin Sistemas confiável e rastreável.

O administrador deverá conseguir responder, a qualquer momento:

1. Quanto entrou na empresa?
2. Quanto saiu?
3. Qual foi a finalidade de cada despesa?
4. Quem realizou o gasto?
5. Qual despesa pertence a uma OS?
6. Quais despesas são indiretas?
7. Quanto cada OS custou?
8. Quanto foi gasto com cada cliente?
9. Quanto foi gasto por cada técnico?
10. Quanto foi gasto com cada fornecedor?
11. Quais parcelas ainda vencerão?
12. Quais valores foram efetivamente pagos?
13. Quais receitas foram efetivamente recebidas?
14. Quais movimentações já foram conciliadas com o banco?
15. Quais lançamentos ainda precisam de identificação?

O sistema deverá fornecer respostas com base nos registros reais, sem estimativas apresentadas como fatos e sem duplicidade.

Não implementar somente telas e gráficos.

Implementar os processos, relacionamentos, cálculos, validações, controles e integrações necessários para que a informação financeira seja confiável.

Antes de iniciar, auditar o projeto existente, apresentar as alterações necessárias e preservar integralmente os dados atuais.

Desenvolver progressivamente, testar cada etapa e somente considerar concluída uma funcionalidade quando estiver efetivamente operacional.
