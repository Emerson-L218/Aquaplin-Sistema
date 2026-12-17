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

/// Número legível do orçamento, ex.: ORC-00012.
String formatarNumeroOrcamento(int? numero) => numero == null
    ? 'ORC-(a definir)'
    : 'ORC-${numero.toString().padLeft(5, '0')}';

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

  int get total => (quantidade * valorUnitario).round();
  int get custo => ((custoUnitario ?? 0) * quantidade).round();
}

class DadosOrcamento {
  const DadosOrcamento({
    required this.clienteId,
    required this.tipo,
    required this.titulo,
    required this.itens,
    required this.data,
    this.validoAte,
    this.desconto = 0,
    this.condicoesPagamento,
    this.prazoExecucao,
    this.observacoes,
  });

  final String clienteId;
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
    this.numeroOs,
    this.receitas = const [],
  });

  final OrcamentoRow orcamento;
  final List<OrcamentoItemRow> itens;
  final ClienteRow cliente;
  final String? numeroOs;
  final List<LancamentoRow> receitas;

  SituacaoOrcamento get situacao =>
      SituacaoOrcamento.doCodigo(orcamento.situacao);
  TipoOrcamento get tipo => TipoOrcamento.doCodigo(orcamento.tipo);
  String get numero => formatarNumeroOrcamento(orcamento.numero);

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
      final agora = _agora();
      final antes = await _detalhe(o);
      await (_db.update(_db.orcamentos)..where((t) => t.id.equals(id))).write(
        OrcamentosCompanion(
          clienteId: Value(d.clienteId),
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
        tipo: d.tipo,
        titulo: d.orcamento.titulo,
        data: hoje,
        validoAte: validade,
        desconto: d.orcamento.desconto,
        condicoesPagamento: d.orcamento.condicoesPagamento,
        prazoExecucao: d.orcamento.prazoExecucao,
        observacoes: d.orcamento.observacoes,
        itens: [
          for (final i in d.itens)
            ItemOrcamentoDados(
              tipo: TipoItemOrcamento.doCodigo(i.tipo),
              produtoId: i.produtoId,
              descricao: i.descricao,
              quantidade: i.quantidade,
              unidade: i.unidade,
              valorUnitario: i.valorUnitario,
              custoUnitario: i.custoUnitario,
            ),
        ],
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
      if (a.gerarReceita) {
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
            valorTotal: d.total,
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

  Future<DadosEmpresa> dadosEmpresa() async => DadosEmpresa(
    nome:
        await _db.lerConfiguracao(_cfgNome) ?? 'AquaPlin Serviços em Piscinas',
    documento: await _db.lerConfiguracao(_cfgDocumento),
    telefone: await _db.lerConfiguracao(_cfgTelefone),
    email: await _db.lerConfiguracao(_cfgEmail),
    endereco: await _db.lerConfiguracao(_cfgEndereco),
  );

  Future<void> salvarDadosEmpresa(String executorId, DadosEmpresa d) async {
    await _permissoes.exigir(executorId, P.orcamentos);
    if (d.nome.trim().isEmpty) throw ErroRegra('Informe o nome da empresa.');
    final agora = _agora();
    await _db.transaction(() async {
      for (final (chave, valor) in [
        (_cfgNome, d.nome.trim()),
        (_cfgDocumento, d.documento),
        (_cfgTelefone, d.telefone),
        (_cfgEmail, d.email),
        (_cfgEndereco, d.endereco),
      ]) {
        final v = textoOuNulo(valor);
        if (v == null) {
          await (_db.delete(
            _db.configuracoes,
          )..where((c) => c.chave.equals(chave))).go();
        } else {
          await _db
              .into(_db.configuracoes)
              .insertOnConflictUpdate(
                ConfiguracoesCompanion.insert(
                  chave: chave,
                  valor: v,
                  atualizadoEm: agora,
                ),
              );
        }
      }
    });
  }

  static const _cfgNome = 'empresa.nome';
  static const _cfgDocumento = 'empresa.documento';
  static const _cfgTelefone = 'empresa.telefone';
  static const _cfgEmail = 'empresa.email';
  static const _cfgEndereco = 'empresa.endereco';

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
    return OrcamentoDetalhe(
      orcamento: o,
      itens: itens,
      cliente: cliente,
      numeroOs: numeroOs,
      receitas: receitas,
    );
  }
}

/// Dados da empresa no cabeçalho do PDF (Configurações › Orçamentos).
class DadosEmpresa {
  const DadosEmpresa({
    required this.nome,
    this.documento,
    this.telefone,
    this.email,
    this.endereco,
  });

  final String nome;
  final String? documento;
  final String? telefone;
  final String? email;
  final String? endereco;
}

String _qtd(double v) {
  final t = v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return t.replaceAll('.', ',');
}
