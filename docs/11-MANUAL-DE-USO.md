# Manual básico de utilização

## No computador do escritório

### Entrar
Abra o **AquaPlin Sistemas**, digite seu login e senha. No primeiro acesso,
crie sua senha definitiva. Para sair ou trocar de pessoa: cartão do usuário
na barra lateral › **Trocar usuário**.

### Ajuda dentro do programa
Aperte **F1** em qualquer tela (ou **Ajuda › App Sistema**): a ajuda abre
já explicando aquela tela. Pesquise por uma palavra, clique em **Abrir
esta tela** para ir até ela e em **Voltar** para retornar.

### Clientes
- **Cadastro › Clientes › Novo cliente.** Escolha o tipo:
  - **Fixo**: atendido o ano todo;
  - **Temporário**: atendido na temporada de verão;
  - **Avulso**: serviço pontual (não conta como cliente ativo).
- Digite o CEP para preencher o endereço. Se aparecer aviso de cliente
  parecido, confira antes de salvar para não duplicar.
- Para achar alguém rápido: **Pesquisar cliente** na barra lateral.
- Cliente que parou: **Arquivar** (nada é apagado). Voltou: **Reativar**
  (mesmo código e histórico).
- Fim da temporada: o programa avisa quais temporários encerrar; o
  administrador confirma.
- **Importar planilha** (botão na lista de clientes): traz vários clientes
  de uma planilha do Excel, por exemplo a do antigo app Gestão. O programa
  mostra a prévia (novos, possíveis repetidos e linhas com problema) e só
  grava os marcados depois de **Importar**. Clientes "Inativo" entram já
  arquivados; a piscina só é criada quando a planilha traz comprimento,
  largura e profundidade média (senão o volume vai para as observações).

### Ficha do cliente
Abra o cliente e use as abas:
- **Dados › Atendimento e mensalidade**:
  - marque os **dias de atendimento** (pode ser mais de um) e clique em
    **Salvar cliente**. Na lista de clientes, o filtro **Dia de
    atendimento** mostra só quem é atendido naquele dia;
  - **Frequência da visita**: *Semanal* (padrão), *Quinzenal* (a cada 14
    dias, sempre no mesmo dia da semana) ou *Mensal* (uma vez por mês, na
    mesma semana). Para quinzenal e mensal, escolha a **data de
    referência**: um dia em que a visita acontece (exemplo: a próxima
    visita). A agenda conta as semanas a partir dela;
  - **No inverno**: para o cliente fixo que no inverno quer menos visitas
    (exemplo: toda semana no ano todo e a cada 15 dias no inverno),
    escolha a frequência de inverno. Nos meses do inverno (padrão: de
    abril a setembro) a agenda gera as visitas nessa frequência sozinha;
    depois volta à normal. *Igual ao resto do ano* = não muda;
  - **Informar mensalidade** / **Reajustar** (administrador e gestor):
    digite o novo valor, a data a partir da qual ele vale e, se quiser, o
    motivo. O valor antigo fica guardado no **Histórico da mensalidade**,
    com a data e quem registrou. Um reajuste com data futura aparece como
    "Próximo valor" até a data chegar. O técnico **não** vê valores.
  - **Mensalidade no inverno**: *Informar valor de inverno* grava o valor
    só dos meses do inverno. Ao gerar as mensalidades no Financeiro, esses
    meses saem com o valor de inverno (descrição "Mensalidade 07/2027
    (inverno)") e os outros com o normal. Para voltar a cobrar o normal no
    inverno, informe 0. O reajuste em lote reajusta os dois valores.
- **Piscinas**: cadastre formato e medidas; o volume aparece na hora.
- **Equipamentos**: cadastre motores e outros aparelhos com potência e
  horário; o consumo em kWh e o custo aparecem na hora. Para trocar um
  motor, use **Substituir** (o antigo fica no histórico).
- **Água**: **Nova medição** abre a mesma tela do celular. O gráfico mostra
  a evolução do parâmetro escolhido (faixa verde = ideal) e a tabela lista
  as medições. **Faixas ideais** (administrador) muda os limites das cores.
- **Estoque**: produtos que ficam na casa do cliente. Lance o **estoque
  inicial**, as **compras** e as **saídas**. A tabela mostra saldo, consumo
  médio e quanto tempo o produto deve durar.
- **Compras**: todas as compras, preservadas.
- **Serviços** / **Extras**: registre o que foi feito e os produtos
  aplicados (saem do estoque automaticamente). Abra um serviço para anexar
  fotos ou mudar a situação.
- **Manutenções**, **Histórico** e **Documentos**: consulta e anexos.

### Produtos
- **Produtos › Base oficial**: consulta da base única de produtos.
- **Correção da água** (administrador, na Base oficial): clique em
  *definir* na coluna e informe, pelo rótulo, quanto o produto muda o
  parâmetro (ex.: *0,1 kg a cada 10 m³ sobe o pH em 0,2*). É isso que faz a
  medição da água sugerir o produto e a quantidade.
- **Produtos › Importar planilha** (administrador): escolha a planilha,
  confira a prévia e confirme.
- **Produtos › Pendências de estoque** (administrador): resolva as saídas
  maiores que o saldo.

### Agenda
- **Agenda › Agenda de serviços**: veja o mês (ou a semana, em *Semana*).
  Cada dia mostra quantos serviços tem; a cor indica a situação (agendado,
  em andamento, concluído, cancelado). Filtre por técnico e situação.
  Clique no dia para ver a lista; no menu de cada serviço: *Reagendar*,
  *Cancelar* (pede o motivo) ou *Abrir ficha*. Para mudar o dia de uma
  visita, **arraste-a** com o mouse para o novo dia (a hora não muda); se
  errar, clique em *Desfazer* na mensagem que aparece embaixo.
- **Gerar visitas do mês**: o programa mostra a prévia das visitas de rotina
  de cada cliente (pelos dias de atendimento e pela frequência). Escolha o
  tipo de serviço, o técnico e a hora e clique em *Gerar*. Pode gerar de
  novo sem medo: o que já existe não é repetido.
  A janela mostra os **meses do inverno**; clique em *Alterar meses* para
  mudar (ex.: de maio a setembro). Nesses meses vale a frequência de
  inverno de cada cliente.
- **Agendar serviço**: para uma visita fora da rotina (cliente, tipo,
  piscina, técnico, data, hora e duração).
- Quando alguém registra o serviço de um cliente que tem visita agendada no
  dia, o registro já vem preenchido e a visita fica concluída.

### Financeiro (administrador e gestor)

- **Painel financeiro**: escolha o mês nas setas. O primeiro bloco mostra o
  dinheiro que entrou e saiu de fato; o segundo, o que pertence ao mês
  (mesmo sem pagar); o terceiro, o que está em aberto e vencido. Mais
  abaixo, o gráfico **Mês a mês** (receitas e despesas dos últimos 12
  meses; pare o mouse sobre um mês para ver os valores) e o **Resumo por
  categoria** (escolha *Mês*, *3*, *6* ou *12 meses*; a seta mostra se
  subiu ou desceu em relação ao período anterior).
- **Lançamentos**: botões *Lançar receita* e *Lançar despesa* no alto. Na
  despesa, escolha a classificação (custo direto, indireto ou
  investimento) e, embaixo, se foi paga agora, fica pendente, é parcelada
  ou se repete todo mês. Clique numa linha para ver tudo sobre o
  lançamento, registrar pagamentos, anexar o comprovante, corrigir ou
  cancelar (com motivo).
- **Atalhos**: nas telas do Financeiro, **F7** lança receita e **F8** lança
  despesa. Na lista, o botão *Pagar*/*Receber* registra o pagamento sem
  abrir o detalhe. No detalhe, *Lançar parecido* copia o lançamento.
- **Cartões de crédito e faturas**: o administrador cadastra o cartão (nome,
  4 últimos números, dia de fechamento, dia de vencimento, limite e conta
  que paga a fatura). Para lançar uma compra, use *Lançar compra no cartão*
  (ou escolha *Cartão de crédito* ao lançar a despesa): o programa mostra em
  que fatura cai cada parcela. Clique numa fatura para ver as compras e use
  *Pagar fatura*: isso só quita as compras, não lança a despesa de novo.
- **Ordens de Serviço**: cada serviço ganha um número (OS 00001). Ao lançar,
  escolha a OS no campo *Ordem de Serviço* (digite o número ou o nome do
  cliente; o cliente é preenchido sozinho). Se a compra serviu a várias OS,
  ligue *Dividir entre OS*, escolha as OS e use *Dividir em partes iguais*
  (ou digite cada valor; a soma deve dar o total). Abra um serviço na ficha
  do cliente para ver o **Financeiro desta OS** e lançar receita ou despesa
  já ligada a ela.
- **Despesas do técnico**: chegam do celular como *Aguardando aprovação*
  (filtro da lista e aviso no Painel). Abra, confira o cupom e clique em
  *Aprovar* ou *Recusar* (com motivo). Se foi no cartão de crédito da
  empresa, use *Passar para o cartão* para mandá-la às faturas.
- **Extratos e conciliação** (administrador): no site ou aplicativo do
  banco, exporte o extrato em **OFX** (ou CSV). Aqui, escolha a **Conta** e
  clique em **Importar extrato**; confira a prévia e confirme. A tabela
  mostra entradas e saídas em colunas separadas. Clique numa movimentação:
  - se aparecer uma **sugestão**, confira e clique em **Confirmar** (se for
    uma conta em aberto, ela fica paga/recebida com a data do banco);
  - se não houver, use **Lançar receita/despesa** e escolha a categoria;
  - transferência entre contas da empresa: **Sem efeito**.
  O botão **Confirmar sugestões seguras** faz de uma vez as que só têm uma
  correspondência certa. No alto aparece o saldo do banco comparado com o
  do sistema.
- **Orçamentos** (menu Agenda › Orçamentos): na primeira vez, clique em *Dados da
  empresa no PDF* e preencha nome, CNPJ, telefone, WhatsApp, e-mail,
  Instagram, endereço, quem assina e a **imagem da assinatura**; ali também
  ficam a validade padrão, o **próximo número** (para continuar a
  numeração do papel) e os textos que todo orçamento novo já traz
  (condições de pagamento, prazo, observações). Depois, **Novo orçamento**:
  se tiver um modelo, escolha em *Começar de um modelo pronto*; escolha o
  cliente (e a piscina, se ele tiver mais de uma), o tipo e o título; em cada
  item, digite a descrição (o programa sugere itens já usados, com o último
  preço), a quantidade, o valor ao cliente e, se quiser, o custo (só você
  vê). Salve e clique em **Gerar PDF**, ou em **WhatsApp**: a conversa do
  cliente abre com a mensagem pronta e a pasta mostra o PDF, é só arrastar o
  arquivo para a conversa. Para reaproveitar, **Salvar como modelo**. Quando
  aparecer o aviso amarelo de orçamento vencendo, mande uma mensagem ao
  cliente. Quando ele
  aprovar, clique em **Cliente aprovou**, escolha o dia do serviço e
  confirme: a OS entra na Agenda e a receita fica a receber no Financeiro.
  Se ele não quiser, **Cliente recusou** (anote o motivo). Para fazer um
  parecido, use **Duplicar**.
- **Composições de preço e Custos da empresa** (abas dentro de Orçamentos,
  vindas da planilha CPU): os campos **amarelos** são para você mudar; o
  resto o programa calcula. Em *Custos da empresa*, aba **Parâmetros**,
  ficam o salário mínimo e o ISS (todo janeiro aparece o lembrete de
  atualizar), dias e horas de trabalho, ocupação, imprevistos, margem,
  taxas e o carro. Ao lado da ocupação aparece a **ocupação real da
  Agenda** (últimos 30 dias) e ao lado do combustível o **preço do último
  abastecimento**: clique em *Usar* para copiar. Para o programa achar o
  preço do litro, escreva os litros na despesa de combustível (ex.:
  "Gasolina 30 L"). Nas abas **A** a **E** ficam os custos fixos (com a
  **média dos últimos 12 meses do Financeiro** e o botão *Usar média*),
  equipamentos, veículo, produtos (botão **Atualizar custos pelas compras**)
  e materiais. Clique em **Salvar**: antes, o programa mostra **quanto muda
  o preço** de cada composição. Em *Composições de preço*, abra uma, escolha
  um cliente para simular (volume da piscina e visitas por mês vêm da
  ficha, e aparece a mensalidade atual dele) e clique em **Inserir em
  orçamento**; ou, no *Novo orçamento*, use **Inserir da composição de
  preço**. O aviso vermelho do **teto do MEI** aparece quando a agenda cheia
  passaria do limite. Ao aprovar um orçamento com visitas de manutenção, o
  programa oferece **atualizar a mensalidade do cliente**; nesse caso, a
  receita do orçamento lança só o que não é visita (as visitas entram pela
  mensalidade).
- **Estoque da AquaPlin e compras** (menu Produtos): para lançar uma
  compra de fornecedor, clique em **Importar nota (XML)** e escolha o
  arquivo .xml que o fornecedor manda por e-mail (ou use **Nova compra** e
  preencha à mão). Confira o produto de cada item e a **quantidade na
  unidade do produto** (ex.: 2 baldes de 10 kg = 20 kg; o valor é por kg).
  Escolha se já foi paga, se é boleto ou cartão, e clique em **Lançar
  compra**: a despesa vai para o Financeiro e os produtos para o depósito.
  Na tabela, use os botões de cada produto para **entregar ao cliente**
  (vai para o estoque dele), **aplicar direto numa OS** ou **ajustar**.
  Se aparecer o aviso de **compras dos clientes**, clique em *Ver compras
  dos clientes*, marque as que a AquaPlin pagou e clique em *A AquaPlin
  pagou* (ou *O cliente pagou*).
- **Faturas de clientes**: na primeira vez que abrir o Painel no mês, o
  programa avisa quantas faturas faltam. Clique em *Gerar faturas do mês*,
  confira a lista e clique em *Gerar rascunhos*. Se um cliente deve pagar
  outro valor só neste mês, clique nele e em *Ajustar valor* (precisa de
  justificativa; a mensalidade do cadastro não muda). Depois clique em
  *Emitir rascunhos*. Quando o cliente pagar, clique em *Receber*; pode ser
  só uma parte. *Salvar PDF*, dentro da fatura, guarda o arquivo para mandar
  ao cliente. O dia de vencimento fica na ficha, ao lado da mensalidade
  (*mudar*).
- **Lembrar pagamentos** (na mesma tela): mostra as mensalidades atrasadas do
  mês. Clique em *Lembrar* no cliente, ou em *Lembrar todos os atrasados*
  para ir um por um. O WhatsApp abre com a mensagem pronta (valor, mês e
  vencimento); quem envia é você. Em *Chave Pix › Informar* (só o
  administrador), guarde a chave para ela ir em todas as mensagens. O botão também aparece ao abrir uma
  mensalidade em aberto em *Lançamentos*.
- **Nova fatura (avulsa)**: para serviço extra ou cliente que não é fixo nem
  temporário. Escolha o cliente na lista ou escreva o nome de quem não é
  cliente (não precisa cadastrar). Escreva o serviço, o valor e o vencimento e
  clique em *Emitir fatura*. Se o serviço já foi lançado, escolha a cobrança
  em *O que cobrar* para não cobrar duas vezes.
- **Enviar a fatura ao cliente**: depois de emitir, clique no balão na linha
  do cliente (ou em *WhatsApp*, dentro da fatura). A conversa abre com a
  mensagem pronta e a pasta abre com o PDF selecionado: arraste o PDF para a
  conversa e envie.
- **Conciliação de faturas** (só administrador): no começo do mês, baixe o
  extrato no site do banco (OFX de preferência) e clique em *Importar
  extrato*. Clique em *Confirmar sugestões seguras*. Depois olhe a coluna
  *Resultado* das outras linhas: *Confirmar* se a pessoa for a certa,
  *Resolver* se o valor veio diferente, *Escolher fatura* se o programa não
  reconheceu quem pagou. *Desfazer* pede o motivo e reabre a fatura. Se a
  esposa paga pelo cliente, confirme uma vez: nas próximas o programa
  reconhece.
- **Fornecedores** e **Contas, categorias e formas de pagamento**: cadastros
  usados nos lançamentos.

### Relatórios
**Relatórios › Financeiro** (administrador e gestor): escolha Mês,
Trimestre ou Ano e use as setas para andar no tempo. *Competência* mostra o
que pertence ao período (pago ou não); *Caixa* mostra só o que entrou e saiu
de fato. Nas abas você vê entradas e saídas, o resultado de cada OS, os
gastos por técnico, cliente, fornecedor e categoria, as parcelas que ainda
vão vencer, o fluxo de caixa dia a dia e a comparação com o ano anterior.
**Exportar planilha** salva o que está na tela para abrir no Excel.

**Relatórios › Consumo de produtos** (só administrador): escolha o cliente (ou todos), o
produto e o período do comparativo.

### Configurações
- **Usuários e permissões** (administrador): cadastre pessoas, redefina
  senhas, ajuste permissões.
- **Backup e restauração**: veja `09-BACKUP-E-RESTAURACAO.md`.
- **Dispositivos e sincronização**: veja `10-SINCRONIZACAO.md`.

## No celular do técnico

1. Abra o **AquaPlin Técnico** e entre com seu login e senha.
2. Procure o cliente e toque nele. O botão **Atendimento de hoje** mostra
   só os clientes marcados para o dia; a ficha mostra os dias de atendimento.
3. **Registrar serviço**: escolha o tipo, a situação e, se usou produto,
   **Adicionar produto aplicado** com a quantidade. Salve.
   Na tela inicial, **Agenda de hoje** mostra as visitas marcadas: toque em
   **Cheguei** ao chegar e em **Concluir** ao terminar (o registro abre já
   preenchido). Se ficou alguma visita de dias anteriores sem concluir,
   aparece o aviso vermelho **Esqueceu de concluir**: toque em *Concluir* e
   registre o que foi feito (se a visita não aconteceu, avise o escritório).
4. Para fotos: abra o serviço na lista › **Tirar foto** ou **Da galeria**.
   O quadro **Fotos** no fim da ficha mostra todas as fotos do cliente.
   As que estão só no computador aparecem como **Ver foto**: toque, no
   Wi-Fi do escritório, e ela fica guardada no celular. Ao sincronizar, as
   fotos dos clientes da agenda de hoje e amanhã já vêm sozinhas (menu ⋮ ›
   *Fotos do escritório* para desligar e ver o espaço usado).
5. **Aplicar produto** (sem serviço): escolha o produto e a quantidade.
   Errou? Em "Aplicado hoje (sem serviço)", toque em **Corrigir**.
   **Medir água** (no quadro *Água* da ficha, ou no aviso que aparece
   depois de registrar um serviço): digite ou use **+ / −**; *Repetir
   valores da última* copia a medição anterior. A cor mostra na hora se
   está bom (verde), atenção (amarelo) ou fora (vermelho). Ao salvar, se
   algo precisar de correção, aparece o produto e a quantidade sugeridos:
   toque em **Aplicar** e confira antes de gravar.
   **Tarefas feitas**: no registro do serviço, toque em cada tarefa que fez
   (ou *Marcar todas*). A lista de cada tipo de serviço é mudada no PC, no
   lápis ao lado de *Tarefas feitas*.
   **Equipamentos**: no quadro *Equipamentos* da ficha, toque no equipamento
   para ver dados, fotos e histórico; **Registrar manutenção** e depois
   fotografe a peça ou o conserto (opcional).
   **Produto acabando**: se aparecer o aviso laranja no quadro *Produtos na
   casa do cliente*, toque no sino ao lado do produto e escreva um recado
   (opcional). O escritório vê o aviso no **sino** do PC depois da
   sincronização e marca *Resolvido* quando repor.
   **Registro rápido**: o serviço já vem com o tipo, a piscina e todas as
   tarefas marcadas: desmarque o que não fez e toque em **Salvar e medir
   água** para já medir. Para mudar data, situação ou técnico, toque em
   *Alterar*.
   **Errou alguma coisa?** Toque no serviço e em **Corrigir** (ou em
   *Corrigir* ao lado do produto aplicado para acertar a quantidade). Na
   água, toque em *Corrigir* embaixo da última medição; na manutenção, abra
   o equipamento, toque na manutenção e em *Corrigir*; na despesa, toque nela
   enquanto estiver *Aguardando aprovação*. A correção vai ao escritório na
   sincronização. Se o escritório também tiver mudado o mesmo registro, vale
   o que está no computador e aparece o aviso em "registros recusados".
6. **Minhas despesas** (botão na tela inicial) › **Nova despesa**: toque em
   *Fotografar o cupom* — o app lê o valor sozinho; confira. Escreva o que
   comprou, escolha a categoria; a OS de hoje já vem marcada (troque para
   *Sem OS* se foi um gasto geral, como almoço). Toque em *Guardar despesa*.
7. Pode trabalhar sem internet. No escritório, toque em **Sincronizar**.
   Os dados do celular ficam trancados (menu ⋮ mostra "Dados do celular
   protegidos"). Se um dia aparecer o aviso de que os dados não puderam ser
   abertos, conecte de novo ao computador (código de pareamento) e tudo
   volta.
8. Se aparecer "registros recusados", toque para ver o motivo e avise o
   escritório.
