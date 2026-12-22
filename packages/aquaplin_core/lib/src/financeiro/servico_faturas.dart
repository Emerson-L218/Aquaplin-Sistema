part of 'servico_financeiro.dart';

/// Situação de uma fatura de cliente.
enum SituacaoFaturaCliente {
  rascunho('RASCUNHO', 'Rascunho'),
  emitida('EMITIDA', 'Emitida'),
  parcial('PARCIAL', 'Parcialmente paga'),
  paga('PAGA', 'Paga'),
  vencida('VENCIDA', 'Vencida'),
  cancelada('CANCELADA', 'Cancelada');

  const SituacaoFaturaCliente(this.codigo, this.nome);
  final String codigo;
  final String nome;
}

/// De onde vem a fatura.
enum TipoFatura {
  /// Da mensalidade do cadastro: uma por cliente e mês.
  mensal('MENSAL', 'Mensal'),

  /// Serviço extra, para qualquer cliente: a conta a receber nasce com ela.
  avulsa('AVULSA', 'Avulsa'),

  /// Documento de uma conta a receber que já existia (OS, orçamento). Não
  /// cria outra; cancelar a fatura não cancela a cobrança.
  cobranca('COBRANCA', 'Avulsa');

  const TipoFatura(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoFatura doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => mensal);
}

/// Quem recebe uma fatura avulsa sem estar no cadastro de clientes. Os
/// dados ficam só na fatura.
class PessoaFatura {
  const PessoaFatura({required this.nome, this.whatsapp, this.documento});
  final String nome;
  final String? whatsapp;
  final String? documento;

  List<String> problemas() => [
    if (nome.trim().isEmpty) 'Informe o nome.',
    if (nome.trim().length > 160) 'O nome tem mais de 160 letras.',
    ?validarTelefone(whatsapp),
    ?validarDocumento(documento),
  ];
}

/// A pessoa da fatura no formato de cliente, só para mostrar e procurar:
/// nunca é gravada. O id junta as faturas da mesma pessoa.
ClienteRow _pessoaComoCliente(FaturaRow f) {
  final nome = f.pessoaNome ?? '';
  final indice = normalizarTexto(nome);
  return ClienteRow(
    id: 'PESSOA/${f.pessoaDocumento ?? '$indice/${f.pessoaWhatsapp ?? ''}'}',
    criadoEm: f.criadoEm,
    atualizadoEm: f.atualizadoEm,
    versao: f.versao,
    codigo: 0,
    nome: nome,
    documento: f.pessoaDocumento,
    tipo: 'AVULSO',
    whatsapp: f.pessoaWhatsapp,
    indiceBusca: [indice, ?f.pessoaDocumento, ?f.pessoaWhatsapp].join(' '),
  );
}

/// Conta a receber em aberto que ainda não tem fatura.
class CobrancaSemFatura {
  CobrancaSemFatura(this.lancamento, this.parcela);
  final LancamentoRow lancamento;
  final ParcelaRow parcela;
  int get saldo => parcela.valor - parcela.valorPago;
}

/// Tipo de ajuste pontual da fatura.
enum TipoAjusteFatura {
  desconto('DESCONTO', 'Desconto', -1),
  acrescimo('ACRESCIMO', 'Acréscimo por serviço adicional', 1),
  abatimento('ABATIMENTO', 'Abatimento', -1),
  complementar('COMPLEMENTAR', 'Cobrança complementar', 1),

  /// O valor informado é o novo valor final.
  correcao('CORRECAO', 'Correção do valor', 0),
  outroMenos('OUTRO_MENOS', 'Outro ajuste (diminui)', -1),
  outroMais('OUTRO_MAIS', 'Outro ajuste (aumenta)', 1);

  const TipoAjusteFatura(this.codigo, this.nome, this.sinal);
  final String codigo;
  final String nome;

  /// −1 diminui, 1 aumenta, 0 = informa o novo valor final.
  final int sinal;

  static TipoAjusteFatura doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => correcao);

  /// Nome para o cliente (sem "(diminui)").
  String get nomeNoPdf =>
      sinal == 0 || nome.startsWith('Outro') ? 'Ajuste do valor' : nome;

  /// Quanto o valor final muda (centavos, com sinal).
  int diferenca(int valor, int valorAtual) =>
      sinal == 0 ? valor - valorAtual : sinal * valor;
}

/// Serviços prestados, quando o cliente ainda não tem uma fatura anterior.
const descricaoFaturaPadrao = 'Limpeza e tratamento da piscina';

String formatarNumeroFatura(int numero) =>
    'FAT-${numero.toString().padLeft(6, '0')}';

/// Fatura com o cliente e o que já foi recebido.
class FaturaCompleta {
  FaturaCompleta({
    required this.fatura,
    required this.cliente,
    required this.recebido,
    required this.hoje,
    this.parcela,
  });

  final FaturaRow fatura;

  /// Se [semCadastro], só o nome, o documento e o WhatsApp da fatura.
  final ClienteRow cliente;
  bool get semCadastro => fatura.clienteId == null;

  /// Centavos já recebidos (soma dos recebimentos válidos).
  final int recebido;
  final DateTime hoje;

  /// Conta a receber criada na emissão (nulo no rascunho).
  final ParcelaRow? parcela;
  String? get parcelaId => parcela?.id;

  TipoFatura get tipo => TipoFatura.doCodigo(fatura.tipo);
  bool get mensal => tipo == TipoFatura.mensal;

  int get ajustes => fatura.valorFinal - fatura.valorOriginal;
  bool get emitida => fatura.situacao == SituacaoFaturaCliente.emitida.codigo;
  int get saldo => emitida ? fatura.valorFinal - recebido : 0;

  /// Passou do vencimento e ainda falta receber.
  bool get atrasada =>
      emitida && saldo > 0 && fatura.vencimento.isBefore(soData(hoje));

  SituacaoFaturaCliente get situacao {
    if (fatura.situacao == SituacaoFaturaCliente.cancelada.codigo) {
      return SituacaoFaturaCliente.cancelada;
    }
    if (!emitida) return SituacaoFaturaCliente.rascunho;
    if (saldo <= 0) return SituacaoFaturaCliente.paga;
    if (recebido > 0) return SituacaoFaturaCliente.parcial;
    return atrasada
        ? SituacaoFaturaCliente.vencida
        : SituacaoFaturaCliente.emitida;
  }

  /// "Parcialmente paga · vencida" quando for o caso.
  String get textoSituacao =>
      situacao == SituacaoFaturaCliente.parcial && atrasada
      ? '${situacao.nome} · vencida'
      : situacao.nome;
}

/// Ajuste da fatura com o nome de quem fez.
class AjusteFatura {
  AjusteFatura(this.ajuste, this.usuario);
  final FaturaAjusteRow ajuste;
  final String? usuario;
  TipoAjusteFatura get tipo => TipoAjusteFatura.doCodigo(ajuste.tipo);
  bool get desfeito => ajuste.excluidoEm != null;
}

class DetalheFaturaCliente {
  DetalheFaturaCliente({
    required this.completa,
    required this.ajustes,
    required this.recebimentos,
    required this.historico,
    this.conciliados = const {},
    this.endereco,
  });

  final FaturaCompleta completa;
  FaturaRow get fatura => completa.fatura;
  ClienteRow get cliente => completa.cliente;

  /// Do mais antigo ao mais novo, inclusive os desfeitos.
  final List<AjusteFatura> ajustes;

  /// Recebimentos, inclusive os estornados.
  final List<BaixaRow> recebimentos;

  /// Recebimentos conciliados com o extrato (id da baixa → movimentação).
  final Map<String, ExtratoTransacaoRow> conciliados;
  final List<ItemHistoricoFinanceiro> historico;
  final EnderecoRow? endereco;

  String get nomeArquivoPdf {
    final f = fatura;
    final nome = cliente.nome
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    return 'Fatura_${f.competencia.year}-'
        '${f.competencia.month.toString().padLeft(2, '0')}_$nome'
        // Pode haver mais de uma avulsa no mês.
        '${completa.mensal ? '' : '_${f.numero ?? ''}'}.pdf';
  }
}

/// Totais de uma lista de faturas (rascunhos e canceladas à parte).
class ResumoFaturas {
  ResumoFaturas(Iterable<FaturaCompleta> faturas) {
    for (final f in faturas) {
      switch (f.situacao) {
        case SituacaoFaturaCliente.cancelada:
          continue;
        case SituacaoFaturaCliente.rascunho:
          rascunhos++;
          valorRascunhos += f.fatura.valorFinal;
          continue;
        case SituacaoFaturaCliente.parcial:
          parciais++;
        case _:
      }
      emitidas++;
      faturado += f.fatura.valorFinal;
      recebido += f.recebido;
      pendente += f.saldo;
      if (f.atrasada) vencido += f.saldo;
    }
  }

  int rascunhos = 0;
  int valorRascunhos = 0;
  int emitidas = 0;
  int parciais = 0;

  /// Direitos a receber (valor final das faturas emitidas).
  int faturado = 0;

  /// Dinheiro que entrou por conta dessas faturas (em qualquer mês).
  int recebido = 0;
  int pendente = 0;
  int vencido = 0;
}

/// Faturas de clientes. O rascunho não conta em lugar nenhum; emitida, a
/// fatura vira **uma** conta a receber com o valor final. Dinheiro
/// recebido é sempre um recebimento (baixa) dessa conta, nunca a fatura.
extension FaturasClientes on ServicoFinanceiro {
  static const _tabFatura = 'faturas';

  Future<void> _podeGerar(String executorId) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
  }

  /// Gera os rascunhos do [mes] para os clientes escolhidos, com o valor da
  /// mensalidade. Quem já tem fatura no mês fica como está. Devolve os ids
  /// criados.
  Future<List<String>> gerarFaturas(
    String executorId,
    DateTime mes,
    Set<String> clienteIds,
  ) async {
    await _podeGerar(executorId);
    final ini = inicioDoMes(mes);
    return _db.transaction(() async {
      final ids = <String>[];
      for (final p in await previaMensalidades(executorId, mes)) {
        if (p.jaGerada || !clienteIds.contains(p.cliente.id)) continue;
        final id = novoId();
        final agora = _agora();
        await _db
            .into(_db.faturas)
            .insert(
              FaturasCompanion.insert(
                id: id,
                criadoEm: agora,
                atualizadoEm: agora,
                criadoPor: Value(executorId),
                atualizadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
                numero: Value(await _db.proximoValor(_tabFatura)),
                clienteId: Value(p.cliente.id),
                competencia: ini,
                chave: Value(_chaveFatura(p.cliente.id, ini)),
                descricao: await _ultimaDescricao(p.cliente.id),
                valorOriginal: p.valor,
                valorFinal: p.valor,
                vencimento: p.vencimento,
                mensalidadeId: Value(p.mensalidadeId),
                inverno: Value(p.inverno),
                situacao: SituacaoFaturaCliente.rascunho.codigo,
              ),
            );
        await _criado(_tabFatura, id, executorId);
        await _abaterCreditos(executorId, id);
        ids.add(id);
      }
      return ids;
    });
  }

  /// Contas a receber em aberto do cliente que ainda não têm fatura e podem
  /// ganhar uma (só as de uma parcela).
  Future<List<CobrancaSemFatura>> cobrancasSemFatura(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final l = _db.lancamentos, p = _db.lancamentoParcelas, f = _db.faturas;
    return [
      for (final r
          in await (_db.select(l).join([
                  innerJoin(
                    p,
                    p.lancamentoId.equalsExp(l.id) & p.excluidoEm.isNull(),
                  ),
                  leftOuterJoin(f, f.lancamentoId.equalsExp(l.id)),
                ])
                ..where(
                  l.clienteId.equals(clienteId) &
                      l.tipo.equals(TipoLancamento.receita.codigo) &
                      l.canceladoEm.isNull() &
                      l.excluidoEm.isNull() &
                      l.aprovacao.equals(AprovacaoLancamento.aprovado.codigo) &
                      f.id.isNull() &
                      p.totalParcelas.equals(1) &
                      p.situacao.equals(SituacaoParcela.pago.codigo).not(),
                )
                ..orderBy([OrderingTerm.desc(p.vencimento)]))
              .get())
        CobrancaSemFatura(r.readTable(l), r.readTable(p)),
    ];
  }

  /// Fatura avulsa, para um cliente ou para uma [pessoa] sem cadastro:
  /// rascunho ou já emitida (vira uma conta a receber). Devolve o id.
  Future<String> criarFaturaAvulsa(
    String executorId, {
    String? clienteId,
    PessoaFatura? pessoa,
    required String descricao,
    required int valor,
    required DateTime vencimento,
    String? observacoes,
    bool emitir = false,
  }) async {
    await _podeGerar(executorId);
    if ((clienteId == null) == (pessoa == null)) {
      throw ErroRegra('Escolha o cliente ou escreva o nome da pessoa.');
    }
    if (valor <= 0) throw ErroRegra('Informe um valor maior que zero.');
    if (valor > 100000000000) {
      throw ErroRegra('Valor muito alto. Confira o número.');
    }
    return _db.transaction(() async {
      final id = await _inserirAvulsa(
        executorId,
        tipo: TipoFatura.avulsa,
        clienteId: clienteId,
        pessoa: pessoa,
        competencia: inicioDoMes(_agora()),
        descricao: descricao,
        valor: valor,
        vencimento: vencimento,
        observacoes: observacoes,
      );
      await _abaterCreditos(executorId, id);
      if (emitir) await emitirFaturas(executorId, [id]);
      return id;
    });
  }

  /// Fatura de uma conta a receber que já existe (OS, orçamento aprovado).
  /// Já sai emitida e **não** cria outra receita. Devolve o id.
  Future<String> criarFaturaDaCobranca(
    String executorId,
    String lancamentoId, {
    String? descricao,
    String? observacoes,
  }) async {
    await _podeGerar(executorId);
    return _db.transaction(() async {
      final l = await _lancamento(lancamentoId);
      if (l.tipo != TipoLancamento.receita.codigo || l.clienteId == null) {
        throw ErroRegra('Só uma receita com cliente pode ter fatura.');
      }
      if (l.canceladoEm != null) {
        throw ErroRegra('Este lançamento está cancelado.');
      }
      if (await _faturaDe(l.id) != null) {
        throw ErroRegra('Esta cobrança já tem fatura.');
      }
      final parcelas = await _parcelas(l.id);
      if (parcelas.length != 1) {
        throw ErroRegra(
          'Esta cobrança é parcelada. A fatura só pode ser feita para '
          'cobrança de uma parcela.',
        );
      }
      return _inserirAvulsa(
        executorId,
        tipo: TipoFatura.cobranca,
        clienteId: l.clienteId,
        competencia: l.competencia,
        descricao: textoOuNulo(descricao) ?? l.descricao,
        valor: l.valorTotal,
        vencimento: parcelas.single.vencimento,
        observacoes: observacoes,
        lancamentoId: l.id,
      );
    });
  }

  Future<String> _inserirAvulsa(
    String executorId, {
    required TipoFatura tipo,
    required String? clienteId,
    PessoaFatura? pessoa,
    required DateTime competencia,
    required String descricao,
    required int valor,
    required DateTime vencimento,
    String? observacoes,
    String? lancamentoId,
  }) async {
    if (descricao.trim().isEmpty) {
      throw ErroRegra('Descreva os serviços prestados.');
    }
    if (clienteId != null) {
      final c = await (_db.select(
        _db.clientes,
      )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
      if (c == null || c.excluidoEm != null) {
        throw ErroRegra('Cliente não encontrado.');
      }
    }
    final id = novoId();
    final agora = _agora();
    final emitida = lancamentoId != null;
    await _db
        .into(_db.faturas)
        .insert(
          (pessoa == null ? const FaturasCompanion() : _dadosPessoa(pessoa))
              .copyWith(
                id: Value(id),
                criadoEm: Value(agora),
                atualizadoEm: Value(agora),
                criadoPor: Value(executorId),
                atualizadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
                numero: Value(await _db.proximoValor(_tabFatura)),
                tipo: Value(tipo.codigo),
                clienteId: Value(clienteId),
                competencia: Value(competencia),
                descricao: Value(descricao.trim()),
                valorOriginal: Value(valor),
                valorFinal: Value(valor),
                vencimento: Value(soData(vencimento)),
                observacoes: Value(textoOuNulo(observacoes)),
                lancamentoId: Value(lancamentoId),
                emitidaEm: Value(emitida ? agora : null),
                situacao: Value(
                  emitida
                      ? SituacaoFaturaCliente.emitida.codigo
                      : SituacaoFaturaCliente.rascunho.codigo,
                ),
              ),
        );
    await _criado(_tabFatura, id, executorId);
    return id;
  }

  FaturasCompanion _dadosPessoa(PessoaFatura p) {
    final problemas = p.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
    return FaturasCompanion(
      pessoaNome: Value(p.nome.trim().replaceAll(RegExp(r'\s+'), ' ')),
      pessoaDocumento: Value(textoOuNulo(somenteDigitos(p.documento))),
      pessoaWhatsapp: Value(textoOuNulo(somenteDigitos(p.whatsapp))),
    );
  }

  /// Texto da conta a receber de uma avulsa. Sem cadastro, leva o nome da
  /// pessoa, porque o lançamento não tem cliente.
  static String _textoAvulsa(FaturaRow f) {
    final linha = f.descricao.split('\n').first.trim();
    final fim = f.pessoaNome == null ? '' : ' · ${f.pessoaNome}';
    final max = 200 - fim.length;
    return '${linha.length > max ? linha.substring(0, max) : linha}$fim';
  }

  /// Emite os rascunhos: cada um vira uma conta a receber com o valor
  /// final. Os que já foram emitidos são ignorados. Devolve quantos emitiu.
  Future<int> emitirFaturas(String executorId, Iterable<String> ids) async {
    await _podeGerar(executorId);
    return _db.transaction(() async {
      var n = 0;
      for (final id in ids) {
        final f = await _faturaCliente(id);
        if (f.situacao != SituacaoFaturaCliente.rascunho.codigo) continue;
        final mensal = f.tipo == TipoFatura.mensal.codigo;
        if (mensal) await _liberarChave(executorId, f);
        final lancamento = (await _registrar(
          executorId,
          DadosLancamento(
            tipo: TipoLancamento.receita,
            descricao: mensal
                ? 'Mensalidade ${mesAno(f.competencia)}'
                      '${f.inverno ? ' (inverno)' : ''}'
                : _textoAvulsa(f),
            categoriaId: idCategoriaPadrao(
              TipoLancamento.receita,
              mensal ? categoriaMensalidades : categoriaServicosExtras,
            ),
            valorTotal: f.valorFinal,
            dataOperacao: mensal ? f.competencia : soData(_agora()),
            competencia: f.competencia,
            primeiroVencimento: f.vencimento,
            clienteId: f.clienteId,
          ),
          chaveOrigem: mensal
              ? ServicoFinanceiro._chaveMensalidade(f.clienteId!, f.competencia)
              : null,
          origemId: f.mensalidadeId,
        )).single;
        await _gravarFatura(
          executorId,
          f,
          FaturasCompanion(
            situacao: Value(SituacaoFaturaCliente.emitida.codigo),
            emitidaEm: Value(_agora()),
            lancamentoId: Value(lancamento),
          ),
        );
        n++;
      }
      return n;
    });
  }

  /// Gera e já emite, sem passar pelo rascunho. Devolve quantas.
  Future<int> gerarMensalidades(
    String executorId,
    DateTime mes,
    Set<String> clienteIds,
  ) => _db.transaction(
    () async => emitirFaturas(
      executorId,
      await gerarFaturas(executorId, mes, clienteIds),
    ),
  );

  /// Ajuste pontual (só o administrador). [valor] é sempre positivo, em
  /// centavos; na correção, é o novo valor final. A mensalidade do cadastro
  /// e o valor original da fatura não mudam.
  Future<void> ajustarFatura(
    String executorId,
    String id, {
    required TipoAjusteFatura tipo,
    required int valor,
    required String justificativa,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    if (justificativa.trim().isEmpty) {
      throw ErroRegra('Escreva a justificativa do ajuste.');
    }
    if (valor <= 0) throw ErroRegra('Informe um valor maior que zero.');
    await _db.transaction(() async {
      await _ajustar(executorId, id, tipo, valor, justificativa.trim());
    });
  }

  Future<String> _ajustar(
    String executorId,
    String id,
    TipoAjusteFatura tipo,
    int valor,
    String justificativa,
  ) async {
    final f = await _faturaCliente(id);
    final diferenca = tipo.diferenca(valor, f.valorFinal);
    if (diferenca == 0) throw ErroRegra('O valor final já é esse.');
    final novo = f.valorFinal + diferenca;
    final ajusteId = novoId();
    final agora = _agora();
    await _mudarValorFinal(executorId, f, novo);
    await _db
        .into(_db.faturaAjustes)
        .insert(
          FaturaAjustesCompanion.insert(
            id: ajusteId,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            faturaId: id,
            tipo: tipo.codigo,
            valor: diferenca,
            justificativa: justificativa,
            valorAnterior: f.valorFinal,
            valorNovo: novo,
          ),
        );
    await _criado('fatura_ajustes', ajusteId, executorId);
    return ajusteId;
  }

  /// Desfaz um ajuste lançado errado (continua guardado, riscado).
  Future<void> desfazerAjusteFatura(
    String executorId,
    String ajusteId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final a = await (_db.select(
        _db.faturaAjustes,
      )..where((x) => x.id.equals(ajusteId))).getSingleOrNull();
      if (a == null) throw ErroRegra('Ajuste não encontrado.');
      if (a.excluidoEm != null) throw ErroRegra('Este ajuste já foi desfeito.');
      final f = await _faturaCliente(a.faturaId);
      await _mudarValorFinal(executorId, f, f.valorFinal - a.valor);
      final agora = _agora();
      await (_db.update(
        _db.faturaAjustes,
      )..where((x) => x.id.equals(a.id))).write(
        FaturaAjustesCompanion(
          excluidoEm: Value(agora),
          motivoDesfazer: Value(motivo.trim()),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(a.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'fatura_ajustes',
        registroId: a.id,
        antes: {'situacao': 'VALIDO'},
        depois: {'situacao': 'DESFEITO', 'motivoDesfazer': motivo.trim()},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      await _liberarCreditos(executorId, {a.id});
    });
  }

  /// Muda a descrição dos serviços, o vencimento, as observações e, na
  /// fatura sem cadastro, os dados da [pessoa].
  Future<void> alterarFatura(
    String executorId,
    String id, {
    required String descricao,
    required DateTime vencimento,
    String? observacoes,
    PessoaFatura? pessoa,
  }) async {
    await _podeGerar(executorId);
    if (descricao.trim().isEmpty) {
      throw ErroRegra('Descreva os serviços prestados.');
    }
    await _db.transaction(() async {
      final f = await _faturaCliente(id);
      _exigirAtiva(f);
      if (pessoa != null && f.clienteId != null) {
        throw ErroRegra('Os dados do cliente são alterados na ficha dele.');
      }
      await _gravarFatura(
        executorId,
        f,
        (pessoa == null ? const FaturasCompanion() : _dadosPessoa(pessoa))
            .copyWith(
              descricao: Value(descricao.trim()),
              vencimento: Value(soData(vencimento)),
              observacoes: Value(textoOuNulo(observacoes)),
            ),
      );
      if (pessoa != null && f.lancamentoId != null) {
        final texto = _textoAvulsa(await _faturaCliente(id));
        final l = await _lancamento(f.lancamentoId!);
        if (l.descricao != texto) {
          await (_db.update(
            _db.lancamentos,
          )..where((t) => t.id.equals(l.id))).write(
            LancamentosCompanion(
              descricao: Value(texto),
              atualizadoEm: Value(_agora()),
              atualizadoPor: Value(executorId),
              versao: Value(l.versao + 1),
            ),
          );
          await _auditoria.registrarAlteracoes(
            tabela: ServicoFinanceiro._tabLanc,
            registroId: l.id,
            antes: {'descricao': l.descricao},
            depois: {'descricao': texto},
            usuarioId: executorId,
            dispositivoId: dispositivoId,
          );
        }
      }
      if (f.lancamentoId != null &&
          !soData(vencimento).isAtSameMomentAs(f.vencimento)) {
        final p = (await _parcelas(f.lancamentoId!)).single;
        await _gravarParcela(
          executorId,
          p,
          LancamentoParcelasCompanion(vencimento: Value(soData(vencimento))),
        );
      }
    });
  }

  /// Cancela a fatura (continua guardada). Depois pode-se gerar outra para
  /// o mesmo cliente e mês. Emitida: só o administrador, sem recebimentos.
  Future<void> cancelarFatura(
    String executorId,
    String id,
    String motivo,
  ) async {
    await _podeGerar(executorId);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final f = await _faturaCliente(id);
      _exigirAtiva(f);
      if (f.lancamentoId != null && f.tipo != TipoFatura.cobranca.codigo) {
        // Cancela a conta a receber, que cancela a fatura junto.
        await cancelar(executorId, f.lancamentoId!, motivo);
      } else {
        // Rascunho, ou fatura de uma cobrança que já existia: a cobrança
        // continua valendo e pode ganhar outra fatura.
        if (f.lancamentoId != null) {
          await _permissoes.exigir(executorId, P.financeiroAprovar);
        }
        await _marcarFaturaCancelada(executorId, f, motivo);
        if (f.lancamentoId != null) {
          await _gravarFatura(
            executorId,
            await _faturaCliente(id),
            const FaturasCompanion(lancamentoId: Value(null)),
          );
        }
      }
    });
  }

  /// Faturas de um mês de competência ([mes] nulo = todos), por cliente.
  Future<List<FaturaCompleta>> faturasClientes(
    String executorId, {
    DateTime? mes,
    SituacaoFaturaCliente? situacao,
    String? clienteId,
    String texto = '',
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final f = _db.faturas;
    final busca = _semAcentoMin(texto);
    return [
      for (final c in await _faturasCompletas(
        f.excluidoEm.isNull() &
            (mes == null
                ? const Constant(true)
                : f.competencia.equals(inicioDoMes(mes))) &
            (clienteId == null
                ? const Constant(true)
                : f.clienteId.equals(clienteId)),
      ))
        if ((situacao == null ||
                c.situacao == situacao ||
                (situacao == SituacaoFaturaCliente.vencida && c.atrasada)) &&
            (busca.isEmpty || _semAcentoMin(c.cliente.nome).contains(busca)))
          c,
    ];
  }

  Future<DetalheFaturaCliente> detalheFaturaCliente(
    String executorId,
    String id,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final completa = (await _faturasCompletas(_db.faturas.id.equals(id)))
        .firstOrNull;
    if (completa == null) throw ErroRegra('Fatura não encontrada.');
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final ajustes =
        await (_db.select(_db.faturaAjustes)
              ..where((a) => a.faturaId.equals(id))
              ..orderBy([
                (a) => OrderingTerm.asc(a.criadoEm),
                (a) => OrderingTerm.asc(a.id),
              ]))
            .get();
    final lancamentoId = completa.fatura.lancamentoId;
    final itens = await _montarHistorico([
      for (final r in await _auditoria.historico(_tabFatura, id)) (r, 'Fatura'),
      for (final a in ajustes)
        for (final r in await _auditoria.historico('fatura_ajustes', a.id))
          (r, 'Ajuste de ${formatarDinheiro(a.valor)}'),
      if (lancamentoId != null) ...await _historicoLancamento(lancamentoId),
    ]);
    final recebimentos = completa.parcelaId == null
        ? const <BaixaRow>[]
        : await (_db.select(_db.baixas)
                ..where((b) => b.parcelaId.equals(completa.parcelaId!))
                ..orderBy([(b) => OrderingTerm.asc(b.data)]))
              .get();
    return DetalheFaturaCliente(
      completa: completa,
      conciliados: await _transacoesDasBaixas([
        for (final b in recebimentos) b.id,
      ]),
      ajustes: [
        for (final a in ajustes) AjusteFatura(a, usuarios[a.criadoPor]),
      ],
      recebimentos: recebimentos,
      historico: itens,
      endereco:
          await (_db.select(_db.enderecos)
                ..where(
                  (e) =>
                      e.clienteId.equals(completa.cliente.id) &
                      e.excluidoEm.isNull(),
                )
                ..orderBy([(e) => OrderingTerm.desc(e.principal)])
                ..limit(1))
              .getSingleOrNull(),
    );
  }

  /// A fatura de um lançamento (para o detalhe do lançamento), se houver.
  Future<String?> faturaDoLancamento(String lancamentoId) async =>
      (await _faturaDe(lancamentoId))?.id;

  // -------------------------------------------------------------------------
  // Internos
  // -------------------------------------------------------------------------

  static String _chaveFatura(String clienteId, DateTime mes) =>
      '$clienteId/${mes.year}-${mes.month.toString().padLeft(2, '0')}';

  Future<List<FaturaCompleta>> _faturasCompletas(
    Expression<bool> filtro,
  ) async {
    final f = _db.faturas;
    final c = _db.clientes;
    final p = _db.lancamentoParcelas;
    final linhas =
        await (_db.select(f).join([
                leftOuterJoin(c, c.id.equalsExp(f.clienteId)),
                leftOuterJoin(
                  p,
                  p.lancamentoId.equalsExp(f.lancamentoId) &
                      p.excluidoEm.isNull(),
                ),
              ])
              ..where(filtro)
              ..orderBy([
                OrderingTerm.asc(f.competencia),
                OrderingTerm.asc(f.numero),
              ]))
            .get();
    final hoje = _agora();
    final r = [
      for (final r in linhas)
        FaturaCompleta(
          fatura: r.readTable(f),
          cliente: r.readTableOrNull(c) ?? _pessoaComoCliente(r.readTable(f)),
          recebido: r.readTableOrNull(p)?.valorPago ?? 0,
          parcela: r.readTableOrNull(p),
          hoje: hoje,
        ),
    ];
    // Mês, nome (com e sem cadastro juntos) e número.
    r.sort((a, b) {
      final mes = a.fatura.competencia.compareTo(b.fatura.competencia);
      if (mes != 0) return mes;
      final nome = a.cliente.indiceBusca.compareTo(b.cliente.indiceBusca);
      return nome != 0
          ? nome
          : (a.fatura.numero ?? 0).compareTo(b.fatura.numero ?? 0);
    });
    return r;
  }

  Future<FaturaRow> _faturaCliente(String id) async {
    final f = await (_db.select(
      _db.faturas,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null || f.excluidoEm != null) {
      throw ErroRegra('Fatura não encontrada.');
    }
    return f;
  }

  Future<FaturaRow?> _faturaDe(String lancamentoId) => (_db.select(
    _db.faturas,
  )..where((t) => t.lancamentoId.equals(lancamentoId))).getSingleOrNull();

  void _exigirAtiva(FaturaRow f) {
    if (f.situacao == SituacaoFaturaCliente.cancelada.codigo) {
      throw ErroRegra('Fatura cancelada não pode ser alterada.');
    }
  }

  /// Texto da última fatura do cliente (agilidade: não digitar de novo).
  Future<String> _ultimaDescricao(String clienteId) async =>
      (await (_db.select(_db.faturas)
                ..where(
                  (f) =>
                      f.clienteId.equals(clienteId) &
                      f.tipo.equals(TipoFatura.mensal.codigo),
                )
                ..orderBy([
                  (f) => OrderingTerm.desc(f.competencia),
                  (f) => OrderingTerm.desc(f.criadoEm),
                ])
                ..limit(1))
              .getSingleOrNull())
          ?.descricao ??
      descricaoFaturaPadrao;

  Future<void> _mudarValorFinal(
    String executorId,
    FaturaRow f,
    int novo,
  ) async {
    _exigirAtiva(f);
    if (novo <= 0) {
      throw ErroRegra(
        'O valor final precisa ser maior que zero. Para não cobrar este '
        'mês, cancele a fatura.',
      );
    }
    if (novo > 100000000000) {
      throw ErroRegra('Valor muito alto. Confira o número.');
    }
    if (f.lancamentoId case final lancamentoId?) {
      final l = await _lancamento(lancamentoId);
      final p = (await _parcelas(lancamentoId)).single;
      if (novo < p.valorPago) {
        throw ErroRegra(
          'O valor final não pode ficar menor que o já recebido '
          '(${formatarDinheiro(p.valorPago)}).',
        );
      }
      await (_db.update(
        _db.lancamentos,
      )..where((t) => t.id.equals(l.id))).write(
        LancamentosCompanion(
          valorTotal: Value(novo),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(l.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: ServicoFinanceiro._tabLanc,
        registroId: l.id,
        antes: l.toJson(),
        depois: (await _lancamento(l.id)).toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      await _gravarParcela(
        executorId,
        p,
        LancamentoParcelasCompanion(valor: Value(novo)),
      );
      await _recalcularParcela(executorId, p.id);
    }
    await _gravarFatura(
      executorId,
      f,
      FaturasCompanion(valorFinal: Value(novo)),
    );
  }

  Future<void> _gravarFatura(
    String executorId,
    FaturaRow antes,
    FaturasCompanion mudancas,
  ) async {
    await (_db.update(_db.faturas)..where((t) => t.id.equals(antes.id))).write(
      mudancas.copyWith(
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(antes.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabFatura,
      registroId: antes.id,
      antes: antes.toJson(),
      depois: (await _faturaCliente(antes.id)).toJson(),
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<void> _marcarFaturaCancelada(
    String executorId,
    FaturaRow f,
    String motivo,
  ) async {
    final ajustes = await (_db.select(
      _db.faturaAjustes,
    )..where((a) => a.faturaId.equals(f.id))).get();
    await _liberarCreditos(executorId, {for (final a in ajustes) a.id});
    await _gravarFatura(
      executorId,
      f,
      FaturasCompanion(
        situacao: Value(SituacaoFaturaCliente.cancelada.codigo),
        canceladaEm: Value(_agora()),
        motivoCancelamento: Value(motivo.trim()),
        // Libera o mês para uma fatura nova.
        chave: const Value(null),
      ),
    );
  }

  /// Uma mensalidade cancelada deste mês ainda guarda a chave que impede
  /// repetir: passa a chave para o nome dela, para emitir a nova.
  Future<void> _liberarChave(String executorId, FaturaRow f) async {
    final chave = ServicoFinanceiro._chaveMensalidade(
      f.clienteId!,
      f.competencia,
    );
    final l = await (_db.select(
      _db.lancamentos,
    )..where((t) => t.chaveOrigem.equals(chave))).getSingleOrNull();
    if (l == null) return;
    if (l.canceladoEm == null) {
      throw ErroRegra(
        'Já existe uma conta a receber desta mensalidade '
        '(${l.numero == null ? 'sem número' : formatarNumeroLancamento(l.numero!)}).',
      );
    }
    final nova = '$chave/cancelada/${l.id}';
    await (_db.update(_db.lancamentos)..where((t) => t.id.equals(l.id))).write(
      LancamentosCompanion(
        chaveOrigem: Value(nova),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(l.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: ServicoFinanceiro._tabLanc,
      registroId: l.id,
      antes: {'chaveOrigem': chave},
      depois: {'chaveOrigem': nova},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }
}
