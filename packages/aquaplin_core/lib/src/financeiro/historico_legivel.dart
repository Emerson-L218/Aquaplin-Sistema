part of 'servico_financeiro.dart';

/// Campos que só interessam ao programa: ficam na auditoria, mas não
/// aparecem no histórico da tela.
const _camposInternos = {
  'chave',
  'chaveOrigem',
  'origemId',
  'recorrenciaId',
  'lancamentoId',
  'mensalidadeId',
  'faturaId',
  'aprovadoPor',
  'canceladoPor',
  'inverno',
  'excluidoEm',
};

const _nomesDosCampos = {
  'numero': 'Número',
  'tipo': 'Tipo',
  'descricao': 'Descrição',
  'categoriaId': 'Categoria',
  'subcategoriaId': 'Subcategoria',
  'classificacao': 'Classificação',
  'origem': 'Origem',
  'responsavelId': 'Responsável',
  'dataOperacao': 'Data',
  'competencia': 'Mês de referência',
  'valorTotal': 'Valor total',
  'valorOriginal': 'Valor original',
  'valorFinal': 'Valor final',
  'valor': 'Valor',
  'valorPago': 'Já recebido/pago',
  'formaPagamentoId': 'Forma de pagamento',
  'contaId': 'Conta',
  'conta_id': 'Conta',
  'clienteId': 'Cliente',
  'fornecedorId': 'Fornecedor',
  'servicoId': 'Ordem de Serviço',
  'cartaoId': 'Cartão',
  'finalidade': 'Finalidade',
  'observacoes': 'Observações',
  'aprovacao': 'Aprovação',
  'aprovadoEm': 'Aprovado em',
  'canceladoEm': 'Cancelado em',
  'canceladaEm': 'Cancelada em',
  'motivoCancelamento': 'Motivo do cancelamento',
  'motivoEstorno': 'Motivo do estorno',
  'motivoDesfazer': 'Motivo de desfazer',
  'motivo_desfazer': 'Motivo de desfazer',
  'desfeita_em': 'Desfeita em',
  'vencimento': 'Vencimento',
  'situacao': 'Situação',
  'quitadaEm': 'Quitada em',
  'emitidaEm': 'Emitida em',
  'legenda': 'Legenda',
  'pessoaNome': 'Nome',
  'pessoaDocumento': 'CPF/CNPJ',
  'pessoaWhatsapp': 'WhatsApp',
};

const _camposEmCentavos = {
  'valor',
  'valorTotal',
  'valorOriginal',
  'valorFinal',
  'valorPago',
};

const _camposDeData = {
  'dataOperacao',
  'vencimento',
  'quitadaEm',
  'emitidaEm',
  'aprovadoEm',
  'canceladoEm',
  'canceladaEm',
  'desfeita_em',
};

/// Situações que não têm uma lista própria no programa.
const _outrasSituacoes = {
  'ATIVO': 'Ativo',
  'CANCELADO': 'Cancelado',
  'VALIDO': 'Válido',
  'ESTORNADO': 'Estornado',
  'DESFEITO': 'Desfeito',
};

/// Escreve uma mudança em português: "Valor final: de R$ 350,00 para R$ 320,00".
/// [nomes] traduz os códigos internos de categoria, conta, cliente etc.
String descreverMudanca(
  AuditoriaRow r, [
  Map<String, String> nomes = const {},
]) {
  final campo = r.campo;
  if (campo == null) {
    return switch (r.operacao) {
      OperacaoAuditoria.criacao => 'registro criado',
      OperacaoAuditoria.exclusao => 'removido',
      OperacaoAuditoria.arquivamento => 'arquivado',
      OperacaoAuditoria.restauracao => 'restaurado',
      _ => r.operacao.toLowerCase(),
    };
  }
  String valor(String? v) {
    if (v == null || v.isEmpty) return '(vazio)';
    if (_camposEmCentavos.contains(campo)) {
      final c = int.tryParse(v);
      return c == null ? v : formatarDinheiro(c);
    }
    if (_camposDeData.contains(campo) || campo == 'competencia') {
      final ms = int.tryParse(v);
      final d =
          (ms == null
                  ? DateTime.tryParse(v)
                  : DateTime.fromMillisecondsSinceEpoch(ms))
              ?.toLocal();
      if (d == null) return v;
      final mes = '${'${d.month}'.padLeft(2, '0')}/${d.year}';
      return campo == 'competencia'
          ? mes
          : '${'${d.day}'.padLeft(2, '0')}/$mes';
    }
    return switch (campo) {
          'situacao' =>
            SituacaoFaturaCliente.values
                    .where((s) => s.codigo == v)
                    .firstOrNull
                    ?.nome ??
                SituacaoParcela.values
                    .where((s) => s.codigo == v)
                    .firstOrNull
                    ?.nome ??
                _outrasSituacoes[v],
          'aprovacao' =>
            AprovacaoLancamento.values
                .where((a) => a.codigo == v)
                .firstOrNull
                ?.nome,
          'classificacao' => ClassificacaoDespesa.doCodigo(v)?.nome,
          'origem' =>
            OrigemLancamento.values
                .where((o) => o.codigo == v)
                .firstOrNull
                ?.nome,
          _ => nomes[v],
        } ??
        v;
  }

  final nome = _nomesDosCampos[campo] ?? campo;
  return r.valorAnterior == null
      ? '$nome: ${valor(r.valorNovo)}'
      : '$nome: de ${valor(r.valorAnterior)} para ${valor(r.valorNovo)}';
}

extension _HistoricoLegivel on ServicoFinanceiro {
  /// Junta os registros, do mais novo para o mais antigo, já com o nome de
  /// quem fez e o texto da mudança.
  Future<List<ItemHistoricoFinanceiro>> _montarHistorico(
    List<(AuditoriaRow, String)> registros,
  ) async {
    final visiveis = [
      for (final r in registros)
        if (!_camposInternos.contains(r.$1.campo)) r,
    ]..sort((a, b) => b.$1.seq.compareTo(a.$1.seq));
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final codigos = {
      for (final (r, _) in visiveis)
        if (r.campo?.toLowerCase().endsWith('id') ?? false) ...[
          ?r.valorAnterior,
          ?r.valorNovo,
        ],
    };
    final nomes = {
      ...usuarios,
      if (codigos.isNotEmpty) ...{
        for (final x in await _db.select(_db.categoriasFinanceiras).get())
          x.id: x.nome,
        for (final x in await _db.select(_db.contasFinanceiras).get())
          x.id: x.nome,
        for (final x in await _db.select(_db.formasPagamento).get())
          x.id: x.nome,
        for (final x in await _db.select(_db.cartoesCredito).get())
          x.id: x.nome,
        for (final x in await (_db.select(
          _db.clientes,
        )..where((c) => c.id.isIn(codigos))).get())
          x.id: x.nome,
        for (final x in await (_db.select(
          _db.fornecedores,
        )..where((f) => f.id.isIn(codigos))).get())
          x.id: x.nome,
        for (final x in await (_db.select(
          _db.servicos,
        )..where((s) => s.id.isIn(codigos))).get())
          x.id: formatarNumeroOs(x.numeroOs),
      },
    };
    return [
      for (final (r, rotulo) in visiveis)
        ItemHistoricoFinanceiro(
          r,
          usuarios[r.usuarioId],
          rotulo,
          descreverMudanca(r, nomes),
        ),
    ];
  }

  /// Conciliações (também as desfeitas) dos recebimentos [baixas].
  Future<List<(AuditoriaRow, String)>> _historicoConciliacoes(
    List<String> baixas,
  ) async {
    if (baixas.isEmpty) return const [];
    final c = _db.conciliacoes, t = _db.extratoTransacoes;
    return [
      for (final l in await (_db.select(c).join([
        innerJoin(t, t.id.equalsExp(c.transacaoId)),
      ])..where(c.baixaId.isIn(baixas))).get())
        for (final r in await _auditoria.historico(
          ExtratosFinanceiro._tabConciliacao,
          l.readTable(c).id,
        ))
          (
            r,
            'Conciliação com o banco (${l.readTable(t).descricao}, '
                '${formatarDinheiro(l.readTable(t).valor)})',
          ),
    ];
  }
}
