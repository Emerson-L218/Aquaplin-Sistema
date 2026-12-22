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
  return 'Olá, $chamado! Passando para lembrar que $oQue de '
      '${nomeMes(mes).toLowerCase()}, no valor de ${formatarDinheiro(valor)}, '
      '$quando. Se já pagou, por favor desconsidere esta mensagem. '
      'Obrigado! $empresa';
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
