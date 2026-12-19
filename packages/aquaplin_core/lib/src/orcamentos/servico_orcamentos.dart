import 'dart:convert';

import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../financeiro/calculos_financeiros.dart';
import '../financeiro/catalogo_financeiro.dart';
import '../financeiro/servico_financeiro.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import '../servicos/servico_atendimentos.dart';
import '../servicos/tipos_servico.dart';

/// Número legível do orçamento, ex.: ORC-0017.
String formatarNumeroOrcamento(int? numero) =>
    numero == null ? 'ORC-(a definir)' : 'ORC-${numeroCurtoOrcamento(numero)}';

/// Só o número com 4 dígitos, como no PDF ("ORÇAMENTO Nº 0017").
String numeroCurtoOrcamento(int? numero) =>
    numero == null ? '(a definir)' : numero.toString().padLeft(4, '0');

/// Tipo do orçamento (documento principal, módulo Orçamentos).
enum TipoOrcamento {
  limpeza('LIMPEZA', 'Limpeza', 'Limpeza'),
  manutencao('MANUTENCAO', 'Manutenção', 'Manutenção do motor'),
  eletrico('ELETRICO', 'Serviço elétrico', 'Manutenção elétrica'),
  hidraulico('HIDRAULICO', 'Serviço hidráulico', 'Manutenção hidráulica'),
  instalacao('INSTALACAO', 'Instalação', 'Instalação de equipamento'),
  materiais('MATERIAIS', 'Materiais', 'Limpeza'),
  equipamentos('EQUIPAMENTOS', 'Equipamentos', 'Instalação de equipamento'),
  outros('OUTROS', 'Outros', 'Limpeza');

  const TipoOrcamento(this.codigo, this.nome, this.tipoServicoSugerido);
  final String codigo;
  final String nome;

  /// Tipo de serviço sugerido para a OS na aprovação.
  final String tipoServicoSugerido;

  static TipoOrcamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => outros);
}

enum SituacaoOrcamento {
  rascunho('RASCUNHO', 'Rascunho'),
  enviado('ENVIADO', 'Enviado ao cliente'),
  aprovado('APROVADO', 'Aprovado'),
  recusado('RECUSADO', 'Recusado'),
  cancelado('CANCELADO', 'Cancelado');

  const SituacaoOrcamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static SituacaoOrcamento doCodigo(String c) =>
      values.firstWhere((s) => s.codigo == c, orElse: () => rascunho);

  bool get editavel => this == rascunho || this == enviado;
}

enum TipoItemOrcamento {
  servico('SERVICO', 'Serviço'),
  produto('PRODUTO', 'Produto'),
  material('MATERIAL', 'Material'),
  equipamento('EQUIPAMENTO', 'Equipamento');

  const TipoItemOrcamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoItemOrcamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => servico);
}

class ItemOrcamentoDados {
  const ItemOrcamentoDados({
    required this.descricao,
    required this.quantidade,
    required this.valorUnitario,
    this.tipo = TipoItemOrcamento.servico,
    this.produtoId,
    this.unidade,
    this.custoUnitario,
    this.composicaoId,
  });

  final TipoItemOrcamento tipo;
  final String? produtoId;
  final String descricao;
  final double quantidade;
  final String? unidade;

  /// Preço ao cliente por unidade (centavos).
  final int valorUnitario;

  /// Custo previsto por unidade (centavos), só para a AquaPlin.
  final int? custoUnitario;

  /// Composição de preço de onde o item veio (ou `null`).
  final String? composicaoId;

  int get total => (quantidade * valorUnitario).round();
  int get custo => ((custoUnitario ?? 0) * quantidade).round();

  Map<String, Object?> paraJson() => {
    'tipo': tipo.codigo,
    'produtoId': produtoId,
    'descricao': descricao,
    'quantidade': quantidade,
    'unidade': unidade,
    'valorUnitario': valorUnitario,
    'custoUnitario': custoUnitario,
    if (composicaoId != null) 'composicaoId': composicaoId,
  };

  factory ItemOrcamentoDados.deJson(Map<String, Object?> j) =>
      ItemOrcamentoDados(
        tipo: TipoItemOrcamento.doCodigo(j['tipo'] as String? ?? ''),
        produtoId: j['produtoId'] as String?,
        descricao: j['descricao'] as String? ?? '',
        quantidade: (j['quantidade'] as num? ?? 1).toDouble(),
        unidade: j['unidade'] as String?,
        valorUnitario: (j['valorUnitario'] as num? ?? 0).toInt(),
        custoUnitario: (j['custoUnitario'] as num?)?.toInt(),
        composicaoId: j['composicaoId'] as String?,
      );

  factory ItemOrcamentoDados.daLinha(OrcamentoItemRow i) => ItemOrcamentoDados(
    tipo: TipoItemOrcamento.doCodigo(i.tipo),
    produtoId: i.produtoId,
    descricao: i.descricao,
    quantidade: i.quantidade,
    unidade: i.unidade,
    valorUnitario: i.valorUnitario,
    custoUnitario: i.custoUnitario,
    composicaoId: i.composicaoId,
  );
}

class DadosOrcamento {
  const DadosOrcamento({
    required this.clienteId,
    required this.tipo,
    required this.titulo,
    required this.itens,
    required this.data,
    this.piscinaId,
    this.validoAte,
    this.desconto = 0,
    this.condicoesPagamento,
    this.prazoExecucao,
    this.observacoes,
  });

  final String clienteId;
  final String? piscinaId;
  final TipoOrcamento tipo;
  final String titulo;
  final List<ItemOrcamentoDados> itens;
  final DateTime data;
  final DateTime? validoAte;
  final int desconto;
  final String? condicoesPagamento;
  final String? prazoExecucao;
  final String? observacoes;

  int get subtotal => itens.fold(0, (s, i) => s + i.total);
}

/// Orçamento com itens, totais e as ligações (OS e receita).
class OrcamentoDetalhe {
  OrcamentoDetalhe({
    required this.orcamento,
    required this.itens,
    required this.cliente,
    this.piscina,
    this.endereco,
    this.numeroOs,
    this.receitas = const [],
  });

  final OrcamentoRow orcamento;
  final List<OrcamentoItemRow> itens;
  final ClienteRow cliente;

  /// Piscina escolhida (ou a única do cliente).
  final PiscinaRow? piscina;

  /// Endereço da piscina, ou o principal do cliente.
  final EnderecoRow? endereco;
  final String? numeroOs;
  final List<LancamentoRow> receitas;

  SituacaoOrcamento get situacao =>
      SituacaoOrcamento.doCodigo(orcamento.situacao);
  TipoOrcamento get tipo => TipoOrcamento.doCodigo(orcamento.tipo);
  String get numero => formatarNumeroOrcamento(orcamento.numero);
  String get numeroCurto => numeroCurtoOrcamento(orcamento.numero);

  /// Nome do arquivo, como a AquaPlin já usa: Orcam_0017_Ana_Castro.pdf.
  String get nomeArquivoPdf {
    final nome = normalizarTexto(cliente.nome)
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join('_')
        .replaceAll(RegExp(r'[^A-Za-z0-9_]'), '');
    return 'Orcam_${numeroCurto}_$nome.pdf';
  }

  /// Dias de validade (da data até a validade).
  int? get diasValidade =>
      orcamento.validoAte?.difference(soData(orcamento.data)).inDays;

  /// Dias até vencer (negativo = vencido). `null` sem validade.
  int? diasParaVencer(DateTime hoje) =>
      orcamento.validoAte?.difference(soData(hoje)).inDays;

  int get subtotal =>
      itens.fold(0, (s, i) => s + (i.quantidade * i.valorUnitario).round());
  int get total => subtotal - orcamento.desconto;
  int get custoPrevisto => itens.fold(
    0,
    (s, i) => s + ((i.custoUnitario ?? 0) * i.quantidade).round(),
  );
  int get resultadoPrevisto => total - custoPrevisto;

  /// Vencido: passou da validade sem decisão.
  bool vencido(DateTime hoje) =>
      situacao.editavel &&
      orcamento.validoAte != null &&
      soData(hoje).isAfter(orcamento.validoAte!);
}

/// Como o orçamento aprovado vira OS e receita.
class DadosAprovacao {
  const DadosAprovacao({
    required this.dataServico,
    this.tipoServicoId,
    this.tecnicoId,
    this.gerarReceita = true,
    this.categoriaId,
    this.parcelas = 1,
    this.primeiroVencimento,
    this.contaId,
    this.formaPagamentoId,
    this.valorReceita,
  });

  /// Dia (e hora) marcado para fazer o serviço: a OS entra na Agenda.
  final DateTime dataServico;

  /// Padrão: o sugerido pelo tipo do orçamento.
  final String? tipoServicoId;
  final String? tecnicoId;

  /// Lança a receita prevista (a receber) ligada ao cliente e à OS.
  final bool gerarReceita;

  /// Padrão: "Orçamentos aprovados".
  final String? categoriaId;
  final int parcelas;
  final DateTime? primeiroVencimento;
  final String? contaId;
  final String? formaPagamentoId;

  /// Valor da receita em centavos, quando não é o total (ex.: as visitas
  /// mensais passam a entrar pela mensalidade). Zero = não lança receita.
  final int? valorReceita;
}

/// Previsto × realizado de uma OS que veio de orçamento.
class PrevistoOs {
  PrevistoOs({required this.orcamento});
  final OrcamentoDetalhe orcamento;
  int get receitaPrevista => orcamento.total;
  int get custoPrevisto => orcamento.custoPrevisto;
}

/// Orçamentos (Entrega F7): elaborar, enviar (PDF), aprovar ou recusar.
/// Aprovado, vira uma Ordem de Serviço agendada e a receita prevista no
/// Financeiro (origem Orçamento). Nada é apagado: cancelado fica no
/// histórico. Orçamentos não vão para o celular.
class ServicoOrcamentos {
  ServicoOrcamentos(
    this._db, {
    DateTime Function()? relogio,
    this.dispositivoId,
    this.numerar = true,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;
  final bool numerar;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'orcamentos';

  // ---------------------------------------------------------------------
  // Consulta
  // ---------------------------------------------------------------------

  Future<List<OrcamentoDetalhe>> pesquisar(
    String executorId, {
    SituacaoOrcamento? situacao,
    String? clienteId,
    String texto = '',
  }) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final q = _db.select(_db.orcamentos)
      ..where((o) {
        Expression<bool> e = o.excluidoEm.isNull();
        if (situacao != null) e = e & o.situacao.equals(situacao.codigo);
        if (clienteId != null) e = e & o.clienteId.equals(clienteId);
        return e;
      })
      ..orderBy([
        (o) => OrderingTerm.desc(o.data),
        (o) => OrderingTerm.desc(o.criadoEm),
      ]);
    final termo = normalizarTexto(texto);
    final saida = <OrcamentoDetalhe>[];
    for (final o in await q.get()) {
      final d = await _detalhe(o);
      if (termo.isNotEmpty &&
          !normalizarTexto(
            '${d.numero} ${o.numero ?? ''} ${o.titulo} ${d.cliente.nome}',
          ).contains(termo)) {
        continue;
      }
      saida.add(d);
    }
    return saida;
  }

  Future<OrcamentoDetalhe> detalhe(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    return _detalhe(await _orcamento(id));
  }

  /// O orçamento que originou a OS (para o previsto × realizado).
  Future<PrevistoOs?> previstoDaOs(String executorId, String servicoId) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final o =
        await (_db.select(_db.orcamentos)..where(
              (t) => t.servicoId.equals(servicoId) & t.excluidoEm.isNull(),
            ))
            .getSingleOrNull();
    if (o == null) return null;
    return PrevistoOs(orcamento: await _detalhe(o));
  }

  /// Agilidade: itens usados antes com esta descrição (último preço e
  /// custo), para o próximo orçamento sair mais rápido.
  Future<List<OrcamentoItemRow>> itensUsados(
    String executorId, {
    String texto = '',
    int limite = 15,
  }) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final termo = normalizarTexto(texto);
    final todos =
        await (_db.select(_db.orcamentoItens)
              ..where((i) => i.excluidoEm.isNull())
              ..orderBy([(i) => OrderingTerm.desc(i.criadoEm)]))
            .get();
    final vistos = <String>{};
    final saida = <OrcamentoItemRow>[];
    for (final i in todos) {
      final chave = normalizarTexto(i.descricao);
      if (!vistos.add(chave)) continue;
      if (termo.isNotEmpty && !chave.contains(termo)) continue;
      saida.add(i);
      if (saida.length >= limite) break;
    }
    return saida;
  }

  // ---------------------------------------------------------------------
  // Elaborar
  // ---------------------------------------------------------------------

  Future<String> criar(String executorId, DadosOrcamento d) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    _validar(d);
    final id = novoId();
    await _db.transaction(() async {
      await _clienteValido(d.clienteId);
      await _piscinaValida(d.clienteId, d.piscinaId);
      final agora = _agora();
      final numero = numerar ? await _db.proximoValor(_tabela) : null;
      await _db
          .into(_db.orcamentos)
          .insert(
            OrcamentosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              numero: Value(numero),
              clienteId: d.clienteId,
              piscinaId: Value(d.piscinaId),
              data: soData(d.data),
              validoAte: Value(
                d.validoAte == null ? null : soData(d.validoAte!),
              ),
              tipo: d.tipo.codigo,
              titulo: d.titulo.trim(),
              desconto: Value(d.desconto),
              condicoesPagamento: Value(textoOuNulo(d.condicoesPagamento)),
              prazoExecucao: Value(textoOuNulo(d.prazoExecucao)),
              observacoes: Value(textoOuNulo(d.observacoes)),
            ),
          );
      await _gravarItens(executorId, id, d.itens);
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

  /// Altera um orçamento ainda não decidido (os itens são trocados).
  Future<void> alterar(String executorId, String id, DadosOrcamento d) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    _validar(d);
    await _db.transaction(() async {
      final o = await _orcamento(id);
      if (!SituacaoOrcamento.doCodigo(o.situacao).editavel) {
        throw ErroRegra(
          'Orçamento ${SituacaoOrcamento.doCodigo(o.situacao).nome.toLowerCase()}'
          ' não pode ser alterado. Use "Duplicar" para fazer outro.',
        );
      }
      await _clienteValido(d.clienteId);
      await _piscinaValida(d.clienteId, d.piscinaId);
      final agora = _agora();
      final antes = await _detalhe(o);
      await (_db.update(_db.orcamentos)..where((t) => t.id.equals(id))).write(
        OrcamentosCompanion(
          clienteId: Value(d.clienteId),
          piscinaId: Value(d.piscinaId),
          data: Value(soData(d.data)),
          validoAte: Value(d.validoAte == null ? null : soData(d.validoAte!)),
          tipo: Value(d.tipo.codigo),
          titulo: Value(d.titulo.trim()),
          desconto: Value(d.desconto),
          condicoesPagamento: Value(textoOuNulo(d.condicoesPagamento)),
          prazoExecucao: Value(textoOuNulo(d.prazoExecucao)),
          observacoes: Value(textoOuNulo(d.observacoes)),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(o.versao + 1),
        ),
      );
      await (_db.update(
        _db.orcamentoItens,
      )..where((i) => i.orcamentoId.equals(id) & i.excluidoEm.isNull())).write(
        OrcamentoItensCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
        ),
      );
      await _gravarItens(executorId, id, d.itens);
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: id,
        antes: {'total': antes.total, 'itens': antes.itens.length},
        depois: {'total': d.subtotal - d.desconto, 'itens': d.itens.length},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Agilidade: copia um orçamento (para outro cliente ou de novo), como
  /// rascunho com a data de hoje.
  Future<String> duplicar(
    String executorId,
    String id, {
    String? clienteId,
  }) async {
    final d = await detalhe(executorId, id);
    final hoje = soData(_agora());
    final validade = d.orcamento.validoAte == null
        ? null
        : hoje.add(d.orcamento.validoAte!.difference(d.orcamento.data));
    return criar(
      executorId,
      DadosOrcamento(
        clienteId: clienteId ?? d.orcamento.clienteId,
        piscinaId: clienteId == null ? d.orcamento.piscinaId : null,
        tipo: d.tipo,
        titulo: d.orcamento.titulo,
        data: hoje,
        validoAte: validade,
        desconto: d.orcamento.desconto,
        condicoesPagamento: d.orcamento.condicoesPagamento,
        prazoExecucao: d.orcamento.prazoExecucao,
        observacoes: d.orcamento.observacoes,
        itens: [for (final i in d.itens) ItemOrcamentoDados.daLinha(i)],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Decidir
  // ---------------------------------------------------------------------

  /// Marca como enviado ao cliente (ex.: depois de gerar o PDF).
  Future<void> marcarEnviado(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    await _db.transaction(() async {
      final o = await _orcamento(id);
      if (o.situacao != SituacaoOrcamento.rascunho.codigo) return;
      await _mudarSituacao(
        executorId,
        o,
        SituacaoOrcamento.enviado,
        extra: OrcamentosCompanion(enviadoEm: Value(_agora())),
      );
    });
  }

  /// O cliente aprovou: cria a OS (agendada na data combinada) e, se
  /// pedido, a receita a receber ligada a ela. Retorna o ID da OS.
  Future<String> aprovar(String executorId, String id, DadosAprovacao a) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (a.gerarReceita) {
      await _permissoes.exigir(executorId, P.financeiroLancar);
    }
    late String servicoId;
    await _db.transaction(() async {
      final o = await _orcamento(id);
      final situacao = SituacaoOrcamento.doCodigo(o.situacao);
      if (!situacao.editavel) {
        throw ErroRegra(
          'Este orçamento já está ${situacao.nome.toLowerCase()}.',
        );
      }
      final d = await _detalhe(o);
      if (d.total <= 0) throw ErroRegra('O orçamento está sem valor.');
      final atend = ServicoAtendimentos(
        _db,
        relogio: _agora,
        dispositivoId: dispositivoId,
      );
      var tipoId = a.tipoServicoId;
      if (tipoId == null) {
        final tipos = await atend.tipos(executorId);
        final chave = chaveTipoServico(d.tipo.tipoServicoSugerido);
        tipoId =
            (tipos
                        .where((t) => chaveTipoServico(t.nome) == chave)
                        .firstOrNull ??
                    tipos.first)
                .id;
      }
      servicoId = (await atend.registrar(
        executorId,
        o.clienteId,
        DadosServico(
          tipoId: tipoId,
          natureza: NaturezaServico.extra,
          data: a.dataServico,
          situacao: SituacaoServico.agendado,
          tecnicoId: a.tecnicoId,
          descricao: '${d.numero}: ${o.titulo}',
          materiais: [
            for (final i in d.itens)
              if (i.tipo != TipoItemOrcamento.servico.codigo)
                MaterialServico(
                  i.descricao,
                  '${_qtd(i.quantidade)}${i.unidade == null ? '' : ' ${i.unidade}'}',
                ),
          ],
        ),
      )).servicoId;
      final valorReceita = a.valorReceita ?? d.total;
      if (a.gerarReceita && valorReceita > 0) {
        await ServicoFinanceiro(
          _db,
          relogio: _agora,
          dispositivoId: dispositivoId,
          numerar: numerar,
        ).registrarDeOrcamento(
          executorId,
          DadosLancamento(
            tipo: TipoLancamento.receita,
            descricao: '${d.numero}: ${o.titulo}',
            categoriaId:
                a.categoriaId ??
                idCategoriaPadrao(
                  TipoLancamento.receita,
                  'Orçamentos aprovados',
                ),
            valorTotal: valorReceita,
            dataOperacao: soData(_agora()),
            competencia: a.dataServico,
            clienteId: o.clienteId,
            servicoId: servicoId,
            parcelas: a.parcelas,
            primeiroVencimento: a.primeiroVencimento ?? a.dataServico,
            contaId: a.contaId,
            formaPagamentoId: a.formaPagamentoId,
            origem: OrigemLancamento.orcamento,
          ),
          orcamentoId: id,
        );
      }
      await _mudarSituacao(
        executorId,
        o,
        SituacaoOrcamento.aprovado,
        extra: OrcamentosCompanion(
          decididoEm: Value(_agora()),
          decididoPor: Value(executorId),
          servicoId: Value(servicoId),
        ),
      );
    });
    return servicoId;
  }

  /// O cliente não aceitou (o motivo ajuda a melhorar os próximos).
  Future<void> recusar(String executorId, String id, String motivo) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final o = await _orcamento(id);
      if (!SituacaoOrcamento.doCodigo(o.situacao).editavel) {
        throw ErroRegra('Este orçamento já foi decidido.');
      }
      await _mudarSituacao(
        executorId,
        o,
        SituacaoOrcamento.recusado,
        extra: OrcamentosCompanion(
          decididoEm: Value(_agora()),
          decididoPor: Value(executorId),
          motivoRecusa: Value(motivo.trim()),
        ),
      );
    });
  }

  /// Cancela um orçamento feito por engano (fica no histórico).
  Future<void> cancelar(String executorId, String id, String motivo) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final o = await _orcamento(id);
      if (!SituacaoOrcamento.doCodigo(o.situacao).editavel) {
        throw ErroRegra(
          'Orçamento já decidido não é cancelado aqui. Se aprovado, cancele '
          'a OS e a receita.',
        );
      }
      await _mudarSituacao(
        executorId,
        o,
        SituacaoOrcamento.cancelado,
        extra: OrcamentosCompanion(
          decididoEm: Value(_agora()),
          decididoPor: Value(executorId),
          motivoRecusa: Value(motivo.trim()),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------
  // Dados da empresa (cabeçalho do PDF)
  // ---------------------------------------------------------------------

  Future<DadosEmpresa> dadosEmpresa() async {
    Future<String?> ler(String c) => _db.lerConfiguracao('empresa.$c');
    final dias = int.tryParse(await ler('validade_dias') ?? '');
    return DadosEmpresa(
      nome: await ler('nome') ?? 'AquaPlin Serviços em Piscinas',
      documento: await ler('documento'),
      telefone: await ler('telefone'),
      whatsapp: await ler('whatsapp'),
      email: await ler('email'),
      instagram: await ler('instagram'),
      endereco: await ler('endereco'),
      responsavel: await ler('responsavel'),
      validadeDias: dias ?? DadosEmpresa.validadePadrao,
      condicoesPadrao: await ler('condicoes'),
      prazoPadrao: await ler('prazo') ?? DadosEmpresa.prazoSugerido,
      observacoesPadrao: await ler('observacoes'),
    );
  }

  Future<void> salvarDadosEmpresa(String executorId, DadosEmpresa d) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (d.nome.trim().isEmpty) throw ErroRegra('Informe o nome da empresa.');
    if (d.validadeDias < 1 || d.validadeDias > 365) {
      throw ErroRegra('A validade padrão deve ficar entre 1 e 365 dias.');
    }
    final agora = _agora();
    await _db.transaction(() async {
      for (final (chave, valor) in [
        ('nome', d.nome.trim()),
        ('documento', d.documento),
        ('telefone', d.telefone),
        ('whatsapp', d.whatsapp),
        ('email', d.email),
        ('instagram', d.instagram),
        ('endereco', d.endereco),
        ('responsavel', d.responsavel),
        ('validade_dias', '${d.validadeDias}'),
        ('condicoes', d.condicoesPadrao),
        ('prazo', d.prazoPadrao),
        ('observacoes', d.observacoesPadrao),
      ]) {
        final v = textoOuNulo(valor);
        final c = 'empresa.$chave';
        if (v == null) {
          await (_db.delete(
            _db.configuracoes,
          )..where((t) => t.chave.equals(c))).go();
        } else {
          await _db
              .into(_db.configuracoes)
              .insertOnConflictUpdate(
                ConfiguracoesCompanion.insert(
                  chave: c,
                  valor: v,
                  atualizadoEm: agora,
                ),
              );
        }
      }
    });
  }

  // ---------------------------------------------------------------------
  // Numeração
  // ---------------------------------------------------------------------

  /// Número que o próximo orçamento vai receber.
  Future<int> proximoNumero() async {
    final linha = await (_db.select(
      _db.sequencias,
    )..where((t) => t.nome.equals(_tabela))).getSingleOrNull();
    return (linha?.ultimoValor ?? 0) + 1;
  }

  /// Continua a numeração que a AquaPlin já usava no papel (ex.: o
  /// próximo é 18). Não pode repetir um número já usado.
  Future<void> definirProximoNumero(String executorId, int proximo) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (proximo < 1) throw ErroRegra('O número deve ser 1 ou maior.');
    await _db.transaction(() async {
      final maior = await _db
          .customSelect('SELECT MAX(numero) AS m FROM orcamentos')
          .getSingle();
      final usado = maior.read<int?>('m') ?? 0;
      if (proximo <= usado) {
        throw ErroRegra(
          'O número ${numeroCurtoOrcamento(usado)} já foi usado. '
          'Escolha ${usado + 1} ou maior.',
        );
      }
      await _db
          .into(_db.sequencias)
          .insert(
            SequenciasCompanion.insert(nome: _tabela),
            mode: InsertMode.insertOrIgnore,
          );
      await (_db.update(_db.sequencias)..where((t) => t.nome.equals(_tabela)))
          .write(SequenciasCompanion(ultimoValor: Value(proximo - 1)));
    });
  }

  // ---------------------------------------------------------------------
  // Aviso de vencimento
  // ---------------------------------------------------------------------

  /// Orçamentos em aberto que vencem nos próximos [dias] (ou hoje), para
  /// lembrar de cobrar a resposta do cliente.
  Future<List<OrcamentoDetalhe>> vencendo(
    String executorId, {
    int dias = 3,
  }) async {
    final hoje = soData(_agora());
    final todos = await pesquisar(executorId);
    return [
      for (final d in todos)
        if (d.situacao.editavel &&
            d.orcamento.validoAte != null &&
            !d.orcamento.validoAte!.isBefore(hoje) &&
            d.diasParaVencer(hoje)! <= dias)
          d,
    ]..sort((a, b) => a.orcamento.validoAte!.compareTo(b.orcamento.validoAte!));
  }

  // ---------------------------------------------------------------------
  // Modelos prontos
  // ---------------------------------------------------------------------

  Future<List<ModeloOrcamento>> modelos(String executorId) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    final linhas =
        await (_db.select(_db.orcamentoModelos)
              ..where((m) => m.excluidoEm.isNull())
              ..orderBy([(m) => OrderingTerm.asc(m.nome)]))
            .get();
    return [for (final l in linhas) ModeloOrcamento._daLinha(l)];
  }

  /// Guarda o orçamento como modelo (itens, preços e textos), para o
  /// próximo sair com poucos cliques. Mesmo nome = atualiza o modelo.
  Future<String> salvarComoModelo(
    String executorId,
    String orcamentoId,
    String nome,
  ) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (nome.trim().isEmpty) throw ErroRegra('Dê um nome ao modelo.');
    final d = await _detalhe(await _orcamento(orcamentoId));
    final agora = _agora();
    final itens = jsonEncode([
      for (final i in d.itens) ItemOrcamentoDados.daLinha(i).paraJson(),
    ]);
    final existente =
        (await (_db.select(
              _db.orcamentoModelos,
            )..where((m) => m.excluidoEm.isNull())).get())
            .where((m) => normalizarTexto(m.nome) == normalizarTexto(nome))
            .firstOrNull;
    final dados = OrcamentoModelosCompanion(
      nome: Value(nome.trim()),
      tipo: Value(d.orcamento.tipo),
      titulo: Value(d.orcamento.titulo),
      itens: Value(itens),
      desconto: Value(d.orcamento.desconto),
      condicoesPagamento: Value(d.orcamento.condicoesPagamento),
      prazoExecucao: Value(d.orcamento.prazoExecucao),
      observacoes: Value(d.orcamento.observacoes),
      atualizadoEm: Value(agora),
      atualizadoPor: Value(executorId),
    );
    if (existente != null) {
      await (_db.update(_db.orcamentoModelos)
            ..where((m) => m.id.equals(existente.id)))
          .write(dados.copyWith(versao: Value(existente.versao + 1)));
      return existente.id;
    }
    final id = novoId();
    await _db
        .into(_db.orcamentoModelos)
        .insert(
          dados.copyWith(
            id: Value(id),
            criadoEm: Value(agora),
            criadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
          ),
        );
    return id;
  }

  Future<void> excluirModelo(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    await (_db.update(
      _db.orcamentoModelos,
    )..where((m) => m.id.equals(id))).write(
      OrcamentoModelosCompanion(
        excluidoEm: Value(_agora()),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Internos
  // ---------------------------------------------------------------------

  void _validar(DadosOrcamento d) {
    final problemas = [
      if (d.titulo.trim().isEmpty) 'Informe o título do orçamento.',
      if (d.itens.isEmpty) 'Inclua pelo menos um item.',
      for (final (n, i) in d.itens.indexed) ...[
        if (i.descricao.trim().isEmpty) 'Descreva o item ${n + 1}.',
        if (!(i.quantidade > 0)) 'Informe a quantidade do item ${n + 1}.',
        if (i.valorUnitario < 0)
          'O valor do item ${n + 1} não pode ser negativo.',
      ],
      if (d.desconto < 0) 'O desconto não pode ser negativo.',
      if (d.desconto > d.subtotal) 'O desconto é maior que o total.',
      if (d.validoAte != null && soData(d.validoAte!).isBefore(soData(d.data)))
        'A validade não pode ser antes da data do orçamento.',
    ];
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
  }

  Future<void> _gravarItens(
    String executorId,
    String orcamentoId,
    List<ItemOrcamentoDados> itens,
  ) async {
    final agora = _agora();
    for (final (n, i) in itens.indexed) {
      await _db
          .into(_db.orcamentoItens)
          .insert(
            OrcamentoItensCompanion.insert(
              id: novoId(),
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              orcamentoId: orcamentoId,
              ordem: n + 1,
              tipo: i.tipo.codigo,
              produtoId: Value(i.produtoId),
              descricao: i.descricao.trim(),
              quantidade: i.quantidade,
              unidade: Value(textoOuNulo(i.unidade)),
              valorUnitario: i.valorUnitario,
              custoUnitario: Value(i.custoUnitario),
              composicaoId: Value(i.composicaoId),
            ),
          );
    }
  }

  Future<void> _mudarSituacao(
    String executorId,
    OrcamentoRow o,
    SituacaoOrcamento nova, {
    OrcamentosCompanion extra = const OrcamentosCompanion(),
  }) async {
    final agora = _agora();
    await (_db.update(_db.orcamentos)..where((t) => t.id.equals(o.id))).write(
      extra.copyWith(
        situacao: Value(nova.codigo),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
        versao: Value(o.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabela,
      registroId: o.id,
      antes: {'situacao': o.situacao},
      depois: {'situacao': nova.codigo},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<void> _clienteValido(String clienteId) async {
    final c = await (_db.select(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
  }

  Future<void> _piscinaValida(String clienteId, String? piscinaId) async {
    if (piscinaId == null) return;
    final p = await (_db.select(
      _db.piscinas,
    )..where((t) => t.id.equals(piscinaId))).getSingleOrNull();
    if (p == null || p.excluidoEm != null || p.clienteId != clienteId) {
      throw ErroRegra('A piscina escolhida não é deste cliente.');
    }
  }

  Future<OrcamentoRow> _orcamento(String id) async {
    final o = await (_db.select(
      _db.orcamentos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (o == null || o.excluidoEm != null) {
      throw ErroRegra('Orçamento não encontrado.');
    }
    return o;
  }

  Future<OrcamentoDetalhe> _detalhe(OrcamentoRow o) async {
    final itens =
        await (_db.select(_db.orcamentoItens)
              ..where((i) => i.orcamentoId.equals(o.id) & i.excluidoEm.isNull())
              ..orderBy([(i) => OrderingTerm.asc(i.ordem)]))
            .get();
    final cliente = await (_db.select(
      _db.clientes,
    )..where((c) => c.id.equals(o.clienteId))).getSingle();
    String? numeroOs;
    if (o.servicoId != null) {
      final s = await (_db.select(
        _db.servicos,
      )..where((t) => t.id.equals(o.servicoId!))).getSingleOrNull();
      numeroOs = s == null ? null : formatarNumeroOs(s.numeroOs);
    }
    final receitas =
        await (_db.select(_db.lancamentos)..where(
              (l) =>
                  l.origem.equals(OrigemLancamento.orcamento.codigo) &
                  l.origemId.equals(o.id) &
                  l.excluidoEm.isNull(),
            ))
            .get();
    PiscinaRow? piscina;
    if (o.piscinaId != null) {
      piscina = await (_db.select(
        _db.piscinas,
      )..where((t) => t.id.equals(o.piscinaId!))).getSingleOrNull();
    } else {
      final ps =
          await (_db.select(_db.piscinas)..where(
                (t) =>
                    t.clienteId.equals(o.clienteId) &
                    t.excluidoEm.isNull() &
                    t.arquivadoEm.isNull(),
              ))
              .get();
      if (ps.length == 1) piscina = ps.single;
    }
    final enderecos =
        await (_db.select(_db.enderecos)
              ..where(
                (e) => e.clienteId.equals(o.clienteId) & e.excluidoEm.isNull(),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.principal)]))
            .get();
    final endereco =
        enderecos.where((e) => e.id == piscina?.enderecoId).firstOrNull ??
        enderecos.firstOrNull;
    return OrcamentoDetalhe(
      orcamento: o,
      itens: itens,
      cliente: cliente,
      piscina: piscina,
      endereco: endereco,
      numeroOs: numeroOs,
      receitas: receitas,
    );
  }
}

/// Dados da empresa no cabeçalho do PDF e os textos padrão de um
/// orçamento novo (Agenda › Orçamentos › Dados da empresa no PDF).
class DadosEmpresa {
  const DadosEmpresa({
    required this.nome,
    this.documento,
    this.telefone,
    this.whatsapp,
    this.email,
    this.instagram,
    this.endereco,
    this.responsavel,
    this.validadeDias = validadePadrao,
    this.condicoesPadrao,
    this.prazoPadrao,
    this.observacoesPadrao,
  });

  static const validadePadrao = 7;
  static const prazoSugerido = 'A combinar após aprovação do orçamento.';

  final String nome;

  /// CNPJ (ou CPF).
  final String? documento;
  final String? telefone;
  final String? whatsapp;
  final String? email;

  /// Perfil no Instagram, ex.: @aquaplin.piscinas.
  final String? instagram;
  final String? endereco;

  /// Quem assina pela empresa (nome embaixo da assinatura).
  final String? responsavel;

  /// Validade padrão de um orçamento novo, em dias.
  final int validadeDias;
  final String? condicoesPadrao;
  final String? prazoPadrao;
  final String? observacoesPadrao;
}

/// Modelo pronto de orçamento (ex.: "Limpeza mensal", "Troca de areia").
class ModeloOrcamento {
  const ModeloOrcamento({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.titulo,
    required this.itens,
    this.desconto = 0,
    this.condicoesPagamento,
    this.prazoExecucao,
    this.observacoes,
  });

  factory ModeloOrcamento._daLinha(OrcamentoModeloRow l) {
    List<ItemOrcamentoDados> itens;
    try {
      itens = [
        for (final j in jsonDecode(l.itens) as List)
          ItemOrcamentoDados.deJson((j as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      itens = const [];
    }
    return ModeloOrcamento(
      id: l.id,
      nome: l.nome,
      tipo: TipoOrcamento.doCodigo(l.tipo),
      titulo: l.titulo,
      itens: itens,
      desconto: l.desconto,
      condicoesPagamento: l.condicoesPagamento,
      prazoExecucao: l.prazoExecucao,
      observacoes: l.observacoes,
    );
  }

  final String id;
  final String nome;
  final TipoOrcamento tipo;
  final String titulo;
  final List<ItemOrcamentoDados> itens;
  final int desconto;
  final String? condicoesPagamento;
  final String? prazoExecucao;
  final String? observacoes;

  int get total => itens.fold(0, (s, i) => s + i.total) - desconto;
}

/// Mensagem pronta para mandar o orçamento pelo WhatsApp.
String mensagemWhatsAppOrcamento(OrcamentoDetalhe d, DadosEmpresa empresa) {
  final primeiro = d.cliente.nome.trim().split(RegExp(r'\s+')).first;
  final validade = d.orcamento.validoAte == null
      ? ''
      : ', válido até ${_dataBr(d.orcamento.validoAte!)}';
  return 'Olá, $primeiro! Segue o orçamento nº ${d.numeroCurto} da '
      '${empresa.nome} (${d.orcamento.titulo}), no valor de '
      '${formatarDinheiro(d.total)}$validade. Qualquer dúvida, estou à '
      'disposição.';
}

String _dataBr(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

String _qtd(double v) {
  final t = v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return t.replaceAll('.', ',');
}
