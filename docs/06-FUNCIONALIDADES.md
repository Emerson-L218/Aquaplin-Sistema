# Relação das funcionalidades (1ª etapa)

Versão 0.16.0. Tudo abaixo está implementado **e coberto por testes
automáticos** (ver `03-RELATORIO-DE-TESTES.md`).

## Programa do escritório (Windows)

| Menu | Funcionalidade |
|---|---|
| Acesso | Criação do administrador no primeiro uso; login com senha (Argon2id); bloqueio de 5 min após 5 tentativas erradas; sessão expira após 12 h sem uso; troca de senha obrigatória no 1º acesso; trocar usuário |
| Cadastro › Clientes | Clientes **fixos, temporários e avulsos**; código sequencial (CLI-000001); CPF/CNPJ, telefones, e-mail e CEP validados; endereço automático pelo CEP (ViaCEP; sem internet, preenchimento manual); **dados da empresa pelo CNPJ** (BrasilAPI: razão social, telefone, e-mail e endereço, só nos campos vazios); **sugestões ao digitar** cidade e bairro (o que já foi usado antes); aviso de cadastro parecido (telefone/nome/documento); pesquisa, filtros e paginação; arquivar e reativar com o mesmo código; temporadas de verão (temporários entram na temporada vigente ou na próxima, encerramento com confirmação do administrador); exclusão só pelo administrador e só sem histórico; **importação por planilha** (.xlsx) com prévia e aviso de repetidos; **dias de atendimento** (seg. a dom., mais de um) e **frequência da visita** (semanal, quinzenal ou mensal, com a data de referência) com filtro da lista por dia; **mensalidade com histórico de reajustes** (valor, data a partir da qual vale, motivo e quem registrou; nada é apagado) — o valor só aparece para administrador e gestor; **reajuste de mensalidades em lote** (percentual, data, motivo, prévia cliente a cliente e arredondamento opcional; quem já tem reajuste na data fica de fora) |
| Ficha do cliente (11 abas) | Dados · Piscinas · Equipamentos · Água · Estoque · Compras · Serviços · Extras · Manutenções · Histórico · Documentos |
| Piscinas | Formatos retangular, quadrada, circular e oval; profundidade mínima/máxima ou média manual; **volume calculado na hora** (m³ e litros) com a memória de cálculo; histórico de alterações |
| Equipamentos | **Vários equipamentos/motores por cliente**; potência em W, kW ou CV; horas por dia e dias por mês; **consumo em kWh** individual e total, com custo pela tarifa; substituição guarda o antigo; histórico por equipamento (serviços e manutenções) |
| Produtos | Base oficial **única** importada da planilha (Marca, Categoria, Produto, Função) com prévia; reimportar não duplica e não apaga; divergências só mudam a base se marcadas; unidade, desativação e cadastro manual só pelo administrador; **dose usual** (ex.: 0,04 kg a cada 10 m³) definida pelo administrador; **correção da água** (ex.: 0,1 kg a cada 10 m³ sobe o pH em 0,2), usada nas sugestões da medição |
| Estoque do cliente | Estoque inicial, compras (com fornecedor, validade e valores), reposições, aplicações, perdas, vencidos e ajustes — **tudo por movimentações com lotes** (FIFO por validade); saldo nunca negativo (excedente vira pendência para o administrador); estorno e correção; **histórico de compras preservado**; consumo médio mensal e **duração estimada** do saldo; estoque mínimo |
| Produtos › Estoque da AquaPlin e compras | **Administrador e gestor.** O **depósito da AquaPlin**, separado do estoque de cada cliente. **Nova compra** de fornecedor ou **Importar nota (XML)** da NF-e: a nota preenche fornecedor (pelo CNPJ; se não existir, é cadastrado), número, data, itens, total com frete e os boletos; cada item já vem com o **produto sugerido** (pelo que foi ligado antes àquela descrição da nota, ou pelo nome parecido). A mesma nota não entra duas vezes. A compra gera **uma despesa** no Financeiro (origem *Compra*, padrão *Produtos químicos* / custo direto; já paga, a pagar em boleto ou no cartão) e a **entrada no depósito** (com validade). Compra feita para uma OS fica ligada a ela; marcando *Já foi aplicado nesta OS* os produtos entram e saem na hora (nada fica em estoque). Tabela com saldo, **custo médio**, valor em estoque, última compra e validade. Ações por produto: **Entregar ao cliente** (sai do depósito e entra no estoque do cliente, **sem despesa nova**), **Aplicar direto numa OS** (sem passar pelo estoque do cliente) e **Ajuste/perda** (com motivo). Saldo nunca fica negativo. **Cancelar compra** lançada por engano (cancela a despesa e tira os produtos; fica no histórico). **Compras dos clientes**: as compras antigas do estoque dos clientes aparecem para dizer, uma a uma ou todas de uma vez, se **a AquaPlin pagou** (vira despesa na data da compra, ligada ao cliente) ou **o cliente pagou** |
| Produtos › Pendências de estoque | O administrador resolve as saídas maiores que o saldo (entrada não lançada, quantidade corrigida, aceitar ou estornar) |
| Serviços e manutenções | **Quantidade sugerida pelo volume** da piscina × dose do produto (o técnico pode mudar); **Repetir último serviço** (preenche tipo, piscina, descrição, equipamentos, materiais e produtos com as mesmas quantidades); serviços de rotina e extras com tipo, data, situação, técnico, piscina, equipamentos, materiais, **produtos aplicados (descontam o estoque uma única vez)**, observações e fotos; manutenções de equipamento; histórico organizado nas abas |
| Ficha › Água | **Parâmetros da água**: pH, cloro livre, cloro total e alcalinidade total (obrigatórios: pH e cloro livre), aspecto (cristalina, turva, leitosa, verde), piscina, data e observações. Cada valor fica **verde, amarelo ou vermelho** pelas **faixas ideais** (padrão: pH 7,2 a 7,6; cloro 1 a 3 ppm; alcalinidade 80 a 120 ppm), que o administrador muda em *Faixas ideais*. **Cloro combinado** (total − livre) acima de 0,2 ppm avisa para fazer supercloração. Gráfico da evolução de cada parâmetro com a faixa ideal em verde e tabela das medições (excluir medição digitada errada fica no histórico). **Sugestão de correção**: depois de salvar, o programa sugere o produto e a quantidade pelo volume da piscina e pela *correção da água* de cada produto (primeiro os que o cliente tem em casa), com o botão **Aplicar** que já abre a saída do estoque preenchida |
| Documentos e fotos | Anexos em qualquer parte da ficha; o mesmo arquivo nunca é guardado duas vezes |
| Agenda › Orçamentos | **Administrador e gestor.** Orçamentos de limpeza, manutenção, serviços elétricos e hidráulicos, instalações, materiais e equipamentos, numerados (**ORC-0017**; o próximo número pode continuar a numeração do papel). Itens de serviço, produto, material ou equipamento com quantidade, unidade, **preço ao cliente** e **custo previsto** (o custo e o resultado previsto aparecem só para a AquaPlin, nunca no PDF); piscina do serviço, desconto, validade (padrão 7 dias), condições de pagamento, prazo e observações (os textos padrão vêm de *Dados da empresa no PDF*). **Modelos prontos**: *Salvar como modelo* guarda título, itens, preços e textos; no *Novo orçamento*, *Começar de um modelo pronto* preenche tudo. **Aviso de vencendo**: a lista avisa os orçamentos sem resposta que vencem em até 3 dias (filtro *Vencendo*). Ao digitar um item, o programa sugere os **itens já usados** com o último preço e custo. **Gerar PDF** no modelo da AquaPlin (logo, Space Grotesk, cliente, local do serviço com a piscina e o volume, itens por mão de obra/materiais/equipamentos, total, condições, prazo, validade, observações e assinatura) com o nome `Orcam_0017_Cliente.pdf`; **WhatsApp** guarda o PDF, mostra o arquivo na pasta e abre a conversa do cliente com a mensagem pronta. Os dois marcam o orçamento como *Enviado*. **Cliente aprovou**: escolhe dia/hora, tipo de serviço e técnico; vira uma **OS agendada** (aparece na Agenda, com os materiais) e, se marcado, a **receita a receber** (origem *Orçamento*, categoria *Orçamentos aprovados*, ligada ao cliente e à OS, em parcelas). **Cliente recusou** (com motivo), **Cancelar** (feito por engano) e **Duplicar** (para outro orçamento parecido). Editar só antes da decisão; nada é apagado. Situações: rascunho, enviado, aprovado, recusado, cancelado e *vencido* (passou da validade sem resposta). No **Financeiro desta OS** aparece o **previsto no orçamento × realizado** |
| Orçamentos › Composições de preço e Custos da empresa | **Administrador e gestor** (só no PC; não vai ao celular). A planilha CPU dentro do programa: **Parâmetros** (MEI/DAS com lembrete do salário mínimo em janeiro, mão de obra, ocupação com a **ocupação real da Agenda** dos últimos 30 dias, imprevistos, margem, taxas, carro com o **preço do último abastecimento** lançado no Financeiro), **A Custos fixos** (com a média dos últimos 12 meses do Financeiro por categoria e *Usar média*), **B Equipamentos** (depreciação), **C Veículo**, **D Produtos** (dose por m³, ligado à base de produtos, *Atualizar custos pelas compras*) e **E Materiais**. Calcula custo/hora, hora técnica, custo/km, custo dos produtos por m³. **Composições**: visita de manutenção (por m³ e visitas/mês) e serviços avulsos, com horas, deslocamento, km, materiais e % próprios; quadro CPU, preço, preço mensal, simulação por cliente (volume e frequência da ficha, mensalidade atual) e **aviso do teto do MEI**. *Nova*, *Duplicar*, *Inserir em orçamento* (ou *Inserir da composição de preço* no Novo orçamento: preenche valor e custo). Ao **Salvar**, mostra antes quanto muda o preço de cada composição; *Desfazer* volta ao salvo. Ao aprovar orçamento com visitas, oferece **atualizar a mensalidade** do cliente (e a receita do orçamento fica sem as visitas) |
| Agenda › Agenda de serviços | Calendário **por mês ou por semana** com os serviços (OS) de cada dia, por **técnico** e **situação** (cores); clicar no dia mostra a lista com **Reagendar**, **Cancelar** (com motivo) e **Abrir ficha**. **Agendar serviço** (cliente, tipo, piscina, técnico, data, hora e duração). **Arrastar e soltar** uma visita agendada para outro dia (mantém a hora; *Desfazer* logo em seguida). **Gerar visitas do mês**: prévia das visitas de rotina pelos **dias de atendimento** e pela **frequência** de cada cliente (semanal, quinzenal ou mensal), sem duplicar. Ao registrar o serviço de um cliente com visita agendada no dia, o registro já vem preenchido e conclui a visita |
| Financeiro › Painel | O que **entrou e saiu de fato** no mês (caixa), as **receitas e despesas que pertencem ao mês** (competência), o que está **em aberto** e **vencido**, despesas por classificação (direto, indireto, investimento) e por categoria, receitas por categoria e saldo registrado de cada conta. **Mês a mês**: gráfico de receitas e despesas dos últimos 12 meses com o resultado de cada mês. **Resumo por categoria**: mês, 3, 6 ou 12 meses, com quantidade, % do total, subcategorias e comparação com o período anterior. Previsto nunca aparece como recebido/pago |
| Financeiro › Lançamentos | **Lançar receita** e **Lançar despesa** (pagos, pendentes, parcelados, recorrentes ou pagos em parte); entradas e saídas em **colunas separadas**; filtros por mês (vencimento ou competência), tipo, situação (em aberto, vencidas, pagas, aguardando aprovação, canceladas), classificação, cliente, fornecedor e texto. O detalhe mostra **por que** o lançamento existe (origem, categoria, classificação, finalidade, cliente, fornecedor), **quem** gastou e quem lançou, parcelas com pagamentos e estornos, comprovantes e **histórico de alterações**. Despesa sempre classificada. Parcelas com centavos na última; vencimentos ajustáveis. Cancelar e estornar guardam o motivo (nada é apagado). Agilidade: descrições já usadas são sugeridas e repetem categoria, classificação, forma e conta do último lançamento igual; a categoria sugere a classificação; dinheiro vai para o Caixa; **F7/F8** lançam receita/despesa; botão **Pagar/Receber** na própria lista; **Lançar parecido** no detalhe |
| Financeiro › Cartões de crédito e faturas | Cadastro do cartão (só os 4 últimos números, fechamento, vencimento, limite, conta que paga). Compra no cartão à vista ou parcelada: cada parcela cai numa fatura e fica no seu mês de competência, ligada à compra original (cliente, fornecedor, finalidade). Faturas atual, futuras, fechadas, vencidas e pagas; limite comprometido e disponível; mudar parcela de fatura. **Pagar fatura** (total ou parte) só quita as compras: sai do banco no dia do pagamento e **não cria despesa nova**; estorno guardado com motivo |
| Financeiro › Ordens de Serviço | Cada serviço tem **número de OS** (OS 00001, dado pelo computador; os antigos foram numerados pela data). No lançamento, campo **Ordem de Serviço** (procura por número ou cliente; o cliente vem junto) e **Dividir entre OS** (várias OS, soma igual ao total, botão *Dividir em partes iguais*). No detalhe do serviço, **Financeiro desta OS**: receitas, custos diretos, resultado estimado, já recebido, cada lançamento clicável; indiretos, investimentos e despesas aguardando aprovação aparecem à parte e não entram no resultado. Despesa do técnico paga no crédito: **Passar para o cartão** (vai para as faturas) |
| Financeiro › Extratos e conciliação | **Só administrador.** Importa o extrato do banco em **OFX** ou **CSV** (Itaú, Bradesco, Nubank etc.: o programa reconhece as colunas Data, Descrição/Histórico, Documento, Valor ou Crédito/Débito e Saldo; vírgula ou ponto decimal; arquivo em UTF-8 ou Windows), com **prévia** (período, totais, novas e repetidas; aviso se o arquivo é de outra conta). Importar o mesmo arquivo, ou outro que repete o período, **não duplica**. Tabela com **Entradas e Saídas em colunas separadas**, saldo após cada movimentação e situação; resumo com saldo inicial, entradas, saídas, saldo final, quantidade, conciliadas, pendentes e não identificadas; filtros por conta, mês, situação, tipo e texto. **Sugestões de conciliação** (mesmo valor, data próxima, mesma conta, palavras da descrição): pagamentos já registrados, parcelas em aberto (confirmar registra o recebimento/pagamento com a data do banco, sem criar outro lançamento) e pagamentos de fatura do cartão. **Confirmar sugestões seguras** de uma vez (só as que trazem no extrato o nome ou CPF/CNPJ do cliente ou fornecedor e não são disputadas por outra movimentação). O que não tem correspondência: **Lançar receita/despesa** (valor, data e conta vêm do extrato; categoria e classificação o administrador escolhe) ou **Sem efeito** (ex.: transferência entre contas próprias). **Desfazer** guarda o motivo; nada é apagado. **Saldo do banco × sistema** na data do último extrato. No detalhe do lançamento: *Conciliação com o extrato do banco* |
| Financeiro › Faturas de clientes | Fatura mensal de cada cliente: gerar (uma por cliente e mês, com prévia), conferir em rascunho, **ajustar o valor** com justificativa, emitir uma ou todas, receber (inteira ou em parte), PDF, cancelar e histórico. Resumo do mês, filtros por mês, situação e cliente. Veja *Faturas de clientes (v0.32.0)* |
| Financeiro › Conciliação de faturas | **Só administrador.** Três colunas: fatura (original, ajustes, **valor final**, vencimento, situação), extrato do banco e resultado. Sugere, confirma em lote só o que é seguro, trata parciais, atrasados, sobras e um pagamento para várias faturas; desfazer reabre a fatura. Veja *Conciliação de faturas (v0.33.0)* |
| Financeiro › Fornecedores | Cadastro (código FOR-000001, CPF/CNPJ único), arquivar/reativar e a lista de compras e pagamentos de cada fornecedor |
| Financeiro › Contas, categorias e formas | Caixa e contas bancárias (saldo inicial), categorias e subcategorias de receita e despesa (as do pedido já vêm cadastradas), formas de pagamento e a regra das compras parceladas na competência |
| Relatórios › Consumo de produtos | **Só administrador**: comparativo (mês, 3, 6 e 12 meses contra o período anterior), ranking de produtos, meses de maior e menor consumo, média mensal, evolução em gráfico, reposição necessária e maior variação, por cliente ou geral |
| Relatórios › Financeiro | **Administrador e gestor** (permissão *ver o Financeiro*). Período por mês, trimestre ou ano, com setas para andar, e **visão de competência ou de caixa** (sem misturar previsto com realizado). Abas: **Entradas e saídas** (mensalidades, serviços extras, orçamentos executados, vendas, outros; custos diretos, indiretos, investimentos, despesas administrativas, compras, despesas dos técnicos, outras; totais, resultado e comparação com o período anterior; despesas aguardando aprovação à parte; **saldo bancário conferido com o extrato**), **Por OS** (receitas, custos diretos, resultado e margem; outros custos fora do resultado), **Por técnico**, **Por cliente** (resultado de cada cliente), **Por fornecedor**, **Por categoria**, **Parcelas futuras** (vencidas e os próximos 12 meses, com a parte parcelada), **Fluxo de caixa** (dia a dia com o saldo de todas as contas e o previsto à parte) e **Comparar anos** (mês a mês contra o ano anterior). **Exportar planilha** (CSV que o Excel abre) em qualquer aba. O Painel financeiro tem o botão *Relatórios* |
| Configurações | Usuários e permissões (perfis + exceções por usuário); backup e restauração; dispositivos e sincronização; **atualização do sistema com um clique** (verifica no GitHub, faz backup, instala por cima e abre de novo; já baixa o app do técnico para os celulares) |
| Atalhos do teclado | F2 cliente novo · F3 ou Ctrl+F pesquisar · F4 lista de clientes · F7 receita e F8 despesa (telas do Financeiro) · Ctrl+S salvar o cadastro · Enter passa ao próximo campo (lista em Ajuda › Atalhos do teclado) |
| Barra lateral e status | Pesquisa rápida de clientes, clientes ativos da temporada, usuário conectado, situação da sincronização, estado do banco e versão |

## Aplicativo do técnico (Android)

Conectar ao computador por código; entrar com login e senha (sem rede);
procurar clientes (com o filtro **atendimento de hoje**, que vira a **rota do dia**: botão **Atendido** abre o registro já preenchido com o último serviço e o cliente fica marcado como atendido); botões **Ligar, WhatsApp e Mapa** na ficha do cliente; ver dados, **dias de atendimento**, endereço, piscinas, produtos na casa do
cliente e serviços; **registrar serviço** (rotina ou extra) com produtos
aplicados; **aplicar produto**; fotos pela câmera ou galeria; trabalhar
**sem rede** e **sincronizar** no Wi-Fi do escritório, sem duplicar nada; **atualizar o app** com a versão que está no computador (botão "Atualizar app");
ver registros recusados; atualizar usuários e senhas antes de entrar.
**Água**: a ficha do cliente mostra a **última medição** com as cores; **Medir água**
(também oferecido logo depois de registrar um serviço) com botões **+ e −**,
**Repetir valores da última**, cores na hora, cloro combinado e, ao salvar,
a **sugestão de produto e quantidade** com o botão *Aplicar*. Sem rede; vai
ao escritório na sincronização.
**Equipamentos**: a ficha mostra os equipamentos em uso com a **última
manutenção**; a página do equipamento tem dados, **fotos** e **histórico**;
**Registrar manutenção** (o equipamento do serviço de hoje já vem escolhido)
e em seguida **fotos da manutenção** pela câmera ou galeria.
**Tarefas do serviço**: cada tipo de serviço tem sua lista de tarefas
(a *Limpeza* já vem com 7: aspirar, escovar, peneirar, cesto do skimmer,
pré-filtro, retrolavar, medir a água); no registro, cada tarefa é marcada com
um toque ou **Marcar todas**; o escritório muda a lista no PC (lápis ao lado
de *Tarefas feitas*). As tarefas feitas aparecem no detalhe do serviço.
**Produto acabando**: o quadro de produtos avisa o que está sem estoque ou
abaixo do mínimo; o sino ao lado do produto **avisa o escritório** (com
recado). No PC, o **sino de notificações** mostra os avisos; *Resolvido*
tira da lista.
**Corrigir o que já foi salvo** (T3): no detalhe do serviço (*Corrigir*,
e *Corrigir* ao lado de cada produto aplicado — o estoque é acertado
sozinho), na medição da água, na manutenção (pelo histórico do
equipamento) e na despesa que aguarda aprovação. A tela abre preenchida; é
só trocar o que estava errado. Antes de sincronizar a correção vai junto;
depois, vai como correção e fica no histórico do PC. Se o escritório também
mudou o mesmo registro, vale o que está no PC e o celular mostra o aviso em
"registros recusados". Excluir continua só no escritório.
**Visita rápida**: o registro já abre com o tipo do último serviço (ou
Limpeza), a piscina (se só tem uma), todas as tarefas marcadas (o técnico
desmarca o que não fez) e a linha "Hoje · Concluído · técnico" (toque em
*Alterar* para mudar); *Salvar e medir água* guarda e já abre a medição;
na manutenção o tipo é escolhido com um toque e as descrições mais usadas
viram botões; na despesa, as mais lançadas preenchem tudo com um toque;
em *Aplicar produto* a quantidade vem pela dose do produto e o volume da
piscina.
**Fotos antigas do escritório** (T4): a ficha do cliente no celular tem o
quadro **Fotos** com todas as fotos do cliente, também as tiradas no PC.
As que ainda não estão no celular aparecem como *Ver foto*: um toque baixa
pelo Wi-Fi do escritório e a foto fica guardada (até 300 MB; passando
disso, o celular apaga as abertas há mais tempo, nunca no PC). Ao
sincronizar, o celular já traz as fotos dos clientes da agenda de hoje e
amanhã (pode desligar no menu ⋮ › *Fotos do escritório*). **Aplicar
produto sem serviço** feito hoje aparece em "Aplicado hoje" com *Corrigir*
(o estoque é acertado sozinho).
**Dados protegidos** (T5): o banco do celular é cifrado com uma chave
guardada no cofre do Android. Se o celular for perdido, quem copiar o
arquivo não consegue ler os dados. A troca é automática na atualização e
não perde nada do que falta enviar.
**Minhas despesas**: o técnico lança o que gastou no trabalho (material,
combustível, lanche), **sem rede**, com a **foto do cupom** — o app **lê o
valor da foto** (o técnico confere) — e a **OS de hoje já sugerida**; forma
de pagamento (repete a última), parcelas no crédito, data e finalidade. A
despesa vai ao escritório na sincronização e fica **aguardando aprovação**;
com OS é custo direto dela, sem OS segue a categoria (almoço = indireto).
**Agenda de hoje**: as visitas agendadas do técnico (e as sem técnico) na
tela inicial, com **Cheguei** (marca a hora de chegada) e **Concluir** (abre
o registro do serviço já preenchido e marca a hora de saída), sem rede.
**Aviso de visita sem concluir**: visitas de dias anteriores (até 30 dias)
que ficaram sem "Concluir" aparecem num quadro vermelho no topo, com o
botão Concluir (o registro abre com a data da visita); na agenda de hoje,
quem tocou em "Cheguei" há mais de 3 horas vê "não esqueça de concluir".

## Permissões por perfil (padrão)

O administrador pode liberar ou bloquear permissões individualmente para
cada usuário (Configurações › Usuários e permissões).

| Permissão | Administrador | Gestor | Técnico |
|---|:-:|:-:|:-:|
| Consultar clientes | ✔ | ✔ | ✔ |
| Cadastrar e alterar clientes | ✔ | ✔ | — |
| Ver e reajustar mensalidades | ✔ | ✔ | — |
| Arquivar e reativar clientes | ✔ | ✔ | — |
| Excluir clientes sem histórico | ✔ | — | — |
| Consultar o histórico dos clientes | ✔ | ✔ | ✔ |
| Cadastrar e alterar piscinas | ✔ | ✔ | — |
| Cadastrar e alterar equipamentos | ✔ | ✔ | ✔ |
| Registrar serviços e manutenções | ✔ | ✔ | ✔ |
| Consultar a base oficial de produtos | ✔ | ✔ | ✔ |
| Importar e atualizar a base oficial de produtos | ✔ | — | — |
| Cadastrar novos produtos (procedimento autorizado) | ✔ | — | — |
| Consultar o estoque dos clientes | ✔ | ✔ | ✔ |
| Registrar compras de produtos | ✔ | ✔ | — |
| Registrar aplicações de produtos | ✔ | ✔ | ✔ |
| Autorizar ajustes e pendências de estoque | ✔ | — | — |
| Ver valores de compras | ✔ | ✔ | — |
| Ver o Financeiro (painel, lançamentos, contas a pagar e receber) | ✔ | ✔ | — |
| Lançar receitas e despesas, pagamentos e recebimentos | ✔ | ✔ | — |
| Aprovar despesas, cancelar e reclassificar lançamentos | ✔ | — | — |
| Cadastrar contas, caixa e formas de pagamento | ✔ | — | — |
| Cadastrar categorias financeiras | ✔ | — | — |
| Cadastrar e alterar fornecedores | ✔ | ✔ | — |
| Relatórios, comparativos e detalhes de consumo | ✔ | — | — |
| Cadastrar e gerenciar usuários | ✔ | — | — |
| Gerenciar permissões | ✔ | — | — |
| Alterar configurações gerais | ✔ | — | — |
| Executar backup | ✔ | ✔ | — |
| Restaurar backup | ✔ | — | — |
| Parear e revogar dispositivos de sincronização | ✔ | — | — |
| Consultar registros de auditoria | ✔ | — | — |

## Ajuda do App Sistema (v0.28.0)

Menu **Ajuda › App Sistema** ou tecla **F1** em qualquer tela: abre a
ajuda já no assunto da tela aberta (com a ficha do cliente aberta, abre
"Ficha do cliente"). Assuntos à esquerda, por menu, com pesquisa (sem
acentos); à direita: onde fica, quem pode usar, para que serve, passo a
passo e dicas. **Abrir esta tela** vai direto à tela (se o usuário tiver
permissão) e **Voltar** retorna para onde estava. Inclui o app do
técnico. Os textos ficam em `apps/aquaplin/lib/shell/conteudo_ajuda.dart`
(atualizar junto com este manual quando uma tela mudar).

## Inverno: frequência e mensalidade próprias (v0.29.0)

Para clientes fixos que no inverno pedem menos visitas. Na ficha, campo
**No inverno** (igual ao resto do ano, semanal, quinzenal ou mensal) e
**Mensalidade no inverno** (histórico próprio; 0 = volta ao valor
normal). Os meses do inverno (padrão abril a setembro, pode virar o ano)
ficam na janela **Gerar visitas do mês** (*Alterar meses*). Nesses meses a
rotina da agenda e o filtro "atendimento do dia" usam a frequência de
inverno (sem data de referência, a quinzenal conta a partir do 1º dia do
inverno), e o Financeiro gera a mensalidade com o valor de inverno. O
reajuste em lote reajusta também o valor de inverno. Esquema 21.

## Lembrar pagamento por WhatsApp (v0.30.0)

Em **Financeiro › Faturas de clientes › Lembrar pagamentos** (e no
detalhe de uma mensalidade em aberto): abre a conversa do cliente com a
mensagem pronta (valor que falta, mês e vencimento). *Lembrar todos os
atrasados* abre um cliente por vez. O programa não envia sozinho e não muda
valores nem situação; só anota no histórico do lançamento que o lembrete foi
aberto. Usa o WhatsApp da ficha ou, na falta, os telefones. Sem mudança no
banco (esquema 21).

Desde a v0.33.1 a mensagem leva a **chave Pix** da empresa, informada uma
vez na própria janela (configuração `empresa.pix`; só o administrador muda,
com registro na auditoria). Sem chave, a mensagem vai sem essa frase.

## Rolagem e teclado (v0.31.0)

A barra de rolagem fica sempre visível em toda área com mais conteúdo do que
cabe; nas tabelas largas, também a horizontal, na borda de baixo. O cabeçalho
das tabelas principais continua à vista ao descer. **Page Up / Page Down**
movem quase uma tela e **Home / End** vão ao começo e ao fim, na área clicada
ou com foco (sem nenhuma, na maior área; com uma janela aberta, só nela). Em
campos de texto com conteúdo, Home e End movem o cursor; em campos de várias
linhas, as quatro teclas são do campo. Código em `apps/aquaplin/lib/ui/rolagem.dart`:
tela nova com tabela de página inteira usa `TabelaRolavel`; tabela larga dentro
de uma página usa `RolagemHorizontal`. Sem mudança no banco (esquema 21).

## Faturas de clientes (v0.32.0)

**Financeiro › Faturas de clientes** (no lugar de *Gerar mensalidades do
mês*). A fatura é o **valor a receber**; o dinheiro só conta como recebido
quando há um recebimento.

- **Gerar**: prévia dos clientes ativos com mensalidade. Uma fatura por
  cliente e mês; gerar de novo não repete. Fatura cancelada libera o mês, mas
  o cliente não vem marcado sozinho. O texto dos serviços repete o da última
  fatura do cliente.
- **Rascunho → Emitida → Parcialmente paga → Paga**, mais **Vencida** e
  **Cancelada**, calculadas sozinhas. O rascunho não entra nas contas a
  receber. Emitir cria **uma** conta a receber com o valor final.
- **Ajustes** (só administrador): desconto, acréscimo, abatimento, cobrança
  complementar, correção e outros, sempre com justificativa; guardam data,
  usuário, valor antes, depois e motivo. Não mudam a mensalidade do cadastro
  nem o valor original. Podem ser desfeitos (ficam riscados). O valor final
  não pode ficar abaixo do já recebido.
- **O mês da fatura não muda**, seja qual for a data do pagamento.
- **PDF** no modelo do orçamento, com valor original, ajustes e total.
- **Atualização do banco (esquema 22)**: tabelas `faturas` e
  `fatura_ajustes`. As mensalidades já geradas ganham a sua fatura, sem mudar
  nenhum lançamento nem recebimento. O backup automático é feito antes.

## Conciliação de faturas (v0.33.0)

**Financeiro › Conciliação de faturas**. Compara o que entrou no banco com o
**valor final da fatura** (já ajustado), nunca com a mensalidade do cadastro.

- **Resultado**: Conciliado, Pagamento parcial, Sugestão: confira, Valor
  divergente, Pendente, Recebimento não identificado e Possível duplicidade.
- **Como reconhece quem pagou**: CPF/CNPJ no extrato, nome do cliente (duas
  palavras) ou **pagador conhecido** (aprendido quando o administrador
  confirma; esquecido se a conciliação for desfeita).
- **Confirmar sugestões seguras**: só valor final igual, pagador reconhecido e
  nenhuma outra possibilidade. Duas faturas de mesmo valor, dois recebimentos
  iguais ou só o valor igual esperam a conferência.
- **Resolver / Escolher fatura**: receber só uma parte, dividir entre várias
  faturas e escolher o destino da **sobra**: crédito (vira abatimento na
  próxima fatura gerada) ou outra receita. O dinheiro entra no caixa uma vez.
- **Recebimento já lançado à mão**: só é ligado ao extrato, sem criar outro.
- **Atrasado**: a fatura fica no mês dela; o dinheiro entra na data do banco.
- **Desfazer** (com motivo): estorna o recebimento criado pela conciliação,
  reabre a fatura, desfaz o crédito e guarda o histórico. Um recebimento
  conciliado não pode ser estornado por fora: desfaça a conciliação antes.
- **Extrato sem repetição**: OFX e CSV do mesmo período são reconhecidos por
  dia, valor e nome; em caso de dúvida a linha entra como *possível
  duplicidade*. Código do banco repetido não faz perder movimentação.
- **Lançar receita** pelo extrato avisa se o cliente tem fatura em aberto com
  aquele valor.
- **Resumo e filtros**: mês, ano inteiro, cliente ou pagador, situação e conta.
- **Banco (esquema 23)**: tabelas `pagadores_conhecidos` e
  `creditos_clientes`; colunas `conciliacoes.baixa_criada` e
  `extrato_transacoes.duplicidade_de`. Só acrescenta; backup automático antes.

## Envio da fatura e histórico claro (v0.34.0)

- **Enviar a fatura pelo WhatsApp**: balão na linha do cliente em Faturas de
  clientes ou botão dentro da fatura (só depois de emitida). Abre a conversa
  com a mensagem pronta, com o valor final, e a pasta `faturas` com o PDF
  selecionado para arrastar. Fica no histórico da fatura. A mensagem e o PDF
  levam a chave Pix da empresa, se foi informada em *Lembrar pagamentos*.
- **Histórico em português** na fatura e no lançamento: "Valor final: de
  R$ 350,00 para R$ 320,00", com o nome da conta, da categoria e do cliente em
  vez de códigos. Mostra também as conciliações feitas e desfeitas.

## Fatura avulsa (v0.35.0)

- **Nova fatura**, em Financeiro › Faturas de clientes: para qualquer cliente
  (fixo, temporário ou avulso), quantas forem precisas no mês. Não interfere na
  fatura da mensalidade.
- **Cobrança nova**: ao emitir, vira uma conta a receber em *Serviços extras*.
- **Cobrança que já existe** (OS ou orçamento aprovado, de uma parcela): a
  fatura usa a mesma conta a receber, sem criar outra receita. Cancelar a
  fatura não cancela a cobrança. Também pelo lançamento › *Gerar fatura*.
- Ajuste, PDF, WhatsApp, recebimento parcial e conciliação iguais aos da
  fatura mensal.
- **Banco (esquema 24)**: coluna `faturas.tipo`. Só acrescenta.

## Fatura para pessoa sem cadastro (v0.36.0)

- Em **Nova fatura**, escreva o nome de quem não é cliente, com WhatsApp e
  CPF/CNPJ se quiser. A pessoa **não** entra no cadastro: os dados ficam só na
  fatura e podem ser corrigidos em *Alterar*.
- Se o nome digitado já é de um cliente, o programa pede para escolhê-lo.
- A conta a receber leva o nome na descrição ("Troca da areia · João").
- PDF, WhatsApp, recebimento e conciliação iguais. Na conciliação, a sobra só
  pode ser *Outra receita* (crédito exige cliente cadastrado).
- **Banco (esquema 25)**: `faturas.cliente_id` passa a ser opcional e entram
  `pessoa_nome`, `pessoa_documento` e `pessoa_whatsapp`. A tabela é recriada
  com todas as linhas copiadas.

## Preparado para os módulos futuros

Ordens de Serviço (como módulo próprio) e Equipe já estão
registrados como módulos futuros (não aparecem no
menu). A Agenda (F4) já está no menu, e os Orçamentos (F7) ficam dentro dela (Agenda › Orçamentos). Eles vão usar os mesmos clientes, produtos e identificadores.
