part of 'servico_financeiro.dart';

/// Motivo de uma movimentação do estoque da empresa (depósito da AquaPlin).
enum MotivoEmpresa {
  compra('COMPRA', 'Compra de fornecedor', entrada: true),
  ajustePositivo('AJUSTE_POSITIVO', 'Ajuste positivo', entrada: true),
  transferenciaCliente(
    'TRANSFERENCIA_CLIENTE',
    'Entregue ao cliente',
    entrada: false,
  ),
  aplicacaoOs('APLICACAO_OS', 'Aplicado na OS', entrada: false),
  ajusteNegativo('AJUSTE_NEGATIVO', 'Ajuste negativo', entrada: false),
  perda('PERDA', 'Perda', entrada: false),
  estornoCompra('ESTORNO_COMPRA', 'Compra cancelada', entrada: false);

  const MotivoEmpresa(this.codigo, this.nome, {required this.entrada});
  final String codigo;
  final String nome;
  final bool entrada;

  static MotivoEmpresa doCodigo(String c) =>
      values.firstWhere((m) => m.codigo == c, orElse: () => ajusteNegativo);
}

/// Um produto de uma compra de fornecedor.
class ItemCompraEmpresa {
  const ItemCompraEmpresa({
    required this.produtoId,
    required this.quantidade,
    required this.valorUnitario,
    this.unidade,
    this.validade,
    this.descricaoNota,
  });

  final String produtoId;

  /// Na unidade do produto (kg, L…).
  final double quantidade;

  /// Custo por unidade do produto (centavos).
  final int valorUnitario;

  /// Só quando o produto ainda não tem unidade (o administrador define).
  final String? unidade;
  final DateTime? validade;

  /// Como o item estava escrito na nota (o sistema aprende a ligação).
  final String? descricaoNota;
}

/// Compra de fornecedor para o estoque da empresa. Gera **uma** despesa
/// no Financeiro e a entrada dos produtos no depósito.
class DadosCompraEmpresa {
  const DadosCompraEmpresa({
    required this.data,
    required this.itens,
    this.fornecedorId,
    this.numeroNota,
    this.chaveNfe,
    this.valorTotal,
    this.descricao,
    this.categoriaId,
    this.subcategoriaId,
    this.classificacao,
    this.servicoId,
    this.aplicarNaOs = false,
    this.formaPagamentoId,
    this.contaId,
    this.cartaoId,
    this.parcelas = 1,
    this.primeiroVencimento,
    this.vencimentos,
    this.pagoEm,
    this.observacoes,
  });

  final DateTime data;
  final List<ItemCompraEmpresa> itens;
  final String? fornecedorId;
  final String? numeroNota;

  /// Chave de 44 dígitos da NF-e (impede lançar a mesma nota duas vezes).
  final String? chaveNfe;

  /// Total da nota (centavos), quando diferente da soma dos itens (frete,
  /// impostos, desconto). Padrão: a soma dos itens.
  final int? valorTotal;
  final String? descricao;

  /// Padrão: "Produtos químicos" (custo direto).
  final String? categoriaId;
  final String? subcategoriaId;
  final ClassificacaoDespesa? classificacao;

  /// Compra feita para uma Ordem de Serviço: a despesa fica ligada a ela.
  final String? servicoId;

  /// Os produtos foram aplicados na hora, na OS: entram e saem do depósito
  /// juntos (nada fica no estoque, nem no do cliente).
  final bool aplicarNaOs;
  final String? formaPagamentoId;
  final String? contaId;
  final String? cartaoId;
  final int parcelas;
  final DateTime? primeiroVencimento;
  final List<DateTime>? vencimentos;

  /// Já paga (à vista) nesta data.
  final DateTime? pagoEm;
  final String? observacoes;

  int get somaItens =>
      itens.fold(0, (s, i) => s + (i.quantidade * i.valorUnitario).round());
}

/// Uma linha da tabela do estoque da empresa.
class LinhaEstoqueEmpresa {
  LinhaEstoqueEmpresa({
    required this.produto,
    required this.saldo,
    required this.custoMedio,
    this.ultimaCompra,
    this.proximaValidade,
  });

  final ProdutoComCategoria produto;
  final double saldo;

  /// Custo médio por unidade (centavos).
  final int custoMedio;
  final DateTime? ultimaCompra;
  final DateTime? proximaValidade;

  String get unidade => produto.produto.unidadeMedida ?? '';
  int get valorEmEstoque => (saldo * custoMedio).round();
}

/// Movimentação do depósito, com os nomes para mostrar.
class MovimentacaoEmpresaDetalhe {
  MovimentacaoEmpresaDetalhe({
    required this.mov,
    required this.produto,
    this.cliente,
    this.numeroOs,
    this.usuario,
    this.fornecedor,
  });

  final MovimentacaoEmpresaRow mov;
  final String produto;
  final String? cliente;
  final String? numeroOs;
  final String? usuario;
  final String? fornecedor;

  MotivoEmpresa get motivo => MotivoEmpresa.doCodigo(mov.motivo);
}

/// Compra de fornecedor com os itens.
class CompraEmpresaDetalhe {
  CompraEmpresaDetalhe({
    required this.compra,
    required this.itens,
    this.fornecedor,
    this.lancamento,
  });

  final CompraEmpresaRow compra;
  final List<(CompraEmpresaItemRow, String)> itens;
  final String? fornecedor;
  final LancamentoRow? lancamento;

  bool get cancelada => compra.excluidoEm != null;
}

/// O que a nota (XML) traz, antes de gravar.
class PreviaNfe {
  PreviaNfe({
    required this.nota,
    required this.produtosSugeridos,
    this.fornecedor,
    this.compraExistente,
  });

  final NotaFiscalLida nota;

  /// Fornecedor já cadastrado com o CNPJ da nota (nulo = será criado).
  final FornecedorRow? fornecedor;

  /// A mesma nota já foi lançada (pela chave).
  final CompraEmpresaRow? compraExistente;

  /// Produto sugerido para cada item da nota (mesma ordem; nulo = escolher).
  final List<ProdutoSugerido?> produtosSugeridos;
}

class ProdutoSugerido {
  ProdutoSugerido(this.produtoId, {required this.peloHistorico});
  final String produtoId;

  /// Já foi ligado antes, nesta mesma descrição da nota (mais confiável).
  final bool peloHistorico;
}

/// Compra antiga do estoque de um cliente, ainda sem dizer quem pagou.
class CompraDeCliente {
  CompraDeCliente({
    required this.compra,
    required this.cliente,
    required this.produtos,
  });

  final CompraRow compra;
  final String cliente;
  final String produtos;

  /// Valor em centavos (nulo se a compra foi lançada sem valor).
  int? get valor =>
      compra.valorTotal == null ? null : (compra.valorTotal! * 100).round();
}

/// Como lançar as compras antigas que a AquaPlin pagou.
class DadosVinculoCompras {
  const DadosVinculoCompras({
    this.categoriaId,
    this.subcategoriaId,
    this.classificacao,
    this.contaId,
    this.formaPagamentoId,
    this.fornecedorId,
    this.jaPagas = true,
    this.valores = const {},
  });

  /// Padrão: "Produtos químicos" (custo direto).
  final String? categoriaId;
  final String? subcategoriaId;
  final ClassificacaoDespesa? classificacao;
  final String? contaId;
  final String? formaPagamentoId;
  final String? fornecedorId;

  /// Registra o pagamento na data da compra (padrão: sim).
  final bool jaPagas;

  /// Valor (centavos) para as compras lançadas sem valor: compraId → valor.
  final Map<String, int> valores;
}

/// Estoque da empresa e compras de fornecedor (Entrega F6).
///
/// Regras:
/// - a compra gera **uma** despesa (origem Compra) e a entrada no depósito;
/// - transferir para o cliente não é despesa nova: sai do depósito e entra
///   no estoque do cliente;
/// - aplicar na OS sai do depósito sem criar saldo no estoque do cliente;
/// - o saldo nunca fica negativo; nada é apagado (correção = ajuste ou
///   cancelamento da compra, que fica no histórico).
extension EstoqueEmpresa on ServicoFinanceiro {
  static const _tabCompra = 'compras_empresa';
  static const _tabMov = 'movimentacoes_empresa';

  // ---------------------------------------------------------------------
  // Consulta
  // ---------------------------------------------------------------------

  /// Produtos do depósito (com saldo ou que já passaram por ele).
  Future<List<LinhaEstoqueEmpresa>> estoqueEmpresa(
    String executorId, {
    String texto = '',
    bool soComSaldo = false,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    final movs = await (_db.select(
      _db.movimentacoesEmpresa,
    )..where((m) => m.excluidoEm.isNull())).get();
    final porProduto = <String, List<MovimentacaoEmpresaRow>>{};
    for (final m in movs) {
      (porProduto[m.produtoId] ??= []).add(m);
    }
    final validades = <String, DateTime>{};
    final itensComValidade = await (_db.select(
      _db.compraEmpresaItens,
    )..where((i) => i.validade.isNotNull() & i.excluidoEm.isNull())).get();
    final termo = normalizarTexto(texto);
    final linhas = <LinhaEstoqueEmpresa>[];
    for (final MapEntry(key: pid, value: lista) in porProduto.entries) {
      final p = await _produtoEstoque(pid);
      if (termo.isNotEmpty &&
          !normalizarTexto(
            '${p.produto.nome} ${p.produto.marca} ${p.categoria.nome}',
          ).contains(termo)) {
        continue;
      }
      final (saldo, custo) = _saldoECusto(lista);
      if (soComSaldo && saldo <= 0) continue;
      final compras = lista.where(
        (m) => m.motivo == MotivoEmpresa.compra.codigo,
      );
      DateTime? ultima;
      for (final c in compras) {
        if (ultima == null || c.data.isAfter(ultima)) ultima = c.data;
      }
      if (saldo > 0) {
        for (final i in itensComValidade.where((i) => i.produtoId == pid)) {
          final v = validades[pid];
          if (i.validade!.isAfter(_agora()) &&
              (v == null || i.validade!.isBefore(v))) {
            validades[pid] = i.validade!;
          }
        }
      }
      linhas.add(
        LinhaEstoqueEmpresa(
          produto: p,
          saldo: saldo,
          custoMedio: custo,
          ultimaCompra: ultima,
          proximaValidade: validades[pid],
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

  /// Saldo de um produto no depósito.
  Future<double> saldoEmpresa(String executorId, String produtoId) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    return (_saldoECusto(await _movsProduto(produtoId))).$1;
  }

  /// Histórico do depósito (todos os produtos ou um só), do mais novo
  /// para o mais antigo.
  Future<List<MovimentacaoEmpresaDetalhe>> movimentacoesEmpresa(
    String executorId, {
    String? produtoId,
    int limite = 300,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    final q = _db.select(_db.movimentacoesEmpresa)
      ..where((m) {
        Expression<bool> e = m.excluidoEm.isNull();
        if (produtoId != null) e = e & m.produtoId.equals(produtoId);
        return e;
      })
      ..orderBy([
        (m) => OrderingTerm.desc(m.data),
        (m) => OrderingTerm.desc(m.criadoEm),
      ])
      ..limit(limite);
    final movs = await q.get();
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final saida = <MovimentacaoEmpresaDetalhe>[];
    for (final m in movs) {
      final p = await _produtoEstoque(m.produtoId);
      String? cliente;
      if (m.clienteId != null) {
        cliente = (await (_db.select(
          _db.clientes,
        )..where((c) => c.id.equals(m.clienteId!))).getSingleOrNull())?.nome;
      }
      String? os;
      if (m.servicoId != null) {
        final s = await (_db.select(
          _db.servicos,
        )..where((t) => t.id.equals(m.servicoId!))).getSingleOrNull();
        os = s == null ? null : formatarNumeroOs(s.numeroOs);
      }
      String? fornecedor;
      if (m.compraItemId != null) {
        final item = await (_db.select(
          _db.compraEmpresaItens,
        )..where((i) => i.id.equals(m.compraItemId!))).getSingleOrNull();
        if (item != null) {
          final c = await _compraEmpresa(item.compraId);
          if (c.fornecedorId != null) {
            fornecedor =
                (await (_db.select(_db.fornecedores)
                          ..where((f) => f.id.equals(c.fornecedorId!)))
                        .getSingleOrNull())
                    ?.nome;
          }
        }
      }
      saida.add(
        MovimentacaoEmpresaDetalhe(
          mov: m,
          produto: '${p.descricao} (${p.produto.unidadeMedida ?? ''})',
          cliente: cliente,
          numeroOs: os,
          usuario: usuarios[m.criadoPor],
          fornecedor: fornecedor,
        ),
      );
    }
    return saida;
  }

  /// Compras de fornecedor, das mais novas para as mais antigas.
  Future<List<CompraEmpresaDetalhe>> comprasEmpresa(
    String executorId, {
    bool incluirCanceladas = true,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    final q = _db.select(_db.comprasEmpresa)
      ..orderBy([
        (c) => OrderingTerm.desc(c.data),
        (c) => OrderingTerm.desc(c.criadoEm),
      ]);
    if (!incluirCanceladas) q.where((c) => c.excluidoEm.isNull());
    final saida = <CompraEmpresaDetalhe>[];
    for (final c in await q.get()) {
      saida.add(await _detalheCompra(c));
    }
    return saida;
  }

  Future<CompraEmpresaDetalhe> compraEmpresa(
    String executorId,
    String compraId,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    return _detalheCompra(await _compraEmpresa(compraId));
  }

  // ---------------------------------------------------------------------
  // Nota fiscal (XML)
  // ---------------------------------------------------------------------

  /// Lê o XML da NF-e e prepara a compra: fornecedor pelo CNPJ, nota já
  /// lançada, e o produto de cada item (primeiro pelo que já foi ligado
  /// antes nesta descrição, depois pelo nome parecido).
  Future<PreviaNfe> previaNfe(String executorId, List<int> bytes) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    final nota = lerNfe(bytes);
    FornecedorRow? fornecedor;
    if (nota.emitenteDocumento != null) {
      fornecedor =
          await (_db.select(_db.fornecedores)..where(
                (f) =>
                    f.documento.equals(nota.emitenteDocumento!) &
                    f.excluidoEm.isNull(),
              ))
              .getSingleOrNull();
    }
    final existente = nota.chave == null
        ? null
        : await (_db.select(
            _db.comprasEmpresa,
          )..where((c) => c.chaveNfe.equals(nota.chave!))).getSingleOrNull();
    final sugestoes = <ProdutoSugerido?>[];
    for (final item in nota.itens) {
      sugestoes.add(await sugerirProdutoDaNota(item.descricao));
    }
    return PreviaNfe(
      nota: nota,
      fornecedor: fornecedor,
      compraExistente: existente,
      produtosSugeridos: sugestoes,
    );
  }

  /// Produto para uma descrição de nota: o último ligado a ela, ou o de
  /// nome mais parecido (pelo menos 2 palavras em comum).
  Future<ProdutoSugerido?> sugerirProdutoDaNota(String descricaoNota) async {
    final alvo = normalizarTexto(descricaoNota);
    if (alvo.isEmpty) return null;
    final anteriores =
        await (_db.select(_db.compraEmpresaItens)
              ..where((i) => i.descricaoNota.isNotNull())
              ..orderBy([(i) => OrderingTerm.desc(i.criadoEm)]))
            .get();
    for (final i in anteriores) {
      if (normalizarTexto(i.descricaoNota!) == alvo) {
        final p = await (_db.select(
          _db.produtos,
        )..where((t) => t.id.equals(i.produtoId))).getSingleOrNull();
        if (p != null && p.arquivadoEm == null) {
          return ProdutoSugerido(p.id, peloHistorico: true);
        }
      }
    }
    final palavrasAlvo = _palavrasNota(alvo);
    if (palavrasAlvo.isEmpty) return null;
    String? melhor;
    var pontos = 0;
    final produtos = await (_db.select(
      _db.produtos,
    )..where((p) => p.arquivadoEm.isNull())).get();
    for (final p in produtos) {
      final palavras = _palavrasNota(normalizarTexto('${p.nome} ${p.marca}'));
      final comuns = palavras.intersection(palavrasAlvo).length;
      if (comuns > pontos) {
        pontos = comuns;
        melhor = p.id;
      }
    }
    if (melhor == null || pontos < 2) return null;
    return ProdutoSugerido(melhor, peloHistorico: false);
  }

  /// Fornecedor da nota: o já cadastrado com o mesmo CNPJ, ou um novo.
  Future<String> fornecedorDaNota(
    String executorId,
    NotaFiscalLida nota,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    if (nota.emitenteDocumento != null) {
      final f =
          await (_db.select(_db.fornecedores)..where(
                (f) =>
                    f.documento.equals(nota.emitenteDocumento!) &
                    f.excluidoEm.isNull(),
              ))
              .getSingleOrNull();
      if (f != null) return f.id;
    }
    return ServicoFornecedores(
      _db,
      relogio: _agora,
      dispositivoId: dispositivoId,
    ).criar(
      executorId,
      DadosFornecedor(
        nome: nota.emitenteNome,
        documento: nota.emitenteDocumento,
        observacoes: 'Cadastrado pela nota fiscal ${nota.numero ?? ''}'.trim(),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Compra de fornecedor
  // ---------------------------------------------------------------------

  /// Registra a compra: uma despesa no Financeiro (origem Compra) e a
  /// entrada de cada produto no depósito. Com [DadosCompraEmpresa.servicoId]
  /// a despesa fica ligada à OS; com [DadosCompraEmpresa.aplicarNaOs] os
  /// produtos saem na hora para a OS. Retorna o ID da compra.
  Future<String> registrarCompraEmpresa(
    String executorId,
    DadosCompraEmpresa d,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    await _permissoes.exigir(executorId, P.financeiroLancar);
    final problemas = [
      if (d.itens.isEmpty) 'Inclua pelo menos um produto na compra.',
      for (final (i, item) in d.itens.indexed) ...[
        if (!(item.quantidade > 0))
          'Informe a quantidade do produto ${i + 1} (maior que zero).',
        if (item.valorUnitario < 0)
          'O valor do produto ${i + 1} não pode ser negativo.',
      ],
      if (d.aplicarNaOs && d.servicoId == null)
        'Escolha a Ordem de Serviço onde os produtos foram aplicados.',
    ];
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
    final total = d.valorTotal ?? d.somaItens;
    if (total <= 0) throw ErroRegra('Informe o valor da compra.');
    final chave = textoOuNulo(somenteDigitos(d.chaveNfe));
    final compraId = novoId();
    await _db.transaction(() async {
      if (chave != null) {
        final repetida = await (_db.select(
          _db.comprasEmpresa,
        )..where((c) => c.chaveNfe.equals(chave))).getSingleOrNull();
        if (repetida != null) {
          throw ErroRegra(
            'Esta nota fiscal já foi lançada em ${_dataBr(repetida.data)}. '
            'Nada foi repetido.',
          );
        }
      }
      ServicoRow? os;
      if (d.servicoId != null) {
        os = await (_db.select(
          _db.servicos,
        )..where((s) => s.id.equals(d.servicoId!))).getSingleOrNull();
        if (os == null) throw ErroRegra('Ordem de Serviço não encontrada.');
      }
      String? nomeFornecedor;
      if (d.fornecedorId != null) {
        nomeFornecedor = (await (_db.select(
          _db.fornecedores,
        )..where((f) => f.id.equals(d.fornecedorId!))).getSingleOrNull())?.nome;
      }
      final categoriaId =
          d.categoriaId ??
          idCategoriaPadrao(TipoLancamento.despesa, 'Produtos químicos');
      final categoria = await _categoria(categoriaId);
      final classificacao =
          d.classificacao ??
          ClassificacaoDespesa.doCodigo(categoria.classificacaoPadrao) ??
          ClassificacaoDespesa.direto;
      final descricao =
          textoOuNulo(d.descricao) ??
          [
            'Compra de produtos',
            if (nomeFornecedor != null) '– $nomeFornecedor',
            if (textoOuNulo(d.numeroNota) != null) '(NF ${d.numeroNota})',
          ].join(' ');
      final lancId = (await _registrar(
        executorId,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: descricao,
          categoriaId: categoriaId,
          subcategoriaId: d.subcategoriaId,
          classificacao: classificacao,
          valorTotal: total,
          dataOperacao: d.data,
          fornecedorId: d.fornecedorId,
          servicoId: d.servicoId,
          formaPagamentoId: d.formaPagamentoId,
          contaId: d.contaId,
          cartaoId: d.cartaoId,
          parcelas: d.parcelas,
          primeiroVencimento: d.primeiroVencimento,
          vencimentos: d.vencimentos,
          pagoEm: d.pagoEm,
          observacoes: d.observacoes,
          origem: OrigemLancamento.compra,
        ),
        origemId: compraId,
      )).first;
      final agora = _agora();
      await _db
          .into(_db.comprasEmpresa)
          .insert(
            ComprasEmpresaCompanion.insert(
              id: compraId,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              fornecedorId: Value(d.fornecedorId),
              data: d.data,
              numeroNota: Value(textoOuNulo(d.numeroNota)),
              chaveNfe: Value(chave),
              valorTotal: total,
              lancamentoId: Value(lancId),
              observacoes: Value(textoOuNulo(d.observacoes)),
            ),
          );
      await _criado(_tabCompra, compraId, executorId);
      for (final item in d.itens) {
        await _unidadeDoProduto(executorId, item.produtoId, item.unidade);
        final itemId = novoId();
        await _db
            .into(_db.compraEmpresaItens)
            .insert(
              CompraEmpresaItensCompanion.insert(
                id: itemId,
                criadoEm: agora,
                atualizadoEm: agora,
                criadoPor: Value(executorId),
                atualizadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
                compraId: compraId,
                produtoId: item.produtoId,
                quantidade: _q(item.quantidade),
                valorUnitario: item.valorUnitario,
                validade: Value(item.validade),
                descricaoNota: Value(textoOuNulo(item.descricaoNota)),
              ),
            );
        await _movEmpresa(
          executorId,
          produtoId: item.produtoId,
          motivo: MotivoEmpresa.compra,
          quantidade: item.quantidade,
          data: d.data,
          custo: item.valorUnitario,
          compraItemId: itemId,
        );
        if (d.aplicarNaOs) {
          await _movEmpresa(
            executorId,
            produtoId: item.produtoId,
            motivo: MotivoEmpresa.aplicacaoOs,
            quantidade: -item.quantidade,
            data: d.data,
            custo: item.valorUnitario,
            compraItemId: itemId,
            servicoId: os!.id,
            clienteId: os.clienteId,
          );
        }
      }
    });
    return compraId;
  }

  /// Cancela uma compra lançada por engano: cancela a despesa e tira os
  /// produtos do depósito (precisam ainda estar lá). Fica no histórico.
  Future<void> cancelarCompraEmpresa(
    String executorId,
    String compraId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final c = await _compraEmpresa(compraId);
      if (c.excluidoEm != null) {
        throw ErroRegra('Esta compra já foi cancelada.');
      }
      final itens = await (_db.select(
        _db.compraEmpresaItens,
      )..where((i) => i.compraId.equals(compraId))).get();
      final saidasDaCompra =
          await (_db.select(_db.movimentacoesEmpresa)..where(
                (m) =>
                    m.compraItemId.isIn(itens.map((i) => i.id)) &
                    m.motivo.equals(MotivoEmpresa.aplicacaoOs.codigo),
              ))
              .get();
      if (c.lancamentoId != null) {
        final l = await _lancamento(c.lancamentoId!);
        if (l.canceladoEm == null) {
          await cancelar(
            executorId,
            l.id,
            'Compra cancelada: ${motivo.trim()}',
          );
        }
      }
      for (final i in itens) {
        // O que saiu direto para a OS na própria compra deixa de contar
        // (a compra inteira foi um engano); o resto sai do depósito.
        final agoraMov = _agora();
        for (final m in saidasDaCompra.where((m) => m.compraItemId == i.id)) {
          await (_db.update(
            _db.movimentacoesEmpresa,
          )..where((t) => t.id.equals(m.id))).write(
            MovimentacoesEmpresaCompanion(
              excluidoEm: Value(agoraMov),
              atualizadoEm: Value(agoraMov),
              atualizadoPor: Value(executorId),
              versao: Value(m.versao + 1),
            ),
          );
        }
        await _exigirSaldo(i.produtoId, i.quantidade);
        await _movEmpresa(
          executorId,
          produtoId: i.produtoId,
          motivo: MotivoEmpresa.estornoCompra,
          quantidade: -i.quantidade,
          data: agoraMov,
          custo: i.valorUnitario,
          compraItemId: i.id,
          observacoes: motivo.trim(),
        );
      }
      final agora = _agora();
      await (_db.update(
        _db.comprasEmpresa,
      )..where((t) => t.id.equals(compraId))).write(
        ComprasEmpresaCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(c.versao + 1),
          observacoes: Value(
            [
              if (c.observacoes != null) c.observacoes!,
              'Cancelada em ${_dataBr(agora)}: ${motivo.trim()}',
            ].join('\n'),
          ),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabCompra,
        registroId: compraId,
        antes: {'situacao': 'ATIVA'},
        depois: {'situacao': 'CANCELADA', 'motivo': motivo.trim()},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // ---------------------------------------------------------------------
  // Saídas do depósito
  // ---------------------------------------------------------------------

  /// Entrega produto do depósito para o estoque do cliente. Não é despesa
  /// nova: a despesa foi a compra. Retorna o ID da movimentação do
  /// depósito.
  Future<String> transferirParaCliente(
    String executorId, {
    required String produtoId,
    required String clienteId,
    required double quantidade,
    DateTime? data,
    DateTime? validade,
    String? observacoes,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    if (!(quantidade > 0)) throw ErroRegra('Informe a quantidade.');
    late String movId;
    await _db.transaction(() async {
      await _exigirSaldo(produtoId, quantidade);
      final quando = data ?? _agora();
      final movCliente =
          await ServicoEstoque(
            _db,
            relogio: _agora,
            dispositivoId: dispositivoId,
          ).registrarEntrada(
            executorId,
            clienteId,
            produtoId,
            MotivoMovimentacao.transferenciaEmpresa,
            quantidade,
            data: quando,
            validade: validade,
            observacoes: observacoes,
          );
      movId = await _movEmpresa(
        executorId,
        produtoId: produtoId,
        motivo: MotivoEmpresa.transferenciaCliente,
        quantidade: -quantidade,
        data: quando,
        clienteId: clienteId,
        movimentacaoClienteId: movCliente,
        observacoes: observacoes,
      );
    });
    return movId;
  }

  /// Produto do depósito aplicado direto numa OS (não passa pelo estoque
  /// do cliente). O custo (médio) fica registrado na movimentação.
  Future<String> aplicarNaOs(
    String executorId, {
    required String produtoId,
    required String servicoId,
    required double quantidade,
    DateTime? data,
    String? observacoes,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    if (!(quantidade > 0)) throw ErroRegra('Informe a quantidade.');
    late String movId;
    await _db.transaction(() async {
      final os = await (_db.select(
        _db.servicos,
      )..where((s) => s.id.equals(servicoId))).getSingleOrNull();
      if (os == null) throw ErroRegra('Ordem de Serviço não encontrada.');
      await _exigirSaldo(produtoId, quantidade);
      movId = await _movEmpresa(
        executorId,
        produtoId: produtoId,
        motivo: MotivoEmpresa.aplicacaoOs,
        quantidade: -quantidade,
        data: data ?? os.data,
        servicoId: servicoId,
        clienteId: os.clienteId,
        observacoes: observacoes,
      );
    });
    return movId;
  }

  /// Ajuste de contagem ou perda (com justificativa). [quantidade]
  /// positiva = entrou; negativa = saiu.
  Future<String> ajustarEstoqueEmpresa(
    String executorId, {
    required String produtoId,
    required double quantidade,
    required String justificativa,
    bool perda = false,
    int? custoUnitario,
    String? unidade,
    DateTime? data,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueEmpresa);
    if (quantidade == 0) throw ErroRegra('Informe a quantidade.');
    if (justificativa.trim().isEmpty) {
      throw ErroRegra('Explique o motivo do ajuste.');
    }
    if (perda && quantidade > 0) {
      throw ErroRegra('Perda é sempre uma saída.');
    }
    late String movId;
    await _db.transaction(() async {
      await _unidadeDoProduto(executorId, produtoId, unidade);
      if (quantidade < 0) await _exigirSaldo(produtoId, -quantidade);
      movId = await _movEmpresa(
        executorId,
        produtoId: produtoId,
        motivo: quantidade > 0
            ? MotivoEmpresa.ajustePositivo
            : (perda ? MotivoEmpresa.perda : MotivoEmpresa.ajusteNegativo),
        quantidade: quantidade,
        data: data ?? _agora(),
        custo: quantidade > 0 ? custoUnitario : null,
        observacoes: justificativa.trim(),
      );
    });
    return movId;
  }

  /// Produtos do depósito aplicados numa OS (custo já lançado na compra:
  /// fica fora do resultado, para não contar duas vezes).
  Future<List<MovimentacaoEmpresaDetalhe>> produtosDaEmpresaNaOs(
    String executorId,
    String servicoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final movs =
        await (_db.select(_db.movimentacoesEmpresa)..where(
              (m) =>
                  m.servicoId.equals(servicoId) &
                  m.motivo.equals(MotivoEmpresa.aplicacaoOs.codigo) &
                  m.excluidoEm.isNull(),
            ))
            .get();
    return [
      for (final m in movs)
        MovimentacaoEmpresaDetalhe(
          mov: m,
          produto: await _nomeProduto(m.produtoId),
        ),
    ];
  }

  // ---------------------------------------------------------------------
  // Compras antigas dos clientes
  // ---------------------------------------------------------------------

  /// Compras do estoque dos clientes em que ainda não foi dito quem pagou.
  Future<List<CompraDeCliente>> comprasDeClientesSemDecisao(
    String executorId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    final compras =
        await (_db.select(_db.compras)
              ..where(
                (c) =>
                    c.excluidoEm.isNull() &
                    c.pagoPor.isNull() &
                    c.lancamentoId.isNull(),
              )
              ..orderBy([(c) => OrderingTerm.desc(c.data)]))
            .get();
    final clientes = {
      for (final c in await _db.select(_db.clientes).get()) c.id: c.nome,
    };
    final saida = <CompraDeCliente>[];
    for (final c in compras) {
      final itens = await (_db.select(
        _db.compraItens,
      )..where((i) => i.compraId.equals(c.id))).get();
      final nomes = <String>[];
      for (final i in itens) {
        nomes.add(
          '${await _nomeProduto(i.produtoId)} '
          '${_numeroBr(i.quantidade)} ${i.unidade}',
        );
      }
      saida.add(
        CompraDeCliente(
          compra: c,
          cliente: clientes[c.clienteId] ?? '',
          produtos: nomes.join(', '),
        ),
      );
    }
    return saida;
  }

  /// A AquaPlin pagou estas compras: cria uma despesa para cada uma
  /// (origem Compra, ligada ao cliente). Retorna quantas foram lançadas.
  Future<int> vincularComprasDeClientes(
    String executorId,
    List<String> compraIds,
    DadosVinculoCompras d,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    if (compraIds.isEmpty) throw ErroRegra('Escolha pelo menos uma compra.');
    var feitas = 0;
    await _db.transaction(() async {
      final categoriaId =
          d.categoriaId ??
          idCategoriaPadrao(TipoLancamento.despesa, 'Produtos químicos');
      final categoria = await _categoria(categoriaId);
      final classificacao =
          d.classificacao ??
          ClassificacaoDespesa.doCodigo(categoria.classificacaoPadrao) ??
          ClassificacaoDespesa.direto;
      final semValor = <String>[];
      for (final id in compraIds) {
        final c = await _compraCliente(id);
        if (c.lancamentoId != null || c.pagoPor != null) continue;
        final valor =
            d.valores[id] ??
            (c.valorTotal == null ? null : (c.valorTotal! * 100).round());
        if (valor == null || valor <= 0) {
          semValor.add(_dataBr(c.data));
          continue;
        }
        final cliente = await (_db.select(
          _db.clientes,
        )..where((t) => t.id.equals(c.clienteId))).getSingle();
        final lancId = (await _registrar(
          executorId,
          DadosLancamento(
            tipo: TipoLancamento.despesa,
            descricao: [
              'Compra de produtos para ${cliente.nome}',
              if (c.fornecedor != null) '– ${c.fornecedor}',
            ].join(' '),
            categoriaId: categoriaId,
            subcategoriaId: d.subcategoriaId,
            classificacao: classificacao,
            valorTotal: valor,
            dataOperacao: c.data,
            clienteId: c.clienteId,
            fornecedorId: d.fornecedorId,
            contaId: d.contaId,
            formaPagamentoId: d.formaPagamentoId,
            pagoEm: d.jaPagas ? c.data : null,
            observacoes: 'Compra do estoque do cliente lançada depois.',
            origem: OrigemLancamento.compra,
          ),
          origemId: c.id,
        )).first;
        await _decidirCompraCliente(executorId, c, 'AQUAPLIN', lancId);
        feitas++;
      }
      if (semValor.isNotEmpty) {
        throw ErroRegra(
          'Informe o valor das compras sem valor (${semValor.join(', ')}). '
          'Nada foi lançado.',
        );
      }
    });
    return feitas;
  }

  /// O cliente pagou estas compras (não são despesa da AquaPlin).
  Future<void> marcarPagasPeloCliente(
    String executorId,
    List<String> compraIds,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _db.transaction(() async {
      for (final id in compraIds) {
        final c = await _compraCliente(id);
        if (c.lancamentoId != null || c.pagoPor != null) continue;
        await _decidirCompraCliente(executorId, c, 'CLIENTE', null);
      }
    });
  }

  // ---------------------------------------------------------------------
  // Internos
  // ---------------------------------------------------------------------

  Future<void> _decidirCompraCliente(
    String executorId,
    CompraRow c,
    String pagoPor,
    String? lancamentoId,
  ) async {
    final agora = _agora();
    await (_db.update(_db.compras)..where((t) => t.id.equals(c.id))).write(
      ComprasCompanion(
        pagoPor: Value(pagoPor),
        lancamentoId: Value(lancamentoId),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
        versao: Value(c.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: 'compras',
      registroId: c.id,
      antes: {'pagoPor': null},
      depois: {'pagoPor': pagoPor, 'lancamentoId': ?lancamentoId},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<CompraRow> _compraCliente(String id) async {
    final c = await (_db.select(
      _db.compras,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Compra não encontrada.');
    }
    return c;
  }

  Future<CompraEmpresaRow> _compraEmpresa(String id) async {
    final c = await (_db.select(
      _db.comprasEmpresa,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (c == null) throw ErroRegra('Compra não encontrada.');
    return c;
  }

  Future<CompraEmpresaDetalhe> _detalheCompra(CompraEmpresaRow c) async {
    final itens = await (_db.select(
      _db.compraEmpresaItens,
    )..where((i) => i.compraId.equals(c.id))).get();
    String? fornecedor;
    if (c.fornecedorId != null) {
      fornecedor = (await (_db.select(
        _db.fornecedores,
      )..where((f) => f.id.equals(c.fornecedorId!))).getSingleOrNull())?.nome;
    }
    LancamentoRow? lanc;
    if (c.lancamentoId != null) {
      lanc = await (_db.select(
        _db.lancamentos,
      )..where((l) => l.id.equals(c.lancamentoId!))).getSingleOrNull();
    }
    return CompraEmpresaDetalhe(
      compra: c,
      itens: [for (final i in itens) (i, await _nomeProduto(i.produtoId))],
      fornecedor: fornecedor,
      lancamento: lanc,
    );
  }

  Future<ProdutoComCategoria> _produtoEstoque(String id) async {
    final p = await (_db.select(
      _db.produtos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (p == null) throw ErroRegra('Produto não encontrado.');
    final c = await (_db.select(
      _db.categoriasProduto,
    )..where((t) => t.id.equals(p.categoriaId))).getSingle();
    return ProdutoComCategoria(p, c);
  }

  Future<String> _nomeProduto(String id) async {
    final p = await _produtoEstoque(id);
    return p.descricao;
  }

  /// O produto precisa de unidade para entrar no depósito; na primeira
  /// vez o administrador a define.
  Future<void> _unidadeDoProduto(
    String executorId,
    String produtoId,
    String? unidade,
  ) async {
    final p = await _produtoEstoque(produtoId);
    if (!p.ativo) {
      throw ErroRegra('O produto "${p.descricao}" está desativado.');
    }
    if (p.produto.unidadeMedida != null) return;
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
    await ServicoProdutos(
      _db,
      relogio: _agora,
      dispositivoId: dispositivoId,
    ).definirUnidade(executorId, produtoId, unidade);
  }

  Future<List<MovimentacaoEmpresaRow>> _movsProduto(String produtoId) =>
      (_db.select(_db.movimentacoesEmpresa)
            ..where(
              (m) => m.produtoId.equals(produtoId) & m.excluidoEm.isNull(),
            )
            ..orderBy([
              (m) => OrderingTerm.asc(m.data),
              (m) => OrderingTerm.asc(m.criadoEm),
            ]))
          .get();

  /// Saldo e custo médio (média ponderada móvel, em centavos).
  (double, int) _saldoECusto(List<MovimentacaoEmpresaRow> movs) {
    final ordenadas = [...movs]
      ..sort((a, b) {
        final c = a.data.compareTo(b.data);
        return c != 0 ? c : a.criadoEm.compareTo(b.criadoEm);
      });
    var qtd = 0.0;
    var valor = 0.0;
    for (final m in ordenadas) {
      final medio = qtd > 0 ? valor / qtd : 0.0;
      if (m.quantidade > 0) {
        valor += m.quantidade * (m.custoUnitario?.toDouble() ?? medio);
        qtd += m.quantidade;
      } else {
        // Saída de compra cancelada leva o custo dela; as outras, o médio.
        final custo =
            m.motivo == MotivoEmpresa.estornoCompra.codigo &&
                m.custoUnitario != null
            ? m.custoUnitario!.toDouble()
            : medio;
        valor += m.quantidade * custo;
        qtd += m.quantidade;
      }
      if (qtd <= 1e-9) {
        qtd = 0;
        valor = 0;
      }
    }
    return (_q(qtd), qtd > 0 ? (valor / qtd).round() : 0);
  }

  Future<void> _exigirSaldo(String produtoId, double quantidade) async {
    final (saldo, _) = _saldoECusto(await _movsProduto(produtoId));
    if (quantidade > saldo + 1e-9) {
      final p = await _produtoEstoque(produtoId);
      throw ErroRegra(
        'Não há ${_numeroBr(quantidade)} ${p.produto.unidadeMedida ?? ''} de '
        '"${p.descricao}" no estoque da AquaPlin: o saldo é '
        '${_numeroBr(saldo)} ${p.produto.unidadeMedida ?? ''}.',
      );
    }
  }

  Future<String> _movEmpresa(
    String executorId, {
    required String produtoId,
    required MotivoEmpresa motivo,
    required double quantidade,
    required DateTime data,
    int? custo,
    String? compraItemId,
    String? clienteId,
    String? servicoId,
    String? movimentacaoClienteId,
    String? observacoes,
  }) async {
    final custoFinal =
        custo ?? (_saldoECusto(await _movsProduto(produtoId))).$2;
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.movimentacoesEmpresa)
        .insert(
          MovimentacoesEmpresaCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            produtoId: produtoId,
            motivo: motivo.codigo,
            quantidade: _q(quantidade),
            data: data,
            custoUnitario: Value(custoFinal),
            compraItemId: Value(compraItemId),
            clienteId: Value(clienteId),
            servicoId: Value(servicoId),
            movimentacaoClienteId: Value(movimentacaoClienteId),
            observacoes: Value(textoOuNulo(observacoes)),
          ),
        );
    await _criado(_tabMov, id, executorId);
    return id;
  }
}

double _q(double v) => (v * 1000).roundToDouble() / 1000;

String _numeroBr(double v) {
  final t = v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return t.replaceAll('.', ',');
}

Set<String> _palavrasNota(String texto) => {
  for (final p in texto.split(RegExp(r'[^a-z0-9]+')))
    if (p.length >= 3 && !_palavrasVazias.contains(p)) p,
};

const _palavrasVazias = {'com', 'para', 'por', 'und', 'pct', 'cx'};
