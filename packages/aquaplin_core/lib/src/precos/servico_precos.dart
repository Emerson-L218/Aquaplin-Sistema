import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart';
import '../financeiro/catalogo_financeiro.dart';
import '../orcamentos/servico_orcamentos.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'modelo_precos.dart';

/// Ideia (b): o último abastecimento com litros informados.
class Abastecimento {
  const Abastecimento({
    required this.data,
    required this.valor,
    required this.litros,
    required this.descricao,
  });
  final DateTime data;
  final double valor;
  final double litros;
  final String descricao;
  double get precoLitro => valor / litros;
}

/// Ideia (c): ocupação real da agenda nos últimos 30 dias.
class OcupacaoReal {
  const OcupacaoReal({
    required this.visitas,
    required this.horas,
    required this.horasDisponiveis,
  });
  final int visitas;
  final double horas;
  final double horasDisponiveis;
  double get ocupacao => horasDisponiveis > 0 ? horas / horasDisponiveis : 0;
}

/// Preço de embalagem sugerido pela última compra do produto.
class PrecoDaCompra {
  const PrecoDaCompra({
    required this.data,
    required this.precoUnidade,
    required this.unidade,
    required this.precoEmbalagem,
  });
  final DateTime data;

  /// Preço pago por unidade do produto (kg, L, g, mL ou un).
  final double precoUnidade;
  final String unidade;
  final double precoEmbalagem;
}

/// Média real das despesas do Financeiro nos últimos 12 meses.
class MediaFinanceiro {
  const MediaFinanceiro(this.media, this.nomes);
  final double media;

  /// Nomes das categorias somadas (para mostrar ao lado).
  final String nomes;
}

/// Categoria (ou subcategoria) de despesa para ligar a um custo fixo.
class CategoriaDespesa {
  const CategoriaDespesa(this.id, this.nome);
  final String id;
  final String nome;
}

/// Dados do cliente para a composição da visita.
class DadosClientePreco {
  const DadosClientePreco({
    this.volumeM3,
    required this.visitasPorMes,
    this.mensalidade,
    this.piscina,
  });
  final double? volumeM3;
  final double visitasPorMes;
  final double? mensalidade;
  final String? piscina;
}

/// Composições de preço: guarda a planilha CPU no banco do PC (uma
/// configuração) e busca os dados reais do app para ajudar a preencher.
/// Não vai para o celular.
class ServicoPrecos {
  ServicoPrecos(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const chave = 'precos.modelo';

  /// O modelo salvo, ou o da planilha (valores de exemplo) na 1ª vez.
  Future<ModeloPrecos> carregar(String executorId) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final texto = await _db.lerConfiguracao(chave);
    if (texto == null) return ModeloPrecos.planilha();
    try {
      return ModeloPrecos.deTexto(texto);
    } on Object {
      return ModeloPrecos.planilha();
    }
  }

  Future<void> salvar(String executorId, ModeloPrecos m) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    validarModelo(m);
    final antes = await _db.lerConfiguracao(chave);
    final agora = _agora();
    await _db.transaction(() async {
      await _db
          .into(_db.configuracoes)
          .insertOnConflictUpdate(
            ConfiguracoesCompanion.insert(
              chave: chave,
              valor: m.paraTexto(),
              atualizadoEm: agora,
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'configuracoes',
        registroId: chave,
        operacao: antes == null
            ? OperacaoAuditoria.criacao
            : OperacaoAuditoria.alteracao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Confere o que não pode (divisão por zero, nomes vazios…).
  static void validarModelo(ModeloPrecos m) {
    final p = m.parametros;
    if (p.diasPorMes <= 0 || p.diasPorMes > 31) {
      throw ErroRegra('Dias trabalhados por mês: de 1 a 31.');
    }
    if (p.horasPorDia <= 0 || p.horasPorDia > 24) {
      throw ErroRegra('Horas por dia: de 1 a 24.');
    }
    if (p.ocupacao <= 0 || p.ocupacao > 1) {
      throw ErroRegra('Ocupação da agenda: de 1% a 100%.');
    }
    if (p.taxaCartao + p.inadimplencia >= 0.9) {
      throw ErroRegra('Taxa de cartão + inadimplência muito alta.');
    }
    if (p.consumoKmPorLitro <= 0) {
      throw ErroRegra('Informe o consumo do veículo (km por litro).');
    }
    for (final i in [
      ...m.custosFixos,
      ...m.equipamentos,
      ...m.veiculo,
      ...m.produtos,
      ...m.materiais,
    ]) {
      if (i.nome.trim().isEmpty) throw ErroRegra('Há um item sem nome.');
      if (i.valor < 0) throw ErroRegra('"${i.nome}": valor negativo.');
    }
    final nomes = <String>{};
    for (final c in m.composicoes) {
      if (c.nome.trim().isEmpty) throw ErroRegra('Há composição sem nome.');
      if (!nomes.add(c.nome.trim().toLowerCase())) {
        throw ErroRegra('Já existe uma composição "${c.nome.trim()}".');
      }
      if (c.horasServico < 0 || c.horasDeslocamento < 0 || c.km < 0) {
        throw ErroRegra('"${c.nome}": horas e km não podem ser negativos.');
      }
      if (c.ehVisita && c.visitasPorMes <= 0) {
        throw ErroRegra('"${c.nome}": informe as visitas por mês.');
      }
      if ((c.taxas ?? 0) >= 0.9) {
        throw ErroRegra('"${c.nome}": taxas muito altas.');
      }
    }
  }

  // -------------------------------------------------------------------
  // Dados reais do app
  // -------------------------------------------------------------------

  /// Categorias de despesa (com as subcategorias) para ligar aos custos.
  Future<List<CategoriaDespesa>> categoriasDespesa(String executorId) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final todas =
        await (_db.select(_db.categoriasFinanceiras)..where(
              (c) =>
                  c.tipo.equals(TipoLancamento.despesa.codigo) &
                  c.excluidoEm.isNull(),
            ))
            .get();
    final porId = {for (final c in todas) c.id: c};
    final saida = [
      for (final c in todas)
        CategoriaDespesa(
          c.id,
          c.paiId == null
              ? c.nome
              : '${porId[c.paiId]?.nome ?? ''} › ${c.nome}',
        ),
    ]..sort((a, b) => a.nome.compareTo(b.nome));
    return saida;
  }

  /// Média mensal das despesas (12 meses fechados) de cada custo fixo
  /// ligado a categorias do Financeiro.
  Future<Map<String, MediaFinanceiro>> mediasFinanceiro(
    String executorId,
    ModeloPrecos m,
  ) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final hoje = _agora();
    final fim = DateTime(hoje.year, hoje.month);
    final inicio = DateTime(fim.year, fim.month - 12);
    final nomes = {
      for (final c in await categoriasDespesa(executorId)) c.id: c.nome,
    };
    final saida = <String, MediaFinanceiro>{};
    for (final i in m.custosFixos) {
      if (i.categoriasFinanceiras.isEmpty) continue;
      final ids = i.categoriasFinanceiras;
      final linhas =
          await (_db.select(_db.lancamentos)..where(
                (l) =>
                    l.tipo.equals(TipoLancamento.despesa.codigo) &
                    l.excluidoEm.isNull() &
                    l.canceladoEm.isNull() &
                    l.competencia.isBiggerOrEqualValue(inicio) &
                    l.competencia.isSmallerThanValue(fim) &
                    (l.categoriaId.isIn(ids) | l.subcategoriaId.isIn(ids)),
              ))
              .get();
      final total = linhas.fold<int>(0, (s, l) => s + l.valorTotal);
      saida[i.id] = MediaFinanceiro(
        total / 100 / 12,
        [for (final id in ids) nomes[id] ?? '?'].join(', '),
      );
    }
    return saida;
  }

  /// Ideia (b): o último abastecimento (despesa de Combustível) que tem
  /// os litros escritos na descrição ou na observação.
  Future<Abastecimento?> ultimoAbastecimento(String executorId) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final sub = idCategoriaPadrao(
      TipoLancamento.despesa,
      'Deslocamento',
      'Combustível',
    );
    final linhas =
        await (_db.select(_db.lancamentos)
              ..where(
                (l) =>
                    l.excluidoEm.isNull() &
                    l.canceladoEm.isNull() &
                    l.subcategoriaId.equals(sub),
              )
              ..orderBy([(l) => OrderingTerm.desc(l.dataOperacao)])
              ..limit(30))
            .get();
    for (final l in linhas) {
      final litros = litrosNoTexto('${l.descricao} ${l.observacoes ?? ''}');
      if (litros == null || l.valorTotal <= 0) continue;
      return Abastecimento(
        data: l.dataOperacao,
        valor: l.valorTotal / 100,
        litros: litros,
        descricao: l.descricao,
      );
    }
    return null;
  }

  /// Ideia (c): horas de visita dos últimos 30 dias (check-in/check-out,
  /// ou a duração prevista, ou o tempo da composição) mais o
  /// deslocamento, divididas pelas horas de trabalho do mês.
  Future<OcupacaoReal?> ocupacaoReal(String executorId, ModeloPrecos m) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final hoje = _agora();
    final fim = DateTime(hoje.year, hoje.month, hoje.day + 1);
    final inicio = fim.subtract(const Duration(days: 30));
    final servicos =
        await (_db.select(_db.servicos)..where(
              (s) =>
                  s.excluidoEm.isNull() &
                  s.situacao.isNotValue('CANCELADO') &
                  s.data.isBiggerOrEqualValue(inicio) &
                  s.data.isSmallerThanValue(fim),
            ))
            .get();
    if (servicos.isEmpty) return null;
    final visita = m.visitaPadrao;
    final padrao = visita?.horasServico ?? 1;
    final desloc = visita?.horasDeslocamento ?? 0;
    var horas = 0.0;
    for (final s in servicos) {
      double h = padrao;
      final ini = s.checkinEm;
      final fimS = s.checkoutEm;
      if (ini != null && fimS != null && fimS.isAfter(ini)) {
        final real = fimS.difference(ini).inMinutes / 60;
        if (real <= 12) h = real;
      } else if ((s.duracaoMin ?? 0) > 0) {
        h = s.duracaoMin! / 60;
      }
      horas += h + desloc;
    }
    final p = m.parametros;
    return OcupacaoReal(
      visitas: servicos.length,
      horas: horas,
      horasDisponiveis: p.diasPorMes * p.horasPorDia,
    );
  }

  /// "Atualizar custos": preço da embalagem pela última compra de cada
  /// produto ligado à Base de produtos (compras da empresa ou dos
  /// clientes, a mais recente com valor).
  Future<Map<String, PrecoDaCompra>> precosDasCompras(
    String executorId,
    ModeloPrecos m,
  ) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final saida = <String, PrecoDaCompra>{};
    for (final i in m.produtos) {
      final pid = i.produtoId;
      if (pid == null) continue;
      final produto = await (_db.select(
        _db.produtos,
      )..where((p) => p.id.equals(pid))).getSingleOrNull();
      if (produto == null) continue;
      DateTime? data;
      double? preco;
      final empresa = await _db
          .customSelect(
            'SELECT c.data AS data, i.valor_unitario AS v '
            'FROM compra_empresa_itens i '
            'JOIN compras_empresa c ON c.id = i.compra_id '
            'WHERE i.produto_id = ? AND i.excluido_em IS NULL '
            'AND c.excluido_em IS NULL AND i.valor_unitario > 0 '
            'ORDER BY c.data DESC LIMIT 1',
            variables: [Variable.withString(pid)],
            readsFrom: {_db.compraEmpresaItens, _db.comprasEmpresa},
          )
          .getSingleOrNull();
      if (empresa != null) {
        data = empresa.read<DateTime>('data');
        preco = empresa.read<int>('v') / 100;
      }
      final cliente = await _db
          .customSelect(
            'SELECT c.data AS data, i.valor_unitario AS v '
            'FROM compra_itens i JOIN compras c ON c.id = i.compra_id '
            'WHERE i.produto_id = ? AND i.excluido_em IS NULL '
            'AND c.excluido_em IS NULL AND i.valor_unitario > 0 '
            'ORDER BY c.data DESC LIMIT 1',
            variables: [Variable.withString(pid)],
            readsFrom: {_db.compraItens, _db.compras},
          )
          .getSingleOrNull();
      if (cliente != null) {
        final d = cliente.read<DateTime>('data');
        if (data == null || d.isAfter(data)) {
          data = d;
          preco = cliente.read<double>('v');
        }
      }
      if (data == null || preco == null) continue;
      final unidade = produto.unidadeMedida ?? 'un';
      final fator = switch (unidade) {
        'g' || 'mL' || 'ml' => 1000.0,
        'kg' || 'L' || 'l' => 1.0,
        _ => 0.0,
      };
      saida[i.id] = PrecoDaCompra(
        data: data,
        precoUnidade: preco,
        unidade: unidade,
        precoEmbalagem: fator == 0 ? preco : preco * fator * i.conteudo,
      );
    }
    return saida;
  }

  /// Aplica os preços das compras (sem salvar): o resultado passa pela
  /// prévia (ideia d) antes de gravar.
  static ModeloPrecos aplicarPrecosDasCompras(
    ModeloPrecos m,
    Map<String, PrecoDaCompra> precos,
  ) => m.copiar(
    produtos: [
      for (final i in m.produtos)
        precos[i.id] == null
            ? i
            : i.copiar(
                valor:
                    (precos[i.id]!.precoEmbalagem * 100).roundToDouble() / 100,
              ),
    ],
  );

  /// Volume da piscina, visitas por mês (frequência da Agenda) e a
  /// mensalidade atual do cliente.
  Future<DadosClientePreco> dadosDoCliente(
    String executorId,
    String clienteId, {
    String? piscinaId,
  }) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final cliente = await (_db.select(
      _db.clientes,
    )..where((c) => c.id.equals(clienteId))).getSingle();
    final piscinas =
        await (_db.select(_db.piscinas)
              ..where(
                (p) =>
                    p.clienteId.equals(clienteId) &
                    p.excluidoEm.isNull() &
                    p.arquivadoEm.isNull(),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.criadoEm)]))
            .get();
    final piscina =
        piscinas.where((p) => p.id == piscinaId).firstOrNull ??
        piscinas.firstOrNull;
    double? mensalidade;
    try {
      final s = await ServicoClientes(
        _db,
        relogio: _agora,
      ).mensalidade(executorId, clienteId);
      mensalidade = s.atual?.valor;
    } on AcessoNegado {
      mensalidade = null;
    }
    return DadosClientePreco(
      volumeM3: piscina?.volumeM3,
      piscina: piscina?.identificacao,
      visitasPorMes: visitasPorMesDoCliente(
        cliente.frequenciaVisita,
        cliente.diasAtendimento,
      ),
      mensalidade: mensalidade,
    );
  }

  /// Ideia (e): a mensalidade que sai das visitas de manutenção do
  /// orçamento (itens que vieram de uma composição de visita), ou `null`.
  static double? mensalidadeDoOrcamento(OrcamentoDetalhe d, ModeloPrecos m) {
    var total = 0;
    var achou = false;
    for (final i in d.itens) {
      final c = i.composicaoId == null ? null : m.composicao(i.composicaoId!);
      if (c == null || !c.ehVisita) continue;
      achou = true;
      total += (i.quantidade * i.valorUnitario).round();
    }
    return achou && total > 0 ? total / 100 : null;
  }
}
