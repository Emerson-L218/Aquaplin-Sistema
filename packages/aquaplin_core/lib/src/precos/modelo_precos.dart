import 'dart:convert';
import 'dart:math' as math;

/// Composições de preço (CPU): a planilha "CPU Piscina MEI" do Emerson
/// dentro do Orçamento. Este arquivo é só cálculo (Dart puro, sem banco):
/// os mesmos números da planilha, com os campos editáveis dela.
///
/// Valores em reais (double). Percentuais em fração (0,05 = 5%).

/// Classificação dos itens, como na aba "Itens" da planilha.
enum ClassificacaoItem {
  essencial('ESSENCIAL', 'Essencial'),
  naoEssencial('NAO_ESSENCIAL', 'Não essencial'),
  condicional('CONDICIONAL', 'Condicional');

  const ClassificacaoItem(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static ClassificacaoItem doCodigo(String? c) =>
      values.where((v) => v.codigo == c).firstOrNull ?? naoEssencial;
}

/// Como um custo fixo mensal é obtido. Os calculados não são digitados.
enum CalculoCustoFixo {
  manual('MANUAL'),
  das('DAS'),
  retirada('RETIRADA'),
  provisao('PROVISAO'),
  ajudante('AJUDANTE');

  const CalculoCustoFixo(this.codigo);
  final String codigo;

  static CalculoCustoFixo doCodigo(String? c) =>
      values.where((v) => v.codigo == c).firstOrNull ?? manual;

  /// Mão de obra: retirada, provisão e ajudante (planilha Custos F20).
  bool get maoDeObra =>
      this == retirada || this == provisao || this == ajudante;
}

/// Parâmetros gerais (aba Parâmetros).
class ParametrosPreco {
  const ParametrosPreco({
    this.salarioMinimo = 1621,
    this.inssMei = 0.05,
    this.issFixo = 5,
    this.limiteAnualMei = 81000,
    this.retirada = 3000,
    this.provisaoFerias = 2 / 12,
    this.diasPorMes = 22,
    this.horasPorDia = 8,
    this.ocupacao = 0.75,
    this.imprevistos = 0.05,
    this.margem = 0.10,
    this.taxaCartao = 0.02,
    this.inadimplencia = 0.02,
    this.precoCombustivel = 7.10,
    this.consumoKmPorLitro = 37,
    this.anoValoresMei = 2026,
  });

  final double salarioMinimo;
  final double inssMei;
  final double issFixo;
  final double limiteAnualMei;
  final double retirada;
  final double provisaoFerias;
  final double diasPorMes;
  final double horasPorDia;
  final double ocupacao;
  final double imprevistos;
  final double margem;
  final double taxaCartao;
  final double inadimplencia;
  final double precoCombustivel;
  final double consumoKmPorLitro;

  /// Ano dos valores do MEI (para lembrar de atualizar em janeiro).
  final int anoValoresMei;

  double get das => salarioMinimo * inssMei + issFixo;
  double get limiteMensalMei => limiteAnualMei / 12;
  double get horasFaturaveis => diasPorMes * horasPorDia * ocupacao;
  double get combustivelPorKm =>
      consumoKmPorLitro > 0 ? precoCombustivel / consumoKmPorLitro : 0;

  /// Ajudante: salário mínimo + FGTS 8% + INSS patronal 3% + 13º/férias.
  double get custoAjudante => salarioMinimo * (1 + 0.08 + 0.03 + 2 / 12);

  ParametrosPreco copiar({
    double? salarioMinimo,
    double? inssMei,
    double? issFixo,
    double? limiteAnualMei,
    double? retirada,
    double? provisaoFerias,
    double? diasPorMes,
    double? horasPorDia,
    double? ocupacao,
    double? imprevistos,
    double? margem,
    double? taxaCartao,
    double? inadimplencia,
    double? precoCombustivel,
    double? consumoKmPorLitro,
    int? anoValoresMei,
  }) => ParametrosPreco(
    salarioMinimo: salarioMinimo ?? this.salarioMinimo,
    inssMei: inssMei ?? this.inssMei,
    issFixo: issFixo ?? this.issFixo,
    limiteAnualMei: limiteAnualMei ?? this.limiteAnualMei,
    retirada: retirada ?? this.retirada,
    provisaoFerias: provisaoFerias ?? this.provisaoFerias,
    diasPorMes: diasPorMes ?? this.diasPorMes,
    horasPorDia: horasPorDia ?? this.horasPorDia,
    ocupacao: ocupacao ?? this.ocupacao,
    imprevistos: imprevistos ?? this.imprevistos,
    margem: margem ?? this.margem,
    taxaCartao: taxaCartao ?? this.taxaCartao,
    inadimplencia: inadimplencia ?? this.inadimplencia,
    precoCombustivel: precoCombustivel ?? this.precoCombustivel,
    consumoKmPorLitro: consumoKmPorLitro ?? this.consumoKmPorLitro,
    anoValoresMei: anoValoresMei ?? this.anoValoresMei,
  );

  Map<String, Object?> paraJson() => {
    'salarioMinimo': salarioMinimo,
    'inssMei': inssMei,
    'issFixo': issFixo,
    'limiteAnualMei': limiteAnualMei,
    'retirada': retirada,
    'provisaoFerias': provisaoFerias,
    'diasPorMes': diasPorMes,
    'horasPorDia': horasPorDia,
    'ocupacao': ocupacao,
    'imprevistos': imprevistos,
    'margem': margem,
    'taxaCartao': taxaCartao,
    'inadimplencia': inadimplencia,
    'precoCombustivel': precoCombustivel,
    'consumoKmPorLitro': consumoKmPorLitro,
    'anoValoresMei': anoValoresMei,
  };

  factory ParametrosPreco.deJson(Map<String, Object?> j) {
    const p = ParametrosPreco();
    double d(String k, double padrao) => (j[k] as num?)?.toDouble() ?? padrao;
    return ParametrosPreco(
      salarioMinimo: d('salarioMinimo', p.salarioMinimo),
      inssMei: d('inssMei', p.inssMei),
      issFixo: d('issFixo', p.issFixo),
      limiteAnualMei: d('limiteAnualMei', p.limiteAnualMei),
      retirada: d('retirada', p.retirada),
      provisaoFerias: d('provisaoFerias', p.provisaoFerias),
      diasPorMes: d('diasPorMes', p.diasPorMes),
      horasPorDia: d('horasPorDia', p.horasPorDia),
      ocupacao: d('ocupacao', p.ocupacao),
      imprevistos: d('imprevistos', p.imprevistos),
      margem: d('margem', p.margem),
      taxaCartao: d('taxaCartao', p.taxaCartao),
      inadimplencia: d('inadimplencia', p.inadimplencia),
      precoCombustivel: d('precoCombustivel', p.precoCombustivel),
      consumoKmPorLitro: d('consumoKmPorLitro', p.consumoKmPorLitro),
      anoValoresMei: (j['anoValoresMei'] as num?)?.toInt() ?? p.anoValoresMei,
    );
  }
}

/// Item de custo genérico das abas A..E. Os campos que não se aplicam a
/// uma aba ficam com o valor padrão.
class ItemCusto {
  const ItemCusto({
    required this.id,
    required this.nome,
    this.classificacao = ClassificacaoItem.essencial,
    this.incluir = true,
    this.valor = 0,
    this.vidaUtilMeses = 12,
    this.conteudo = 1,
    this.dose = 0,
    this.calculo = CalculoCustoFixo.manual,
    this.produtoId,
    this.categoriasFinanceiras = const [],
    this.observacao,
  });

  final String id;
  final String nome;
  final ClassificacaoItem classificacao;

  /// Coluna "Incluir (S/N)" da planilha.
  final bool incluir;

  /// A: valor mensal · B: valor de compra · C: R$/km · D: preço da
  /// embalagem · E: valor por visita.
  final double valor;

  /// B: vida útil (meses).
  final double vidaUtilMeses;

  /// D: conteúdo da embalagem (kg ou L).
  final double conteudo;

  /// D: dose média mensal (g ou mL por m³).
  final double dose;

  /// A: como o valor é obtido (DAS, retirada… ou digitado).
  final CalculoCustoFixo calculo;

  /// D: produto da Base de produtos (para "Atualizar custos").
  final String? produtoId;

  /// A: categorias/subcategorias do Financeiro para a média de 12 meses.
  final List<String> categoriasFinanceiras;
  final String? observacao;

  ItemCusto copiar({
    String? nome,
    ClassificacaoItem? classificacao,
    bool? incluir,
    double? valor,
    double? vidaUtilMeses,
    double? conteudo,
    double? dose,
    String? produtoId,
    bool limparProduto = false,
    List<String>? categoriasFinanceiras,
    String? observacao,
  }) => ItemCusto(
    id: id,
    nome: nome ?? this.nome,
    classificacao: classificacao ?? this.classificacao,
    incluir: incluir ?? this.incluir,
    valor: valor ?? this.valor,
    vidaUtilMeses: vidaUtilMeses ?? this.vidaUtilMeses,
    conteudo: conteudo ?? this.conteudo,
    dose: dose ?? this.dose,
    calculo: calculo,
    produtoId: limparProduto ? null : (produtoId ?? this.produtoId),
    categoriasFinanceiras: categoriasFinanceiras ?? this.categoriasFinanceiras,
    observacao: observacao ?? this.observacao,
  );

  Map<String, Object?> paraJson() => {
    'id': id,
    'nome': nome,
    'classificacao': classificacao.codigo,
    'incluir': incluir,
    'valor': valor,
    'vidaUtilMeses': vidaUtilMeses,
    'conteudo': conteudo,
    'dose': dose,
    'calculo': calculo.codigo,
    'produtoId': produtoId,
    'categoriasFinanceiras': categoriasFinanceiras,
    'observacao': observacao,
  };

  factory ItemCusto.deJson(Map<String, Object?> j) => ItemCusto(
    id: j['id'] as String,
    nome: j['nome'] as String? ?? '',
    classificacao: ClassificacaoItem.doCodigo(j['classificacao'] as String?),
    incluir: j['incluir'] as bool? ?? true,
    valor: (j['valor'] as num?)?.toDouble() ?? 0,
    vidaUtilMeses: (j['vidaUtilMeses'] as num?)?.toDouble() ?? 12,
    conteudo: (j['conteudo'] as num?)?.toDouble() ?? 1,
    dose: (j['dose'] as num?)?.toDouble() ?? 0,
    calculo: CalculoCustoFixo.doCodigo(j['calculo'] as String?),
    produtoId: j['produtoId'] as String?,
    categoriasFinanceiras: [
      for (final c in (j['categoriasFinanceiras'] as List?) ?? const [])
        c as String,
    ],
    observacao: j['observacao'] as String?,
  );
}

/// `VISITA` (manutenção mensal, aba CPU) ou `SERVICO` (aba Outros serviços).
enum TipoComposicao {
  visita('VISITA', 'Visita'),
  servico('SERVICO', 'Serviço');

  const TipoComposicao(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoComposicao doCodigo(String? c) =>
      values.where((v) => v.codigo == c).firstOrNull ?? servico;
}

/// Uma composição de preço (uma linha de "Outros serviços" ou a CPU da
/// visita de manutenção).
class Composicao {
  const Composicao({
    required this.id,
    required this.nome,
    this.tipo = TipoComposicao.servico,
    this.horasServico = 1,
    this.horasDeslocamento = 0.5,
    this.km = 15,
    this.materiais = 0,
    this.volumeM3 = 30,
    this.visitasPorMes = 4,
    this.imprevistos,
    this.margem,
    this.taxas,
    this.observacao,
  });

  final String id;
  final String nome;
  final TipoComposicao tipo;
  final double horasServico;
  final double horasDeslocamento;
  final double km;

  /// Serviço: materiais e produtos (R$). Na visita é calculado.
  final double materiais;

  /// Visita: volume da piscina e visitas por mês.
  final double volumeM3;
  final double visitasPorMes;

  /// Só desta composição (vazio = o dos Parâmetros).
  final double? imprevistos;
  final double? margem;

  /// Taxa de cartão + inadimplência (vazio = a soma dos Parâmetros).
  final double? taxas;
  final String? observacao;

  bool get ehVisita => tipo == TipoComposicao.visita;
  double get horas => horasServico + horasDeslocamento;

  Composicao copiar({
    String? id,
    String? nome,
    TipoComposicao? tipo,
    double? horasServico,
    double? horasDeslocamento,
    double? km,
    double? materiais,
    double? volumeM3,
    double? visitasPorMes,
    double? Function()? imprevistos,
    double? Function()? margem,
    double? Function()? taxas,
    String? observacao,
  }) => Composicao(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    horasServico: horasServico ?? this.horasServico,
    horasDeslocamento: horasDeslocamento ?? this.horasDeslocamento,
    km: km ?? this.km,
    materiais: materiais ?? this.materiais,
    volumeM3: volumeM3 ?? this.volumeM3,
    visitasPorMes: visitasPorMes ?? this.visitasPorMes,
    imprevistos: imprevistos == null ? this.imprevistos : imprevistos(),
    margem: margem == null ? this.margem : margem(),
    taxas: taxas == null ? this.taxas : taxas(),
    observacao: observacao ?? this.observacao,
  );

  Map<String, Object?> paraJson() => {
    'id': id,
    'nome': nome,
    'tipo': tipo.codigo,
    'horasServico': horasServico,
    'horasDeslocamento': horasDeslocamento,
    'km': km,
    'materiais': materiais,
    'volumeM3': volumeM3,
    'visitasPorMes': visitasPorMes,
    'imprevistos': imprevistos,
    'margem': margem,
    'taxas': taxas,
    'observacao': observacao,
  };

  factory Composicao.deJson(Map<String, Object?> j) => Composicao(
    id: j['id'] as String,
    nome: j['nome'] as String? ?? '',
    tipo: TipoComposicao.doCodigo(j['tipo'] as String?),
    horasServico: (j['horasServico'] as num?)?.toDouble() ?? 1,
    horasDeslocamento: (j['horasDeslocamento'] as num?)?.toDouble() ?? 0.5,
    km: (j['km'] as num?)?.toDouble() ?? 0,
    materiais: (j['materiais'] as num?)?.toDouble() ?? 0,
    volumeM3: (j['volumeM3'] as num?)?.toDouble() ?? 30,
    visitasPorMes: (j['visitasPorMes'] as num?)?.toDouble() ?? 4,
    imprevistos: (j['imprevistos'] as num?)?.toDouble(),
    margem: (j['margem'] as num?)?.toDouble(),
    taxas: (j['taxas'] as num?)?.toDouble(),
    observacao: j['observacao'] as String?,
  );
}

/// Tudo o que a planilha guarda: parâmetros, custos A..E e composições.
class ModeloPrecos {
  const ModeloPrecos({
    required this.parametros,
    required this.custosFixos,
    required this.equipamentos,
    required this.veiculo,
    required this.produtos,
    required this.materiais,
    required this.composicoes,
  });

  final ParametrosPreco parametros;
  final List<ItemCusto> custosFixos;
  final List<ItemCusto> equipamentos;
  final List<ItemCusto> veiculo;
  final List<ItemCusto> produtos;
  final List<ItemCusto> materiais;
  final List<Composicao> composicoes;

  ModeloPrecos copiar({
    ParametrosPreco? parametros,
    List<ItemCusto>? custosFixos,
    List<ItemCusto>? equipamentos,
    List<ItemCusto>? veiculo,
    List<ItemCusto>? produtos,
    List<ItemCusto>? materiais,
    List<Composicao>? composicoes,
  }) => ModeloPrecos(
    parametros: parametros ?? this.parametros,
    custosFixos: custosFixos ?? this.custosFixos,
    equipamentos: equipamentos ?? this.equipamentos,
    veiculo: veiculo ?? this.veiculo,
    produtos: produtos ?? this.produtos,
    materiais: materiais ?? this.materiais,
    composicoes: composicoes ?? this.composicoes,
  );

  Composicao? composicao(String id) =>
      composicoes.where((c) => c.id == id).firstOrNull;

  /// A primeira composição de visita (a "visita de manutenção").
  Composicao? get visitaPadrao =>
      composicoes.where((c) => c.ehVisita).firstOrNull;

  CalculoPrecos get calculo => CalculoPrecos(this);

  Map<String, Object?> paraJson() => {
    'versao': 1,
    'parametros': parametros.paraJson(),
    'custosFixos': [for (final i in custosFixos) i.paraJson()],
    'equipamentos': [for (final i in equipamentos) i.paraJson()],
    'veiculo': [for (final i in veiculo) i.paraJson()],
    'produtos': [for (final i in produtos) i.paraJson()],
    'materiais': [for (final i in materiais) i.paraJson()],
    'composicoes': [for (final c in composicoes) c.paraJson()],
  };

  String paraTexto() => jsonEncode(paraJson());

  factory ModeloPrecos.deJson(Map<String, Object?> j) {
    List<ItemCusto> itens(String k) => [
      for (final i in (j[k] as List?) ?? const [])
        ItemCusto.deJson((i as Map).cast<String, Object?>()),
    ];
    return ModeloPrecos(
      parametros: ParametrosPreco.deJson(
        ((j['parametros'] as Map?) ?? const {}).cast<String, Object?>(),
      ),
      custosFixos: itens('custosFixos'),
      equipamentos: itens('equipamentos'),
      veiculo: itens('veiculo'),
      produtos: itens('produtos'),
      materiais: itens('materiais'),
      composicoes: [
        for (final c in (j['composicoes'] as List?) ?? const [])
          Composicao.deJson((c as Map).cast<String, Object?>()),
      ],
    );
  }

  factory ModeloPrecos.deTexto(String texto) =>
      ModeloPrecos.deJson((jsonDecode(texto) as Map).cast<String, Object?>());

  /// Os valores de exemplo da planilha "CPU Piscina MEI" (2026).
  factory ModeloPrecos.planilha() {
    const e = ClassificacaoItem.essencial;
    const n = ClassificacaoItem.naoEssencial;
    const c = ClassificacaoItem.condicional;
    ItemCusto a(
      String id,
      String nome,
      ClassificacaoItem cl,
      double valor,
      bool incluir, {
      CalculoCustoFixo calculo = CalculoCustoFixo.manual,
      String? obs,
    }) => ItemCusto(
      id: 'fixo.$id',
      nome: nome,
      classificacao: cl,
      valor: valor,
      incluir: incluir,
      calculo: calculo,
      observacao: obs,
    );
    ItemCusto b(
      String id,
      String nome,
      ClassificacaoItem cl,
      double compra,
      bool incluir,
      double vida, [
      String? obs,
    ]) => ItemCusto(
      id: 'equip.$id',
      nome: nome,
      classificacao: cl,
      valor: compra,
      incluir: incluir,
      vidaUtilMeses: vida,
      observacao: obs,
    );
    ItemCusto d(
      String id,
      String nome,
      ClassificacaoItem cl,
      double preco,
      bool incluir,
      double conteudo,
      double dose,
    ) => ItemCusto(
      id: 'prod.$id',
      nome: nome,
      classificacao: cl,
      valor: preco,
      incluir: incluir,
      conteudo: conteudo,
      dose: dose,
    );
    Composicao s(
      String id,
      String nome,
      double h,
      double desl,
      double km,
      double mat, [
      String? obs,
    ]) => Composicao(
      id: 'comp.$id',
      nome: nome,
      horasServico: h,
      horasDeslocamento: desl,
      km: km,
      materiais: mat,
      observacao: obs,
    );
    return ModeloPrecos(
      parametros: const ParametrosPreco(),
      custosFixos: [
        a(
          'das',
          'DAS-MEI (INSS + ISS)',
          e,
          0,
          true,
          calculo: CalculoCustoFixo.das,
          obs: 'Imposto fixo mensal do MEI, mesmo sem faturar.',
        ),
        a(
          'retirada',
          'Retirada (pró-labore)',
          e,
          0,
          true,
          calculo: CalculoCustoFixo.retirada,
          obs: 'Seu salário.',
        ),
        a(
          'provisao',
          'Provisão de férias e 13º',
          e,
          0,
          true,
          calculo: CalculoCustoFixo.provisao,
          obs: 'Reserva mensal, pois o MEI não tem férias remuneradas.',
        ),
        a(
          'celular',
          'Celular e internet',
          e,
          120,
          true,
          obs: 'Plano de uso profissional (WhatsApp, agenda, cobrança).',
        ),
        a(
          'veiculo',
          'Seguro, IPVA e licenciamento do veículo (÷12)',
          e,
          250,
          true,
          obs: 'Some o anual e divida por 12. Só a parte profissional.',
        ),
        a(
          'rc',
          'Seguro de responsabilidade civil',
          n,
          60,
          false,
          obs: 'Recomendado: cobre dano ao equipamento do cliente.',
        ),
        a(
          'contador',
          'Contador / consultoria contábil',
          n,
          100,
          false,
          obs: 'O MEI faz a declaração anual (DASN-SIMEI) sozinho.',
        ),
        a('software', 'Software de gestão / agenda', n, 50, true),
        a('marketing', 'Marketing e divulgação', n, 100, true),
        a('cursos', 'Cursos e treinamentos', n, 50, false),
        a('garagem', 'Garagem / espaço para estoque', n, 200, false),
        a(
          'saude',
          'Plano de saúde / previdência (além do INSS)',
          n,
          300,
          false,
          obs: 'Normalmente já sai da retirada.',
        ),
        a(
          'ajudante',
          'Ajudante (MEI pode ter 1 empregado)',
          c,
          0,
          false,
          calculo: CalculoCustoFixo.ajudante,
          obs: 'Salário mínimo + FGTS 8% + INSS patronal 3% + 13º/férias 1/6.',
        ),
      ],
      equipamentos: [
        b(
          'kit',
          'Kit de limpeza: haste, escova, peneira, mangueira',
          e,
          450,
          true,
          24,
        ),
        b('aspirador', 'Aspirador manual + cabeçote', e, 300, true, 24),
        b(
          'teste',
          'Kit de teste de água (pH, cloro, alcalinidade)',
          e,
          120,
          true,
          12,
        ),
        b('epi', 'EPI: luvas, óculos, máscara, bota', e, 250, true, 12),
        b('baldes', 'Baldes, dosadores, funil e recipientes', e, 100, true, 12),
        b('ferramentas', 'Caixa de ferramentas básicas', e, 200, true, 36),
        b(
          'lavadora',
          'Lavadora de alta pressão / hidrojato',
          n,
          700,
          false,
          36,
        ),
        b('robo', 'Aspirador robótico profissional', n, 3500, false, 48),
        b('fotometro', 'Fotômetro digital', n, 900, false, 36),
        b('uniforme', 'Uniforme e identificação', n, 150, false, 12),
      ],
      veiculo: const [
        ItemCusto(
          id: 'km.combustivel',
          nome: 'Combustível',
          observacao: 'Preço do litro ÷ km por litro (dos Parâmetros).',
        ),
        ItemCusto(
          id: 'km.manutencao',
          nome: 'Manutenção, óleo e pneus',
          valor: 0.25,
          observacao: 'Some as despesas do ano e divida pelos km rodados.',
        ),
        ItemCusto(
          id: 'km.depreciacao',
          nome: 'Depreciação do veículo',
          classificacao: ClassificacaoItem.condicional,
          valor: 0.30,
          observacao: 'Inclua se o veículo é só do negócio.',
        ),
        ItemCusto(
          id: 'km.pedagio',
          nome: 'Pedágio / estacionamento médio',
          classificacao: ClassificacaoItem.condicional,
          valor: 0.05,
          observacao: 'Inclua se faz parte da rota.',
        ),
      ],
      produtos: [
        d(
          'cloro',
          'Cloro granulado estabilizado (tricloro)',
          e,
          150,
          true,
          10,
          40,
        ),
        d('algicida', 'Algicida de manutenção', e, 25, true, 1, 20),
        d('redutor', 'Redutor de pH', e, 40, true, 2, 5),
        d('alcalinidade', 'Elevador de alcalinidade', e, 35, true, 2, 5),
        d('clarificante', 'Clarificante', e, 20, true, 1, 4),
        d(
          'estabilizante',
          'Estabilizante (ácido cianúrico)',
          c,
          60,
          false,
          1,
          5,
        ),
        d('sal', 'Sal para piscina de sal', c, 40, false, 25, 100),
      ],
      materiais: const [
        ItemCusto(
          id: 'mat.apoio',
          nome: 'Luvas descartáveis, panos, sacos, fita de teste',
          valor: 3,
          observacao: 'Consumo pequeno que se repete a cada visita.',
        ),
      ],
      composicoes: [
        const Composicao(
          id: 'comp.visita',
          nome: 'Visita de manutenção (mensal)',
          tipo: TipoComposicao.visita,
          horasServico: 1,
          horasDeslocamento: 0.5,
          km: 15,
          volumeM3: 30,
          visitasPorMes: 4,
        ),
        s(
          'avaliacao',
          'Visita de avaliação / orçamento',
          0.5,
          0.5,
          15,
          0,
          'Pode ser abatida se o cliente fechar contrato.',
        ),
        s(
          'choque',
          'Tratamento de choque (superclorinação)',
          1,
          0.5,
          15,
          25,
          'Material: cloro de choque e clarificante.',
        ),
        s('aspiracao', 'Aspiração e limpeza pesada de fundo', 2, 0.5, 15, 10),
        s('retrolavagem', 'Retrolavagem e limpeza do filtro', 0.75, 0.5, 15, 5),
        s(
          'bordas',
          'Limpeza de bordas e azulejos',
          2,
          0.5,
          15,
          15,
          'Se usar hidrojato, ligue-o em Equipamentos.',
        ),
        s(
          'verde',
          'Recuperação de piscina verde',
          4,
          0.5,
          15,
          120,
          'Cloro, algicida, clarificante e retorno de acompanhamento.',
        ),
        s(
          'areia',
          'Troca de areia do filtro (só mão de obra)',
          2.5,
          0.5,
          15,
          0,
          'A areia é cobrada à parte, com custo + margem.',
        ),
        s(
          'cartucho',
          'Troca de cartucho / vedação (só mão de obra)',
          0.75,
          0.5,
          15,
          0,
          'Peça cobrada à parte.',
        ),
        s(
          'esvaziar',
          'Esvaziar, lavar e reencher a piscina',
          5,
          0.5,
          15,
          60,
          'Inclui produtos para o reenchimento.',
        ),
        s(
          'dosador',
          'Ajuste / instalação de dosador de cloro',
          1.5,
          0.5,
          15,
          0,
          'Equipamento cobrado à parte.',
        ),
      ],
    );
  }
}

/// Uma linha da composição (aba CPU: código, item, qtd., custo…).
class LinhaComposicao {
  const LinhaComposicao(
    this.codigo,
    this.item,
    this.quantidade,
    this.unidade,
    this.custoUnitario,
  );
  final String codigo;
  final String item;
  final double quantidade;
  final String unidade;
  final double custoUnitario;
  double get subtotal => quantidade * custoUnitario;
}

/// Resultado de uma composição (custo, acréscimos e preço).
class PrecoComposicao {
  PrecoComposicao({
    required this.composicao,
    required this.linhas,
    required this.imprevistos,
    required this.margem,
    required this.taxas,
  });

  final Composicao composicao;
  final List<LinhaComposicao> linhas;

  /// Percentuais usados (da composição ou dos Parâmetros).
  final double imprevistos;
  final double margem;
  final double taxas;

  double get custo => linhas.fold(0.0, (s, l) => s + l.subtotal);
  double get valorImprevistos => custo * imprevistos;
  double get valorMargem => custo * margem;
  double get precoAntesTaxas => custo + valorImprevistos + valorMargem;
  double get valorTaxas =>
      taxas >= 1 ? 0 : precoAntesTaxas / (1 - taxas) - precoAntesTaxas;

  /// PREÇO UNITÁRIO (por visita ou por serviço).
  double get preco => precoAntesTaxas + valorTaxas;

  /// Visita: preço mensal do contrato (visitas × preço).
  double get precoMensal => preco * composicao.visitasPorMes;
  double get precoPorM3 =>
      composicao.volumeM3 > 0 ? precoMensal / composicao.volumeM3 : 0;

  /// Materiais e produtos (para a lista): na visita, produtos + apoio.
  double get materiais => composicao.ehVisita
      ? linhas
            .where((l) => l.codigo.startsWith('3.'))
            .fold(0.0, (s, l) => s + l.subtotal)
      : composicao.materiais;

  /// Fração do preço (coluna "% do preço").
  double parte(double valor) => preco == 0 ? 0 : valor / preco;
}

/// Teto do MEI com a agenda cheia (aba CPU, "Resultados").
class TetoMei {
  const TetoMei({
    required this.visitasMaximas,
    required this.faturamentoAgendaCheia,
    required this.limiteMensal,
  });
  final double visitasMaximas;
  final double faturamentoAgendaCheia;
  final double limiteMensal;
  bool get dentro => faturamentoAgendaCheia <= limiteMensal;
}

/// Os cálculos das abas Custos e CPU.
class CalculoPrecos {
  CalculoPrecos(this.modelo);
  final ModeloPrecos modelo;

  ParametrosPreco get _p => modelo.parametros;

  /// Valor mensal de um custo fixo (calculado ou digitado).
  double valorFixo(ItemCusto i) => switch (i.calculo) {
    CalculoCustoFixo.das => _p.das,
    CalculoCustoFixo.retirada => _p.retirada,
    CalculoCustoFixo.provisao => _p.retirada * _p.provisaoFerias,
    CalculoCustoFixo.ajudante => _p.custoAjudante,
    CalculoCustoFixo.manual => i.valor,
  };

  double considerado(ItemCusto i) => i.incluir ? valorFixo(i) : 0;

  double get totalFixos =>
      modelo.custosFixos.fold(0.0, (s, i) => s + considerado(i));
  double get maoDeObra => modelo.custosFixos
      .where((i) => i.calculo.maoDeObra)
      .fold(0.0, (s, i) => s + considerado(i));
  double get dasConsiderado => modelo.custosFixos
      .where((i) => i.calculo == CalculoCustoFixo.das)
      .fold(0.0, (s, i) => s + considerado(i));
  double get demaisFixos => totalFixos - maoDeObra - dasConsiderado;

  /// B: depreciação mensal de um equipamento.
  double depreciacao(ItemCusto i) =>
      i.incluir && i.vidaUtilMeses > 0 ? i.valor / i.vidaUtilMeses : 0;
  double get totalDepreciacao =>
      modelo.equipamentos.fold(0.0, (s, i) => s + depreciacao(i));

  /// C: R$/km de um item (combustível vem dos Parâmetros).
  double valorKm(ItemCusto i) =>
      i.id == 'km.combustivel' ? _p.combustivelPorKm : i.valor;
  double get custoPorKm =>
      modelo.veiculo.fold(0.0, (s, i) => s + (i.incluir ? valorKm(i) : 0));

  /// D: custo por m³ por mês de um produto.
  double custoProdutoM3(ItemCusto i) =>
      i.incluir && i.conteudo > 0 ? i.valor / (i.conteudo * 1000) * i.dose : 0;
  double get produtosPorM3Mes =>
      modelo.produtos.fold(0.0, (s, i) => s + custoProdutoM3(i));

  /// E: materiais de apoio por visita.
  double get materiaisPorVisita =>
      modelo.materiais.fold(0.0, (s, i) => s + (i.incluir ? i.valor : 0));

  double get horas => _p.horasFaturaveis;
  double _porHora(double v) => horas > 0 ? v / horas : 0;
  double get maoDeObraPorHora => _porHora(maoDeObra);
  double get dasPorHora => _porHora(dasConsiderado);
  double get demaisPorHora => _porHora(demaisFixos);
  double get depreciacaoPorHora => _porHora(totalDepreciacao);

  /// CUSTO TOTAL POR HORA (CPU C17).
  double get custoPorHora =>
      maoDeObraPorHora + dasPorHora + demaisPorHora + depreciacaoPorHora;

  double get taxasPadrao => _p.taxaCartao + _p.inadimplencia;

  double _fator(double imp, double mar, double tx) =>
      tx >= 1 ? 0 : (1 + imp + mar) / (1 - tx);

  /// VALOR DA HORA TÉCNICA (CPU C38): base dos outros serviços.
  double get horaTecnica =>
      custoPorHora * _fator(_p.imprevistos, _p.margem, taxasPadrao);

  /// Composição completa de [c].
  PrecoComposicao preco(Composicao c) {
    final h = c.horas;
    final linhas = <LinhaComposicao>[
      LinhaComposicao('1.1', 'Mão de obra', h, 'h', maoDeObraPorHora),
      LinhaComposicao('1.2', 'DAS-MEI (rateado)', h, 'h', dasPorHora),
      LinhaComposicao('1.3', 'Demais custos fixos', h, 'h', demaisPorHora),
      LinhaComposicao(
        '1.4',
        'Depreciação de equipamentos',
        h,
        'h',
        depreciacaoPorHora,
      ),
      LinhaComposicao('2.1', 'Deslocamento do veículo', c.km, 'km', custoPorKm),
      if (c.ehVisita) ...[
        LinhaComposicao(
          '3.1',
          'Produtos químicos',
          c.volumeM3,
          'm³',
          c.visitasPorMes > 0 ? produtosPorM3Mes / c.visitasPorMes : 0,
        ),
        LinhaComposicao(
          '3.2',
          'Materiais de apoio',
          1,
          'visita',
          materiaisPorVisita,
        ),
      ] else
        LinhaComposicao(
          '3.1',
          'Materiais e produtos',
          1,
          'serviço',
          c.materiais,
        ),
    ];
    return PrecoComposicao(
      composicao: c,
      linhas: linhas,
      imprevistos: c.imprevistos ?? _p.imprevistos,
      margem: c.margem ?? _p.margem,
      taxas: c.taxas ?? taxasPadrao,
    );
  }

  /// Teto do MEI com a agenda cheia de visitas iguais a [c].
  TetoMei teto(Composicao c) {
    final maximas = c.horas > 0 ? horas / c.horas : 0.0;
    return TetoMei(
      visitasMaximas: maximas,
      faturamentoAgendaCheia: maximas * preco(c).preco,
      limiteMensal: _p.limiteMensalMei,
    );
  }
}

/// Ideia (d): como o preço de cada composição muda entre dois modelos.
class MudancaPreco {
  const MudancaPreco(this.composicao, this.antes, this.depois);
  final Composicao composicao;
  final double antes;
  final double depois;
  double get diferenca => depois - antes;
  double get percentual => antes == 0 ? 0 : diferenca / antes;
  bool get mudou => (depois - antes).abs() >= 0.005;
}

List<MudancaPreco> compararPrecos(ModeloPrecos antes, ModeloPrecos depois) {
  final ca = antes.calculo;
  final cd = depois.calculo;
  return [
    for (final c in depois.composicoes)
      MudancaPreco(
        c,
        antes.composicao(c.id) == null
            ? 0
            : ca.preco(antes.composicao(c.id)!).preco,
        cd.preco(c).preco,
      ),
  ];
}

/// Visitas por mês a partir da frequência e dos dias de atendimento do
/// cliente (semanal: 4 por dia da semana; quinzenal: 2; mensal: 1).
double visitasPorMesDoCliente(String? frequencia, String? diasAtendimento) {
  final dias = math.max(
    1,
    (diasAtendimento ?? '').split(',').where((d) => d.trim().isNotEmpty).length,
  );
  return switch (frequencia) {
    'QUINZENAL' => 2.0 * dias,
    'MENSAL' => 1.0 * dias,
    _ => 4.0 * dias,
  };
}

/// Ideia (b): litros escritos na despesa de combustível ("Gasolina 30 L",
/// "32,5 litros"). Devolve `null` se não achar.
double? litrosNoTexto(String texto) {
  final m = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(?:l\b|lt\b|lts\b|litros?\b)',
    caseSensitive: false,
  ).firstMatch(texto);
  if (m == null) return null;
  final v = double.tryParse(m.group(1)!.replaceAll(',', '.'));
  return v == null || v <= 0 ? null : v;
}
