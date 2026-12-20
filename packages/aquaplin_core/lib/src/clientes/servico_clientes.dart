import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'validacoes.dart';

/// Tipo de cliente (campo obrigatório).
enum TipoCliente {
  /// Atendido o ano inteiro; entra na contagem de ativos.
  fixo('FIXO', 'Fixo'),

  /// Atendido na temporada de verão; conta só durante a temporada ativa.
  temporario('TEMPORARIO', 'Temporário'),

  /// Serviços pontuais; nunca entra na contagem de clientes ativos.
  avulso('AVULSO', 'Avulso');

  const TipoCliente(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static TipoCliente porCodigo(String codigo) =>
      values.firstWhere((t) => t.codigo == codigo);
}

/// De quanto em quanto tempo o cliente é visitado (nos dias de
/// atendimento).
enum FrequenciaVisita {
  semanal('SEMANAL', 'Toda semana'),
  quinzenal('QUINZENAL', 'A cada 15 dias (semana sim, semana não)'),
  mensal('MENSAL', 'Uma vez por mês');

  const FrequenciaVisita(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static FrequenciaVisita doCodigo(String? c) =>
      values.where((f) => f.codigo == c).firstOrNull ?? semanal;
}

/// Se o cliente tem visita prevista em [dia]: o dia da semana tem de ser
/// um dos dias de atendimento e, na quinzenal, a semana tem de ser a da
/// referência (ou 2, 4, 6… semanas depois/antes); na mensal, a mesma
/// semana do mês da referência (1ª, 2ª, 3ª ou 4ª; dia 29 a 31 = última).
/// Sem referência, quinzenal e mensal valem toda semana (até informar).
///
/// Com [inverno] e [frequenciaInverno], nos meses do inverno vale a
/// frequência de inverno; sem referência, a quinzenal do inverno conta a
/// partir do 1º dia do inverno.
bool visitaPrevistaNoDia(
  String? diasAtendimento,
  String? frequencia,
  DateTime? referencia,
  DateTime dia, {
  String? frequenciaInverno,
  PeriodoInverno? inverno,
}) {
  if (!DiaSemana.lerTexto(diasAtendimento).contains(DiaSemana.daData(dia))) {
    return false;
  }
  var f = FrequenciaVisita.doCodigo(frequencia);
  if (frequenciaInverno != null && inverno != null && inverno.contem(dia)) {
    f = FrequenciaVisita.doCodigo(frequenciaInverno);
    referencia ??= inverno.inicioAte(dia);
  }
  if (f == FrequenciaVisita.semanal || referencia == null) return true;
  if (f == FrequenciaVisita.quinzenal) {
    DateTime segunda(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day - (d.weekday - 1));
    final semanas = segunda(dia).difference(segunda(referencia)).inDays ~/ 7;
    return semanas.isEven;
  }
  int semanaDoMes(DateTime d) => ((d.day - 1) ~/ 7) + 1;
  final alvo = semanaDoMes(referencia);
  if (alvo >= 5) {
    // Última semana do mês.
    return DateTime(dia.year, dia.month, dia.day + 7).month != dia.month;
  }
  return semanaDoMes(dia) == alvo;
}

/// Meses do inverno (do mês [inicio] ao mês [fim], inclusive; pode virar
/// o ano, ex.: de novembro a fevereiro). Configurado pelo escritório.
class PeriodoInverno {
  const PeriodoInverno(this.inicio, this.fim);

  /// Padrão: de abril a setembro.
  static const padrao = PeriodoInverno(4, 9);

  final int inicio;
  final int fim;

  static const nomesMeses = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// Se o mês de [d] está no inverno.
  bool contem(DateTime d) => inicio <= fim
      ? d.month >= inicio && d.month <= fim
      : d.month >= inicio || d.month <= fim;

  /// 1º dia do inverno que contém [d] (ou do último que começou antes).
  DateTime inicioAte(DateTime d) =>
      DateTime(d.month >= inicio ? d.year : d.year - 1, inicio);

  /// Ex.: "de junho a agosto".
  String get texto => 'de ${nomesMeses[inicio - 1]} a ${nomesMeses[fim - 1]}';

  @override
  bool operator ==(Object other) =>
      other is PeriodoInverno && other.inicio == inicio && other.fim == fim;

  @override
  int get hashCode => Object.hash(inicio, fim);
}

/// Período do inverno gravado nas configurações (ou o padrão).
Future<PeriodoInverno> lerPeriodoInverno(AquaplinDb db) async {
  int? mes(String? v) {
    final n = int.tryParse(v ?? '');
    return n != null && n >= 1 && n <= 12 ? n : null;
  }

  return PeriodoInverno(
    mes(await db.lerConfiguracao(ChavesConfig.invernoMesInicio)) ??
        PeriodoInverno.padrao.inicio,
    mes(await db.lerConfiguracao(ChavesConfig.invernoMesFim)) ??
        PeriodoInverno.padrao.fim,
  );
}

/// Dia da semana de atendimento.
enum DiaSemana {
  seg('SEG', 'Seg', 'Segunda'),
  ter('TER', 'Ter', 'Terça'),
  qua('QUA', 'Qua', 'Quarta'),
  qui('QUI', 'Qui', 'Quinta'),
  sex('SEX', 'Sex', 'Sexta'),
  sab('SAB', 'Sáb', 'Sábado'),
  dom('DOM', 'Dom', 'Domingo');

  const DiaSemana(this.codigo, this.curto, this.nome);

  final String codigo;
  final String curto;
  final String nome;

  /// Dia da semana de uma data (segunda = [seg]).
  static DiaSemana daData(DateTime d) => values[d.weekday - 1];

  /// Lê o texto gravado no banco (ex.: `SEG,QUI`), na ordem da semana.
  static Set<DiaSemana> lerTexto(String? texto) {
    final codigos = (texto ?? '').split(',').map((c) => c.trim()).toSet();
    return {
      for (final d in values)
        if (codigos.contains(d.codigo)) d,
    };
  }

  /// Texto para gravar no banco; nulo quando nenhum dia foi marcado.
  static String? paraTexto(Set<DiaSemana> dias) => dias.isEmpty
      ? null
      : [
          for (final d in values)
            if (dias.contains(d)) d.codigo,
        ].join(',');

  /// Texto para mostrar (ex.: "Seg, Qui"); "Não informado" se vazio.
  static String descrever(Set<DiaSemana> dias) => dias.isEmpty
      ? 'Não informado'
      : [
          for (final d in values)
            if (dias.contains(d)) d.curto,
        ].join(', ');
}

/// Código legível do cliente, ex.: CLI-000123.
String formatarCodigoCliente(int codigo) =>
    'CLI-${codigo.toString().padLeft(6, '0')}';

/// Dados editáveis da ficha do cliente (identificação e endereço principal).
class DadosCliente {
  const DadosCliente({
    required this.nome,
    required this.tipo,
    this.documento,
    this.telefone1,
    this.telefone2,
    this.whatsapp,
    this.email,
    this.observacoes,
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.cidade,
    this.uf,
    this.referencia,
    this.diasAtendimento,
    this.frequenciaVisita,
    this.referenciaVisita,
    this.frequenciaInverno,
  });

  final String nome;
  final TipoCliente tipo;
  final String? documento;
  final String? telefone1;
  final String? telefone2;
  final String? whatsapp;
  final String? email;
  final String? observacoes;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final String? cidade;
  final String? uf;
  final String? referencia;

  /// Dias de atendimento. Nulo = não mexer nos dias já gravados (ex.: na
  /// importação de planilha).
  final Set<DiaSemana>? diasAtendimento;

  /// Frequência da visita. Nulo = não mexer (como os dias).
  final FrequenciaVisita? frequenciaVisita;

  /// Data que marca a semana da visita quinzenal/mensal.
  final DateTime? referenciaVisita;

  /// Frequência nos meses do inverno (nulo = a mesma do resto do ano).
  /// Só é gravada junto com [frequenciaVisita].
  final FrequenciaVisita? frequenciaInverno;

  /// Telefones informados, só com dígitos.
  Iterable<String> get telefones => [
    telefone1,
    telefone2,
    whatsapp,
  ].map(somenteDigitos).where((t) => t.isNotEmpty);

  /// Lista de problemas de preenchimento (vazia se estiver tudo certo).
  List<String> problemas() => [
    if (nome.trim().isEmpty) 'Informe o nome ou a razão social.',
    ?validarDocumento(documento),
    for (final t in [telefone1, telefone2, whatsapp]) ?validarTelefone(t),
    ?validarEmail(email),
    ?validarCep(cep),
    ?validarUf(uf),
  ];
}

/// Participação do cliente em uma temporada.
class ParticipacaoTemporada {
  ParticipacaoTemporada(this.temporada, this.vinculo);

  final TemporadaRow temporada;
  final ClienteTemporadaRow vinculo;
}

/// Ficha completa do cliente.
class FichaCliente {
  FichaCliente({
    required this.cliente,
    required this.endereco,
    required this.temporadas,
  });

  final ClienteRow cliente;
  final EnderecoRow? endereco;

  /// Temporadas do cliente, da mais recente para a mais antiga.
  final List<ParticipacaoTemporada> temporadas;

  TipoCliente get tipo => TipoCliente.porCodigo(cliente.tipo);
  bool get arquivado => cliente.arquivadoEm != null;
  String get codigo => formatarCodigoCliente(cliente.codigo);

  DadosCliente get dados => DadosCliente(
    nome: cliente.nome,
    tipo: tipo,
    documento: cliente.documento,
    telefone1: cliente.telefone1,
    telefone2: cliente.telefone2,
    whatsapp: cliente.whatsapp,
    email: cliente.email,
    observacoes: cliente.observacoes,
    cep: endereco?.cep,
    logradouro: endereco?.logradouro,
    numero: endereco?.numero,
    complemento: endereco?.complemento,
    bairro: endereco?.bairro,
    cidade: endereco?.cidade,
    uf: endereco?.uf,
    referencia: endereco?.referencia,
    diasAtendimento: diasAtendimento,
    frequenciaVisita: FrequenciaVisita.doCodigo(cliente.frequenciaVisita),
    referenciaVisita: cliente.referenciaVisita,
    frequenciaInverno: frequenciaInverno,
  );

  Set<DiaSemana> get diasAtendimento =>
      DiaSemana.lerTexto(cliente.diasAtendimento);
  FrequenciaVisita get frequenciaVisita =>
      FrequenciaVisita.doCodigo(cliente.frequenciaVisita);

  /// Frequência no inverno (nulo = a mesma do resto do ano).
  FrequenciaVisita? get frequenciaInverno => cliente.frequenciaInverno == null
      ? null
      : FrequenciaVisita.doCodigo(cliente.frequenciaInverno);
}

/// Linha da lista de clientes.
class ResumoCliente {
  ResumoCliente(this.cliente, this.endereco);

  final ClienteRow cliente;
  final EnderecoRow? endereco;

  String get id => cliente.id;
  String get codigo => formatarCodigoCliente(cliente.codigo);
  TipoCliente get tipo => TipoCliente.porCodigo(cliente.tipo);
  bool get arquivado => cliente.arquivadoEm != null;
  String? get telefone =>
      cliente.telefone1 ?? cliente.whatsapp ?? cliente.telefone2;
  Set<DiaSemana> get diasAtendimento =>
      DiaSemana.lerTexto(cliente.diasAtendimento);
  FrequenciaVisita get frequenciaVisita =>
      FrequenciaVisita.doCodigo(cliente.frequenciaVisita);

  /// Visita prevista nesta data (dias + frequência; no inverno, a de
  /// inverno, se houver).
  bool visitaNoDia(DateTime d, {PeriodoInverno? inverno}) =>
      visitaPrevistaNoDia(
        cliente.diasAtendimento,
        cliente.frequenciaVisita,
        cliente.referenciaVisita,
        d,
        frequenciaInverno: cliente.frequenciaInverno,
        inverno: inverno,
      );
}

enum SituacaoFiltro { ativos, arquivados, todos }

enum OrdemClientes { nome, codigo, maisRecentes }

class FiltroClientes {
  const FiltroClientes({
    this.texto = '',
    this.tipo,
    this.situacao = SituacaoFiltro.ativos,
    this.ordem = OrdemClientes.nome,
    this.limite = 50,
    this.deslocamento = 0,
    this.dia,
    this.data,
  });

  final String texto;
  final TipoCliente? tipo;

  /// Só clientes atendidos neste dia da semana.
  final DiaSemana? dia;

  /// Só clientes com visita prevista nesta data (dia da semana e
  /// frequência: quinzenal/mensal só na semana certa).
  final DateTime? data;
  final SituacaoFiltro situacao;
  final OrdemClientes ordem;
  final int limite;
  final int deslocamento;
}

class PaginaClientes {
  PaginaClientes(this.itens, this.total);

  final List<ResumoCliente> itens;

  /// Total de clientes que atendem ao filtro (todas as páginas).
  final int total;
}

/// Possível cadastro repetido encontrado antes de salvar.
class AvisoDuplicidade {
  AvisoDuplicidade(this.existente, this.motivo);

  final ClienteRow existente;
  final String motivo;

  /// O mesmo CPF/CNPJ impede o cadastro; os demais avisos só alertam.
  bool get impede => motivo.startsWith('Mesmo CPF');
  String get codigo => formatarCodigoCliente(existente.codigo);
}

/// Linha do histórico de alterações do cliente.
class ItemHistorico {
  ItemHistorico(this.registro, this.usuarioNome, {this.contexto});

  final AuditoriaRow registro;
  final String? usuarioNome;

  /// Parte da ficha a que a alteração se refere (ex.: 'Piscina "Principal"');
  /// nulo para o cadastro do cliente.
  final String? contexto;
}

/// Contagem de clientes para os indicadores.
class ContagemClientes {
  const ContagemClientes({
    required this.fixos,
    required this.temporariosNaTemporada,
    required this.avulsos,
    required this.arquivados,
    required this.temporariosAEncerrar,
    this.temporadaVigente,
  });

  final int fixos;

  /// Temporários com a temporada vigente ativa.
  final int temporariosNaTemporada;
  final int avulsos;
  final int arquivados;

  /// Temporários de uma temporada já terminada, aguardando confirmação
  /// do arquivamento.
  final int temporariosAEncerrar;
  final TemporadaRow? temporadaVigente;

  /// Clientes ativos = fixos + temporários na temporada (avulsos não).
  int get ativos => fixos + temporariosNaTemporada;
}

/// Uma linha do histórico de mensalidades, com o valor que vinha antes.
class ItemMensalidade {
  ItemMensalidade(this.registro, this.valorAnterior, this.usuarioNome);

  final MensalidadeRow registro;

  /// Valor anterior (nulo na primeira mensalidade).
  final double? valorAnterior;

  /// Quem registrou o valor.
  final String? usuarioNome;

  double get valor => registro.valor;
  DateTime get vigenteDesde => registro.vigenteDesde;
  String? get motivo => registro.motivo;
}

/// Uma linha da prévia do reajuste em lote.
class PreviaReajuste {
  const PreviaReajuste({
    required this.clienteId,
    required this.clienteNome,
    required this.codigo,
    required this.valorAtual,
    required this.valorNovo,
    this.jaTemReajuste = false,
    this.inverno = false,
  });

  final String clienteId;
  final String clienteNome;
  final String codigo;
  final double valorAtual;
  final double valorNovo;

  /// Já existe valor cadastrado nesta data ou depois: fica de fora para
  /// não reajustar duas vezes.
  final bool jaTemReajuste;

  /// Linha da mensalidade de inverno (não a normal).
  final bool inverno;
}

/// Mensalidade em vigor hoje e, se houver, um reajuste já agendado.
class SituacaoMensalidade {
  const SituacaoMensalidade({this.atual, this.proxima});

  final MensalidadeRow? atual;
  final MensalidadeRow? proxima;

  bool get vazia => atual == null && proxima == null;
}

/// Cadastro de clientes. Toda operação confere a permissão de quem executa.
class ServicoClientes {
  ServicoClientes(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'clientes';

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  Future<FichaCliente> ficha(String executorId, String clienteId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _ficha(clienteId);
  }

  Future<PaginaClientes> pesquisar(
    String executorId, [
    FiltroClientes filtro = const FiltroClientes(),
  ]) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    Expression<bool> condicaoBase($ClientesTable c) {
      Expression<bool> e = c.excluidoEm.isNull();
      switch (filtro.situacao) {
        case SituacaoFiltro.ativos:
          e = e & c.arquivadoEm.isNull();
        case SituacaoFiltro.arquivados:
          e = e & c.arquivadoEm.isNotNull();
        case SituacaoFiltro.todos:
          break;
      }
      if (filtro.tipo != null) e = e & c.tipo.equals(filtro.tipo!.codigo);
      final dia = filtro.data == null
          ? filtro.dia
          : DiaSemana.daData(filtro.data!);
      if (dia != null) {
        e = e & c.diasAtendimento.like('%${dia.codigo}%');
      }
      for (final termo in _termos(filtro.texto)) {
        e = e & c.indiceBusca.like('%$termo%');
      }
      return e;
    }

    var condicao = condicaoBase;
    final data = filtro.data;
    var total = await _db.clientes.count(where: condicao).getSingle();
    if (data != null) {
      // Frequência: quinzenal e mensal só na semana certa.
      final candidatos = await (_db.select(
        _db.clientes,
      )..where(condicao)).get();
      final inverno = await lerPeriodoInverno(_db);
      final fora = {
        for (final c in candidatos)
          if (!visitaPrevistaNoDia(
            c.diasAtendimento,
            c.frequenciaVisita,
            c.referenciaVisita,
            data,
            frequenciaInverno: c.frequenciaInverno,
            inverno: inverno,
          ))
            c.id,
      };
      total -= fora.length;
      condicao = ($ClientesTable c) =>
          fora.isEmpty ? condicaoBase(c) : condicaoBase(c) & c.id.isNotIn(fora);
    }
    final consulta =
        _db.select(_db.clientes).join([
            leftOuterJoin(
              _db.enderecos,
              _db.enderecos.clienteId.equalsExp(_db.clientes.id) &
                  _db.enderecos.principal.equals(true) &
                  _db.enderecos.excluidoEm.isNull(),
            ),
          ])
          ..where(condicao(_db.clientes))
          ..orderBy([
            switch (filtro.ordem) {
              OrdemClientes.nome => OrderingTerm.asc(_db.clientes.indiceBusca),
              OrdemClientes.codigo => OrderingTerm.asc(_db.clientes.codigo),
              OrdemClientes.maisRecentes => OrderingTerm.desc(
                _db.clientes.codigo,
              ),
            },
          ])
          ..limit(filtro.limite, offset: filtro.deslocamento);
    final linhas = await consulta.get();
    return PaginaClientes([
      for (final l in linhas)
        ResumoCliente(
          l.readTable(_db.clientes),
          l.readTableOrNull(_db.enderecos),
        ),
    ], total);
  }

  /// Procura cadastros parecidos (mesmo documento, telefone ou nome muito
  /// semelhante), inclusive arquivados — para reativar em vez de duplicar.
  Future<List<AvisoDuplicidade>> verificarDuplicidade(
    String executorId,
    DadosCliente dados, {
    String? ignorarId,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _duplicidades(dados, ignorarId);
  }

  Future<ContagemClientes> contagem(String executorId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final hoje = _agora();
    final vigente = await _temporadaVigente(hoje);
    Future<int> contar(Expression<bool> Function($ClientesTable c) f) => _db
        .clientes
        .count(
          where: (c) => c.excluidoEm.isNull() & c.arquivadoEm.isNull() & f(c),
        )
        .getSingle();

    final fixos = await contar((c) => c.tipo.equals(TipoCliente.fixo.codigo));
    final avulsos = await contar(
      (c) => c.tipo.equals(TipoCliente.avulso.codigo),
    );
    final arquivados = await _db.clientes
        .count(where: (c) => c.excluidoEm.isNull() & c.arquivadoEm.isNotNull())
        .getSingle();
    var naTemporada = 0;
    if (vigente != null) {
      naTemporada = await _contarTemporariosNa(vigente.id);
    }
    final aEncerrar = (await _temporariosAEncerrar(hoje)).length;
    return ContagemClientes(
      fixos: fixos,
      temporariosNaTemporada: naTemporada,
      avulsos: avulsos,
      arquivados: arquivados,
      temporariosAEncerrar: aEncerrar,
      temporadaVigente: vigente,
    );
  }

  /// Temporários cuja temporada terminou e ainda não foram arquivados.
  Future<List<ClienteRow>> temporariosAEncerrar(String executorId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _temporariosAEncerrar(_agora());
  }

  /// Histórico de alterações do cadastro, do mais recente ao mais antigo,
  /// com o nome de quem fez cada alteração.
  Future<List<ItemHistorico>> historicoAlteracoes(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final registros = await _auditoria.historico(_tabela, clienteId);
    final ids = {for (final r in registros) ?r.usuarioId};
    final nomes = {
      for (final u in await (_db.select(
        _db.usuarios,
      )..where((u) => u.id.isIn(ids))).get())
        u.id: u.nome,
    };
    return [for (final r in registros) ItemHistorico(r, nomes[r.usuarioId])];
  }

  // -------------------------------------------------------------------------
  // Gravação
  // -------------------------------------------------------------------------

  /// Mensalidade em vigor hoje (e o próximo reajuste, se já cadastrado).
  /// Com [inverno], a mensalidade de inverno (valor 0 = sem valor próprio).
  /// Só administrador e gestor (o técnico não vê valores).
  Future<SituacaoMensalidade> mensalidade(
    String executorId,
    String clienteId, {
    bool inverno = false,
  }) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    final linhas = await _mensalidades(clienteId, inverno: inverno);
    final hoje = _dia(_agora());
    MensalidadeRow? atual;
    MensalidadeRow? proxima;
    for (final m in linhas) {
      // `linhas` vem da mais recente para a mais antiga.
      if (m.vigenteDesde.isAfter(hoje)) {
        proxima = m;
      } else {
        atual = m;
        break;
      }
    }
    return SituacaoMensalidade(atual: atual, proxima: proxima);
  }

  /// Todas as mensalidades do cliente, da mais recente para a mais antiga,
  /// com o valor anterior e quem registrou.
  Future<List<ItemMensalidade>> historicoMensalidades(
    String executorId,
    String clienteId, {
    bool inverno = false,
  }) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    final linhas = await _mensalidades(clienteId, inverno: inverno);
    final ids = {for (final m in linhas) ?m.criadoPor};
    final nomes = {
      for (final u in await (_db.select(
        _db.usuarios,
      )..where((u) => u.id.isIn(ids))).get())
        u.id: u.nome,
    };
    return [
      for (var i = 0; i < linhas.length; i++)
        ItemMensalidade(
          linhas[i],
          i + 1 < linhas.length ? linhas[i + 1].valor : null,
          nomes[linhas[i].criadoPor],
        ),
    ];
  }

  /// Registra o valor da mensalidade a partir de [vigenteDesde]. O valor
  /// anterior continua no histórico; nada é apagado. Com [inverno], é o
  /// valor dos meses do inverno (0 = o inverno volta ao valor normal).
  Future<String> reajustarMensalidade(
    String executorId,
    String clienteId, {
    required double valor,
    required DateTime vigenteDesde,
    String? motivo,
    bool inverno = false,
  }) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    if (valor.isNaN || valor < 0 || (valor == 0 && !inverno)) {
      throw ErroRegra('Informe um valor de mensalidade maior que zero.');
    }
    if (valor > 1000000) {
      throw ErroRegra('Valor de mensalidade muito alto. Confira o número.');
    }
    final id = novoId();
    await _db.transaction(() async {
      await _ficha(clienteId);
      final agora = _agora();
      await _db
          .into(_db.mensalidades)
          .insert(
            MensalidadesCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: clienteId,
              valor: (valor * 100).roundToDouble() / 100,
              vigenteDesde: _dia(vigenteDesde),
              motivo: Value(textoOuNulo(motivo)),
              inverno: Value(inverno),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'mensalidades',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return id;
  }

  /// Dia do mês em que vence a mensalidade do cliente (1 a 31; nulo volta
  /// ao padrão, dia 10). Usado ao gerar as mensalidades no Financeiro.
  Future<void> definirDiaVencimento(
    String executorId,
    String clienteId,
    int? dia,
  ) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    if (dia != null && (dia < 1 || dia > 31)) {
      throw ErroRegra('O dia de vencimento deve ser de 1 a 31.');
    }
    await _db.transaction(() async {
      final antes = (await _ficha(clienteId)).cliente;
      if (antes.diaVencimento == dia) return;
      await (_db.update(
        _db.clientes,
      )..where((c) => c.id.equals(clienteId))).write(
        ClientesCompanion(
          diaVencimento: Value(dia),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: clienteId,
        antes: {'diaVencimento': antes.diaVencimento},
        depois: {'diaVencimento': dia},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Prévia do reajuste de todas as mensalidades de uma vez: cada
  /// cliente não arquivado com mensalidade valendo em [vigenteDesde],
  /// com o valor novo (+[percentual]%, centavos ou reais inteiros).
  Future<List<PreviaReajuste>> previaReajusteEmLote(
    String executorId, {
    required double percentual,
    required DateTime vigenteDesde,
    bool arredondarReais = false,
  }) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    if (percentual.isNaN || percentual <= -100 || percentual > 1000) {
      throw ErroRegra('Informe um percentual válido (ex.: 5 ou 7,5).');
    }
    final dia = _dia(vigenteDesde);
    final linhas =
        await (_db.select(_db.mensalidades)
              ..where((m) => m.excluidoEm.isNull())
              ..orderBy([
                (m) => OrderingTerm.desc(m.vigenteDesde),
                (m) => OrderingTerm.desc(m.criadoEm),
                (m) => OrderingTerm.desc(m.id),
              ]))
            .get();
    // Normal e inverno são reajustados cada um no seu histórico.
    final porCliente = <(String, bool), List<MensalidadeRow>>{};
    for (final m in linhas) {
      porCliente.putIfAbsent((m.clienteId, m.inverno), () => []).add(m);
    }
    final clientes =
        await (_db.select(_db.clientes)
              ..where(
                (c) =>
                    c.id.isIn({for (final k in porCliente.keys) k.$1}) &
                    c.excluidoEm.isNull() &
                    c.arquivadoEm.isNull(),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.nome)]))
            .get();
    final previa = <PreviaReajuste>[];
    for (final c in clientes) {
      for (final inverno in [false, true]) {
        final ms = porCliente[(c.id, inverno)];
        if (ms == null) continue;
        final vigente = ms.where((m) => !m.vigenteDesde.isAfter(dia));
        if (vigente.isEmpty) continue;
        final atual = vigente.first.valor;
        if (atual <= 0) continue;
        final bruto = atual * (1 + percentual / 100);
        final novo = arredondarReais
            ? bruto.roundToDouble()
            : (bruto * 100).roundToDouble() / 100;
        previa.add(
          PreviaReajuste(
            clienteId: c.id,
            clienteNome: c.nome,
            codigo: formatarCodigoCliente(c.codigo),
            valorAtual: atual,
            valorNovo: novo,
            jaTemReajuste: ms.any((m) => !m.vigenteDesde.isBefore(dia)),
            inverno: inverno,
          ),
        );
      }
    }
    return previa;
  }

  /// Grava o reajuste dos clientes escolhidos (uma linha nova de
  /// mensalidade para cada um; os valores anteriores ficam no histórico).
  /// Retorna quantos foram reajustados.
  Future<int> reajustarEmLote(
    String executorId,
    List<PreviaReajuste> itens, {
    required DateTime vigenteDesde,
    String? motivo,
  }) async {
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    var n = 0;
    await _db.transaction(() async {
      for (final i in itens) {
        if (i.jaTemReajuste || i.valorNovo == i.valorAtual) continue;
        await reajustarMensalidade(
          executorId,
          i.clienteId,
          valor: i.valorNovo,
          vigenteDesde: vigenteDesde,
          motivo: motivo,
          inverno: i.inverno,
        );
        n++;
      }
    });
    return n;
  }

  Future<List<MensalidadeRow>> _mensalidades(
    String clienteId, {
    bool inverno = false,
  }) =>
      (_db.select(_db.mensalidades)
            ..where(
              (m) =>
                  m.clienteId.equals(clienteId) &
                  m.excluidoEm.isNull() &
                  m.inverno.equals(inverno),
            )
            ..orderBy([
              (m) => OrderingTerm.desc(m.vigenteDesde),
              (m) => OrderingTerm.desc(m.criadoEm),
              (m) => OrderingTerm.desc(m.id),
            ]))
          .get();

  static DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Semanal grava nulo (o padrão).
  static String? _frequencia(FrequenciaVisita? f) =>
      f == null || f == FrequenciaVisita.semanal ? null : f.codigo;

  static DateTime? _dataRef(DadosCliente d) =>
      d.frequenciaVisita == null ||
          d.referenciaVisita == null ||
          (d.frequenciaVisita == FrequenciaVisita.semanal &&
              (d.frequenciaInverno ?? FrequenciaVisita.semanal) ==
                  FrequenciaVisita.semanal)
      ? null
      : _dia(d.referenciaVisita!);

  /// Igual à do resto do ano grava nulo.
  static String? _frequenciaInverno(DadosCliente d) =>
      d.frequenciaInverno == null || d.frequenciaInverno == d.frequenciaVisita
      ? null
      : d.frequenciaInverno!.codigo;

  /// Cadastra um cliente e devolve o ID. Temporários entram na temporada
  /// vigente (ou na próxima, se cadastrados fora da temporada).
  Future<String> criar(String executorId, DadosCliente dados) async {
    await _permissoes.exigir(executorId, P.clientesEditar);
    _validar(dados);
    final id = novoId();
    await _db.transaction(() async {
      await _garantirDocumentoLivre(dados.documento, null);
      final codigo = await _db.proximoValor(_tabela);
      final agora = _agora();
      await _db
          .into(_db.clientes)
          .insert(
            ClientesCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              codigo: codigo,
              nome: dados.nome.trim(),
              documento: Value(_documento(dados.documento)),
              tipo: dados.tipo.codigo,
              telefone1: Value(_telefone(dados.telefone1)),
              telefone2: Value(_telefone(dados.telefone2)),
              whatsapp: Value(_telefone(dados.whatsapp)),
              email: Value(textoOuNulo(dados.email)?.toLowerCase()),
              observacoes: Value(textoOuNulo(dados.observacoes)),
              diasAtendimento: Value(
                DiaSemana.paraTexto(dados.diasAtendimento ?? const {}),
              ),
              frequenciaVisita: Value(_frequencia(dados.frequenciaVisita)),
              referenciaVisita: Value(_dataRef(dados)),
              frequenciaInverno: Value(_frequenciaInverno(dados)),
              indiceBusca: _indice(codigo, dados),
            ),
          );
      await _db
          .into(_db.enderecos)
          .insert(
            EnderecosCompanion.insert(
              id: novoId(),
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: id,
              cep: Value(_cep(dados.cep)),
              logradouro: Value(textoOuNulo(dados.logradouro)),
              numero: Value(textoOuNulo(dados.numero)),
              complemento: Value(textoOuNulo(dados.complemento)),
              bairro: Value(textoOuNulo(dados.bairro)),
              cidade: Value(textoOuNulo(dados.cidade)),
              uf: Value(textoOuNulo(dados.uf)?.toUpperCase()),
              referencia: Value(textoOuNulo(dados.referencia)),
            ),
          );
      if (dados.tipo == TipoCliente.temporario) {
        await _entrarNaTemporada(id, executorId);
      }
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return id;
  }

  /// Altera a ficha. Cada campo modificado vai para o histórico.
  Future<void> alterar(
    String executorId,
    String clienteId,
    DadosCliente dados,
  ) async {
    await _permissoes.exigir(executorId, P.clientesEditar);
    _validar(dados);
    await _db.transaction(() async {
      final atual = await _ficha(clienteId);
      await _garantirDocumentoLivre(dados.documento, clienteId);
      final agora = _agora();
      final c = atual.cliente;
      await (_db.update(
        _db.clientes,
      )..where((t) => t.id.equals(clienteId))).write(
        ClientesCompanion(
          nome: Value(dados.nome.trim()),
          documento: Value(_documento(dados.documento)),
          tipo: Value(dados.tipo.codigo),
          telefone1: Value(_telefone(dados.telefone1)),
          telefone2: Value(_telefone(dados.telefone2)),
          whatsapp: Value(_telefone(dados.whatsapp)),
          email: Value(textoOuNulo(dados.email)?.toLowerCase()),
          observacoes: Value(textoOuNulo(dados.observacoes)),
          diasAtendimento: dados.diasAtendimento == null
              ? const Value.absent()
              : Value(DiaSemana.paraTexto(dados.diasAtendimento!)),
          frequenciaVisita: dados.frequenciaVisita == null
              ? const Value.absent()
              : Value(_frequencia(dados.frequenciaVisita)),
          referenciaVisita: dados.frequenciaVisita == null
              ? const Value.absent()
              : Value(_dataRef(dados)),
          frequenciaInverno: dados.frequenciaVisita == null
              ? const Value.absent()
              : Value(_frequenciaInverno(dados)),
          indiceBusca: Value(_indice(c.codigo, dados)),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(c.versao + 1),
        ),
      );
      final endereco = EnderecosCompanion(
        cep: Value(_cep(dados.cep)),
        logradouro: Value(textoOuNulo(dados.logradouro)),
        numero: Value(textoOuNulo(dados.numero)),
        complemento: Value(textoOuNulo(dados.complemento)),
        bairro: Value(textoOuNulo(dados.bairro)),
        cidade: Value(textoOuNulo(dados.cidade)),
        uf: Value(textoOuNulo(dados.uf)?.toUpperCase()),
        referencia: Value(textoOuNulo(dados.referencia)),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
      );
      final e = atual.endereco;
      if (e == null) {
        await _db
            .into(_db.enderecos)
            .insert(
              endereco.copyWith(
                id: Value(novoId()),
                clienteId: Value(clienteId),
                criadoEm: Value(agora),
                criadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
              ),
            );
      } else {
        await (_db.update(_db.enderecos)..where((t) => t.id.equals(e.id)))
            .write(endereco.copyWith(versao: Value(e.versao + 1)));
      }

      if (atual.tipo != dados.tipo && !atual.arquivado) {
        if (dados.tipo == TipoCliente.temporario) {
          await _entrarNaTemporada(clienteId, executorId);
        } else if (atual.tipo == TipoCliente.temporario) {
          await _sairDasTemporadas(clienteId, executorId);
        }
      }

      final novo = await _ficha(clienteId);
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: clienteId,
        antes: _mapaAuditoria(atual),
        depois: _mapaAuditoria(novo),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Arquiva o cliente: sai da lista e da contagem, mas cadastro, código e
  /// todo o histórico são preservados para reativação.
  Future<void> arquivar(
    String executorId,
    String clienteId, {
    String? motivo,
  }) async {
    await _permissoes.exigir(executorId, P.clientesArquivar);
    await _db.transaction(() => _arquivar(executorId, clienteId, motivo));
  }

  /// Reativa um cliente arquivado com o mesmo cadastro e código. Um
  /// temporário volta para a temporada vigente (ou a próxima).
  Future<void> reativar(String executorId, String clienteId) async {
    await _permissoes.exigir(executorId, P.clientesArquivar);
    await _db.transaction(() async {
      final atual = await _ficha(clienteId);
      final c = atual.cliente;
      if (atual.arquivado) {
        await (_db.update(
          _db.clientes,
        )..where((t) => t.id.equals(clienteId))).write(
          ClientesCompanion(
            arquivadoEm: const Value(null),
            motivoArquivamento: const Value(null),
            atualizadoEm: Value(_agora()),
            atualizadoPor: Value(executorId),
            versao: Value(c.versao + 1),
          ),
        );
      }
      final novaTemporada =
          atual.tipo == TipoCliente.temporario &&
          await _entrarNaTemporada(clienteId, executorId);
      if (!atual.arquivado && !novaTemporada) {
        throw ErroRegra('Este cliente já está ativo.');
      }
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: clienteId,
        operacao: OperacaoAuditoria.restauracao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Arquiva, de uma vez, os temporários escolhidos cuja temporada acabou.
  /// Exige confirmação do administrador na tela (não é automático, para
  /// não arquivar quem renovou).
  Future<int> encerrarTemporada(
    String executorId,
    List<String> clienteIds,
  ) async {
    await _permissoes.exigir(executorId, P.clientesArquivar);
    final pendentes = {
      for (final c in await _temporariosAEncerrar(_agora())) c.id,
    };
    var n = 0;
    await _db.transaction(() async {
      for (final id in clienteIds.where(pendentes.contains)) {
        await _arquivar(executorId, id, 'Fim da temporada');
        n++;
      }
    });
    return n;
  }

  /// Exclui um cadastro feito por engano. O registro permanece no banco
  /// marcado como excluído (para a auditoria e a sincronização).
  Future<void> excluir(String executorId, String clienteId) async {
    await _permissoes.exigir(executorId, P.clientesExcluir);
    await _db.transaction(() async {
      final atual = await _ficha(clienteId);
      final piscinas = await _db.piscinas
          .count(
            where: (p) => p.clienteId.equals(clienteId) & p.excluidoEm.isNull(),
          )
          .getSingle();
      final equipamentos = await _db.equipamentos
          .count(
            where: (e) => e.clienteId.equals(clienteId) & e.excluidoEm.isNull(),
          )
          .getSingle();
      if (piscinas + equipamentos > 0) {
        throw ErroRegra(
          'Este cliente tem piscinas ou equipamentos cadastrados. Para não '
          'perder dados, '
          'arquive o cliente em vez de excluir (ou exclua antes o que foi '
          'cadastrado por engano).',
        );
      }
      // Estoque e serviços (próximas entregas) acrescentarão
      // aqui a verificação de vínculos que impedem a exclusão.
      await (_db.update(
        _db.clientes,
      )..where((t) => t.id.equals(clienteId))).write(
        ClientesCompanion(
          excluidoEm: Value(_agora()),
          // Libera o CPF/CNPJ para um cadastro correto; o valor antigo
          // continua na auditoria.
          documento: const Value(null),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(atual.cliente.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: clienteId,
        antes: {'documento': atual.cliente.documento},
        depois: {'documento': null},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: clienteId,
        operacao: OperacaoAuditoria.exclusao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Temporadas
  // -------------------------------------------------------------------------

  /// Temporada que contém [data], ou `null` fora da temporada.
  Future<TemporadaRow?> temporadaVigente([DateTime? data]) =>
      _temporadaVigente(data ?? _agora());

  Future<TemporadaRow?> _temporadaVigente(DateTime data) async {
    final p = await _periodo();
    final dia = DateTime(data.year, data.month, data.day);
    for (final anoInicio in [data.year - 1, data.year]) {
      final (inicio, fim) = p.datas(anoInicio);
      if (!dia.isBefore(inicio) && !dia.isAfter(fim)) {
        return _temporada(anoInicio, p);
      }
    }
    return null;
  }

  /// Temporada vigente ou, fora dela, a próxima a começar.
  Future<TemporadaRow> _temporadaAlvo(DateTime data) async {
    final vigente = await _temporadaVigente(data);
    if (vigente != null) return vigente;
    final p = await _periodo();
    final dia = DateTime(data.year, data.month, data.day);
    final (inicio, _) = p.datas(data.year);
    return _temporada(dia.isBefore(inicio) ? data.year : data.year + 1, p);
  }

  Future<TemporadaRow> _temporada(int anoInicio, _Periodo p) async {
    final nome = p.nome(anoInicio);
    final existente = await (_db.select(
      _db.temporadas,
    )..where((t) => t.nome.equals(nome))).getSingleOrNull();
    if (existente != null) return existente;
    final (inicio, fim) = p.datas(anoInicio);
    final agora = _agora();
    await _db
        .into(_db.temporadas)
        .insert(
          TemporadasCompanion.insert(
            id: novoId(),
            criadoEm: agora,
            atualizadoEm: agora,
            dispositivoOrigem: Value(dispositivoId),
            nome: nome,
            inicio: inicio,
            fim: fim,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return (_db.select(
      _db.temporadas,
    )..where((t) => t.nome.equals(nome))).getSingle();
  }

  Future<_Periodo> _periodo() async {
    final inicio =
        await _db.lerConfiguracao(ChavesConfig.temporadaInicio) ?? '11-01';
    final fim = await _db.lerConfiguracao(ChavesConfig.temporadaFim) ?? '04-30';
    return _Periodo.ler(inicio, fim);
  }

  /// Coloca o temporário na temporada alvo. Retorna `true` se ele não
  /// estava ativo nela.
  Future<bool> _entrarNaTemporada(String clienteId, String executorId) async {
    final temporada = await _temporadaAlvo(_agora());
    final existente =
        await (_db.select(_db.clienteTemporadas)..where(
              (v) =>
                  v.clienteId.equals(clienteId) &
                  v.temporadaId.equals(temporada.id),
            ))
            .getSingleOrNull();
    final agora = _agora();
    if (existente == null) {
      await _db
          .into(_db.clienteTemporadas)
          .insert(
            ClienteTemporadasCompanion.insert(
              id: novoId(),
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: clienteId,
              temporadaId: temporada.id,
              ativadoEm: agora,
            ),
          );
      return true;
    }
    if (existente.encerradoEm == null) return false;
    await (_db.update(
      _db.clienteTemporadas,
    )..where((v) => v.id.equals(existente.id))).write(
      ClienteTemporadasCompanion(
        encerradoEm: const Value(null),
        encerradoPor: const Value(null),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
        versao: Value(existente.versao + 1),
      ),
    );
    return true;
  }

  Future<void> _sairDasTemporadas(String clienteId, String executorId) =>
      (_db.update(_db.clienteTemporadas)..where(
            (v) => v.clienteId.equals(clienteId) & v.encerradoEm.isNull(),
          ))
          .write(
            ClienteTemporadasCompanion(
              encerradoEm: Value(_agora()),
              encerradoPor: Value(executorId),
              atualizadoEm: Value(_agora()),
              atualizadoPor: Value(executorId),
            ),
          );

  Future<int> _contarTemporariosNa(String temporadaId) async {
    final c = _db.clientes;
    final v = _db.clienteTemporadas;
    final total = c.id.count();
    final q = _db.selectOnly(c)
      ..join([innerJoin(v, v.clienteId.equalsExp(c.id))])
      ..addColumns([total])
      ..where(
        c.excluidoEm.isNull() &
            c.arquivadoEm.isNull() &
            c.tipo.equals(TipoCliente.temporario.codigo) &
            v.temporadaId.equals(temporadaId) &
            v.encerradoEm.isNull(),
      );
    return (await q.getSingle()).read(total) ?? 0;
  }

  Future<List<ClienteRow>> _temporariosAEncerrar(DateTime hoje) async {
    final dia = DateTime(hoje.year, hoje.month, hoje.day);
    final c = _db.clientes;
    final v = _db.clienteTemporadas;
    final t = _db.temporadas;
    final linhas =
        await (_db.select(c).join([
              innerJoin(v, v.clienteId.equalsExp(c.id)),
              innerJoin(t, t.id.equalsExp(v.temporadaId)),
            ])..where(
              c.excluidoEm.isNull() &
                  c.arquivadoEm.isNull() &
                  c.tipo.equals(TipoCliente.temporario.codigo) &
                  v.encerradoEm.isNull(),
            ))
            .get();
    final terminou = <String, ClienteRow>{};
    final continua = <String>{};
    for (final l in linhas) {
      final cliente = l.readTable(c);
      if (l.readTable(t).fim.isBefore(dia)) {
        terminou[cliente.id] = cliente;
      } else {
        continua.add(cliente.id);
      }
    }
    terminou.removeWhere((id, _) => continua.contains(id));
    return terminou.values.toList()..sort((a, b) => a.nome.compareTo(b.nome));
  }

  // -------------------------------------------------------------------------
  // Apoio
  // -------------------------------------------------------------------------

  Future<void> _arquivar(
    String executorId,
    String clienteId,
    String? motivo,
  ) async {
    final atual = await _ficha(clienteId);
    if (atual.arquivado) throw ErroRegra('Este cliente já está arquivado.');
    await (_db.update(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).write(
      ClientesCompanion(
        arquivadoEm: Value(_agora()),
        motivoArquivamento: Value(textoOuNulo(motivo)),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(atual.cliente.versao + 1),
      ),
    );
    await _sairDasTemporadas(clienteId, executorId);
    await _auditoria.registrarOperacao(
      tabela: _tabela,
      registroId: clienteId,
      operacao: OperacaoAuditoria.arquivamento,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<FichaCliente> _ficha(String clienteId) async {
    final cliente = await (_db.select(
      _db.clientes,
    )..where((c) => c.id.equals(clienteId))).getSingleOrNull();
    if (cliente == null || cliente.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    final endereco =
        await (_db.select(_db.enderecos)
              ..where(
                (e) =>
                    e.clienteId.equals(clienteId) &
                    e.principal.equals(true) &
                    e.excluidoEm.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    final temporadas =
        await (_db.select(_db.clienteTemporadas).join([
                innerJoin(
                  _db.temporadas,
                  _db.temporadas.id.equalsExp(
                    _db.clienteTemporadas.temporadaId,
                  ),
                ),
              ])
              ..where(_db.clienteTemporadas.clienteId.equals(clienteId))
              ..orderBy([OrderingTerm.desc(_db.temporadas.inicio)]))
            .get();
    return FichaCliente(
      cliente: cliente,
      endereco: endereco,
      temporadas: [
        for (final l in temporadas)
          ParticipacaoTemporada(
            l.readTable(_db.temporadas),
            l.readTable(_db.clienteTemporadas),
          ),
      ],
    );
  }

  void _validar(DadosCliente dados) {
    final problemas = dados.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
  }

  Future<void> _garantirDocumentoLivre(String? documento, String? id) async {
    final d = _documento(documento);
    if (d == null) return;
    final outro = await (_db.select(
      _db.clientes,
    )..where((c) => c.documento.equals(d))).getSingleOrNull();
    if (outro != null && outro.id != id) {
      throw ErroRegra(
        'Este CPF/CNPJ já pertence ao cliente '
        '${formatarCodigoCliente(outro.codigo)} – ${outro.nome}'
        '${outro.arquivadoEm != null ? ' (arquivado; reative o cadastro)' : ''}.',
      );
    }
  }

  Future<List<AvisoDuplicidade>> _duplicidades(
    DadosCliente dados,
    String? ignorarId,
  ) async {
    final doc = _documento(dados.documento);
    final telefones = dados.telefones.toSet();
    final nome = normalizarTexto(dados.nome);
    final avisos = <AvisoDuplicidade>[];
    final todos = await (_db.select(
      _db.clientes,
    )..where((c) => c.excluidoEm.isNull())).get();
    for (final c in todos) {
      if (c.id == ignorarId) continue;
      final arq = c.arquivadoEm != null ? ' (arquivado)' : '';
      if (doc != null && c.documento == doc) {
        avisos.add(AvisoDuplicidade(c, 'Mesmo CPF/CNPJ$arq'));
        continue;
      }
      final tels = [
        c.telefone1,
        c.telefone2,
        c.whatsapp,
      ].map(somenteDigitos).where((t) => t.isNotEmpty);
      if (tels.any(telefones.contains)) {
        avisos.add(AvisoDuplicidade(c, 'Mesmo telefone$arq'));
        continue;
      }
      if (nome.length >= 3 && semelhancaNomes(nome, c.nome) >= 0.85) {
        avisos.add(AvisoDuplicidade(c, 'Nome muito parecido$arq'));
      }
    }
    return avisos;
  }

  static Iterable<String> _termos(String texto) sync* {
    for (final t in normalizarTexto(texto).split(' ')) {
      final limpo = t.replaceAll(RegExp(r'[%_\\]'), '');
      if (limpo.isEmpty) continue;
      // "48 99999-0000" e "123.456.789-09": compara só os dígitos.
      final digitos = somenteDigitos(limpo);
      yield RegExp(r'^[\d().\-/]+$').hasMatch(limpo) ? digitos : limpo;
    }
  }

  static String _indice(int codigo, DadosCliente d) => [
    normalizarTexto(d.nome),
    formatarCodigoCliente(codigo).toLowerCase(),
    '$codigo',
    somenteDigitos(d.documento),
    ...d.telefones,
    normalizarTexto(d.cidade ?? ''),
    normalizarTexto(d.bairro ?? ''),
    normalizarTexto(d.email ?? ''),
  ].where((s) => s.isNotEmpty).join(' ');

  static String? _documento(String? d) => textoOuNulo(somenteDigitos(d));
  static String? _telefone(String? t) => textoOuNulo(somenteDigitos(t));
  static String? _cep(String? c) => textoOuNulo(somenteDigitos(c));

  static Map<String, Object?> _mapaAuditoria(FichaCliente f) {
    final c = f.cliente;
    final e = f.endereco;
    return {
      'nome': c.nome,
      'documento': c.documento,
      'tipo': c.tipo,
      'telefone1': c.telefone1,
      'telefone2': c.telefone2,
      'whatsapp': c.whatsapp,
      'email': c.email,
      'observacoes': c.observacoes,
      'dias_atendimento': c.diasAtendimento,
      'frequencia_visita': c.frequenciaVisita,
      'referencia_visita': c.referenciaVisita?.toIso8601String().substring(
        0,
        10,
      ),
      'frequencia_inverno': c.frequenciaInverno,
      'cep': e?.cep,
      'logradouro': e?.logradouro,
      'numero': e?.numero,
      'complemento': e?.complemento,
      'bairro': e?.bairro,
      'cidade': e?.cidade,
      'uf': e?.uf,
      'referencia': e?.referencia,
    };
  }
}

/// Datas configuradas da temporada (mês e dia de início e fim).
class _Periodo {
  _Periodo(this.mesInicio, this.diaInicio, this.mesFim, this.diaFim);

  factory _Periodo.ler(String inicio, String fim) {
    (int, int) md(String s, (int, int) padrao) {
      final p = s.split('-');
      final m = p.length == 2 ? int.tryParse(p[0]) : null;
      final d = p.length == 2 ? int.tryParse(p[1]) : null;
      if (m == null || d == null || m < 1 || m > 12 || d < 1 || d > 31) {
        return padrao;
      }
      return (m, d);
    }

    final (mi, di) = md(inicio, (11, 1));
    final (mf, df) = md(fim, (4, 30));
    return _Periodo(mi, di, mf, df);
  }

  final int mesInicio;
  final int diaInicio;
  final int mesFim;
  final int diaFim;

  /// A temporada passa da virada do ano (ex.: novembro a abril)?
  bool get viraAno => mesFim * 100 + diaFim < mesInicio * 100 + diaInicio;

  /// Primeiro e último dia da temporada que começa em [anoInicio].
  (DateTime, DateTime) datas(int anoInicio) => (
    DateTime(anoInicio, mesInicio, diaInicio),
    DateTime(viraAno ? anoInicio + 1 : anoInicio, mesFim, diaFim),
  );

  String nome(int anoInicio) =>
      viraAno ? '$anoInicio/${anoInicio + 1}' : '$anoInicio';
}
