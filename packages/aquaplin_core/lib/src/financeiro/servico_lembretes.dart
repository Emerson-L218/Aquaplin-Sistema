part of 'servico_financeiro.dart';

/// Uma mensalidade em aberto, com o necessário para lembrar o cliente.
class MensalidadeEmAberto {
  MensalidadeEmAberto({
    required this.cliente,
    required this.lancamento,
    required this.parcela,
    required this.atrasada,
    this.ultimoLembrete,
  });

  final ClienteRow cliente;
  final LancamentoRow lancamento;
  final ParcelaRow parcela;

  /// Venceu antes de hoje.
  final bool atrasada;

  /// Quando o lembrete foi aberto pela última vez no WhatsApp.
  final DateTime? ultimoLembrete;

  /// Centavos que ainda faltam receber.
  int get emAberto => parcela.valor - parcela.valorPago;
  bool get pagaEmParte => parcela.valorPago > 0;
}

/// Mensagem pronta para lembrar uma mensalidade pelo WhatsApp. Não depende
/// de tela nem do banco. [valor] é o que falta receber, em centavos.
String mensagemLembretePagamento({
  required String cliente,
  required int valor,
  required DateTime mes,
  required DateTime vencimento,
  required DateTime hoje,
  required String empresa,
  bool pessoaJuridica = false,
  bool pagaEmParte = false,
  String? chavePix,
}) {
  final nome = cliente.trim();
  final chamado = pessoaJuridica ? nome : nome.split(RegExp(r'\s+')).first;
  final dia = soData(vencimento);
  final data =
      '${dia.day.toString().padLeft(2, '0')}/'
      '${dia.month.toString().padLeft(2, '0')}/${dia.year}';
  final quando = dia.isBefore(soData(hoje))
      ? 'venceu em $data'
      : dia == soData(hoje)
      ? 'vence hoje ($data)'
      : 'vence em $data';
  final oQue = pagaEmParte ? 'o restante da mensalidade' : 'a mensalidade';
  final pix = (chavePix ?? '').trim();
  final comoPagar = pix.isEmpty
      ? ' '
      : '\n\nChave Pix para pagamento: $pix\n\n';
  return 'Olá, $chamado! Passando para lembrar que $oQue de '
      '${nomeMes(mes).toLowerCase()}, no valor de ${formatarDinheiro(valor)}, '
      '$quando.${comoPagar}Se já pagou, por favor desconsidere esta mensagem. '
      'Obrigado! $empresa';
}

/// Mensagem que acompanha o PDF da fatura no WhatsApp. O valor é o da
/// fatura (já ajustado), nunca o da mensalidade do cadastro.
String mensagemEnvioFatura(
  FaturaCompleta f,
  String empresa, {
  String? chavePix,
}) {
  final nome = f.cliente.nome.trim();
  final chamado = f.cliente.documento?.length == 14
      ? nome
      : nome.split(RegExp(r'\s+')).first;
  final v = f.fatura.vencimento;
  final pix = (chavePix ?? '').trim();
  final fim = f.saldo == 0
      ? 'Ela já está paga. Obrigado!'
      : '${f.recebido > 0 ? 'Falta pagar ${formatarDinheiro(f.saldo)}. ' : ''}'
            '${pix.isEmpty ? '' : '\n\nChave Pix para pagamento: $pix\n\n'}'
            'Qualquer dúvida, estou à disposição.';
  final qual = f.mensal
      ? 'a fatura de ${nomeMes(f.fatura.competencia).toLowerCase()} da $empresa'
      : 'a fatura da $empresa referente a: '
            '${f.fatura.descricao.trim().replaceAll(RegExp(r'\s*\n\s*'), '; ')}';
  return 'Olá, $chamado! Segue $qual, no valor '
      'de ${formatarDinheiro(f.fatura.valorFinal)}, com vencimento em '
      '${v.day.toString().padLeft(2, '0')}/'
      '${v.month.toString().padLeft(2, '0')}/${v.year}. $fim';
}

/// Lembretes de mensalidade por WhatsApp. O programa só abre a conversa:
/// quem envia é a pessoa, por isso nada muda nos valores nem na situação.
extension LembretesPagamento on ServicoFinanceiro {
  static const _campoLembrete = 'Lembrete por WhatsApp';

  /// Mensalidades do [mes] (competência) que ainda têm valor a receber,
  /// das mais antigas para as mais novas.
  Future<List<MensalidadeEmAberto>> mensalidadesEmAberto(
    String executorId,
    DateTime mes,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    return _mensalidadesEmAberto(
      _db.lancamentos.competencia.equals(inicioDoMes(mes)),
    );
  }

  /// A mensalidade em aberto de um lançamento; nulo quando não é
  /// mensalidade, já foi paga ou foi cancelada.
  Future<MensalidadeEmAberto?> mensalidadeEmAbertoDoLancamento(
    String executorId,
    String lancamentoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    return (await _mensalidadesEmAberto(
      _db.lancamentos.id.equals(lancamentoId),
    )).firstOrNull;
  }

  Future<List<MensalidadeEmAberto>> _mensalidadesEmAberto(
    Expression<bool> filtro,
  ) async {
    final l = _db.lancamentos;
    final p = _db.lancamentoParcelas;
    final c = _db.clientes;
    final linhas =
        await (_db.select(p).join([
                innerJoin(l, l.id.equalsExp(p.lancamentoId)),
                innerJoin(c, c.id.equalsExp(l.clienteId)),
              ])
              ..where(
                filtro &
                    l.origem.equals(OrigemLancamento.mensalidade.codigo) &
                    l.excluidoEm.isNull() &
                    p.excluidoEm.isNull() &
                    l.canceladoEm.isNull() &
                    p.valorPago.isSmallerThan(p.valor),
              )
              ..orderBy([
                OrderingTerm.asc(p.vencimento),
                OrderingTerm.asc(c.indiceBusca),
              ]))
            .get();
    final ids = [for (final r in linhas) r.readTable(l).id];
    final lembretes = <String, DateTime>{
      for (final a
          in await (_db.select(_db.auditoria)
                ..where(
                  (a) =>
                      a.tabela.equals(ServicoFinanceiro._tabLanc) &
                      a.campo.equals(_campoLembrete) &
                      a.registroId.isIn(ids),
                )
                ..orderBy([(a) => OrderingTerm.asc(a.seq)]))
              .get())
        a.registroId: a.registradoEm,
    };
    final hoje = soData(_agora());
    return [
      for (final r in linhas)
        MensalidadeEmAberto(
          cliente: r.readTable(c),
          lancamento: r.readTable(l),
          parcela: r.readTable(p),
          atrasada: r.readTable(p).vencimento.isBefore(hoje),
          ultimoLembrete: lembretes[r.readTable(l).id],
        ),
    ];
  }

  /// Chave Pix que vai na mensagem do lembrete; nula se não informada.
  Future<String?> chavePix(String executorId) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    return _db.lerConfiguracao(ChavesConfig.empresaPix);
  }

  /// Informa, troca ou (em branco) tira a chave Pix. Como decide para onde
  /// vai o dinheiro, só o administrador muda, e fica na auditoria.
  Future<void> salvarChavePix(String executorId, String? chave) async {
    await _permissoes.exigir(executorId, P.configuracoesGerais);
    final nova = textoOuNulo(chave);
    if (nova != null && (nova.length > 77 || nova.contains(RegExp(r'\s')))) {
      throw ErroRegra(
        'Confira a chave Pix: ela não tem espaços e tem no máximo 77 '
        'caracteres.',
      );
    }
    await _db.transaction(() async {
      final antes = await _db.lerConfiguracao(ChavesConfig.empresaPix);
      if (nova == antes) return;
      if (nova == null) {
        await (_db.delete(
          _db.configuracoes,
        )..where((c) => c.chave.equals(ChavesConfig.empresaPix))).go();
      } else {
        await _db
            .into(_db.configuracoes)
            .insertOnConflictUpdate(
              ConfiguracoesCompanion.insert(
                chave: ChavesConfig.empresaPix,
                valor: nova,
                atualizadoEm: _agora(),
              ),
            );
      }
      await _auditoria.registrarAlteracoes(
        tabela: 'configuracoes',
        registroId: ChavesConfig.empresaPix,
        antes: {'valor': antes},
        depois: {'valor': nova},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Guarda no histórico da fatura que ela foi mandada ao cliente.
  Future<void> registrarEnvioFatura(String executorId, String faturaId) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _faturaCliente(faturaId);
    await _auditoria.registrarAlteracoes(
      tabela: FaturasClientes._tabFatura,
      registroId: faturaId,
      antes: const {},
      depois: const {
        'Enviada pelo WhatsApp': 'conversa aberta com a mensagem e o PDF',
      },
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Guarda no histórico do lançamento que a conversa foi aberta.
  Future<void> registrarLembrete(String executorId, String lancamentoId) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _lancamento(lancamentoId);
    await _auditoria.registrarAlteracoes(
      tabela: ServicoFinanceiro._tabLanc,
      registroId: lancamentoId,
      antes: const {},
      depois: const {_campoLembrete: 'conversa aberta com a mensagem pronta'},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }
}
