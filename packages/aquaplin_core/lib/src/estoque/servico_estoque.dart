import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../piscinas/calculo_volume.dart';
import '../produtos/servico_produtos.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import '../sincronizacao/conflito.dart';

/// Motivo de uma movimentação de estoque.
enum MotivoMovimentacao {
  estoqueInicial('ESTOQUE_INICIAL', 'Estoque inicial', entrada: true),
  compra('COMPRA', 'Compra', entrada: true),
  reposicao('REPOSICAO', 'Reposição', entrada: true),
  ajustePositivo('AJUSTE_POSITIVO', 'Ajuste positivo', entrada: true),
  transferenciaEmpresa(
    'TRANSFERENCIA_EMPRESA',
    'Vindo do estoque da AquaPlin',
    entrada: true,
  ),
  aplicacao('APLICACAO', 'Aplicação', entrada: false),
  perda('PERDA', 'Perda', entrada: false),
  vencido('VENCIDO', 'Produto vencido', entrada: false),
  ajusteNegativo('AJUSTE_NEGATIVO', 'Ajuste negativo', entrada: false);

  const MotivoMovimentacao(this.codigo, this.nome, {required this.entrada});
  final String codigo;
  final String nome;
  final bool entrada;

  static MotivoMovimentacao doCodigo(String c) =>
      values.firstWhere((m) => m.codigo == c);

  /// Origem do lote criado por uma entrada com este motivo.
  String get origemLote => switch (this) {
    estoqueInicial => 'ESTOQUE_INICIAL',
    compra => 'COMPRA',
    reposicao => 'REPOSICAO',
    transferenciaEmpresa => 'TRANSFERENCIA',
    _ => 'AJUSTE',
  };
}

/// Situação do produto no estoque do cliente.
enum SituacaoEstoque {
  normal('Normal'),
  vencendo('Validade próxima'),
  repor('Repor em breve'),
  abaixoMinimo('Abaixo do mínimo'),
  semEstoque('Sem estoque'),
  pendencia('Pendência');

  const SituacaoEstoque(this.nome);
  final String nome;
}

/// Como o administrador resolve uma pendência (saída maior que o saldo).
enum ResolucaoPendencia {
  /// Havia produto que não foi lançado: cria uma entrada de ajuste com a
  /// diferença (o saldo continua zerado e a saída fica completa).
  entradaNaoLancada('ENTRADA_NAO_LANCADA', 'Entrada não lançada'),

  /// A quantidade da saída estava errada: estorna e lança a correta.
  quantidadeCorrigida('QUANTIDADE_CORRIGIDA', 'Quantidade corrigida'),

  /// Mantém como está (a diferença fica registrada, sem lote de origem).
  aceita('ACEITA', 'Mantida como está'),

  /// A saída foi estornada.
  estornada('ESTORNADA', 'Saída estornada');

  const ResolucaoPendencia(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static ResolucaoPendencia? doCodigo(String? c) =>
      values.where((r) => r.codigo == c).firstOrNull;
}

/// Um produto de uma compra.
class ItemCompraDados {
  const ItemCompraDados({
    required this.produtoId,
    required this.quantidade,
    this.unidade,
    this.valorUnitario,
    this.validade,
  });

  final String produtoId;
  final double quantidade;

  /// Só é usada quando o produto ainda não tem unidade (o administrador a
  /// define na primeira entrada no estoque).
  final String? unidade;
  final double? valorUnitario;
  final DateTime? validade;
}

class DadosCompra {
  const DadosCompra({
    required this.data,
    required this.itens,
    this.fornecedor,
    this.observacoes,
  });

  final DateTime data;
  final List<ItemCompraDados> itens;
  final String? fornecedor;
  final String? observacoes;

  List<String> problemas() => [
    if (itens.isEmpty) 'Inclua pelo menos um produto na compra.',
    for (final (i, item) in itens.indexed)
      if (!(item.quantidade > 0))
        'Informe a quantidade do produto ${i + 1} (maior que zero).',
    if (itens.map((i) => i.produtoId).toSet().length != itens.length)
      'O mesmo produto aparece duas vezes na compra; some as quantidades.',
  ];
}

/// Resultado de uma saída: quanto saiu dos lotes e quanto ficou pendente.
class ResultadoSaida {
  ResultadoSaida({
    required this.movimentacaoId,
    required this.alocado,
    required this.excedente,
    this.pendenciaId,
  });

  final String movimentacaoId;
  final double alocado;

  /// Parte da saída sem saldo (gera pendência). Zero quando havia saldo.
  final double excedente;
  final String? pendenciaId;

  bool get gerouPendencia => pendenciaId != null;
}

/// Lote com o que resta e a duração calculada pelo consumo real.
class LoteDetalhe {
  LoteDetalhe({
    required this.lote,
    required this.restante,
    required this.esgotadoEm,
    required this.estornado,
  });

  final LoteEstoqueRow lote;
  final double restante;

  /// Data da saída que zerou o lote (FIFO).
  final DateTime? esgotadoEm;
  final bool estornado;

  double get consumido => _r(lote.quantidadeInicial - restante);

  /// Duração em dias, só quando o lote já acabou.
  int? get duracaoDias => esgotadoEm == null
      ? null
      : math.max(0, _dias(lote.dataEntrada, esgotadoEm!));

  /// Ex.: "Este produto durou 2,5 meses." ou "Duração ainda não
  /// determinada".
  String get textoDuracao {
    final d = duracaoDias;
    if (estornado) return 'Entrada estornada';
    if (d == null) return 'Duração ainda não determinada';
    if (d < 30) return 'Este produto durou ${d == 1 ? '1 dia' : '$d dias'}.';
    final meses = d / diasPorMes;
    final texto = formatarNumero(meses, casas: 1).replaceAll(',0', '');
    return 'Este produto durou $texto ${texto == '1' ? 'mês' : 'meses'}.';
  }
}

/// Linha da tabela de estoque do cliente (item 9.1 do documento).
class LinhaEstoque {
  LinhaEstoque({
    required this.produto,
    required this.item,
    required this.estoqueInicial,
    required this.comprado,
    required this.outrasEntradas,
    required this.saidas,
    required this.consumidoMes,
    required this.atual,
    required this.ultimaCompra,
    required this.consumoMedioMensal,
    required this.proximaValidade,
    required this.pendenciasAbertas,
    required this.hoje,
  });

  final ProdutoComCategoria produto;
  final ItemEstoqueRow? item;
  final double estoqueInicial;
  final double comprado;

  /// Reposições, ajustes positivos e o que veio do estoque da AquaPlin.
  final double outrasEntradas;

  /// Todas as saídas confirmadas (aplicações, perdas, vencidos, ajustes).
  final double saidas;
  final double consumidoMes;
  final double atual;
  final DateTime? ultimaCompra;

  /// Média real de aplicação por mês; nula com menos de 4 semanas de dados.
  final double? consumoMedioMensal;

  /// Menor validade entre os lotes que ainda têm produto.
  final DateTime? proximaValidade;
  final int pendenciasAbertas;
  final DateTime hoje;

  String get unidade => produto.produto.unidadeMedida ?? '';
  double? get estoqueMinimo => item?.estoqueMinimo;
  String? get observacoes => item?.observacoes;

  /// Quantos meses o saldo atual deve durar, pela média real de consumo.
  double? get saldoEmMeses {
    final m = consumoMedioMensal;
    if (m == null || m <= 0) return null;
    return atual / m;
  }

  SituacaoEstoque get situacao {
    if (pendenciasAbertas > 0) return SituacaoEstoque.pendencia;
    if (atual <= 0) return SituacaoEstoque.semEstoque;
    final minimo = estoqueMinimo;
    if (minimo != null && atual <= minimo) return SituacaoEstoque.abaixoMinimo;
    final meses = saldoEmMeses;
    if (meses != null && meses < 1) return SituacaoEstoque.repor;
    final v = proximaValidade;
    if (v != null && _dias(hoje, v) <= 30) return SituacaoEstoque.vencendo;
    return SituacaoEstoque.normal;
  }
}

/// Compra com seus itens (para o histórico de compras).
class CompraDetalhe {
  CompraDetalhe({required this.compra, required this.itens});

  final CompraRow compra;
  final List<ItemCompraDetalhe> itens;

  /// Total da compra (nulo sem permissão para ver valores ou sem valores).
  double? get total {
    final v = compra.valorTotal;
    return v;
  }
}

class ItemCompraDetalhe {
  ItemCompraDetalhe({
    required this.item,
    required this.produto,
    required this.lote,
  });

  final CompraItemRow item;
  final ProdutoComCategoria produto;
  final LoteDetalhe? lote;
}

/// Movimentação com o nome do usuário que lançou.
class MovimentacaoDetalhe {
  MovimentacaoDetalhe({
    required this.movimentacao,
    required this.usuarioNome,
    required this.alocado,
  });

  final MovimentacaoEstoqueRow movimentacao;
  final String? usuarioNome;

  /// Para saídas: quanto saiu efetivamente dos lotes.
  final double alocado;

  MotivoMovimentacao get motivo =>
      MotivoMovimentacao.doCodigo(movimentacao.motivo);
  bool get entrada => movimentacao.tipo == 'ENTRADA';
  bool get estornada => movimentacao.situacao == 'ESTORNADA';
}

class PendenciaDetalhe {
  PendenciaDetalhe({
    required this.pendencia,
    required this.produto,
    required this.clienteNome,
    required this.movimentacao,
  });

  final PendenciaEstoqueRow pendencia;
  final ProdutoComCategoria produto;
  final String clienteNome;
  final MovimentacaoEstoqueRow movimentacao;

  bool get aberta => pendencia.situacao == 'ABERTA';
  ResolucaoPendencia? get resolucao =>
      ResolucaoPendencia.doCodigo(pendencia.resolucao);
}

/// Ordem de consumo dos lotes: FIFO (o que entrou primeiro sai primeiro).
/// Entre os lotes que têm validade, o que vence antes sai antes — eles
/// trocam de lugar entre si, sem passar na frente dos lotes sem validade.
List<LoteDetalhe> ordemFifo(List<LoteDetalhe> lotes) {
  int porEntrada(LoteDetalhe a, LoteDetalhe b) {
    final d = a.lote.dataEntrada.compareTo(b.lote.dataEntrada);
    return d != 0 ? d : a.lote.criadoEm.compareTo(b.lote.criadoEm);
  }

  final ordem = [...lotes]..sort(porEntrada);
  final posicoes = [
    for (final (i, l) in ordem.indexed)
      if (l.lote.validade != null) i,
  ];
  final comValidade = [for (final i in posicoes) ordem[i]]
    ..sort((a, b) {
      final v = a.lote.validade!.compareTo(b.lote.validade!);
      return v != 0 ? v : porEntrada(a, b);
    });
  for (final (k, i) in posicoes.indexed) {
    ordem[i] = comValidade[k];
  }
  return ordem;
}

/// Dias médios de um mês (365,25 / 12).
const diasPorMes = 30.4375;

double _r(double v) => (v * 1000).round() / 1000;
int _dias(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

/// Estoque de produtos de cada cliente, por movimentações.
///
/// Regras:
/// - `atual = inicial + entradas − saídas`, sempre recalculado a partir dos
///   lotes e das saídas (nada de saldo "solto");
/// - cada entrada cria um lote; uma nova compra não mexe nos lotes
///   anteriores (2 kg + 10 kg = 12 kg);
/// - cada saída consome os lotes pelo método FIFO (vence primeiro sai
///   primeiro, quando há validade; depois o mais antigo);
/// - uma saída maior que o saldo é gravada inteira, o saldo vai a zero (não
///   fica negativo) e a diferença vira pendência para o administrador;
/// - movimentações nunca são alteradas: correção = estorno + novo
///   lançamento;
/// - informar o mesmo ID de movimentação duas vezes não lança de novo
///   (preparado para a sincronização do celular).
class ServicoEstoque {
  ServicoEstoque(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);
  late final _produtos = ServicoProdutos(
    _db,
    relogio: _agora,
    dispositivoId: dispositivoId,
  );

  static const _tabelaMov = 'movimentacoes_estoque';
  static const _tabelaCompras = 'compras';
  static const _tabelaPendencias = 'pendencias_estoque';
  static const _tabelaItens = 'itens_estoque';

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  /// Tabela de estoque do cliente: um produto por linha, com indicadores.
  Future<List<LinhaEstoque>> estoqueDoCliente(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final hoje = _agora();
    final itens = await (_db.select(
      _db.itensEstoque,
    )..where((i) => i.clienteId.equals(clienteId))).get();
    final lotes = await _lotesDoCliente(clienteId);
    final saidas =
        await (_db.select(_db.movimentacoesEstoque)..where(
              (m) =>
                  m.clienteId.equals(clienteId) &
                  m.tipo.equals('SAIDA') &
                  m.situacao.equals('CONFIRMADA'),
            ))
            .get();
    final pendencias =
        await (_db.select(_db.pendenciasEstoque)..where(
              (p) =>
                  p.clienteId.equals(clienteId) & p.situacao.equals('ABERTA'),
            ))
            .get();
    final compras = await _ultimasCompras(clienteId);

    final produtoIds = {
      for (final i in itens) i.produtoId,
      for (final l in lotes) l.lote.produtoId,
      for (final s in saidas) s.produtoId,
    };
    final linhas = <LinhaEstoque>[];
    for (final pid in produtoIds) {
      final produto = await _produto(pid);
      final dosLotes = lotes.where(
        (l) => l.lote.produtoId == pid && !l.estornado,
      );
      double soma(Iterable<LoteDetalhe> ls) =>
          _r(ls.fold(0.0, (t, l) => t + l.lote.quantidadeInicial));
      final dasSaidas = saidas.where((s) => s.produtoId == pid).toList();
      final aplicacoes = dasSaidas.where(
        (s) => s.motivo == MotivoMovimentacao.aplicacao.codigo,
      );
      final inicioMes = DateTime(hoje.year, hoje.month);
      final consumidoMes = _r(
        aplicacoes
            .where((s) => !s.data.isBefore(inicioMes))
            .fold(0.0, (t, s) => t + s.quantidade),
      );
      final comSaldo = dosLotes.where((l) => l.restante > 0);
      final validades = [
        for (final l in comSaldo)
          if (l.lote.validade != null) l.lote.validade!,
      ]..sort();
      linhas.add(
        LinhaEstoque(
          produto: produto,
          item: itens.where((i) => i.produtoId == pid).firstOrNull,
          estoqueInicial: soma(
            dosLotes.where((l) => l.lote.origem == 'ESTOQUE_INICIAL'),
          ),
          comprado: soma(dosLotes.where((l) => l.lote.origem == 'COMPRA')),
          outrasEntradas: soma(
            dosLotes.where(
              (l) =>
                  l.lote.origem == 'REPOSICAO' ||
                  l.lote.origem == 'AJUSTE' ||
                  l.lote.origem == 'TRANSFERENCIA',
            ),
          ),
          saidas: _r(dasSaidas.fold(0.0, (t, s) => t + s.quantidade)),
          consumidoMes: consumidoMes,
          atual: _r(dosLotes.fold(0.0, (t, l) => t + l.restante)),
          ultimaCompra: compras[pid],
          consumoMedioMensal: _media(
            dosLotes.map((l) => l.lote.dataEntrada),
            aplicacoes,
            hoje,
          ),
          proximaValidade: validades.firstOrNull,
          pendenciasAbertas: pendencias.where((p) => p.produtoId == pid).length,
          hoje: hoje,
        ),
      );
    }
    linhas.sort(
      (a, b) => a.produto.produto.nome.toLowerCase().compareTo(
        b.produto.produto.nome.toLowerCase(),
      ),
    );
    return linhas;
  }

  /// Saldo atual de um produto no cliente.
  Future<double> saldo(
    String executorId,
    String clienteId,
    String produtoId,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    return _saldo(clienteId, produtoId);
  }

  /// Lotes do produto (mais recente primeiro), com o que resta e a duração.
  Future<List<LoteDetalhe>> lotes(
    String executorId,
    String clienteId,
    String produtoId,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final todos = await _lotesDoCliente(clienteId, produtoId: produtoId);
    return todos.reversed.toList();
  }

  /// Movimentações do produto no cliente (mais recente primeiro).
  Future<List<MovimentacaoDetalhe>> movimentacoes(
    String executorId,
    String clienteId, {
    String? produtoId,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final q = _db.select(_db.movimentacoesEstoque)
      ..where(
        (m) =>
            m.clienteId.equals(clienteId) &
            (produtoId == null
                ? const Constant(true)
                : m.produtoId.equals(produtoId)),
      )
      ..orderBy([
        (m) => OrderingTerm.desc(m.data),
        (m) => OrderingTerm.desc(m.criadoEm),
        (m) => OrderingTerm.desc(m.id),
      ]);
    final movs = await q.get();
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final alocacoes = await _alocacoesPorMovimentacao(movs.map((m) => m.id));
    return [
      for (final m in movs)
        MovimentacaoDetalhe(
          movimentacao: m,
          usuarioNome: usuarios[m.usuarioId],
          alocado: alocacoes[m.id] ?? 0,
        ),
    ];
  }

  /// Histórico de compras do cliente (mais recente primeiro). Os valores só
  /// aparecem para quem pode ver valores.
  Future<List<CompraDetalhe>> compras(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final verValores = await _permissoes.temPermissao(
      executorId,
      P.estoqueValores,
    );
    final cabecalhos =
        await (_db.select(_db.compras)
              ..where((c) => c.clienteId.equals(clienteId))
              ..orderBy([
                (c) => OrderingTerm.desc(c.data),
                (c) => OrderingTerm.desc(c.criadoEm),
              ]))
            .get();
    final lotes = {
      for (final l in await _lotesDoCliente(clienteId))
        if (l.lote.compraItemId != null) l.lote.compraItemId!: l,
    };
    final resultado = <CompraDetalhe>[];
    for (final c in cabecalhos) {
      final itens = await (_db.select(
        _db.compraItens,
      )..where((i) => i.compraId.equals(c.id))).get();
      resultado.add(
        CompraDetalhe(
          compra: verValores ? c : c.copyWith(valorTotal: const Value(null)),
          itens: [
            for (final i in itens)
              ItemCompraDetalhe(
                item: verValores
                    ? i
                    : i.copyWith(valorUnitario: const Value(null)),
                produto: await _produto(i.produtoId),
                lote: lotes[i.id],
              ),
          ],
        ),
      );
    }
    return resultado;
  }

  /// Pendências (saídas maiores que o saldo). Sem [clienteId], de todos os
  /// clientes.
  Future<List<PendenciaDetalhe>> pendencias(
    String executorId, {
    String? clienteId,
    bool somenteAbertas = true,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final q = _db.select(_db.pendenciasEstoque)
      ..where(
        (p) =>
            (clienteId == null
                ? const Constant(true)
                : p.clienteId.equals(clienteId)) &
            (somenteAbertas
                ? p.situacao.equals('ABERTA')
                : const Constant(true)),
      )
      ..orderBy([(p) => OrderingTerm.desc(p.criadoEm)]);
    final lista = <PendenciaDetalhe>[];
    for (final p in await q.get()) {
      final cliente = await (_db.select(
        _db.clientes,
      )..where((c) => c.id.equals(p.clienteId))).getSingle();
      final mov = await (_db.select(
        _db.movimentacoesEstoque,
      )..where((m) => m.id.equals(p.movimentacaoId))).getSingle();
      lista.add(
        PendenciaDetalhe(
          pendencia: p,
          produto: await _produto(p.produtoId),
          clienteNome: cliente.nome,
          movimentacao: mov,
        ),
      );
    }
    return lista;
  }

  /// Quantidade de pendências abertas (para o aviso da barra de status).
  Future<int> contarPendenciasAbertas(String executorId) async {
    if (!await _permissoes.temPermissao(executorId, P.estoqueVer)) return 0;
    final n = _db.pendenciasEstoque.id.count();
    final q = _db.selectOnly(_db.pendenciasEstoque)
      ..addColumns([n])
      ..where(_db.pendenciasEstoque.situacao.equals('ABERTA'));
    return (await q.getSingle()).read(n) ?? 0;
  }

  // -------------------------------------------------------------------------
  // Entradas
  // -------------------------------------------------------------------------

  /// Estoque que o cliente já tinha ao começar o controle.
  Future<String> registrarEstoqueInicial(
    String executorId,
    String clienteId,
    String produtoId,
    double quantidade, {
    DateTime? data,
    DateTime? validade,
    String? unidade,
    String? observacoes,
    String? id,
  }) => registrarEntrada(
    executorId,
    clienteId,
    produtoId,
    MotivoMovimentacao.estoqueInicial,
    quantidade,
    data: data,
    validade: validade,
    unidade: unidade,
    observacoes: observacoes,
    id: id,
  );

  /// Entrada avulsa: estoque inicial, reposição ou ajuste positivo. Cria um
  /// lote novo; os lotes anteriores não mudam.
  Future<String> registrarEntrada(
    String executorId,
    String clienteId,
    String produtoId,
    MotivoMovimentacao motivo,
    double quantidade, {
    DateTime? data,
    DateTime? validade,
    String? unidade,
    String? observacoes,
    String? id,
  }) async {
    if (!motivo.entrada || motivo == MotivoMovimentacao.compra) {
      throw ArgumentError('Use registrarCompra ou registrarSaida.');
    }
    await _permissoes.exigir(
      executorId,
      motivo == MotivoMovimentacao.ajustePositivo
          ? P.estoqueAjustar
          : P.estoqueComprar,
    );
    _quantidadeValida(quantidade);
    final movId = id ?? novoId();
    if (await _movimentacao(movId) != null) return movId; // já lançada
    await _db.transaction(() async {
      await _clienteAtivo(clienteId);
      await _garantirUnidade(executorId, produtoId, unidade);
      await _garantirItem(executorId, clienteId, produtoId);
      await _entrada(
        executorId,
        movId: movId,
        clienteId: clienteId,
        produtoId: produtoId,
        motivo: motivo,
        quantidade: quantidade,
        data: data ?? _agora(),
        validade: validade,
        observacoes: observacoes,
      );
    });
    return movId;
  }

  /// Registra uma compra: cada item vira um lote novo, somado ao que já
  /// havia (2 kg + 10 kg = 12 kg). Guarda o saldo antes e depois.
  Future<String> registrarCompra(
    String executorId,
    String clienteId,
    DadosCompra dados, {
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueComprar);
    final problemas = dados.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
    final compraId = id ?? novoId();
    final existente = await (_db.select(
      _db.compras,
    )..where((c) => c.id.equals(compraId))).getSingleOrNull();
    if (existente != null) return compraId;
    final verValores = await _permissoes.temPermissao(
      executorId,
      P.estoqueValores,
    );
    await _db.transaction(() async {
      await _clienteAtivo(clienteId);
      final agora = _agora();
      double? total;
      if (verValores) {
        for (final i in dados.itens) {
          if (i.valorUnitario != null) {
            total = (total ?? 0) + i.valorUnitario! * i.quantidade;
          }
        }
      }
      await _db
          .into(_db.compras)
          .insert(
            CompraRow(
              id: compraId,
              criadoEm: agora,
              criadoPor: executorId,
              atualizadoEm: agora,
              atualizadoPor: executorId,
              versao: 1,
              dispositivoOrigem: dispositivoId,
              clienteId: clienteId,
              data: dados.data,
              fornecedor: textoOuNulo(dados.fornecedor),
              valorTotal: total == null ? null : _r(total),
              observacoes: textoOuNulo(dados.observacoes),
            ),
          );
      for (final i in dados.itens) {
        final produto = await _garantirUnidade(
          executorId,
          i.produtoId,
          i.unidade,
        );
        await _garantirItem(executorId, clienteId, i.produtoId);
        final anterior = await _saldo(clienteId, i.produtoId);
        final itemId = novoId();
        await _db
            .into(_db.compraItens)
            .insert(
              CompraItemRow(
                id: itemId,
                criadoEm: agora,
                criadoPor: executorId,
                atualizadoEm: agora,
                atualizadoPor: executorId,
                versao: 1,
                dispositivoOrigem: dispositivoId,
                compraId: compraId,
                produtoId: i.produtoId,
                quantidade: _r(i.quantidade),
                unidade: produto.produto.unidadeMedida!,
                valorUnitario: verValores ? i.valorUnitario : null,
                validade: i.validade,
                saldoAnterior: anterior,
                saldoApos: _r(anterior + i.quantidade),
              ),
            );
        await _entrada(
          executorId,
          movId: novoId(),
          clienteId: clienteId,
          produtoId: i.produtoId,
          motivo: MotivoMovimentacao.compra,
          quantidade: i.quantidade,
          data: dados.data,
          validade: i.validade,
          compraItemId: itemId,
          origemTipo: 'COMPRA',
          origemId: compraId,
        );
      }
      await _auditoria.registrarOperacao(
        tabela: _tabelaCompras,
        registroId: compraId,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return compraId;
  }

  // -------------------------------------------------------------------------
  // Saídas
  // -------------------------------------------------------------------------

  /// Registra uma saída (aplicação, perda, vencido, ajuste negativo). Consome
  /// os lotes por FIFO. Se a quantidade passar do saldo, a saída é gravada
  /// inteira, o saldo vai a zero e a diferença vira pendência. Com [loteId]
  /// (ex.: produto vencido), a saída sai só daquele lote.
  Future<ResultadoSaida> registrarSaida(
    String executorId,
    String clienteId,
    String produtoId,
    MotivoMovimentacao motivo,
    double quantidade, {
    DateTime? data,
    String? loteId,
    String? origemTipo,
    String? origemId,
    String? observacoes,
    String? id,
  }) async {
    if (motivo.entrada) throw ArgumentError('Motivo de entrada.');
    await _permissoes.exigir(
      executorId,
      motivo == MotivoMovimentacao.aplicacao
          ? P.estoqueAplicar
          : P.estoqueAjustar,
    );
    _quantidadeValida(quantidade);
    final movId = id ?? novoId();
    final ja = await _movimentacao(movId);
    if (ja != null) return _resultadoExistente(ja);
    return _db.transaction(() async {
      await _clienteAtivo(clienteId);
      final p = await _produto(produtoId);
      if (p.produto.unidadeMedida == null) {
        throw ErroRegra(
          'Este produto ainda não tem unidade de medida. Registre primeiro '
          'uma entrada (compra ou estoque inicial).',
        );
      }
      await _garantirItem(executorId, clienteId, produtoId);
      return _saida(
        executorId,
        movId: movId,
        clienteId: clienteId,
        produtoId: produtoId,
        motivo: motivo,
        quantidade: quantidade,
        data: data ?? _agora(),
        loteId: loteId,
        origemTipo: origemTipo,
        origemId: origemId,
        observacoes: observacoes,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Correções (somente administrador)
  // -------------------------------------------------------------------------

  /// Estorna uma movimentação: ela continua no histórico marcada como
  /// estornada e deixa de contar no saldo. Uma entrada só pode ser
  /// estornada se o lote ainda não foi usado.
  Future<void> estornar(
    String executorId,
    String movimentacaoId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueAjustar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo do estorno.');
    await _db.transaction(() async {
      await _estornar(executorId, movimentacaoId, motivo);
      await _fecharPendencias(
        executorId,
        movimentacaoId,
        ResolucaoPendencia.estornada,
        motivo,
      );
    });
  }

  /// Corrige a quantidade de uma saída: estorna a original e lança a nova
  /// (ligada à original). Pode gerar nova pendência.
  ///
  /// Quem não tem [P.estoqueAjustar] (o técnico) só corrige as saídas que ele
  /// mesmo lançou. [id] é o da nova saída (vindo do celular, reenviar não
  /// duplica); [versaoBase] é a versão que o celular leu (se o escritório
  /// mudou a saída depois disso, a correção é recusada).
  Future<ResultadoSaida> corrigirSaida(
    String executorId,
    String movimentacaoId,
    double novaQuantidade, {
    String? observacao,
    String? id,
    int? versaoBase,
  }) async {
    _quantidadeValida(novaQuantidade);
    return _db.transaction(() async {
      if (id != null) {
        final ja = await _movimentacao(id);
        if (ja != null) {
          return ResultadoSaida(
            movimentacaoId: id,
            alocado: ja.quantidade,
            excedente: 0,
          );
        }
      }
      final m = await _movimentacao(movimentacaoId);
      if (m == null) throw ErroRegra('Movimentação não encontrada.');
      if (!await _permissoes.temPermissao(executorId, P.estoqueAjustar)) {
        await _permissoes.exigir(executorId, P.estoqueAplicar);
        if (m.criadoPor != executorId) throw AcessoNegado(P.estoqueAjustar);
      }
      conferirVersao(
        m.versao,
        versaoBase,
        excluido: m.excluidoEm != null || m.situacao == 'ESTORNADA',
      );
      return _corrigir(
        executorId,
        movimentacaoId,
        novaQuantidade,
        observacao,
        novoMovId: id,
      );
    });
  }

  /// Resolve uma pendência (saída maior que o saldo).
  Future<void> resolverPendencia(
    String executorId,
    String pendenciaId,
    ResolucaoPendencia resolucao, {
    double? novaQuantidade,
    String? observacao,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueAjustar);
    await _db.transaction(() async {
      final p = await (_db.select(
        _db.pendenciasEstoque,
      )..where((t) => t.id.equals(pendenciaId))).getSingleOrNull();
      if (p == null) throw ErroRegra('Pendência não encontrada.');
      if (p.situacao != 'ABERTA') {
        throw ErroRegra('Esta pendência já foi resolvida.');
      }
      final mov = (await _movimentacao(p.movimentacaoId))!;
      switch (resolucao) {
        case ResolucaoPendencia.entradaNaoLancada:
          final ajusteId = novoId();
          final loteId = await _entrada(
            executorId,
            movId: ajusteId,
            clienteId: p.clienteId,
            produtoId: p.produtoId,
            motivo: MotivoMovimentacao.ajustePositivo,
            quantidade: p.quantidadeExcedente,
            data: mov.data,
            origemTipo: 'PENDENCIA',
            origemId: p.id,
            observacoes:
                textoOuNulo(observacao) ??
                'Entrada não lançada (resolução de pendência)',
          );
          await _alocar(mov.id, loteId, p.quantidadeExcedente);
          await _concluirPendencia(executorId, p, resolucao, observacao);
        case ResolucaoPendencia.quantidadeCorrigida:
          final q = novaQuantidade;
          if (q == null) throw ErroRegra('Informe a quantidade correta.');
          _quantidadeValida(q);
          await _corrigir(executorId, mov.id, q, observacao);
        case ResolucaoPendencia.aceita:
          await _concluirPendencia(executorId, p, resolucao, observacao);
        case ResolucaoPendencia.estornada:
          final motivo = textoOuNulo(observacao) ?? 'Saída estornada';
          await _estornar(executorId, mov.id, motivo);
          await _concluirPendencia(executorId, p, resolucao, observacao);
      }
    });
  }

  /// Estoque mínimo e observações do produto no cliente.
  Future<void> definirItem(
    String executorId,
    String clienteId,
    String produtoId, {
    double? estoqueMinimo,
    String? observacoes,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueComprar);
    if (estoqueMinimo != null && estoqueMinimo < 0) {
      throw ErroRegra('O estoque mínimo não pode ser negativo.');
    }
    await _db.transaction(() async {
      final item = await _garantirItem(executorId, clienteId, produtoId);
      final obs = textoOuNulo(observacoes);
      await (_db.update(
        _db.itensEstoque,
      )..where((i) => i.id.equals(item.id))).write(
        ItensEstoqueCompanion(
          estoqueMinimo: Value(estoqueMinimo),
          observacoes: Value(obs),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(item.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabelaItens,
        registroId: item.id,
        antes: {
          'estoque_minimo': item.estoqueMinimo,
          'observacoes': item.observacoes,
        },
        depois: {'estoque_minimo': estoqueMinimo, 'observacoes': obs},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Internos
  // -------------------------------------------------------------------------

  void _quantidadeValida(double q) {
    if (!(q > 0) || q.isInfinite) {
      throw ErroRegra('Informe uma quantidade maior que zero.');
    }
  }

  Future<void> _clienteAtivo(String clienteId) async {
    final c = await (_db.select(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    if (c.arquivadoEm != null) {
      throw ErroRegra(
        'O cliente está arquivado. Reative o cliente para lançar no estoque.',
      );
    }
  }

  Future<ProdutoComCategoria> _produto(String id) async {
    final p = await (_db.select(
      _db.produtos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (p == null) throw ErroRegra('Produto não encontrado.');
    final c = await (_db.select(
      _db.categoriasProduto,
    )..where((t) => t.id.equals(p.categoriaId))).getSingle();
    return ProdutoComCategoria(p, c);
  }

  /// O produto precisa de unidade para entrar no estoque. Na primeira
  /// entrada, o administrador a define.
  Future<ProdutoComCategoria> _garantirUnidade(
    String executorId,
    String produtoId,
    String? unidade,
  ) async {
    final p = await _produto(produtoId);
    if (!p.ativo) {
      throw ErroRegra('O produto "${p.descricao}" está desativado.');
    }
    if (p.produto.unidadeMedida != null) return p;
    if (unidade == null) {
      throw ErroRegra(
        'O produto "${p.descricao}" ainda não tem unidade de medida. '
        'Informe a unidade (kg, L…).',
      );
    }
    if (!await _permissoes.temPermissao(executorId, P.produtosCadastrar)) {
      throw ErroRegra(
        'O produto "${p.descricao}" ainda não tem unidade de medida. Peça ao '
        'administrador para defini-la.',
      );
    }
    await _produtos.definirUnidade(executorId, produtoId, unidade);
    return _produto(produtoId);
  }

  Future<ItemEstoqueRow> _garantirItem(
    String executorId,
    String clienteId,
    String produtoId,
  ) async {
    final atual =
        await (_db.select(_db.itensEstoque)..where(
              (i) =>
                  i.clienteId.equals(clienteId) & i.produtoId.equals(produtoId),
            ))
            .getSingleOrNull();
    if (atual != null) return atual;
    final agora = _agora();
    final item = ItemEstoqueRow(
      id: novoId(),
      criadoEm: agora,
      criadoPor: executorId,
      atualizadoEm: agora,
      atualizadoPor: executorId,
      versao: 1,
      dispositivoOrigem: dispositivoId,
      clienteId: clienteId,
      produtoId: produtoId,
    );
    await _db.into(_db.itensEstoque).insert(item);
    return item;
  }

  Future<MovimentacaoEstoqueRow?> _movimentacao(String id) => (_db.select(
    _db.movimentacoesEstoque,
  )..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<void> _inserirMov(
    String executorId, {
    required String movId,
    required String clienteId,
    required String produtoId,
    required MotivoMovimentacao motivo,
    required double quantidade,
    required DateTime data,
    String? origemTipo,
    String? origemId,
    String? corrigeId,
    String? observacoes,
  }) async {
    final agora = _agora();
    await _db
        .into(_db.movimentacoesEstoque)
        .insert(
          MovimentacaoEstoqueRow(
            id: movId,
            criadoEm: agora,
            criadoPor: executorId,
            atualizadoEm: agora,
            atualizadoPor: executorId,
            versao: 1,
            dispositivoOrigem: dispositivoId,
            clienteId: clienteId,
            produtoId: produtoId,
            tipo: motivo.entrada ? 'ENTRADA' : 'SAIDA',
            motivo: motivo.codigo,
            quantidade: _r(quantidade),
            data: data,
            origemTipo: origemTipo,
            origemId: origemId,
            usuarioId: executorId,
            situacao: 'CONFIRMADA',
            corrigeId: corrigeId,
            observacoes: textoOuNulo(observacoes),
          ),
        );
    await _auditoria.registrarOperacao(
      tabela: _tabelaMov,
      registroId: movId,
      operacao: OperacaoAuditoria.criacao,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Grava a movimentação de entrada e o lote. Retorna o ID do lote.
  Future<String> _entrada(
    String executorId, {
    required String movId,
    required String clienteId,
    required String produtoId,
    required MotivoMovimentacao motivo,
    required double quantidade,
    required DateTime data,
    DateTime? validade,
    String? compraItemId,
    String? origemTipo,
    String? origemId,
    String? observacoes,
  }) async {
    await _inserirMov(
      executorId,
      movId: movId,
      clienteId: clienteId,
      produtoId: produtoId,
      motivo: motivo,
      quantidade: quantidade,
      data: data,
      origemTipo: origemTipo,
      origemId: origemId,
      observacoes: observacoes,
    );
    final agora = _agora();
    final loteId = novoId();
    await _db
        .into(_db.lotesEstoque)
        .insert(
          LoteEstoqueRow(
            id: loteId,
            criadoEm: agora,
            criadoPor: executorId,
            atualizadoEm: agora,
            atualizadoPor: executorId,
            versao: 1,
            dispositivoOrigem: dispositivoId,
            clienteId: clienteId,
            produtoId: produtoId,
            origem: motivo.origemLote,
            compraItemId: compraItemId,
            movimentacaoId: movId,
            quantidadeInicial: _r(quantidade),
            dataEntrada: data,
            validade: validade,
          ),
        );
    return loteId;
  }

  Future<ResultadoSaida> _saida(
    String executorId, {
    required String movId,
    required String clienteId,
    required String produtoId,
    required MotivoMovimentacao motivo,
    required double quantidade,
    required DateTime data,
    String? loteId,
    String? origemTipo,
    String? origemId,
    String? corrigeId,
    String? observacoes,
  }) async {
    await _inserirMov(
      executorId,
      movId: movId,
      clienteId: clienteId,
      produtoId: produtoId,
      motivo: motivo,
      quantidade: quantidade,
      data: data,
      origemTipo: origemTipo,
      origemId: origemId,
      corrigeId: corrigeId,
      observacoes: observacoes,
    );
    // FIFO: lotes com saldo que já tinham entrado na data da saída; os que
    // vencem antes saem primeiro, depois os mais antigos.
    var disponiveis = (await _lotesDoCliente(
      clienteId,
      produtoId: produtoId,
    )).where((l) => !l.estornado && l.restante > 0).toList();
    if (loteId != null) {
      disponiveis = disponiveis.where((l) => l.lote.id == loteId).toList();
      if (disponiveis.isEmpty) {
        throw ErroRegra('O lote escolhido não tem saldo.');
      }
    } else {
      disponiveis = disponiveis
          .where((l) => _dias(l.lote.dataEntrada, data) >= 0)
          .toList();
    }
    disponiveis = ordemFifo(disponiveis);
    var falta = _r(quantidade);
    for (final l in disponiveis) {
      if (falta <= 0) break;
      final usar = _r(math.min(falta, l.restante));
      await _alocar(movId, l.lote.id, usar);
      falta = _r(falta - usar);
    }
    String? pendenciaId;
    if (falta > 0) {
      pendenciaId = novoId();
      final agora = _agora();
      await _db
          .into(_db.pendenciasEstoque)
          .insert(
            PendenciaEstoqueRow(
              id: pendenciaId,
              criadoEm: agora,
              criadoPor: executorId,
              atualizadoEm: agora,
              atualizadoPor: executorId,
              versao: 1,
              dispositivoOrigem: dispositivoId,
              clienteId: clienteId,
              produtoId: produtoId,
              movimentacaoId: movId,
              quantidadeExcedente: falta,
              situacao: 'ABERTA',
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: _tabelaPendencias,
        registroId: pendenciaId,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    }
    return ResultadoSaida(
      movimentacaoId: movId,
      alocado: _r(quantidade - falta),
      excedente: falta,
      pendenciaId: pendenciaId,
    );
  }

  Future<void> _alocar(String movId, String loteId, double quantidade) async {
    final agora = _agora();
    await _db
        .into(_db.movimentacaoLotes)
        .insert(
          MovimentacaoLoteRow(
            id: novoId(),
            criadoEm: agora,
            atualizadoEm: agora,
            versao: 1,
            dispositivoOrigem: dispositivoId,
            movimentacaoId: movId,
            loteId: loteId,
            quantidade: _r(quantidade),
          ),
        );
  }

  Future<ResultadoSaida> _resultadoExistente(MovimentacaoEstoqueRow m) async {
    final alocado = (await _alocacoesPorMovimentacao([m.id]))[m.id] ?? 0;
    final p = await (_db.select(
      _db.pendenciasEstoque,
    )..where((t) => t.movimentacaoId.equals(m.id))).getSingleOrNull();
    return ResultadoSaida(
      movimentacaoId: m.id,
      alocado: alocado,
      excedente: p?.quantidadeExcedente ?? 0,
      pendenciaId: p?.id,
    );
  }

  Future<void> _estornar(
    String executorId,
    String movimentacaoId,
    String motivo,
  ) async {
    final m = await _movimentacao(movimentacaoId);
    if (m == null) throw ErroRegra('Movimentação não encontrada.');
    if (m.situacao == 'ESTORNADA') {
      throw ErroRegra('Esta movimentação já foi estornada.');
    }
    if (m.tipo == 'ENTRADA') {
      final lote = await (_db.select(
        _db.lotesEstoque,
      )..where((l) => l.movimentacaoId.equals(m.id))).getSingleOrNull();
      if (lote != null) {
        final usado = (await _lotesDoCliente(
          m.clienteId,
          produtoId: m.produtoId,
        )).where((l) => l.lote.id == lote.id).single;
        if (usado.consumido > 0) {
          throw ErroRegra(
            'Esta entrada já foi usada por saídas. Estorne ou corrija as '
            'saídas primeiro, ou lance um ajuste negativo.',
          );
        }
      }
    }
    await (_db.update(
      _db.movimentacoesEstoque,
    )..where((t) => t.id.equals(m.id))).write(
      MovimentacoesEstoqueCompanion(
        situacao: const Value('ESTORNADA'),
        motivoEstorno: Value(motivo.trim()),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(m.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabelaMov,
      registroId: m.id,
      antes: {'situacao': m.situacao},
      depois: {'situacao': 'ESTORNADA', 'motivo_estorno': motivo.trim()},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<ResultadoSaida> _corrigir(
    String executorId,
    String movimentacaoId,
    double novaQuantidade,
    String? observacao, {
    String? novoMovId,
  }) async {
    final m = await _movimentacao(movimentacaoId);
    if (m == null) throw ErroRegra('Movimentação não encontrada.');
    if (m.tipo != 'SAIDA') {
      throw ErroRegra('Só saídas podem ser corrigidas assim.');
    }
    final motivo =
        'Quantidade corrigida: ${formatarNumero(m.quantidade, casas: 3)} → '
        '${formatarNumero(novaQuantidade, casas: 3)}';
    await _estornar(executorId, m.id, motivo);
    await _fecharPendencias(
      executorId,
      m.id,
      ResolucaoPendencia.quantidadeCorrigida,
      observacao,
    );
    return _saida(
      executorId,
      movId: novoMovId ?? novoId(),
      clienteId: m.clienteId,
      produtoId: m.produtoId,
      motivo: MotivoMovimentacao.doCodigo(m.motivo),
      quantidade: novaQuantidade,
      data: m.data,
      origemTipo: m.origemTipo,
      origemId: m.origemId,
      corrigeId: m.id,
      observacoes: textoOuNulo(observacao) ?? m.observacoes,
    );
  }

  Future<void> _fecharPendencias(
    String executorId,
    String movimentacaoId,
    ResolucaoPendencia resolucao,
    String? observacao,
  ) async {
    final abertas =
        await (_db.select(_db.pendenciasEstoque)..where(
              (p) =>
                  p.movimentacaoId.equals(movimentacaoId) &
                  p.situacao.equals('ABERTA'),
            ))
            .get();
    for (final p in abertas) {
      await _concluirPendencia(executorId, p, resolucao, observacao);
    }
  }

  Future<void> _concluirPendencia(
    String executorId,
    PendenciaEstoqueRow p,
    ResolucaoPendencia resolucao,
    String? observacao,
  ) async {
    final agora = _agora();
    await (_db.update(
      _db.pendenciasEstoque,
    )..where((t) => t.id.equals(p.id))).write(
      PendenciasEstoqueCompanion(
        situacao: const Value('RESOLVIDA'),
        resolucao: Value(resolucao.codigo),
        observacaoResolucao: Value(textoOuNulo(observacao)),
        resolvidaPor: Value(executorId),
        resolvidaEm: Value(agora),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
        versao: Value(p.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabelaPendencias,
      registroId: p.id,
      antes: {'situacao': p.situacao},
      depois: {'situacao': 'RESOLVIDA', 'resolucao': resolucao.codigo},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Soma das alocações de cada movimentação.
  Future<Map<String, double>> _alocacoesPorMovimentacao(
    Iterable<String> ids,
  ) async {
    final lista = ids.toList();
    if (lista.isEmpty) return {};
    final linhas = await (_db.select(
      _db.movimentacaoLotes,
    )..where((a) => a.movimentacaoId.isIn(lista))).get();
    final r = <String, double>{};
    for (final a in linhas) {
      r[a.movimentacaoId] = _r((r[a.movimentacaoId] ?? 0) + a.quantidade);
    }
    return r;
  }

  /// Lotes do cliente (mais antigo primeiro) com o que resta, calculado
  /// pelas alocações de saídas confirmadas.
  Future<List<LoteDetalhe>> _lotesDoCliente(
    String clienteId, {
    String? produtoId,
  }) async {
    final lotes =
        await (_db.select(_db.lotesEstoque)
              ..where(
                (l) =>
                    l.clienteId.equals(clienteId) &
                    (produtoId == null
                        ? const Constant(true)
                        : l.produtoId.equals(produtoId)),
              )
              ..orderBy([
                (l) => OrderingTerm.asc(l.dataEntrada),
                (l) => OrderingTerm.asc(l.criadoEm),
              ]))
            .get();
    if (lotes.isEmpty) return const [];
    final movs = {
      for (final m
          in await (_db.select(_db.movimentacoesEstoque)..where(
                (m) =>
                    m.clienteId.equals(clienteId) &
                    (produtoId == null
                        ? const Constant(true)
                        : m.produtoId.equals(produtoId)),
              ))
              .get())
        m.id: m,
    };
    final alocacoes = await (_db.select(
      _db.movimentacaoLotes,
    )..where((a) => a.loteId.isIn(lotes.map((l) => l.id)))).get();
    return [
      for (final l in lotes)
        () {
          var usado = 0.0;
          DateTime? ultima;
          for (final a in alocacoes.where((a) => a.loteId == l.id)) {
            final m = movs[a.movimentacaoId];
            if (m == null || m.situacao != 'CONFIRMADA') continue;
            usado += a.quantidade;
            if (ultima == null || m.data.isAfter(ultima)) ultima = m.data;
          }
          final restante = math.max(0.0, _r(l.quantidadeInicial - usado));
          return LoteDetalhe(
            lote: l,
            restante: restante,
            esgotadoEm: restante <= 0 ? ultima : null,
            estornado: movs[l.movimentacaoId]?.situacao == 'ESTORNADA',
          );
        }(),
    ];
  }

  Future<double> _saldo(String clienteId, String produtoId) async {
    final lotes = await _lotesDoCliente(clienteId, produtoId: produtoId);
    return _r(
      lotes.where((l) => !l.estornado).fold(0.0, (t, l) => t + l.restante),
    );
  }

  /// Data da última compra de cada produto do cliente.
  Future<Map<String, DateTime>> _ultimasCompras(String clienteId) async {
    final r = <String, DateTime>{};
    final lotes = await _lotesDoCliente(clienteId);
    for (final l in lotes) {
      if (l.lote.origem != 'COMPRA' || l.estornado) continue;
      final atual = r[l.lote.produtoId];
      if (atual == null || l.lote.dataEntrada.isAfter(atual)) {
        r[l.lote.produtoId] = l.lote.dataEntrada;
      }
    }
    return r;
  }

  /// Média mensal real de aplicação, nos últimos 12 meses (ou desde a
  /// primeira entrada). Nula com menos de 4 semanas de histórico.
  double? _media(
    Iterable<DateTime> entradas,
    Iterable<MovimentacaoEstoqueRow> aplicacoes,
    DateTime hoje,
  ) {
    final datas = [...entradas, ...aplicacoes.map((a) => a.data)]..sort();
    if (datas.isEmpty) return null;
    final dias = _dias(datas.first, hoje);
    if (dias < 28) return null;
    final janela = math.min(dias.toDouble(), 12 * diasPorMes);
    final inicio = hoje.subtract(Duration(days: janela.round()));
    final total = aplicacoes
        .where((a) => !a.data.isBefore(inicio))
        .fold(0.0, (t, a) => t + a.quantidade);
    return _r(total / (janela / diasPorMes));
  }
}
