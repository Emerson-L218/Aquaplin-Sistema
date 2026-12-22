import 'package:material_ui/material_ui.dart';

import 'estado_shell.dart';

/// Um assunto da ajuda do App Sistema (menu Ajuda › App Sistema, ou F1).
///
/// Os textos aceitam **negrito** entre dois asteriscos.
class TopicoAjuda {
  const TopicoAjuda({
    required this.id,
    required this.grupo,
    required this.titulo,
    required this.icone,
    required this.ondeFica,
    required this.paraQueServe,
    this.paginas = const [],
    this.passos = const [],
    this.dicas = const [],
    this.quemPode,
  });

  final String id;

  /// Grupo da lista (normalmente o nome do menu).
  final String grupo;
  final String titulo;
  final IconData icone;

  /// Caminho no menu, por exemplo "Agenda › Agenda de serviços".
  final String ondeFica;
  final String paraQueServe;

  /// Telas do programa que abrem este assunto quando se aperta F1.
  final List<String> paginas;
  final List<String> passos;
  final List<String> dicas;

  /// Quem pode usar (quando nem todo usuário vê a tela).
  final String? quemPode;

  /// Todo o texto, sem acentos e em minúsculas, para a pesquisa.
  String get textoPesquisa => semAcentos(
    [
      grupo,
      titulo,
      ondeFica,
      paraQueServe,
      ...passos,
      ...dicas,
      quemPode ?? '',
    ].join(' ').replaceAll('*', ''),
  );
}

/// Tira acentos e deixa em minúsculas (para pesquisar "orcamento" e achar
/// "Orçamento").
String semAcentos(String texto) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const para = 'aaaaaeeeeiiiiooooouuuucn';
  final buffer = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = de.indexOf(c);
    buffer.write(i >= 0 ? para[i] : c);
  }
  return buffer.toString();
}

/// Assunto que o F1 abre para a tela [pagina] (com a ficha do cliente
/// aberta quando [fichaAberta]).
String topicoDaPagina(String pagina, {bool fichaAberta = false}) {
  if (fichaAberta &&
      (pagina == Paginas.clientes || pagina == Paginas.historico)) {
    return 'ficha';
  }
  for (final t in topicosAjuda) {
    if (t.paginas.contains(pagina)) return t.id;
  }
  return 'comecar';
}

const _gInicio = 'Primeiros passos';
const _gCadastro = 'Cadastro';
const _gAgenda = 'Agenda';
const _gProdutos = 'Produtos';
const _gFinanceiro = 'Financeiro';
const _gRelatorios = 'Relatórios';
const _gConfig = 'Configurações';
const _gCelular = 'Celular do técnico';

/// Ordem dos grupos na lista da ajuda.
const gruposAjuda = [
  _gInicio,
  _gCadastro,
  _gAgenda,
  _gProdutos,
  _gFinanceiro,
  _gRelatorios,
  _gConfig,
  _gCelular,
];

const topicosAjuda = <TopicoAjuda>[
  // ---------------------------------------------------------------- Início
  TopicoAjuda(
    id: 'comecar',
    grupo: _gInicio,
    titulo: 'Como usar esta ajuda',
    icone: Icons.help_outline,
    ondeFica: 'Ajuda › App Sistema, ou a tecla **F1** em qualquer tela',
    paraQueServe:
        'Explica, em poucas palavras, para que serve cada tela do programa e '
        'o passo a passo para usar.',
    passos: [
      'Em qualquer tela, aperte **F1**: a ajuda abre já no assunto daquela '
          'tela.',
      'Escolha outro assunto na lista da esquerda, ou digite uma palavra no '
          'campo **Pesquisar na ajuda** (por exemplo: "mensalidade", '
          '"fatura", "foto").',
      'Clique em **Abrir esta tela** para ir direto à tela explicada.',
      'Clique em **Voltar** para retornar à tela em que você estava.',
    ],
    dicas: [
      'A ajuda mostra também quem pode usar cada tela (administrador, gestor '
          'ou técnico).',
      'Em qualquer tela, **Page Down** e **Page Up** descem e sobem quase uma '
          'tela; **End** vai ao fim e **Home** volta ao começo. Se houver '
          'mais de uma área com barra de rolagem, clique antes na que quer '
          'mover.',
      'Quando há mais conteúdo do que cabe, a **barra de rolagem** fica '
          'sempre visível à direita (ou embaixo, nas tabelas largas).',
    ],
  ),
  TopicoAjuda(
    id: 'inicio',
    grupo: _gInicio,
    titulo: 'Tela Início e avisos (sino)',
    icone: Icons.home_outlined,
    ondeFica: 'Botão **Início** na barra de menus',
    paraQueServe:
        'Mostra o resumo do dia e o estado do sistema. O **sino** no canto '
        'direito da barra de menus junta os avisos que precisam de atenção.',
    paginas: [Paginas.inicio],
    passos: [
      'Abra o programa e entre com seu login e senha. No primeiro acesso, '
          'crie sua senha definitiva.',
      'Na tela Início, confira os números e os avisos.',
      'Clique no **sino** para ver os avisos: produto acabando na casa do '
          'cliente (aviso do técnico), clientes temporários para encerrar, '
          'nova versão do programa e outros. Clique no aviso para ir à tela '
          'certa.',
      'Para sair ou trocar de pessoa: cartão do usuário na barra lateral › '
          '**Trocar usuário**.',
    ],
    dicas: [
      'Atalhos: **F2** cadastra cliente novo, **F3** ou **Ctrl+F** pesquisa '
          'cliente, **F4** abre a lista de clientes, **F1** abre esta ajuda.',
    ],
  ),

  // -------------------------------------------------------------- Cadastro
  TopicoAjuda(
    id: 'clientes',
    grupo: _gCadastro,
    titulo: 'Clientes',
    icone: Icons.groups_rounded,
    ondeFica: 'Cadastro › Clientes (ou **F4**)',
    paraQueServe:
        'Lista de todos os clientes, com filtros. É daqui que se abre a ficha '
        'de cada cliente.',
    paginas: [Paginas.clientes],
    passos: [
      'Para cadastrar, clique em **Novo cliente** (ou aperte **F2**) e '
          'escolha o tipo: **Fixo** (o ano todo), **Temporário** (temporada '
          'de verão) ou **Avulso** (serviço pontual).',
      'Digite o **CEP** para o endereço vir preenchido sozinho.',
      'Se aparecer o aviso de **cliente parecido**, confira antes de salvar, '
          'para não cadastrar a mesma pessoa duas vezes.',
      'Para achar alguém rápido, use **Pesquisar cliente** na barra lateral '
          '(ou **F3**).',
      'Use o filtro **Dia de atendimento** para ver só quem é atendido num '
          'dia da semana.',
    ],
    dicas: [
      'Cliente que parou: **Arquivar** (nada é apagado). Se voltar, '
          '**Reativar**: mantém o mesmo código e todo o histórico.',
      'No fim da temporada, o programa avisa quais temporários encerrar; o '
          'administrador confirma.',
      '**Importar planilha** (botão na lista) traz vários clientes de uma '
          'planilha do Excel. Você confere a prévia e só os marcados são '
          'gravados.',
    ],
  ),
  TopicoAjuda(
    id: 'ficha',
    grupo: _gCadastro,
    titulo: 'Ficha do cliente',
    icone: Icons.badge_outlined,
    ondeFica: 'Cadastro › Clientes › clique no cliente',
    paraQueServe:
        'Tudo sobre um cliente, separado em abas: dados, piscinas, '
        'equipamentos, água, estoque, compras, serviços e histórico.',
    passos: [
      '**Dados**: nome, contato, endereço. Em **Atendimento e mensalidade**, '
          'marque os **dias de atendimento** e a **frequência** (semanal, '
          'quinzenal ou mensal). Clique em **Salvar cliente** (ou '
          '**Ctrl+S**).',
      'Para quinzenal e mensal, escolha a **data de referência**: um dia em '
          'que a visita acontece. A agenda conta a partir dela.',
      '**No inverno**: para o cliente fixo que no inverno quer menos visitas '
          '(ex.: semanal no ano todo e quinzenal no inverno), escolha a '
          'frequência de inverno. Nos meses do inverno a agenda usa essa '
          'frequência sozinha; depois volta à normal. Deixe **Igual ao resto '
          'do ano** para quem não muda.',
      '**Informar mensalidade** / **Reajustar**: digite o valor, a data a '
          'partir da qual vale e o motivo. O valor antigo fica no **Histórico '
          'da mensalidade**.',
      '**Mensalidade no inverno**: clique em **Informar valor de inverno** '
          'se o cliente paga outro valor no inverno. O Financeiro cobra esse '
          'valor nos meses do inverno e o normal nos outros. Para parar, '
          'informe 0.',
      '**Piscinas**: formato e medidas; o volume aparece na hora.',
      '**Equipamentos**: motores e aparelhos com potência e horário; o '
          'consumo de energia aparece na hora. Para trocar um motor, use '
          '**Substituir** (o antigo fica no histórico).',
      '**Água**: **Nova medição**, gráfico da evolução e tabela das '
          'medições.',
      '**Estoque**: produtos que ficam na casa do cliente (estoque inicial, '
          'compras e saídas), com saldo e quanto tempo deve durar.',
      '**Serviços** / **Extras**: o que foi feito e os produtos aplicados '
          '(saem do estoque sozinhos). Abra um serviço para anexar fotos, '
          'mudar a situação ou ver o **Financeiro desta OS**.',
      '**Manutenções**, **Histórico** e **Documentos**: consulta e anexos.',
    ],
    dicas: [
      'O técnico não vê valores (mensalidade, compras).',
      'Um reajuste com data futura aparece como "Próximo valor" até a data '
          'chegar.',
    ],
  ),
  TopicoAjuda(
    id: 'historico',
    grupo: _gCadastro,
    titulo: 'Histórico',
    icone: Icons.history,
    ondeFica: 'Cadastro › Histórico',
    paraQueServe:
        'Atalho para consultar o histórico de um cliente: ao escolher o '
        'cliente, a ficha abre direto nas abas de histórico (serviços, '
        'manutenções, alterações).',
    paginas: [Paginas.historico],
    passos: [
      'Abra Cadastro › Histórico.',
      'Pesquise e clique no cliente.',
      'Use as abas para ver serviços, manutenções, compras e o histórico de '
          'alterações (quem mudou o quê e quando).',
    ],
  ),

  // ---------------------------------------------------------------- Agenda
  TopicoAjuda(
    id: 'agenda',
    grupo: _gAgenda,
    titulo: 'Agenda de serviços',
    icone: Icons.calendar_month,
    ondeFica: 'Agenda › Agenda de serviços',
    paraQueServe:
        'Calendário das visitas e serviços. As visitas de rotina são geradas '
        'a partir dos dias de atendimento de cada cliente.',
    paginas: [Paginas.agenda],
    passos: [
      'Primeiro, na **ficha de cada cliente**, informe os **dias de '
          'atendimento** e a **frequência** (semanal, quinzenal ou mensal). '
          'Para quinzenal e mensal, escolha também um dia em que a visita '
          'acontece. Se o cliente muda no inverno, escolha também a '
          'frequência **No inverno**.',
      'Os meses do inverno (padrão: de abril a setembro) aparecem na janela de '
          '**Gerar visitas do mês**; clique em **Alterar meses** para mudar.',
      'Aqui na Agenda, clique em **Gerar visitas do mês**. O programa mostra '
          'a prévia das visitas de todos os clientes. Escolha o tipo de '
          'serviço, o técnico e a hora e clique em **Gerar**.',
      'O programa **não** gera os meses seguintes sozinho: gere um mês de '
          'cada vez. Pode gerar de novo sem medo, porque as visitas que já '
          'existem não são repetidas.',
      'Veja o mês (ou a semana, em **Semana**). A cor mostra a situação: '
          'agendado, em andamento, concluído ou cancelado. Filtre por técnico '
          'e situação.',
      'Clique no dia para ver a lista. No menu de cada serviço: '
          '**Reagendar**, **Cancelar** (pede o motivo) ou **Abrir ficha**.',
      'Para mudar uma visita de dia, **arraste** com o mouse para o novo dia '
          '(a hora não muda). Se errar, clique em **Desfazer** na mensagem que '
          'aparece embaixo.',
      'Para uma visita fora da rotina, use **Agendar serviço** (cliente, '
          'tipo, piscina, técnico, data, hora e duração).',
    ],
    dicas: [
      'Quando o técnico registra o serviço no dia, a visita já vem '
          'preenchida e fica como concluída.',
      'No celular, o técnico vê a **Agenda de hoje** e toca em **Cheguei** e '
          '**Concluir**.',
    ],
  ),
  TopicoAjuda(
    id: 'orcamentos',
    grupo: _gAgenda,
    titulo: 'Orçamentos',
    icone: Icons.request_quote_outlined,
    ondeFica: 'Agenda › Orçamentos (aba Orçamentos)',
    paraQueServe:
        'Monta orçamentos para o cliente, gera o PDF ou manda pelo WhatsApp '
        'e, quando aprovado, já agenda a OS e lança a receita.',
    paginas: [Paginas.orcamentos],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Na primeira vez, clique em **Dados da empresa no PDF** e preencha '
          'nome, CNPJ, contatos, endereço, quem assina e a imagem da '
          'assinatura. Ali também ficam a validade padrão, o **próximo '
          'número** e os textos padrão (condições, prazo, observações).',
      'Clique em **Novo orçamento**. Se tiver um modelo, escolha em '
          '**Começar de um modelo pronto**.',
      'Escolha o cliente (e a piscina, se tiver mais de uma), o tipo e o '
          'título.',
      'Em cada item, digite a descrição (o programa sugere itens já usados, '
          'com o último preço), a quantidade, o valor ao cliente e, se quiser, '
          'o custo (só você vê).',
      'Salve e clique em **Gerar PDF** ou em **WhatsApp**: a conversa do '
          'cliente abre com a mensagem pronta e a pasta mostra o PDF para '
          'arrastar.',
      'Quando o cliente aprovar: **Cliente aprovou**, escolha o dia do '
          'serviço e confirme. A OS entra na Agenda e a receita fica a '
          'receber no Financeiro. Se não quiser: **Cliente recusou** (anote o '
          'motivo).',
    ],
    dicas: [
      '**Salvar como modelo** reaproveita um orçamento; **Duplicar** faz um '
          'parecido.',
      'O aviso amarelo mostra orçamento vencendo: mande uma mensagem ao '
          'cliente.',
      'Ao aprovar um orçamento com visitas de manutenção, o programa oferece '
          'atualizar a mensalidade do cliente.',
    ],
  ),
  TopicoAjuda(
    id: 'composicoes',
    grupo: _gAgenda,
    titulo: 'Composições de preço e Custos da empresa',
    icone: Icons.calculate_outlined,
    ondeFica:
        'Agenda › Orçamentos › abas Composições de preço e Custos da '
        'empresa',
    paraQueServe:
        'A planilha de custos (CPU) dentro do programa: calcula o preço de '
        'cada serviço a partir dos custos da empresa, e insere no orçamento.',
    quemPode: 'Administrador e gestor.',
    passos: [
      'Os campos **amarelos** são para você mudar; o resto o programa '
          'calcula.',
      'Em **Custos da empresa**, aba **Parâmetros**: salário mínimo, ISS, '
          'dias e horas de trabalho, ocupação, imprevistos, margem, taxas e o '
          'carro. Clique em **Usar** para copiar a ocupação real da Agenda ou '
          'o preço do último abastecimento.',
      'Nas abas **A** a **E**: custos fixos (com a média dos últimos 12 '
          'meses do Financeiro e o botão **Usar média**), equipamentos, '
          'veículo, produtos (**Atualizar custos pelas compras**) e '
          'materiais.',
      'Clique em **Salvar**: antes, o programa mostra **quanto muda o preço** '
          'de cada composição.',
      'Em **Composições de preço**, abra uma, escolha um cliente para '
          'simular (volume e visitas vêm da ficha) e clique em **Inserir em '
          'orçamento**.',
    ],
    dicas: [
      'Todo janeiro aparece o lembrete de atualizar salário mínimo e ISS.',
      'Para o programa achar o preço do litro, escreva os litros na despesa '
          'de combustível (ex.: "Gasolina 30 L").',
      'O aviso vermelho do **teto do MEI** aparece quando a agenda cheia '
          'passaria do limite.',
    ],
  ),

  // -------------------------------------------------------------- Produtos
  TopicoAjuda(
    id: 'produtos',
    grupo: _gProdutos,
    titulo: 'Base oficial de produtos',
    icone: Icons.inventory_2_outlined,
    ondeFica: 'Produtos › Base oficial de produtos',
    paraQueServe:
        'A lista única de produtos usada em todo o sistema (estoque, '
        'serviços, compras, celular).',
    paginas: [Paginas.produtos],
    passos: [
      'Pesquise pelo nome, marca ou categoria.',
      'Administrador: defina a **unidade** de cada produto e, se precisar, '
          'cadastre um produto à mão.',
      '**Correção da água** (administrador): clique em **definir** na coluna '
          'e informe, pelo rótulo, quanto o produto muda o parâmetro (ex.: '
          '0,1 kg a cada 10 m³ sobe o pH em 0,2). É isso que faz a medição da '
          'água sugerir o produto e a quantidade.',
    ],
    dicas: [
      'Nenhum produto é apagado: os que não se usam mais são desativados.',
    ],
  ),
  TopicoAjuda(
    id: 'importar-produtos',
    grupo: _gProdutos,
    titulo: 'Importar planilha de produtos',
    icone: Icons.upload_file,
    ondeFica: 'Produtos › Importar planilha',
    paraQueServe: 'Atualiza a base oficial a partir da planilha do Excel.',
    paginas: [Paginas.importarProdutos],
    quemPode: 'Administrador.',
    passos: [
      'Clique para escolher a planilha.',
      'Confira a **prévia**: produtos novos, iguais e com diferença.',
      'Nas diferenças, marque o que deve ser atualizado.',
      'Confirme a importação.',
    ],
  ),
  TopicoAjuda(
    id: 'pendencias',
    grupo: _gProdutos,
    titulo: 'Pendências de estoque',
    icone: Icons.report_problem_outlined,
    ondeFica: 'Produtos › Pendências de estoque',
    paraQueServe:
        'Mostra as saídas de produto maiores que o saldo do cliente (por '
        'exemplo, o técnico aplicou mais do que estava registrado).',
    paginas: [Paginas.pendenciasEstoque],
    quemPode: 'Administrador.',
    passos: [
      'Abra a pendência.',
      'Clique em **Resolver**, escolha como acertar o saldo e confirme.',
    ],
  ),
  TopicoAjuda(
    id: 'estoque-empresa',
    grupo: _gProdutos,
    titulo: 'Estoque da AquaPlin e compras',
    icone: Icons.warehouse_outlined,
    ondeFica: 'Produtos › Estoque da AquaPlin e compras',
    paraQueServe:
        'O depósito da empresa: compras de fornecedor entram aqui e saem para '
        'o cliente ou para uma OS.',
    paginas: [Paginas.estoqueEmpresa],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Para lançar uma compra, clique em **Importar nota (XML)** e escolha o '
          'arquivo .xml que o fornecedor manda por e-mail (ou **Nova compra** '
          'para preencher à mão).',
      'Confira o produto de cada item e a **quantidade na unidade do '
          'produto** (ex.: 2 baldes de 10 kg = 20 kg).',
      'Escolha se já foi paga, se é boleto ou cartão, e clique em **Lançar '
          'compra**: a despesa vai para o Financeiro e os produtos para o '
          'depósito.',
      'Na tabela, use os botões de cada produto para **entregar ao '
          'cliente**, **aplicar direto numa OS** ou **ajustar**.',
    ],
    dicas: [
      'Se aparecer o aviso de **compras dos clientes**, clique em **Ver '
          'compras dos clientes** e marque quem pagou (a AquaPlin ou o '
          'cliente).',
    ],
  ),

  // ------------------------------------------------------------ Financeiro
  TopicoAjuda(
    id: 'painel',
    grupo: _gFinanceiro,
    titulo: 'Painel financeiro',
    icone: Icons.dashboard_outlined,
    ondeFica: 'Financeiro › Painel financeiro',
    paraQueServe:
        'Resumo do dinheiro do mês: o que entrou, saiu e está em '
        'aberto.',
    paginas: [Paginas.financeiroPainel],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Escolha o mês nas setas.',
      'Primeiro bloco: o dinheiro que entrou e saiu de fato. Segundo: o que '
          'pertence ao mês (mesmo sem pagar). Terceiro: o que está em aberto '
          'e vencido.',
      'Mais abaixo, o gráfico **Mês a mês** (pare o mouse sobre um mês para '
          'ver os valores) e o **Resumo por categoria** (Mês, 3, 6 ou 12 '
          'meses).',
    ],
    dicas: [
      'Na primeira vez que abrir o Painel no mês, o programa pergunta se quer '
          'gerar as mensalidades.',
      'O aviso de **despesas do técnico aguardando aprovação** aparece aqui.',
    ],
  ),
  TopicoAjuda(
    id: 'lancamentos',
    grupo: _gFinanceiro,
    titulo: 'Lançamentos (contas a pagar e receber)',
    icone: Icons.receipt_long_outlined,
    ondeFica: 'Financeiro › Lançamentos',
    paraQueServe:
        'Todas as receitas e despesas: pagas, pendentes, '
        'parceladas e mensais.',
    paginas: [Paginas.financeiroLancamentos],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Clique em **Lançar receita** (**F7**) ou **Lançar despesa** (**F8**).',
      'Na despesa, escolha a classificação (custo direto, indireto ou '
          'investimento) e, embaixo, se foi paga agora, fica pendente, é '
          'parcelada ou se repete todo mês.',
      'Ligue à **Ordem de Serviço** quando for gasto de um serviço (digite o '
          'número ou o nome do cliente). Se serviu a várias OS, ligue '
          '**Dividir entre OS**.',
      'Clique numa linha para ver tudo, registrar pagamento, anexar '
          'comprovante, corrigir ou cancelar (com motivo).',
    ],
    dicas: [
      'O botão **Pagar**/**Receber** da lista registra o pagamento sem abrir '
          'o detalhe.',
      'No detalhe, **Lançar parecido** copia o lançamento.',
      '**Despesas do técnico** chegam do celular como **Aguardando '
          'aprovação**: abra, confira o cupom e clique em **Aprovar** ou '
          '**Recusar**. Se foi no cartão da empresa, use **Passar para o '
          'cartão**.',
    ],
  ),
  TopicoAjuda(
    id: 'cartoes',
    grupo: _gFinanceiro,
    titulo: 'Cartões de crédito e faturas',
    icone: Icons.credit_card,
    ondeFica: 'Financeiro › Cartões de crédito e faturas',
    paraQueServe:
        'Controla as compras no cartão e em que fatura cai cada '
        'parcela.',
    paginas: [Paginas.financeiroCartoes],
    quemPode: 'Administrador e gestor (cadastrar cartão: administrador).',
    passos: [
      'Cadastre o cartão: nome, 4 últimos números, dia de fechamento, dia de '
          'vencimento, limite e a conta que paga a fatura.',
      'Use **Lançar compra no cartão** (ou escolha **Cartão de crédito** ao '
          'lançar a despesa). O programa mostra em que fatura cai cada '
          'parcela.',
      'Clique numa fatura para ver as compras e use **Pagar fatura**.',
    ],
    dicas: ['Pagar a fatura só quita as compras; não lança a despesa de novo.'],
  ),
  TopicoAjuda(
    id: 'extratos',
    grupo: _gFinanceiro,
    titulo: 'Extratos e conciliação',
    icone: Icons.account_balance_outlined,
    ondeFica: 'Financeiro › Extratos e conciliação',
    paraQueServe:
        'Confere o extrato do banco com os lançamentos do sistema, para o '
        'saldo bater.',
    paginas: [Paginas.financeiroExtratos],
    quemPode: 'Administrador.',
    passos: [
      'No site ou aplicativo do banco, exporte o extrato em **OFX** (ou '
          'CSV).',
      'Aqui, escolha a **Conta** e clique em **Importar extrato**. Confira a '
          'prévia e confirme.',
      'Clique numa movimentação. Se aparecer uma **sugestão**, confira e '
          'clique em **Confirmar**. Se não, use **Lançar receita/despesa**.',
      'Transferência entre contas da empresa: **Sem efeito**.',
    ],
    dicas: [
      '**Confirmar sugestões seguras** faz de uma vez as que têm uma só '
          'correspondência, o mesmo valor e o nome ou CPF/CNPJ de quem pagou '
          'no extrato. As outras esperam a sua conferência.',
      'No alto aparece o saldo do banco comparado com o do sistema.',
    ],
  ),
  TopicoAjuda(
    id: 'mensalidades',
    grupo: _gFinanceiro,
    titulo: 'Faturas de clientes',
    icone: Icons.request_quote_outlined,
    ondeFica: 'Financeiro › Faturas de clientes',
    paraQueServe:
        'Gera, confere, ajusta e emite a fatura de cada cliente no mês. A '
        'fatura é o valor a receber; o dinheiro só conta quando entra.',
    paginas: [Paginas.financeiroMensalidades],
    quemPode:
        'Administrador e gestor. Ajustar valores e cancelar fatura já '
        'emitida: só o administrador.',
    passos: [
      'Escolha o mês e clique em **Gerar faturas do mês**. Confira a lista '
          'e desmarque quem não deve pagar.',
      'Clique em **Gerar rascunhos** para conferir antes, ou em **Gerar e já '
          'emitir** se estiver tudo certo.',
      'Para mudar o valor de um mês só, clique no cliente e em **Ajustar '
          'valor**: escolha o tipo (desconto, acréscimo, correção…), o valor '
          'e escreva a justificativa.',
      'Clique em **Emitir rascunhos**. As faturas entram nas contas a '
          'receber com o valor final.',
      'Serviço extra ou avulso? Clique em **Nova fatura**, escolha o cliente '
          'na lista ou escreva o nome de quem não é cliente, depois o '
          'serviço, o valor e o vencimento, e clique em **Emitir fatura**.',
      'Para mandar ao cliente, clique no **balão do WhatsApp** na linha dele: '
          'a conversa abre com a mensagem pronta e a pasta abre com o PDF já '
          'selecionado. Arraste o PDF para a conversa e envie. A chave Pix '
          'vai junto, se foi informada em **Lembrar pagamentos**.',
      'Quando o cliente pagar, clique em **Receber** (pode ser só uma '
          'parte).',
      'Para cobrar, clique em **Lembrar pagamentos**: o WhatsApp abre com a '
          'mensagem pronta (valor, mês e vencimento); confira e envie.',
      'Para a mensagem levar a sua **chave Pix**, clique em **Informar** '
          'na janela dos lembretes (só o administrador). Basta uma vez.',
    ],
    dicas: [
      'O ajuste vale só para aquela fatura: a mensalidade do cadastro do '
          'cliente não muda.',
      'Cada ajuste guarda data, quem fez, valor antes e depois e o motivo. '
          'Lançou errado? Use **Desfazer** dentro da fatura.',
      'Nunca saem duas faturas mensais do mesmo cliente no mesmo mês. Se '
          'precisar refazer, cancele a fatura e gere outra.',
      'Se o serviço já foi lançado (pela OS ou por um orçamento aprovado), '
          'escolha a cobrança em **O que cobrar**: a fatura usa a mesma, sem '
          'contar duas vezes. Também dá para abrir o lançamento e clicar em '
          '**Gerar fatura**. Cobrança parcelada não gera fatura.',
      'Nome escrito na hora em **Nova fatura** não vira cliente: fica só na '
          'fatura. Coloque o WhatsApp para poder enviar. Para corrigir o '
          'nome ou o número, abra a fatura e clique em **Alterar**.',
      '**Salvar PDF** guarda a fatura no mesmo modelo do orçamento, para '
          'imprimir ou mandar por e-mail.',
      'Situações: Rascunho, Emitida, Parcialmente paga, Paga, Vencida e '
          'Cancelada. Mudam sozinhas.',
      'O texto dos serviços da última fatura do cliente já vem na próxima.',
      'O dia de vencimento e a mensalidade ficam na ficha do cliente '
          '(**mudar**).',
    ],
  ),
  TopicoAjuda(
    id: 'conciliacao',
    grupo: _gFinanceiro,
    titulo: 'Conciliação de faturas',
    icone: Icons.compare_arrows,
    ondeFica: 'Financeiro › Conciliação de faturas',
    paraQueServe:
        'Mostra a fatura de cada cliente ao lado do que entrou no banco, para '
        'saber quem pagou, quem pagou diferente e quem falta. Compara sempre '
        'com o **valor final da fatura**, não com a mensalidade do cadastro.',
    paginas: [Paginas.financeiroConciliacao],
    quemPode: 'Administrador.',
    passos: [
      'Escolha o mês e clique em **Importar extrato** (arquivo OFX ou CSV do '
          'banco).',
      'Clique em **Confirmar sugestões seguras**: são as que têm o valor '
          'final da fatura e o nome ou CPF/CNPJ de quem pagou.',
      'Em **Sugestão: confira**, veja se é a pessoa certa e clique em '
          '**Confirmar**, ou em **Outra fatura**.',
      'Em **Valor divergente**, clique em **Resolver**: dá para receber só '
          'uma parte, dividir entre várias faturas ou dizer o que fazer com '
          'a sobra.',
      'Em **Recebimento não identificado**, clique em **Escolher fatura**. '
          'Se não for fatura, lance como receita ou marque **Sem efeito**.',
      'Errou? Clique em **Desfazer** e escreva o motivo: a fatura volta a '
          'ficar em aberto.',
    ],
    dicas: [
      'Se outra pessoa paga pelo cliente (a esposa, por exemplo), confirme '
          'uma vez: o programa reconhece nas próximas.',
      'A sobra pode virar **crédito**: ela é abatida sozinha na próxima '
          'fatura gerada.',
      'Pagou atrasado? A fatura continua no mês dela e o dinheiro entra no '
          'caixa no dia em que caiu no banco.',
      'Importar o mesmo período de novo não repete nada. Se houver dúvida, '
          'aparece **Possível duplicidade** para você decidir.',
      'As saídas (despesas e cartões) continuam em **Extratos e '
          'conciliação**.',
    ],
  ),
  TopicoAjuda(
    id: 'fornecedores',
    grupo: _gFinanceiro,
    titulo: 'Fornecedores',
    icone: Icons.local_shipping_outlined,
    ondeFica: 'Financeiro › Fornecedores',
    paraQueServe: 'Cadastro dos fornecedores usados nas despesas e compras.',
    paginas: [Paginas.fornecedores],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Clique em **Novo fornecedor** e preencha nome, CPF ou CNPJ e '
          'contato.',
      'Clique no fornecedor para ver os dados e mudar.',
    ],
  ),
  TopicoAjuda(
    id: 'cadastros-financeiros',
    grupo: _gFinanceiro,
    titulo: 'Contas, categorias e formas de pagamento',
    icone: Icons.category_outlined,
    ondeFica: 'Financeiro › Contas, categorias e formas de pagamento',
    paraQueServe:
        'Os cadastros básicos do Financeiro: contas bancárias e caixa, '
        'categorias de receita e despesa e formas de pagamento.',
    paginas: [Paginas.financeiroCadastros],
    quemPode: 'Ver: administrador e gestor. Mudar: administrador.',
    passos: [
      'Escolha a aba: **Contas e caixa**, **Categorias de despesa**, '
          '**Categorias de receita** ou **Formas de pagamento e regras**.',
      'Use **Novo** para incluir ou clique na linha para mudar.',
    ],
    dicas: [
      'Categorias bem separadas deixam o **Resumo por categoria** e os '
          'relatórios mais úteis.',
    ],
  ),

  // ------------------------------------------------------------ Relatórios
  TopicoAjuda(
    id: 'relatorios-financeiro',
    grupo: _gRelatorios,
    titulo: 'Relatório financeiro',
    icone: Icons.bar_chart_rounded,
    ondeFica: 'Relatórios › Financeiro',
    paraQueServe:
        'Entradas e saídas, resultado de cada OS, gastos por técnico, '
        'cliente, fornecedor e categoria, parcelas, fluxo de caixa e '
        'comparação com o ano anterior.',
    paginas: [Paginas.relatoriosFinanceiro],
    quemPode: 'Administrador e gestor.',
    passos: [
      'Escolha **Mês**, **Trimestre** ou **Ano** e use as setas para andar no '
          'tempo.',
      '**Competência** mostra o que pertence ao período (pago ou não); '
          '**Caixa** mostra só o que entrou e saiu de fato.',
      'Use as abas para ver cada relatório.',
      '**Exportar planilha** salva o que está na tela para abrir no Excel.',
    ],
  ),
  TopicoAjuda(
    id: 'relatorios-consumo',
    grupo: _gRelatorios,
    titulo: 'Consumo de produtos',
    icone: Icons.science_outlined,
    ondeFica: 'Relatórios › Consumo de produtos',
    paraQueServe:
        'Mostra quanto de cada produto cada cliente gasta e compara períodos.',
    paginas: [Paginas.relatoriosConsumo],
    quemPode: 'Administrador.',
    passos: [
      'Escolha o cliente (ou todos), o produto e o período do comparativo.',
    ],
  ),

  // --------------------------------------------------------- Configurações
  TopicoAjuda(
    id: 'usuarios',
    grupo: _gConfig,
    titulo: 'Usuários e permissões',
    icone: Icons.manage_accounts_outlined,
    ondeFica: 'Configurações › Usuários e permissões',
    paraQueServe: 'Quem pode entrar no sistema e o que cada um pode fazer.',
    paginas: [Paginas.usuarios],
    quemPode: 'Administrador.',
    passos: [
      'Clique em **Novo usuário**, escolha o perfil (administrador, gestor ou '
          'técnico) e uma senha provisória.',
      'A pessoa cria a senha definitiva no primeiro acesso.',
      'Para quem esqueceu a senha, use **Redefinir senha**.',
      'Ajuste as permissões quando precisar liberar ou bloquear algo.',
    ],
  ),
  TopicoAjuda(
    id: 'backup',
    grupo: _gConfig,
    titulo: 'Backup e restauração',
    icone: Icons.backup_outlined,
    ondeFica: 'Configurações › Backup e restauração',
    paraQueServe: 'Cópias de segurança dos dados, para nada se perder.',
    paginas: [Paginas.backup],
    quemPode:
        'Fazer backup: administrador e gestor. Restaurar: '
        'administrador.',
    passos: [
      'O programa faz backup sozinho ao abrir (se o último tiver mais de 24 '
          'horas).',
      'Em **Cópia extra**, escolha uma pasta de pen drive, OneDrive ou Google '
          'Drive: cada backup também vai para lá.',
      'Para fazer na hora: **Fazer backup agora**.',
      'Para voltar uma cópia: **Restaurar** na lista (ou **Restaurar de '
          'outro arquivo…**). O programa confere a cópia, guarda o banco '
          'atual e fecha. Abra de novo.',
    ],
    dicas: [
      'Os celulares não precisam de backup: o que eles enviam fica no '
          'computador. Sincronize com frequência.',
    ],
  ),
  TopicoAjuda(
    id: 'sincronizacao',
    grupo: _gConfig,
    titulo: 'Dispositivos e sincronização',
    icone: Icons.phonelink_setup,
    ondeFica: 'Configurações › Dispositivos e sincronização',
    paraQueServe:
        'Liga o celular do técnico ao computador do escritório, pelo Wi-Fi '
        '(nada passa pela internet).',
    paginas: [Paginas.sincronizacao],
    quemPode: 'Administrador.',
    passos: [
      'Clique em **Conectar um celular**, escolha o técnico e clique em '
          '**Gerar código**.',
      'Anote o **endereço** (começa com 192.168…) e o **código** (vale 15 '
          'minutos).',
      'No celular, no Wi-Fi do escritório, abra o **AquaPlin Técnico**, '
          'digite o endereço e o código e toque em **Conectar**.',
      'O técnico entra com o login e a senha dele.',
    ],
    dicas: [
      'Celular perdido ou trocado: **desconecte** o aparelho nesta tela.',
    ],
  ),
  TopicoAjuda(
    id: 'atualizacao',
    grupo: _gConfig,
    titulo: 'Atualização do sistema',
    icone: Icons.system_update_alt,
    ondeFica:
        'Configurações › Atualização do sistema (ou Ajuda › Verificar '
        'atualização)',
    paraQueServe: 'Instala a versão nova do programa no PC e no celular.',
    paginas: [Paginas.atualizacao],
    quemPode: 'Administrador.',
    passos: [
      'Clique em **Verificar atualização**.',
      'Se houver versão nova, clique em **Atualizar agora**. Os dados não são '
          'apagados.',
      'O computador já baixa também a versão nova do app do técnico. '
          'Quando o técnico sincronizar no Wi-Fi do escritório, aparece no '
          'celular o botão **Atualizar app**.',
    ],
  ),

  // ---------------------------------------------------- Celular do técnico
  TopicoAjuda(
    id: 'celular-dia',
    grupo: _gCelular,
    titulo: 'Agenda de hoje e registro do serviço',
    icone: Icons.phone_android,
    ondeFica: 'App **AquaPlin Técnico**, tela inicial',
    paraQueServe:
        'O dia do técnico: visitas, registro rápido e produtos '
        'aplicados.',
    passos: [
      'Na tela inicial, **Agenda de hoje** mostra as visitas. Toque em '
          '**Cheguei** ao chegar e em **Concluir** ao terminar.',
      'O registro já vem com o tipo, a piscina e as tarefas marcadas: '
          'desmarque o que não fez e toque em **Salvar e medir água**.',
      'Se usou produto, **Adicionar produto aplicado** com a quantidade.',
      'Fotos: abra o serviço › **Tirar foto** ou **Da galeria**.',
      'Visita de dias anteriores sem concluir aparece no aviso vermelho '
          '**Esqueceu de concluir**.',
    ],
    dicas: [
      'Errou? Toque no serviço e em **Corrigir**. A correção vai ao '
          'escritório na sincronização.',
      'Produto acabando na casa do cliente: toque no **sino** ao lado do '
          'produto; o escritório vê no sino do PC.',
    ],
  ),
  TopicoAjuda(
    id: 'celular-agua',
    grupo: _gCelular,
    titulo: 'Medir a água',
    icone: Icons.water_drop_outlined,
    ondeFica: 'Celular: quadro **Água** da ficha. PC: aba **Água** da ficha',
    paraQueServe: 'Registra pH, alcalinidade e cloro e sugere a correção.',
    passos: [
      'Digite os valores ou use **+ / −**. **Repetir valores da última** '
          'copia a medição anterior.',
      'A cor mostra na hora: verde (bom), amarelo (atenção), vermelho '
          '(fora).',
      'Ao salvar, se algo precisar de correção, aparece o produto e a '
          'quantidade sugeridos. Toque em **Aplicar** e confira antes de '
          'gravar.',
    ],
    dicas: [
      'pH e cloro são obrigatórios.',
      'As faixas ideais são mudadas no PC (aba Água › **Faixas ideais**).',
    ],
  ),
  TopicoAjuda(
    id: 'celular-despesas',
    grupo: _gCelular,
    titulo: 'Despesas do técnico',
    icone: Icons.receipt_outlined,
    ondeFica: 'Celular: botão **Minhas despesas** na tela inicial',
    paraQueServe: 'O técnico lança gastos da rua com a foto do cupom.',
    passos: [
      'Toque em **Nova despesa** › **Fotografar o cupom**: o app lê o valor '
          'sozinho. Confira.',
      'Escreva o que comprou e escolha a categoria. A OS de hoje já vem '
          'marcada (troque para **Sem OS** se foi um gasto geral).',
      'Toque em **Guardar despesa**. No escritório, ela aparece como '
          '**Aguardando aprovação** nos Lançamentos.',
    ],
  ),
  TopicoAjuda(
    id: 'celular-sincronizar',
    grupo: _gCelular,
    titulo: 'Trabalhar sem internet e sincronizar',
    icone: Icons.sync,
    ondeFica: 'Celular: botão **Sincronizar**',
    paraQueServe:
        'O celular funciona sem internet e envia tudo ao computador quando '
        'está no Wi-Fi do escritório.',
    passos: [
      'Trabalhe normalmente na rua, mesmo sem sinal.',
      'No escritório, conectado ao Wi-Fi, toque em **Sincronizar**.',
      'Se aparecer **registros recusados**, toque para ver o motivo e avise '
          'o escritório.',
    ],
    dicas: [
      'Os dados do celular ficam trancados (menu ⋮ mostra "Dados do celular '
          'protegidos").',
      'As fotos dos clientes da agenda de hoje e amanhã já vêm sozinhas ao '
          'sincronizar.',
    ],
  ),
];
