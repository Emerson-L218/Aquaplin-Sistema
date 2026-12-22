part of 'servico_financeiro.dart';

/// Situação de uma movimentação do extrato.
enum SituacaoTransacao {
  pendente('PENDENTE', 'Sugestão a conferir'),
  naoIdentificada('NAO_IDENTIFICADA', 'Não identificada'),
  conciliada('CONCILIADA', 'Conciliada'),
  semEfeito('SEM_EFEITO', 'Sem efeito');

  const SituacaoTransacao(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static SituacaoTransacao doCodigo(String c) =>
      values.firstWhere((s) => s.codigo == c, orElse: () => naoIdentificada);
}

/// O que o arquivo traz, antes de gravar.
class PreviaExtrato {
  PreviaExtrato({
    required this.lido,
    required this.novas,
    required this.repetidas,
    required this.arquivoJaImportado,
    this.avisoConta,
  });

  final ExtratoLido lido;

  /// Movimentações que ainda não existem nesta conta.
  final int novas;

  /// Movimentações que já foram importadas (não serão repetidas).
  final int repetidas;
  final bool arquivoJaImportado;

  /// Aviso se o número da conta no arquivo não bate com o cadastro.
  final String? avisoConta;
}

class ResultadoImportacaoExtrato {
  ResultadoImportacaoExtrato({
    required this.extratoId,
    required this.novas,
    required this.repetidas,
    required this.comSugestao,
  });
  final String extratoId;
  final int novas;
  final int repetidas;
  final int comSugestao;
}

/// De onde vem o candidato a conciliar.
enum TipoCandidato {
  /// Pagamento/recebimento já registrado.
  baixa,

  /// Parcela ainda em aberto: confirmar registra o pagamento.
  parcela,

  /// Pagamento de fatura do cartão.
  fatura,
}

/// Um registro do sistema que pode corresponder à movimentação.
class CandidatoConciliacao {
  CandidatoConciliacao({
    required this.tipo,
    required this.id,
    required this.descricao,
    required this.data,
    required this.valor,
    required this.pontos,
    required this.identificado,
    this.detalhe,
    this.lancamentoId,
  });

  final TipoCandidato tipo;
  final String id;
  final String descricao;
  final DateTime data;
  final int valor;

  /// Proximidade da data, conta e descrição (quanto maior, melhor).
  final int pontos;

  /// Cliente, fornecedor, OS, conta...
  final String? detalhe;
  final String? lancamentoId;

  /// O extrato traz o nome ou o CPF/CNPJ do cliente ou fornecedor. Só o
  /// valor igual não basta: outra pessoa pode ter pago a mesma quantia.
  final bool identificado;

  bool get segura => pontos >= 90 && identificado;
}

/// Uma linha da tela do extrato.
class LinhaExtratoConta {
  LinhaExtratoConta({
    required this.transacao,
    required this.situacao,
    this.saldo,
    this.ligadoA,
    this.lancamentoId,
    this.diferenca = 0,
  });

  final ExtratoTransacaoRow transacao;
  final SituacaoTransacao situacao;

  /// Saldo após a movimentação (do banco ou calculado pelo saldo final).
  final int? saldo;

  /// Descrição do que foi conciliado (lançamento, fatura).
  final String? ligadoA;
  final String? lancamentoId;
  final int diferenca;

  bool get entrada => transacao.tipo == 'ENTRADA';
}

class ResumoExtrato {
  ResumoExtrato({
    required this.saldoInicial,
    required this.entradas,
    required this.saidas,
    required this.saldoFinal,
    required this.quantidade,
    required this.conciliadas,
    required this.pendentes,
    required this.naoIdentificadas,
    required this.semEfeito,
    required this.comDivergencia,
  });

  final int? saldoInicial;
  final int entradas;
  final int saidas;
  final int? saldoFinal;
  final int quantidade;
  final int conciliadas;
  final int pendentes;
  final int naoIdentificadas;
  final int semEfeito;
  final int comDivergencia;
}

class ExtratoDaConta {
  ExtratoDaConta(this.linhas, this.resumo);
  final List<LinhaExtratoConta> linhas;
  final ResumoExtrato resumo;
}

/// Saldo do banco (último extrato) comparado com o do sistema.
class SaldoConferido {
  SaldoConferido({
    required this.conta,
    required this.saldoBanco,
    required this.em,
    required this.saldoSistema,
  });
  final ContaFinanceiraRow conta;
  final int saldoBanco;
  final DateTime em;

  /// Saldo registrado no sistema na mesma data.
  final int saldoSistema;
  int get diferenca => saldoBanco - saldoSistema;
}

/// Conciliação ativa de um lançamento (para mostrar no detalhe).
class ConciliacaoDoLancamento {
  ConciliacaoDoLancamento({
    required this.data,
    required this.descricao,
    required this.valor,
    required this.conta,
  });
  final DateTime data;
  final String descricao;
  final int valor;
  final String conta;
}

/// Extratos bancários e conciliação (Entrega F5).
extension ExtratosFinanceiro on ServicoFinanceiro {
  static const _tabExtrato = 'extratos_importados';
  static const _tabTransacao = 'extrato_transacoes';
  static const _tabConciliacao = 'conciliacoes';

  // -------------------------------------------------------------------------
  // Importação
  // -------------------------------------------------------------------------

  Future<PreviaExtrato> previaExtrato(
    String executorId,
    String contaId,
    String nomeArquivo,
    List<int> bytes,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    final conta = await _contaExtrato(contaId);
    final lido = lerExtrato(nomeArquivo, bytes);
    final hash = sha256.convert(bytes).toString();
    final jaImportado =
        await (_db.select(
          _db.extratosImportados,
        )..where((e) => e.hashArquivo.equals(hash))).getSingleOrNull() !=
        null;
    final novas = await _separarNovas(contaId, lido.linhas);
    String? aviso;
    final noArquivo = lido.contaNoArquivo?.replaceAll(RegExp(r'\D'), '');
    final noCadastro = conta.numero?.replaceAll(RegExp(r'\D'), '');
    if (noArquivo != null &&
        noArquivo.isNotEmpty &&
        noCadastro != null &&
        noCadastro.isNotEmpty &&
        !noArquivo.endsWith(noCadastro) &&
        !noCadastro.endsWith(noArquivo)) {
      aviso =
          'O arquivo é da conta ${lido.contaNoArquivo}, mas a conta '
          'escolhida é ${conta.nome} (${conta.numero}). Confira antes de '
          'importar.';
    }
    return PreviaExtrato(
      lido: lido,
      novas: novas.length,
      repetidas: lido.linhas.length - novas.length,
      arquivoJaImportado: jaImportado,
      avisoConta: aviso,
    );
  }

  /// Grava as movimentações novas do arquivo. Reimportar o mesmo arquivo
  /// (ou outro que repete o período) não duplica nada.
  Future<ResultadoImportacaoExtrato> importarExtrato(
    String executorId,
    String contaId,
    String nomeArquivo,
    List<int> bytes,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _contaExtrato(contaId);
    final lido = lerExtrato(nomeArquivo, bytes);
    final hash = sha256.convert(bytes).toString();
    return _db.transaction(() async {
      final repetido = await (_db.select(
        _db.extratosImportados,
      )..where((e) => e.hashArquivo.equals(hash))).getSingleOrNull();
      if (repetido != null) {
        throw ErroRegra(
          'Este arquivo já foi importado em '
          '${_dataBr(repetido.criadoEm)}. Nada foi repetido.',
        );
      }
      final aGravar = await _separarNovas(contaId, lido.linhas);
      final repetidas = lido.linhas.length - aGravar.length;
      final agora = _agora();
      final extratoId = novoId();
      await _db
          .into(_db.extratosImportados)
          .insert(
            ExtratosImportadosCompanion.insert(
              id: extratoId,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              contaId: contaId,
              nomeArquivo: nomeArquivo,
              formato: lido.formato,
              hashArquivo: hash,
              inicio: Value(lido.inicio),
              fim: Value(lido.fim),
              saldoFinal: Value(lido.saldoFinal),
              saldoFinalEm: Value(lido.saldoFinalEm),
              quantidade: Value(aGravar.length),
              repetidas: Value(repetidas),
            ),
          );
      await _criado(_tabExtrato, extratoId, executorId);
      final novas = <String>[];
      for (final (:linha, :chave, :duplicidadeDe) in aGravar) {
        final l = linha;
        final id = novoId();
        await _db
            .into(_db.extratoTransacoes)
            .insert(
              ExtratoTransacoesCompanion.insert(
                id: id,
                criadoEm: agora,
                atualizadoEm: agora,
                criadoPor: Value(executorId),
                atualizadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
                extratoId: extratoId,
                contaId: contaId,
                data: soData(l.data),
                descricao: l.descricao,
                identificacao: Value(l.identificacao),
                tipo: l.entrada ? 'ENTRADA' : 'SAIDA',
                valor: l.valor.abs(),
                saldo: Value(l.saldo),
                chave: chave,
                situacao: SituacaoTransacao.naoIdentificada.codigo,
                duplicidadeDe: Value(duplicidadeDe),
              ),
            );
        novas.add(id);
      }
      var comSugestao = 0;
      for (final id in novas) {
        if ((await _candidatos(id)).isNotEmpty) {
          comSugestao++;
          await _mudarSituacao(id, SituacaoTransacao.pendente, executorId);
        }
      }
      return ResultadoImportacaoExtrato(
        extratoId: extratoId,
        novas: novas.length,
        repetidas: repetidas,
        comSugestao: comSugestao,
      );
    });
  }

  /// Arquivos já importados da conta (mais novos primeiro).
  Future<List<ExtratoImportadoRow>> extratosImportados(
    String executorId,
    String contaId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    return (_db.select(_db.extratosImportados)
          ..where((e) => e.contaId.equals(contaId) & e.excluidoEm.isNull())
          ..orderBy([(e) => OrderingTerm.desc(e.criadoEm)]))
        .get();
  }

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  /// Movimentações da conta no período [inicio, fim), com saldo e resumo.
  Future<ExtratoDaConta> extratoDaConta(
    String executorId,
    String contaId,
    DateTime inicio,
    DateTime fim, {
    SituacaoTransacao? situacao,
    bool? soEntradas,
    String texto = '',
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    final todas =
        await (_db.select(_db.extratoTransacoes)
              ..where((t) => t.contaId.equals(contaId) & t.excluidoEm.isNull())
              ..orderBy([
                (t) => OrderingTerm.asc(t.data),
                (t) => OrderingTerm.asc(t.criadoEm),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    final saldos = await _saldosCorridos(contaId, todas);
    final ativas = await _conciliacoesAtivas([for (final t in todas) t.id]);
    final ligacoes = await _descricoesLigadas(ativas.values.expand((c) => c));

    int? saldoAntes;
    var entradas = 0, saidas = 0, qtd = 0;
    var conc = 0, pend = 0, naoId = 0, sem = 0, div = 0;
    int? saldoFim;
    final linhas = <LinhaExtratoConta>[];
    final busca = _semAcentoMin(texto.trim());
    for (var i = 0; i < todas.length; i++) {
      final t = todas[i];
      if (t.data.isBefore(inicio)) {
        saldoAntes = saldos[i];
        continue;
      }
      if (!t.data.isBefore(fim)) break;
      if (i == 0 || todas[i - 1].data.isBefore(inicio)) {
        final s = saldos[i];
        saldoAntes ??= s == null
            ? null
            : s - (t.tipo == 'ENTRADA' ? t.valor : -t.valor);
      }
      saldoFim = saldos[i];
      final sit = SituacaoTransacao.doCodigo(t.situacao);
      final cs = ativas[t.id] ?? const <ConciliacaoRow>[];
      final diferenca = cs.fold(0, (s, c) => s + c.diferenca);
      qtd++;
      if (t.tipo == 'ENTRADA') {
        entradas += t.valor;
      } else {
        saidas += t.valor;
      }
      switch (sit) {
        case SituacaoTransacao.conciliada:
          conc++;
          if (diferenca != 0) div++;
        case SituacaoTransacao.pendente:
          pend++;
        case SituacaoTransacao.naoIdentificada:
          naoId++;
        case SituacaoTransacao.semEfeito:
          sem++;
      }
      if (situacao != null && sit != situacao) continue;
      if (soEntradas != null && (t.tipo == 'ENTRADA') != soEntradas) continue;
      final ligados = [for (final c in cs) ?ligacoes[c.id]];
      final ligado = ligados.isEmpty
          ? null
          : ligados.map((x) => x.$1).join(' + ');
      if (busca.isNotEmpty &&
          !_semAcentoMin(
            '${t.descricao} ${t.identificacao ?? ''} ${ligado ?? ''}',
          ).contains(busca)) {
        continue;
      }
      linhas.add(
        LinhaExtratoConta(
          transacao: t,
          situacao: sit,
          saldo: saldos[i],
          ligadoA: ligado,
          lancamentoId: ligados.length == 1 ? ligados.single.$2 : null,
          diferenca: diferenca,
        ),
      );
    }
    return ExtratoDaConta(
      linhas,
      ResumoExtrato(
        saldoInicial: saldoAntes,
        entradas: entradas,
        saidas: saidas,
        saldoFinal: qtd == 0 ? saldoAntes : saldoFim,
        quantidade: qtd,
        conciliadas: conc,
        pendentes: pend,
        naoIdentificadas: naoId,
        semEfeito: sem,
        comDivergencia: div,
      ),
    );
  }

  /// Possíveis correspondências no sistema para a movimentação, da mais
  /// provável para a menos. Só sugere: quem confirma é o administrador.
  Future<List<CandidatoConciliacao>> candidatosConciliacao(
    String executorId,
    String transacaoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    return _candidatos(transacaoId);
  }

  // -------------------------------------------------------------------------
  // Conciliar
  // -------------------------------------------------------------------------

  /// Confirma a correspondência. Se for uma parcela em aberto, registra o
  /// pagamento/recebimento com a data e a conta do extrato (sem criar outro
  /// lançamento).
  Future<void> conciliar(
    String executorId,
    String transacaoId,
    CandidatoConciliacao c,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _db.transaction(() => _conciliar(executorId, transacaoId, c));
  }

  /// Agilidade: confirma de uma vez as sugestões seguras (uma só
  /// correspondência, mesmo valor, data muito próxima e o nome ou CPF/CNPJ
  /// no extrato) do período.
  Future<int> conciliarSugestoesSeguras(
    String executorId,
    String contaId,
    DateTime inicio,
    DateTime fim,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    return _db.transaction(() async {
      final pend =
          await (_db.select(_db.extratoTransacoes)..where(
                (t) =>
                    t.contaId.equals(contaId) &
                    t.excluidoEm.isNull() &
                    t.situacao.equals(SituacaoTransacao.pendente.codigo) &
                    t.data.isBiggerOrEqualValue(inicio) &
                    t.data.isSmallerThanValue(fim),
              ))
              .get();
      final escolhas = <String, CandidatoConciliacao>{};
      final disputas = <String, int>{};
      for (final t in pend) {
        final seguras = [
          for (final c in await _candidatos(t.id))
            if (c.segura) c,
        ];
        for (final c in seguras) {
          disputas[c.id] = (disputas[c.id] ?? 0) + 1;
        }
        if (seguras.length == 1) escolhas[t.id] = seguras.single;
      }
      var n = 0;
      for (final MapEntry(key: id, value: c) in escolhas.entries) {
        // Duas movimentações disputam o mesmo registro: o administrador
        // decide.
        if (disputas[c.id]! > 1) continue;
        await _conciliar(executorId, id, c);
        n++;
      }
      return n;
    });
  }

  /// Movimentação sem correspondência: lança a receita/despesa já paga
  /// (com a data, o valor e a conta do extrato) e concilia. A
  /// classificação vem do administrador: o sistema não inventa finalidade.
  /// Se o cliente tem fatura em aberto com esse valor, avisa
  /// ([FaturaEmAberto]) em vez de criar outra receita, a não ser com
  /// [mesmoComFatura].
  Future<String> lancarDaTransacao(
    String executorId,
    String transacaoId,
    DadosLancamento d, {
    bool mesmoComFatura = false,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _permissoes.exigir(executorId, P.financeiroLancar);
    return _db.transaction(() async {
      final t = await _transacao(transacaoId);
      if (t.situacao == SituacaoTransacao.conciliada.codigo) {
        throw ErroRegra('Esta movimentação já está conciliada.');
      }
      final entrada = t.tipo == 'ENTRADA';
      if ((d.tipo == TipoLancamento.receita) != entrada) {
        throw ErroRegra(
          entrada
              ? 'Entrada no banco só pode virar receita.'
              : 'Saída do banco só pode virar despesa.',
        );
      }
      if (entrada && !mesmoComFatura && d.clienteId != null) {
        for (final f in await _faturasEmAberto(clienteId: d.clienteId)) {
          if (f.saldo == t.valor) throw FaturaEmAberto(f);
        }
      }
      final ids = await _registrar(
        executorId,
        DadosLancamento(
          tipo: d.tipo,
          descricao: d.descricao,
          categoriaId: d.categoriaId,
          subcategoriaId: d.subcategoriaId,
          classificacao: d.classificacao,
          valorTotal: t.valor,
          dataOperacao: t.data,
          competencia: d.competencia,
          formaPagamentoId: d.formaPagamentoId,
          contaId: t.contaId,
          clienteId: d.clienteId,
          fornecedorId: d.fornecedorId,
          servicoId: d.servicoId,
          finalidade: d.finalidade,
          observacoes: d.observacoes,
          responsavelId: d.responsavelId,
          pagoEm: t.data,
          origem: OrigemLancamento.extrato,
        ),
      );
      final parcela = await (_db.select(
        _db.lancamentoParcelas,
      )..where((p) => p.lancamentoId.equals(ids.first))).getSingle();
      final baixa = await (_db.select(
        _db.baixas,
      )..where((b) => b.parcelaId.equals(parcela.id))).getSingle();
      await _ligar(
        executorId,
        t,
        baixaId: baixa.id,
        baixaCriada: true,
        diferenca: 0,
      );
      return ids.first;
    });
  }

  /// Transferência entre contas próprias, tarifa já lançada de outro jeito
  /// etc.: fica registrada como "sem efeito", com o motivo.
  Future<void> marcarSemEfeito(
    String executorId,
    String transacaoId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final t = await _transacao(transacaoId);
      if (t.situacao == SituacaoTransacao.conciliada.codigo) {
        throw ErroRegra('Desfaça a conciliação antes.');
      }
      await _anotar(t, executorId, 'Sem efeito: ${motivo.trim()}');
      await _mudarSituacao(t.id, SituacaoTransacao.semEfeito, executorId);
    });
  }

  /// Desfaz a conciliação (fica guardada como desfeita, com o motivo). O
  /// recebimento que nasceu dela é estornado e a fatura reabre; o que já
  /// estava lançado à mão continua valendo. A linha do banco permanece.
  Future<void> desfazerConciliacao(
    String executorId,
    String transacaoId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final t = await _transacao(transacaoId);
      final agora = _agora();
      final ativas =
          await (_db.select(_db.conciliacoes)..where(
                (c) => c.transacaoId.equals(t.id) & c.desfeitaEm.isNull(),
              ))
              .get();
      for (final c in ativas) {
        await (_db.update(
          _db.conciliacoes,
        )..where((x) => x.id.equals(c.id))).write(
          ConciliacoesCompanion(
            desfeitaEm: Value(agora),
            desfeitaPor: Value(executorId),
            motivoDesfazer: Value(motivo.trim()),
            atualizadoEm: Value(agora),
            atualizadoPor: Value(executorId),
            versao: Value(c.versao + 1),
          ),
        );
        await _auditoria.registrarAlteracoes(
          tabela: _tabConciliacao,
          registroId: c.id,
          antes: {'desfeita_em': null},
          depois: {
            'desfeita_em': agora.toIso8601String(),
            'motivo_desfazer': motivo.trim(),
          },
          usuarioId: executorId,
          dispositivoId: dispositivoId,
        );
        if (c.baixaCriada && c.baixaId != null) {
          await _desfazerBaixaDaConciliacao(executorId, c.baixaId!, motivo);
        }
      }
      await _esquecerDaTransacao(executorId, t.id, motivo);
      final volta = (await _candidatos(t.id)).isEmpty
          ? SituacaoTransacao.naoIdentificada
          : SituacaoTransacao.pendente;
      await _mudarSituacao(t.id, volta, executorId);
    });
  }

  /// Volta uma movimentação "sem efeito" para a conferência.
  Future<void> voltarParaConferencia(
    String executorId,
    String transacaoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _db.transaction(() async {
      final t = await _transacao(transacaoId);
      if (t.situacao != SituacaoTransacao.semEfeito.codigo) return;
      final volta = (await _candidatos(t.id)).isEmpty
          ? SituacaoTransacao.naoIdentificada
          : SituacaoTransacao.pendente;
      await _mudarSituacao(t.id, volta, executorId);
    });
  }

  /// Onde o lançamento aparece no extrato (vazio = ainda não conciliado).
  Future<List<ConciliacaoDoLancamento>> conciliacoesDoLancamento(
    String executorId,
    String lancamentoId,
  ) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroConciliar]);
    final parcelas = await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.lancamentoId.equals(lancamentoId))).get();
    if (parcelas.isEmpty) return const [];
    final baixas = await (_db.select(
      _db.baixas,
    )..where((b) => b.parcelaId.isIn([for (final p in parcelas) p.id]))).get();
    final idsBaixa = [for (final b in baixas) b.id];
    final idsFatura = {
      for (final b in baixas)
        if (b.pagamentoFaturaId != null) b.pagamentoFaturaId!,
    };
    final concs =
        await (_db.select(_db.conciliacoes)..where(
              (c) =>
                  c.desfeitaEm.isNull() &
                  (c.baixaId.isIn(idsBaixa) |
                      c.pagamentoFaturaId.isIn(idsFatura.toList())),
            ))
            .get();
    final r = <ConciliacaoDoLancamento>[];
    for (final c in concs) {
      final t = await _transacao(c.transacaoId);
      final conta = await _contaExtrato(t.contaId);
      r.add(
        ConciliacaoDoLancamento(
          data: t.data,
          descricao: t.descricao,
          valor: t.valor,
          conta: conta.nome,
        ),
      );
    }
    return r;
  }

  /// Para cada conta com extrato que informa o saldo: saldo do banco no
  /// último extrato e o saldo registrado no sistema na mesma data.
  Future<List<SaldoConferido>> saldosConferidos(String executorId) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroConciliar]);
    final contas = await (_db.select(
      _db.contasFinanceiras,
    )..where((c) => c.excluidoEm.isNull() & c.ativa.equals(true))).get();
    final r = <SaldoConferido>[];
    for (final c in contas) {
      final ultimo =
          await (_db.select(_db.extratosImportados)
                ..where(
                  (e) =>
                      e.contaId.equals(c.id) &
                      e.excluidoEm.isNull() &
                      e.saldoFinal.isNotNull() &
                      e.saldoFinalEm.isNotNull(),
                )
                ..orderBy([(e) => OrderingTerm.desc(e.saldoFinalEm)])
                ..limit(1))
              .getSingleOrNull();
      if (ultimo == null) continue;
      r.add(
        SaldoConferido(
          conta: c,
          saldoBanco: ultimo.saldoFinal!,
          em: ultimo.saldoFinalEm!,
          saldoSistema: await _saldoSistemaAte(c, ultimo.saldoFinalEm!),
        ),
      );
    }
    return r;
  }

  // -------------------------------------------------------------------------
  // Internos
  // -------------------------------------------------------------------------

  Future<ContaFinanceiraRow> _contaExtrato(String contaId) async {
    final c = await (_db.select(
      _db.contasFinanceiras,
    )..where((x) => x.id.equals(contaId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Conta não encontrada.');
    }
    return c;
  }

  Future<ExtratoTransacaoRow> _transacao(String id) async {
    final t = await (_db.select(
      _db.extratoTransacoes,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (t == null) throw ErroRegra('Movimentação não encontrada.');
    return t;
  }

  /// Chave de cada linha: o código do banco ou, sem ele, data + valor +
  /// descrição + ordem entre linhas idênticas do mesmo arquivo.
  List<String> _chaves(String contaId, List<LinhaExtrato> linhas) {
    final vistos = <String, int>{};
    return [
      for (final l in linhas)
        if (l.codigoBanco case final c? when c.trim().isNotEmpty)
          () {
            // Código repetido no mesmo arquivo: a 2ª ganha um número.
            final base = '$contaId|B|${c.trim()}';
            final n = vistos[base] = (vistos[base] ?? 0) + 1;
            return n == 1 ? base : '$base|$n';
          }()
        else
          () {
            final base =
                '$contaId|${_dataBr(l.data)}|${l.valor}|'
                '${_semAcentoMin(l.descricao)}';
            final n = vistos[base] = (vistos[base] ?? 0) + 1;
            return '$base|$n';
          }(),
    ];
  }

  Future<Map<String, ExtratoTransacaoRow>> _porChave(
    List<String> chaves,
  ) async {
    final r = <String, ExtratoTransacaoRow>{};
    for (var i = 0; i < chaves.length; i += 500) {
      final lote = chaves.sublist(
        i,
        i + 500 > chaves.length ? chaves.length : i + 500,
      );
      for (final t in await (_db.select(
        _db.extratoTransacoes,
      )..where((t) => t.chave.isIn(lote))).get()) {
        r[t.chave] = t;
      }
    }
    return r;
  }

  /// As linhas do arquivo que ainda não estão no sistema. OFX e CSV do mesmo
  /// período têm chaves diferentes: mesmo dia, mesmo valor e texto parecido
  /// é a mesma movimentação; com texto diferente entra, mas marcada como
  /// possível repetição para o administrador decidir.
  Future<List<({LinhaExtrato linha, String chave, String? duplicidadeDe})>>
  _separarNovas(String contaId, List<LinhaExtrato> linhas) async {
    if (linhas.isEmpty) return const [];
    bool mesma(LinhaExtrato l, ExtratoTransacaoRow t) =>
        t.valor == l.valor.abs() &&
        (t.tipo == 'ENTRADA') == l.entrada &&
        t.data.isAtSameMomentAs(soData(l.data));

    var chaves = _chaves(contaId, linhas);
    // Há banco que reaproveita o código em outro arquivo: com data ou valor
    // diferente, é outra movimentação.
    final antes = await _porChave(chaves);
    chaves = [
      for (final (i, c) in chaves.indexed)
        antes[c] == null || mesma(linhas[i], antes[c]!)
            ? c
            : '$c|${_dataBr(linhas[i].data)}|${linhas[i].valor}',
    ];
    final existentes = await _porChave(chaves);

    var de = linhas.first.data, ate = de;
    for (final l in linhas) {
      if (l.data.isBefore(de)) de = l.data;
      if (l.data.isAfter(ate)) ate = l.data;
    }
    bool comCodigo(String chave) => chave.startsWith('$contaId|B|');
    final usadas = {for (final t in existentes.values) t.id};
    final outras =
        (await (_db.select(_db.extratoTransacoes)
                  ..where(
                    (t) =>
                        t.contaId.equals(contaId) &
                        t.excluidoEm.isNull() &
                        t.data.isBiggerOrEqualValue(soData(de)) &
                        t.data.isSmallerOrEqualValue(soData(ate)),
                  )
                  ..orderBy([(t) => OrderingTerm.asc(t.id)]))
                .get())
            .where((t) => !usadas.contains(t.id))
            .toList();

    final pendentes = [
      for (final (i, l) in linhas.indexed)
        if (!existentes.containsKey(chaves[i])) (l, chaves[i]),
    ];
    final repetidas = <String>{};
    final suspeitas = <String, String>{};
    // Primeiro as parecidas, depois as que só têm dia e valor iguais.
    for (final parecidas in [true, false]) {
      for (final (l, chave) in pendentes) {
        if (repetidas.contains(chave)) continue;
        final i = outras.indexWhere(
          (t) =>
              mesma(l, t) &&
              comCodigo(t.chave) != comCodigo(chave) &&
              (!parecidas || _mesmoTexto(l, t)),
        );
        if (i < 0) continue;
        final t = outras.removeAt(i);
        if (parecidas) {
          repetidas.add(chave);
        } else {
          suspeitas[chave] = t.id;
        }
      }
    }
    return [
      for (final (l, chave) in pendentes)
        if (!repetidas.contains(chave))
          (linha: l, chave: chave, duplicidadeDe: suspeitas[chave]),
    ];
  }

  /// O texto das duas linhas fala da mesma pessoa ou operação?
  static bool _mesmoTexto(LinhaExtrato l, ExtratoTransacaoRow t) {
    if (_semAcentoMin(l.descricao) == _semAcentoMin(t.descricao)) return true;
    final a = _nomesDoExtrato(l.descricao);
    final b = _nomesDoExtrato(t.descricao);
    if (a.isEmpty || b.isEmpty) return false;
    final comuns = a.intersection(b).length;
    final menor = a.length < b.length ? a.length : b.length;
    return comuns == menor || comuns >= 2;
  }

  Future<void> _mudarSituacao(
    String transacaoId,
    SituacaoTransacao s,
    String executorId,
  ) async {
    final t = await _transacao(transacaoId);
    if (t.situacao == s.codigo) return;
    await (_db.update(
      _db.extratoTransacoes,
    )..where((x) => x.id.equals(transacaoId))).write(
      ExtratoTransacoesCompanion(
        situacao: Value(s.codigo),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(t.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabTransacao,
      registroId: transacaoId,
      antes: {'situacao': t.situacao},
      depois: {'situacao': s.codigo},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<void> _anotar(
    ExtratoTransacaoRow t,
    String executorId,
    String texto,
  ) async {
    final obs = [
      if ((t.observacoes ?? '').isNotEmpty) t.observacoes!,
      '${_dataBr(_agora())}: $texto',
    ].join('\n');
    await (_db.update(_db.extratoTransacoes)..where((x) => x.id.equals(t.id)))
        .write(ExtratoTransacoesCompanion(observacoes: Value(obs)));
  }

  Future<Map<String, List<ConciliacaoRow>>> _conciliacoesAtivas(
    List<String> transacoes,
  ) async {
    final r = <String, List<ConciliacaoRow>>{};
    for (var i = 0; i < transacoes.length; i += 500) {
      final lote = transacoes.sublist(
        i,
        i + 500 > transacoes.length ? transacoes.length : i + 500,
      );
      for (final c
          in await (_db.select(
                _db.conciliacoes,
              )..where((c) => c.transacaoId.isIn(lote) & c.desfeitaEm.isNull()))
              .get()) {
        (r[c.transacaoId] ??= []).add(c);
      }
    }
    return r;
  }

  /// Para cada conciliação: (texto do que foi ligado, id do lançamento).
  Future<Map<String, (String, String?)>> _descricoesLigadas(
    Iterable<ConciliacaoRow> concs,
  ) async {
    final r = <String, (String, String?)>{};
    for (final c in concs) {
      if (c.baixaId != null) {
        final b = await (_db.select(
          _db.baixas,
        )..where((x) => x.id.equals(c.baixaId!))).getSingleOrNull();
        if (b == null) continue;
        final p = await _parcela(b.parcelaId);
        final l = await _lancamento(p.lancamentoId);
        r[c.id] = (
          '${l.numero == null ? '' : '${formatarNumeroLancamento(l.numero!)} · '}'
              '${l.descricao}',
          l.id,
        );
      } else if (c.pagamentoFaturaId != null) {
        final pf = await (_db.select(
          _db.pagamentosFatura,
        )..where((x) => x.id.equals(c.pagamentoFaturaId!))).getSingleOrNull();
        if (pf == null) continue;
        final f = await (_db.select(
          _db.faturasCartao,
        )..where((x) => x.id.equals(pf.faturaId))).getSingle();
        final cartao = await (_db.select(
          _db.cartoesCredito,
        )..where((x) => x.id.equals(f.cartaoId))).getSingle();
        r[c.id] = (
          'Pagamento da fatura ${mesAno(f.referencia)} · ${cartao.nome}',
          null,
        );
      }
    }
    return r;
  }

  /// Saldo após cada movimentação: o informado pelo banco na linha ou,
  /// sem ele, calculado a partir do saldo final do extrato mais recente.
  Future<List<int?>> _saldosCorridos(
    String contaId,
    List<ExtratoTransacaoRow> ts,
  ) async {
    final r = List<int?>.filled(ts.length, null);
    int v(int i) => ts[i].tipo == 'ENTRADA' ? ts[i].valor : -ts[i].valor;
    // Âncora: o saldo final do último extrato que informa saldo.
    final ancora =
        await (_db.select(_db.extratosImportados)
              ..where(
                (e) =>
                    e.contaId.equals(contaId) &
                    e.excluidoEm.isNull() &
                    e.saldoFinal.isNotNull() &
                    e.saldoFinalEm.isNotNull(),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.saldoFinalEm)])
              ..limit(1))
            .getSingleOrNull();
    if (ancora != null && ts.isNotEmpty) {
      final dia = soData(ancora.saldoFinalEm!);
      var k = -1;
      for (var i = 0; i < ts.length; i++) {
        if (!ts[i].data.isAfter(dia)) k = i;
      }
      if (k >= 0) {
        r[k] = ancora.saldoFinal;
        for (var i = k - 1; i >= 0; i--) {
          r[i] = r[i + 1]! - v(i + 1);
        }
        for (var i = k + 1; i < ts.length; i++) {
          r[i] = r[i - 1]! + v(i);
        }
      } else {
        // Todas as movimentações são depois da data do saldo.
        var s = ancora.saldoFinal!;
        for (var i = 0; i < ts.length; i++) {
          s += v(i);
          r[i] = s;
        }
      }
    }
    // O saldo informado na própria linha (CSV) vale mais.
    for (var i = 0; i < ts.length; i++) {
      if (ts[i].saldo != null) r[i] = ts[i].saldo;
    }
    return r;
  }

  Future<int> _saldoSistemaAte(ContaFinanceiraRow c, DateTime dia) async {
    final ate = DateTime(dia.year, dia.month, dia.day + 1);
    final baixas =
        await (_db.select(_db.baixas)..where(
              (b) =>
                  b.contaId.equals(c.id) &
                  b.estornadaEm.isNull() &
                  b.excluidoEm.isNull() &
                  b.data.isSmallerThanValue(ate),
            ))
            .get();
    var s = c.saldoInicial;
    for (final b in baixas) {
      if (c.saldoInicialEm != null && b.data.isBefore(c.saldoInicialEm!)) {
        continue;
      }
      final p = await _parcela(b.parcelaId);
      final l = await _lancamento(p.lancamentoId);
      if (l.canceladoEm != null) continue;
      s += l.tipo == TipoLancamento.receita.codigo ? b.valor : -b.valor;
    }
    return s;
  }

  Future<List<CandidatoConciliacao>> _candidatos(String transacaoId) async {
    final t = await _transacao(transacaoId);
    final entrada = t.tipo == 'ENTRADA';
    final tipoLanc = entrada
        ? TipoLancamento.receita.codigo
        : TipoLancamento.despesa.codigo;
    final palavras = _palavras(t.descricao);
    final r = <CandidatoConciliacao>[];

    // Já ligados a alguma movimentação (não oferecer de novo).
    final ativas = await (_db.select(
      _db.conciliacoes,
    )..where((c) => c.desfeitaEm.isNull())).get();
    final baixasUsadas = {for (final c in ativas) ?c.baixaId};
    final faturasUsadas = {for (final c in ativas) ?c.pagamentoFaturaId};

    int pontos(DateTime d, String texto, String? contaId) {
      final dias = d.difference(t.data).inDays.abs();
      var p = 100 - dias * 6;
      if (contaId == t.contaId) p += 5;
      final outras = _palavras(texto);
      if (palavras.intersection(outras).isNotEmpty) p += 10;
      return p;
    }

    Future<String?> detalheDe(LancamentoRow l) async {
      final partes = <String>[];
      if (l.clienteId != null) {
        final c = await (_db.select(
          _db.clientes,
        )..where((x) => x.id.equals(l.clienteId!))).getSingleOrNull();
        if (c != null) partes.add(c.nome);
      }
      if (l.fornecedorId != null) {
        final f = await (_db.select(
          _db.fornecedores,
        )..where((x) => x.id.equals(l.fornecedorId!))).getSingleOrNull();
        if (f != null) partes.add(f.nome);
      }
      if (l.servicoId != null) {
        final s = await (_db.select(
          _db.servicos,
        )..where((x) => x.id.equals(l.servicoId!))).getSingleOrNull();
        if (s?.numeroOs != null) partes.add(formatarNumeroOs(s!.numeroOs));
      }
      return partes.isEmpty ? null : partes.join(' · ');
    }

    final textoBanco = '${t.descricao} ${t.identificacao ?? ''}';

    /// O extrato identifica o cliente ou fornecedor do lançamento? Sem
    /// nenhum dos dois, vale a descrição.
    Future<bool> identifica(LancamentoRow l) async {
      if (l.clienteId != null) {
        final c = await (_db.select(
          _db.clientes,
        )..where((x) => x.id.equals(l.clienteId!))).getSingleOrNull();
        return c != null && extratoIdentifica(textoBanco, c.nome, c.documento);
      }
      if (l.fornecedorId != null) {
        final f = await (_db.select(
          _db.fornecedores,
        )..where((x) => x.id.equals(l.fornecedorId!))).getSingleOrNull();
        return f != null && extratoIdentifica(textoBanco, f.nome, f.documento);
      }
      return palavras
          .difference(_palavrasGenericas)
          .intersection(_palavras(l.descricao))
          .isNotEmpty;
    }

    final ini = t.data.subtract(const Duration(days: 7));
    final fim = t.data.add(const Duration(days: 8));

    // 1. Pagamentos/recebimentos já registrados (mesmo valor, ±7 dias).
    final baixas =
        await (_db.select(_db.baixas)..where(
              (b) =>
                  b.valor.equals(t.valor) &
                  b.estornadaEm.isNull() &
                  b.excluidoEm.isNull() &
                  b.pagamentoFaturaId.isNull() &
                  b.data.isBiggerOrEqualValue(ini) &
                  b.data.isSmallerThanValue(fim) &
                  (b.contaId.isNull() | b.contaId.equals(t.contaId)),
            ))
            .get();
    for (final b in baixas) {
      if (baixasUsadas.contains(b.id)) continue;
      final p = await _parcela(b.parcelaId);
      final l = await _lancamento(p.lancamentoId);
      if (l.tipo != tipoLanc || l.canceladoEm != null) continue;
      final texto = [l.descricao, ?await detalheDe(l)].join(' ');
      r.add(
        CandidatoConciliacao(
          tipo: TipoCandidato.baixa,
          id: b.id,
          descricao: l.descricao,
          data: b.data,
          valor: b.valor,
          pontos: pontos(b.data, texto, b.contaId),
          identificado: await identifica(l),
          detalhe: await detalheDe(l),
          lancamentoId: l.id,
        ),
      );
    }

    // 2. Parcelas em aberto em que falta este valor (vencimento até 15
    // dias; com o nome ou CPF/CNPJ no extrato, atrasadas até um ano).
    final parcelas =
        await (_db.select(_db.lancamentoParcelas)..where(
              (p) =>
                  p.excluidoEm.isNull() &
                  p.faturaId.isNull() &
                  (p.valor - p.valorPago).equals(t.valor) &
                  p.vencimento.isBiggerOrEqualValue(
                    t.data.subtract(const Duration(days: 365)),
                  ) &
                  p.vencimento.isSmallerThanValue(
                    t.data.add(const Duration(days: 16)),
                  ),
            ))
            .get();
    for (final p in parcelas) {
      final l = await _lancamento(p.lancamentoId);
      if (l.tipo != tipoLanc ||
          l.canceladoEm != null ||
          l.aprovacao == AprovacaoLancamento.recusado.codigo) {
        continue;
      }
      final identificado = await identifica(l);
      if (!identificado && t.data.difference(p.vencimento).inDays > 15) {
        continue;
      }
      final texto = [l.descricao, ?await detalheDe(l)].join(' ');
      // Em aberto e longe do vencimento: menos certo.
      r.add(
        CandidatoConciliacao(
          tipo: TipoCandidato.parcela,
          id: p.id,
          descricao: l.descricao,
          data: p.vencimento,
          valor: t.valor,
          pontos:
              pontos(p.vencimento, texto, l.contaId) -
              (p.vencimento.difference(t.data).inDays.abs() > 3 ? 10 : 0),
          identificado: identificado,
          detalhe: await detalheDe(l),
          lancamentoId: l.id,
        ),
      );
    }

    // 3. Pagamentos de fatura (só saídas).
    if (!entrada) {
      final pfs =
          await (_db.select(_db.pagamentosFatura)..where(
                (f) =>
                    f.valor.equals(t.valor) &
                    f.estornadoEm.isNull() &
                    f.excluidoEm.isNull() &
                    f.data.isBiggerOrEqualValue(ini) &
                    f.data.isSmallerThanValue(fim) &
                    (f.contaId.isNull() | f.contaId.equals(t.contaId)),
              ))
              .get();
      for (final pf in pfs) {
        if (faturasUsadas.contains(pf.id)) continue;
        final f = await (_db.select(
          _db.faturasCartao,
        )..where((x) => x.id.equals(pf.faturaId))).getSingle();
        final cartao = await (_db.select(
          _db.cartoesCredito,
        )..where((x) => x.id.equals(f.cartaoId))).getSingle();
        r.add(
          CandidatoConciliacao(
            tipo: TipoCandidato.fatura,
            id: pf.id,
            descricao: 'Pagamento da fatura ${mesAno(f.referencia)}',
            data: pf.data,
            valor: pf.valor,
            pontos: pontos(pf.data, 'fatura cartao ${cartao.nome}', pf.contaId),
            identificado: palavras
                .intersection(_palavras('fatura cartao ${cartao.nome}'))
                .isNotEmpty,
            detalhe: cartao.nome,
          ),
        );
      }
    }
    r.sort((a, b) => b.pontos.compareTo(a.pontos));
    return r;
  }

  Future<void> _conciliar(
    String executorId,
    String transacaoId,
    CandidatoConciliacao c,
  ) async {
    final t = await _transacao(transacaoId);
    if (t.situacao == SituacaoTransacao.conciliada.codigo) {
      throw ErroRegra('Esta movimentação já está conciliada.');
    }
    final validos = await _candidatos(transacaoId);
    if (!validos.any((x) => x.tipo == c.tipo && x.id == c.id)) {
      throw ErroRegra(
        'Este registro não corresponde mais à movimentação (já foi '
        'conciliado ou mudou). Atualize a tela.',
      );
    }
    switch (c.tipo) {
      case TipoCandidato.baixa:
        final b = await (_db.select(
          _db.baixas,
        )..where((x) => x.id.equals(c.id))).getSingle();
        if (b.contaId == null) {
          // O extrato mostra de que conta saiu: completa o pagamento.
          await (_db.update(_db.baixas)..where((x) => x.id.equals(b.id))).write(
            BaixasCompanion(
              contaId: Value(t.contaId),
              atualizadoEm: Value(_agora()),
              atualizadoPor: Value(executorId),
              versao: Value(b.versao + 1),
            ),
          );
          await _auditoria.registrarAlteracoes(
            tabela: ServicoFinanceiro._tabBaixa,
            registroId: b.id,
            antes: {'conta_id': null},
            depois: {'conta_id': t.contaId},
            usuarioId: executorId,
            dispositivoId: dispositivoId,
          );
        }
        await _ligar(
          executorId,
          t,
          baixaId: b.id,
          diferenca: t.valor - b.valor,
        );
      case TipoCandidato.parcela:
        final id = await _baixar(
          executorId,
          c.id,
          DadosBaixa(
            data: t.data,
            valor: t.valor,
            contaId: t.contaId,
            observacoes: 'Conciliado com o extrato: ${t.descricao}',
          ),
        );
        await _ligar(
          executorId,
          t,
          baixaId: id,
          baixaCriada: true,
          diferenca: 0,
        );
      case TipoCandidato.fatura:
        final pf = await (_db.select(
          _db.pagamentosFatura,
        )..where((x) => x.id.equals(c.id))).getSingle();
        await _ligar(
          executorId,
          t,
          pagamentoFaturaId: pf.id,
          diferenca: t.valor - pf.valor,
        );
    }
  }

  Future<void> _ligar(
    String executorId,
    ExtratoTransacaoRow t, {
    String? baixaId,
    String? pagamentoFaturaId,
    bool baixaCriada = false,
    required int diferenca,
  }) async {
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.conciliacoes)
        .insert(
          ConciliacoesCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            transacaoId: t.id,
            baixaId: Value(baixaId),
            pagamentoFaturaId: Value(pagamentoFaturaId),
            baixaCriada: Value(baixaCriada),
            diferenca: Value(diferenca),
          ),
        );
    await _criado(_tabConciliacao, id, executorId);
    await _mudarSituacao(t.id, SituacaoTransacao.conciliada, executorId);
  }
}

/// O texto do extrato traz o CPF/CNPJ ou o nome da pessoa? Com nome de
/// duas ou mais palavras, pelo menos duas precisam aparecer (só "Silva"
/// não identifica ninguém).
bool extratoIdentifica(String textoBanco, String nome, String? documento) {
  final doc = (documento ?? '').replaceAll(RegExp(r'\D'), '');
  // Pontuação de CPF/CNPJ fora, para achar 123.456.789-09 e 12345678909.
  final semPontos = textoBanco.replaceAll(RegExp(r'(?<=\d)[.\-/](?=\d)'), '');
  if (doc.length >= 11 && RegExp('(?<!\\d)$doc(?!\\d)').hasMatch(semPontos)) {
    return true;
  }
  Set<String> nomes(String s) => {
    for (final p in _semAcentoMin(s).split(RegExp(r'[^a-z0-9]+')))
      if (p.length >= 3 && !_ligacoesDeNome.contains(p)) p,
  };
  final doNome = nomes(nome);
  if (doNome.isEmpty) return false;
  final comuns = doNome.intersection(nomes(textoBanco)).length;
  return comuns >= (doNome.length >= 2 ? 2 : 1);
}

const _ligacoesDeNome = {'das', 'dos', 'ltda', 'eireli', 'epp'};

/// Palavras do banco que não dizem quem pagou nem por quê.
const _palavrasGenericas = {
  'recebido',
  'recebida',
  'enviado',
  'enviada',
  'pagamento',
  'pago',
  'compra',
  'debito',
  'credito',
  'cartao',
  'transferencia',
  'transf',
  'deposito',
  'boleto',
};

Set<String> _palavras(String s) => {
  for (final p in _semAcentoMin(s).split(RegExp(r'[^a-z0-9]+')))
    if (p.length >= 4 && !RegExp(r'^\d+$').hasMatch(p)) p,
};

String _semAcentoMin(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
  const para = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = de.indexOf(ch);
    b.write(i >= 0 ? para[i] : ch);
  }
  return b.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _dataBr(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';
