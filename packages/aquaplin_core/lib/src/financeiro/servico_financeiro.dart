import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart' show lerPeriodoInverno;
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import '../sincronizacao/conflito.dart';
import '../estoque/servico_estoque.dart'
    show MotivoMovimentacao, ServicoEstoque;
import '../produtos/servico_produtos.dart';
import '../servicos/servico_atendimentos.dart' show formatarNumeroOs;
import 'calculos_financeiros.dart';
import 'catalogo_financeiro.dart';
import 'leitor_extrato.dart';
import 'leitor_nfe.dart';
import 'servico_fornecedores.dart';

part 'historico_legivel.dart';
part 'servico_cartoes.dart';
part 'servico_os_financeiro.dart';
part 'servico_painel_financeiro.dart';
part 'servico_extratos.dart';
part 'servico_faturas.dart';
part 'servico_conciliacao_faturas.dart';
part 'servico_lembretes.dart';
part 'servico_estoque_empresa.dart';
part 'servico_relatorios_financeiros.dart';

/// Número legível do lançamento, ex.: LAN-000042.
String formatarNumeroLancamento(int? numero) => numero == null
    ? 'LAN-(a definir)'
    : 'LAN-${numero.toString().padLeft(6, '0')}';

/// Dia de vencimento das mensalidades quando o cliente não tem um definido.
const diaVencimentoPadrao = 10;

/// Como as parcelas entram na visão por competência.
enum ModoCompetenciaParcelas {
  /// Cada parcela no seu mês (padrão; exemplo do pedido: 1/3 em dezembro,
  /// 2/3 em janeiro, 3/3 em fevereiro).
  parcela('PARCELA', 'Cada parcela no seu mês'),

  /// Todas as parcelas no mês da compra.
  compra('COMPRA', 'Tudo no mês da compra');

  const ModoCompetenciaParcelas(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static ModoCompetenciaParcelas doCodigo(String? c) =>
      values.firstWhere((m) => m.codigo == c, orElse: () => parcela);
}

/// Dados de um novo lançamento (receita ou despesa).
class DadosLancamento {
  const DadosLancamento({
    required this.tipo,
    required this.descricao,
    required this.categoriaId,
    required this.valorTotal,
    required this.dataOperacao,
    this.subcategoriaId,
    this.classificacao,
    this.competencia,
    this.formaPagamentoId,
    this.contaId,
    this.clienteId,
    this.fornecedorId,
    this.servicoId,
    this.finalidade,
    this.observacoes,
    this.responsavelId,
    this.parcelas = 1,
    this.primeiroVencimento,
    this.vencimentos,
    this.recorrenciaMeses = 1,
    this.pagoEm,
    this.valorPago,
    this.origem = OrigemLancamento.manual,
    this.cartaoId,
    this.faturaReferencia,
    this.rateio = const [],
  });

  final TipoLancamento tipo;
  final String descricao;
  final String categoriaId;
  final String? subcategoriaId;

  /// Obrigatória nas despesas.
  final ClassificacaoDespesa? classificacao;

  /// Valor total em centavos.
  final int valorTotal;
  final DateTime dataOperacao;

  /// Mês de competência (padrão: mês de [dataOperacao]).
  final DateTime? competencia;
  final String? formaPagamentoId;
  final String? contaId;
  final String? clienteId;
  final String? fornecedorId;
  final String? servicoId;
  final String? finalidade;
  final String? observacoes;

  /// Quem realizou o gasto (padrão: quem lança).
  final String? responsavelId;

  /// Quantidade de parcelas (1 = à vista).
  final int parcelas;

  /// Vencimento da 1ª parcela (padrão: [dataOperacao]).
  final DateTime? primeiroVencimento;

  /// Vencimentos ajustados à mão (um por parcela). Se nulo, mensais.
  final List<DateTime>? vencimentos;

  /// Lançamento recorrente: repete o mesmo valor por N meses (ex.: aluguel).
  final int recorrenciaMeses;

  /// Se informado, registra o pagamento/recebimento da 1ª parcela nesta
  /// data (à vista pago, ou pago em parte com [valorPago]).
  final DateTime? pagoEm;

  /// Valor pago agora (centavos). Padrão: a 1ª parcela inteira.
  final int? valorPago;
  final OrigemLancamento origem;

  /// Compra no cartão de crédito: as parcelas caem nas faturas (os
  /// vencimentos são os das faturas) e são pagas pela fatura.
  final String? cartaoId;

  /// Fatura da 1ª parcela (mês do vencimento). Padrão: calculada pela data
  /// da compra e pelo dia de fechamento do cartão.
  final DateTime? faturaReferencia;

  /// Divide o valor entre várias Ordens de Serviço (a soma das partes tem
  /// de ser o valor total). Vazio = sem rateio.
  final List<RateioOs> rateio;
}

/// Campos que podem ser corrigidos depois do lançamento (valores e
/// parcelas não: para isso, cancela-se e lança-se de novo).
class AlteracaoLancamento {
  const AlteracaoLancamento({
    required this.descricao,
    required this.categoriaId,
    this.subcategoriaId,
    this.classificacao,
    required this.competencia,
    this.formaPagamentoId,
    this.contaId,
    this.clienteId,
    this.fornecedorId,
    this.finalidade,
    this.observacoes,
    this.responsavelId,
  });

  final String descricao;
  final String categoriaId;
  final String? subcategoriaId;
  final ClassificacaoDespesa? classificacao;
  final DateTime competencia;
  final String? formaPagamentoId;
  final String? contaId;
  final String? clienteId;
  final String? fornecedorId;
  final String? finalidade;
  final String? observacoes;
  final String? responsavelId;
}

/// Pagamento ou recebimento de uma parcela.
class DadosBaixa {
  const DadosBaixa({
    required this.data,
    required this.valor,
    this.contaId,
    this.formaPagamentoId,
    this.observacoes,
  });
  final DateTime data;
  final int valor;
  final String? contaId;
  final String? formaPagamentoId;
  final String? observacoes;
}

/// Que data o filtro de período usa.
enum CampoDataFiltro { vencimento, competencia }

/// Situação para filtrar a lista.
enum FiltroSituacao {
  todas('Todas'),
  emAberto('Em aberto'),
  vencidas('Vencidas'),
  quitadas('Pagas / recebidas'),
  aguardandoAprovacao('Aguardando aprovação'),
  canceladas('Canceladas');

  const FiltroSituacao(this.nome);
  final String nome;
}

class FiltroLancamentos {
  const FiltroLancamentos({
    this.tipo,
    this.de,
    this.ate,
    this.campoData = CampoDataFiltro.vencimento,
    this.situacao = FiltroSituacao.todas,
    this.clienteId,
    this.fornecedorId,
    this.categoriaId,
    this.classificacao,
    this.texto = '',
    this.cartaoId,
    this.faturaId,
  });

  final TipoLancamento? tipo;

  /// Período (inclusive). Nulo = sem limite.
  final DateTime? de;
  final DateTime? ate;
  final CampoDataFiltro campoData;
  final FiltroSituacao situacao;
  final String? clienteId;
  final String? fornecedorId;

  /// Categoria ou subcategoria.
  final String? categoriaId;
  final ClassificacaoDespesa? classificacao;
  final String texto;

  /// Só compras deste cartão / parcelas desta fatura.
  final String? cartaoId;
  final String? faturaId;
}

/// Uma linha das listas (uma parcela, com os dados do lançamento).
class LinhaFinanceira {
  LinhaFinanceira({
    required this.parcela,
    required this.lancamento,
    this.categoria,
    this.subcategoria,
    this.cliente,
    this.fornecedor,
  });

  final ParcelaRow parcela;
  final LancamentoRow lancamento;
  final String? categoria;
  final String? subcategoria;
  final String? cliente;
  final String? fornecedor;

  TipoLancamento get tipo => TipoLancamento.doCodigo(lancamento.tipo);
  int get emAberto => parcela.valor - parcela.valorPago;
  bool get cancelado => lancamento.canceladoEm != null;

  bool vencida(DateTime hoje) =>
      !cancelado &&
      parcela.situacao != SituacaoParcela.pago.codigo &&
      parcela.vencimento.isBefore(soData(hoje));
}

/// Tudo o que se sabe sobre um lançamento: origem, ligações, parcelas,
/// pagamentos, comprovantes e lançamentos irmãos (recorrência).
class DetalheLancamento {
  DetalheLancamento({
    required this.lancamento,
    required this.parcelas,
    required this.baixas,
    required this.comprovantes,
    required this.nomes,
    required this.recorrentes,
  });

  final LancamentoRow lancamento;
  final List<ParcelaRow> parcelas;

  /// Baixas por parcela (inclui as estornadas, marcadas).
  final Map<String, List<BaixaRow>> baixas;
  final List<ComprovanteRow> comprovantes;

  /// Nomes legíveis: categoria, subcategoria, cliente, fornecedor,
  /// responsavel, criador, aprovador, conta, forma, os, usuários das baixas.
  final Map<String, String> nomes;

  /// Outros lançamentos da mesma recorrência.
  final List<LancamentoRow> recorrentes;

  TipoLancamento get tipo => TipoLancamento.doCodigo(lancamento.tipo);
  int get totalPago => parcelas.fold(0, (s, p) => s + p.valorPago);
  int get totalEmAberto => lancamento.valorTotal - totalPago;
}

/// Item do histórico de alterações de um lançamento.
class ItemHistoricoFinanceiro {
  ItemHistoricoFinanceiro(
    this.registro,
    this.usuario,
    this.descricao,
    this.mudanca,
  );
  final AuditoriaRow registro;
  final String? usuario;

  /// O que mudou de lugar (ex.: "Parcela 2/3").
  final String descricao;

  /// A mudança em português (ex.: "Valor final: de R$ 350,00 para R$ 320,00").
  final String mudanca;
}

/// Totais de um mês para o painel.
class ResumoFinanceiro {
  ResumoFinanceiro({
    required this.mes,
    required this.recebido,
    required this.pago,
    required this.receitasCompetencia,
    required this.despesasCompetencia,
    required this.despesasPorClassificacao,
    required this.aReceberNoMes,
    required this.aPagarNoMes,
    required this.receitasVencidas,
    required this.despesasVencidas,
    required this.aguardandoAprovacao,
    required this.quantidadeAguardando,
    required this.despesasPorCategoria,
    required this.receitasPorCategoria,
    required this.saldosContas,
  });

  final DateTime mes;

  /// Dinheiro que entrou de fato no mês (recebimentos registrados).
  final int recebido;

  /// Dinheiro que saiu de fato no mês (pagamentos registrados).
  final int pago;

  /// Receitas e despesas que pertencem ao mês (competência), pagas ou não.
  final int receitasCompetencia;
  final int despesasCompetencia;
  final Map<ClassificacaoDespesa, int> despesasPorClassificacao;

  /// Ainda em aberto com vencimento no mês.
  final int aReceberNoMes;
  final int aPagarNoMes;

  /// Em aberto com vencimento antes de hoje (todos os meses).
  final int receitasVencidas;
  final int despesasVencidas;

  /// Despesas do técnico aguardando aprovação (fora dos totais).
  final int aguardandoAprovacao;
  final int quantidadeAguardando;
  final List<(String, int)> despesasPorCategoria;
  final List<(String, int)> receitasPorCategoria;

  /// Saldo registrado no sistema por conta (saldo inicial + entradas −
  /// saídas registradas). Não é o saldo conciliado com o banco.
  final List<(ContaFinanceiraRow, int)> saldosContas;

  int get resultadoCaixa => recebido - pago;
  int get resultadoCompetencia => receitasCompetencia - despesasCompetencia;
}

/// Linha da prévia de geração das mensalidades do mês.
class PreviaMensalidade {
  PreviaMensalidade({
    required this.cliente,
    required this.valor,
    required this.vencimento,
    this.faturaExistente,
    this.canceladaAntes = false,
    this.mensalidadeId,
    this.inverno = false,
  });

  final ClienteRow cliente;

  /// Registro de mensalidade usado (normal ou de inverno).
  final String? mensalidadeId;

  /// Valor da mensalidade de inverno.
  final bool inverno;

  /// Valor vigente no vencimento (centavos).
  final int valor;
  final DateTime vencimento;

  /// Já gerada neste mês (não gera de novo).
  final String? faturaExistente;
  bool get jaGerada => faturaExistente != null;

  /// A fatura deste mês foi cancelada: só gera outra se a pessoa marcar.
  final bool canceladaAntes;
}

/// Núcleo do Financeiro: lançamentos, parcelas, pagamentos, comprovantes,
/// mensalidades do mês e cadastros auxiliares. Toda gravação confere a
/// permissão de quem executa e registra a auditoria.
class ServicoFinanceiro {
  ServicoFinanceiro(
    this._db, {
    this.pastaAnexos = '',
    DateTime Function()? relogio,
    this.dispositivoId,
    this.numerar = true,
  }) : _agora = relogio ?? DateTime.now;

  /// Dá número (LAN-000001) aos lançamentos novos. Só o PC numera: no
  /// celular o número chega na sincronização.

  final AquaplinDb _db;

  /// Pasta onde ficam os arquivos (a mesma dos anexos dos clientes).
  final String pastaAnexos;
  final DateTime Function() _agora;
  final String? dispositivoId;
  final bool numerar;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabLanc = 'lancamentos';
  static const _tabParc = 'lancamento_parcelas';
  static const _tabBaixa = 'baixas';

  // -------------------------------------------------------------------------
  // Cadastros auxiliares
  // -------------------------------------------------------------------------

  /// Categorias (principais e subcategorias) de um tipo.
  Future<List<CategoriaFinanceiraRow>> categorias(
    String executorId,
    TipoLancamento tipo, {
    bool incluirInativas = false,
  }) async {
    await _exigirAlgum(executorId, [
      P.financeiroVer,
      P.financeiroLancar,
      P.despesasProprias,
    ]);
    final q = _db.select(_db.categoriasFinanceiras)
      ..where((c) {
        Expression<bool> e = c.tipo.equals(tipo.codigo) & c.excluidoEm.isNull();
        if (!incluirInativas) e = e & c.ativa.equals(true);
        return e;
      })
      ..orderBy([(c) => OrderingTerm.asc(c.nome)]);
    return q.get();
  }

  Future<String> criarCategoria(
    String executorId, {
    required TipoLancamento tipo,
    required String nome,
    String? paiId,
    ClassificacaoDespesa? classificacaoPadrao,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroCategorias);
    final n = nome.trim();
    if (n.isEmpty) throw ErroRegra('Informe o nome da categoria.');
    final id = novoId();
    await _db.transaction(() async {
      if (paiId != null) {
        final pai = await _categoria(paiId);
        if (pai.tipo != tipo.codigo || pai.paiId != null) {
          throw ErroRegra('Categoria principal inválida.');
        }
      }
      final iguais =
          await (_db.select(_db.categoriasFinanceiras)..where(
                (c) =>
                    c.tipo.equals(tipo.codigo) &
                    c.excluidoEm.isNull() &
                    (paiId == null ? c.paiId.isNull() : c.paiId.equals(paiId)),
              ))
              .get();
      if (iguais.any((c) => normalizarTexto(c.nome) == normalizarTexto(n))) {
        throw ErroRegra('Já existe uma categoria com este nome.');
      }
      final agora = _agora();
      await _db
          .into(_db.categoriasFinanceiras)
          .insert(
            CategoriasFinanceirasCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              nome: n,
              tipo: tipo.codigo,
              paiId: Value(paiId),
              classificacaoPadrao: Value(
                tipo == TipoLancamento.despesa
                    ? classificacaoPadrao?.codigo
                    : null,
              ),
            ),
          );
      await _criado('categorias_financeiras', id, executorId);
    });
    return id;
  }

  /// Renomeia, muda a classificação sugerida ou ativa/desativa. Categorias
  /// usadas nunca são apagadas.
  Future<void> alterarCategoria(
    String executorId,
    String id, {
    required String nome,
    ClassificacaoDespesa? classificacaoPadrao,
    required bool ativa,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroCategorias);
    final n = nome.trim();
    if (n.isEmpty) throw ErroRegra('Informe o nome da categoria.');
    await _db.transaction(() async {
      final antes = await _categoria(id);
      await (_db.update(
        _db.categoriasFinanceiras,
      )..where((c) => c.id.equals(id))).write(
        CategoriasFinanceirasCompanion(
          nome: Value(n),
          classificacaoPadrao: Value(
            antes.tipo == TipoLancamento.despesa.codigo
                ? classificacaoPadrao?.codigo
                : null,
          ),
          ativa: Value(ativa),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'categorias_financeiras',
        registroId: id,
        antes: antes.toJson(),
        depois: (await _categoria(id)).toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Future<List<FormaPagamentoRow>> formasPagamento(
    String executorId, {
    bool incluirInativas = false,
  }) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroLancar]);
    final q = _db.select(_db.formasPagamento)
      ..where((f) {
        Expression<bool> e = f.excluidoEm.isNull();
        if (!incluirInativas) e = e & f.ativa.equals(true);
        return e;
      })
      ..orderBy([(f) => OrderingTerm.asc(f.criadoEm)]);
    return q.get();
  }

  Future<String> criarFormaPagamento(
    String executorId, {
    required String nome,
    required TipoFormaPagamento tipo,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroContas);
    final n = nome.trim();
    if (n.isEmpty) throw ErroRegra('Informe o nome da forma de pagamento.');
    final id = novoId();
    final agora = _agora();
    await _db.transaction(() async {
      await _db
          .into(_db.formasPagamento)
          .insert(
            FormasPagamentoCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              nome: n,
              tipo: tipo.codigo,
            ),
          );
      await _criado('formas_pagamento', id, executorId);
    });
    return id;
  }

  Future<void> ativarFormaPagamento(
    String executorId,
    String id,
    bool ativa,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroContas);
    await _db.transaction(() async {
      final antes = await (_db.select(
        _db.formasPagamento,
      )..where((f) => f.id.equals(id))).getSingle();
      await (_db.update(
        _db.formasPagamento,
      )..where((f) => f.id.equals(id))).write(
        FormasPagamentoCompanion(
          ativa: Value(ativa),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'formas_pagamento',
        registroId: id,
        antes: {'ativa': antes.ativa},
        depois: {'ativa': ativa},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Future<List<ContaFinanceiraRow>> contas(
    String executorId, {
    bool incluirInativas = false,
  }) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroLancar]);
    final q = _db.select(_db.contasFinanceiras)
      ..where((c) {
        Expression<bool> e = c.excluidoEm.isNull();
        if (!incluirInativas) e = e & c.ativa.equals(true);
        return e;
      })
      ..orderBy([(c) => OrderingTerm.asc(c.criadoEm)]);
    return q.get();
  }

  /// Cria ([id] nulo) ou altera uma conta. Devolve o ID.
  Future<String> salvarConta(
    String executorId, {
    String? id,
    required String nome,
    required TipoConta tipo,
    String? banco,
    String? agencia,
    String? numero,
    int saldoInicial = 0,
    DateTime? saldoInicialEm,
    bool ativa = true,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroContas);
    final n = nome.trim();
    if (n.isEmpty) throw ErroRegra('Informe o nome da conta.');
    final agora = _agora();
    final dados = ContasFinanceirasCompanion(
      nome: Value(n),
      tipo: Value(tipo.codigo),
      banco: Value(textoOuNulo(banco)),
      agencia: Value(textoOuNulo(agencia)),
      numero: Value(textoOuNulo(numero)),
      saldoInicial: Value(saldoInicial),
      saldoInicialEm: Value(
        saldoInicialEm == null ? null : soData(saldoInicialEm),
      ),
      ativa: Value(ativa),
      atualizadoEm: Value(agora),
      atualizadoPor: Value(executorId),
    );
    return _db.transaction(() async {
      if (id == null) {
        final novo = novoId();
        await _db
            .into(_db.contasFinanceiras)
            .insert(
              dados.copyWith(
                id: Value(novo),
                criadoEm: Value(agora),
                criadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
              ),
            );
        await _criado('contas_financeiras', novo, executorId);
        return novo;
      }
      final antes = await (_db.select(
        _db.contasFinanceiras,
      )..where((c) => c.id.equals(id))).getSingle();
      await (_db.update(_db.contasFinanceiras)..where((c) => c.id.equals(id)))
          .write(dados.copyWith(versao: Value(antes.versao + 1)));
      final depois = await (_db.select(
        _db.contasFinanceiras,
      )..where((c) => c.id.equals(id))).getSingle();
      await _auditoria.registrarAlteracoes(
        tabela: 'contas_financeiras',
        registroId: id,
        antes: antes.toJson(),
        depois: depois.toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      return id;
    });
  }

  Future<ModoCompetenciaParcelas> modoCompetencia() async =>
      ModoCompetenciaParcelas.doCodigo(
        await _db.lerConfiguracao(ChavesConfig.financeiroCompetenciaParcelas),
      );

  Future<void> definirModoCompetencia(
    String executorId,
    ModoCompetenciaParcelas modo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroContas);
    final antes = await modoCompetencia();
    await _db
        .into(_db.configuracoes)
        .insertOnConflictUpdate(
          ConfiguracoesCompanion.insert(
            chave: ChavesConfig.financeiroCompetenciaParcelas,
            valor: modo.codigo,
            atualizadoEm: _agora(),
          ),
        );
    await _auditoria.registrarAlteracoes(
      tabela: 'configuracoes',
      registroId: ChavesConfig.financeiroCompetenciaParcelas,
      antes: {'valor': antes.codigo},
      depois: {'valor': modo.codigo},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Usuários ativos (para escolher o responsável pelo gasto).
  Future<List<UsuarioRow>> responsaveis(String executorId) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroLancar]);
    return (_db.select(_db.usuarios)
          ..where((u) => u.excluidoEm.isNull() & u.ativo.equals(true))
          ..orderBy([(u) => OrderingTerm.asc(u.nome)]))
        .get();
  }

  // -------------------------------------------------------------------------
  // Lançamentos
  // -------------------------------------------------------------------------

  /// Registra uma receita ou despesa com suas parcelas (e, se informado, o
  /// pagamento da 1ª). Recorrente cria um lançamento por mês, ligados entre
  /// si. Devolve os IDs dos lançamentos criados.
  Future<List<String>> registrar(String executorId, DadosLancamento d) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    if (d.origem == OrigemLancamento.mensalidade) {
      throw ErroRegra('Use Financeiro › Faturas de clientes.');
    }
    return _db.transaction(() => _registrar(executorId, d));
  }

  /// Receita prevista de um orçamento aprovado (Entrega F7): origem
  /// Orçamento, ligada a ele.
  Future<String> registrarDeOrcamento(
    String executorId,
    DadosLancamento d, {
    required String orcamentoId,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    return (await _db.transaction(
      () => _registrar(executorId, d, origemId: orcamentoId),
    )).first;
  }

  Future<List<String>> _registrar(
    String executorId,
    DadosLancamento d, {
    String? chaveOrigem,
    String? origemId,
    String? id,
    bool aguardando = false,
  }) async {
    final descricao = d.descricao.trim();
    if (descricao.isEmpty) throw ErroRegra('Informe a descrição.');
    if (d.valorTotal <= 0) throw ErroRegra('Informe um valor maior que zero.');
    if (d.valorTotal > 100000000000) {
      throw ErroRegra('Valor muito alto. Confira o número.');
    }
    if (d.parcelas < 1 || d.parcelas > 120) {
      throw ErroRegra('A quantidade de parcelas deve ser de 1 a 120.');
    }
    if (d.recorrenciaMeses < 1 || d.recorrenciaMeses > 60) {
      throw ErroRegra('A recorrência deve ser de 1 a 60 meses.');
    }
    if (d.parcelas > 1 && d.recorrenciaMeses > 1) {
      throw ErroRegra(
        'Escolha parcelado ou recorrente: os dois juntos não são permitidos.',
      );
    }
    if (d.vencimentos != null && d.vencimentos!.length != d.parcelas) {
      throw ErroRegra('Informe um vencimento para cada parcela.');
    }
    final classificacao = d.tipo == TipoLancamento.despesa
        ? d.classificacao
        : null;
    if (d.tipo == TipoLancamento.despesa && classificacao == null) {
      throw ErroRegra(
        'Classifique a despesa: custo direto, custo indireto ou investimento.',
      );
    }
    await _validarCategoria(d.tipo, d.categoriaId, d.subcategoriaId);
    await _validarRateio(d);
    var clienteId = d.clienteId;
    if (d.servicoId != null && clienteId == null) {
      // Agilidade: a OS já diz de que cliente é.
      clienteId = (await (_db.select(
        _db.servicos,
      )..where((s) => s.id.equals(d.servicoId!))).getSingleOrNull())?.clienteId;
    }
    CartaoCreditoRow? cartao;
    if (d.cartaoId != null) {
      if (d.tipo != TipoLancamento.despesa) {
        throw ErroRegra('Cartão de crédito é só para despesas.');
      }
      if (d.pagoEm != null) {
        throw ErroRegra(
          'Compra no cartão não é paga na hora: ela é paga pela fatura.',
        );
      }
      if (d.vencimentos != null) {
        throw ErroRegra('No cartão, os vencimentos são os das faturas.');
      }
      cartao = await _cartao(d.cartaoId!);
      if (!cartao.ativo) throw ErroRegra('Este cartão está desativado.');
    }
    final formaId =
        d.formaPagamentoId ??
        (cartao != null ? idFormaPadrao(TipoFormaPagamento.credito) : null);
    final faturaBase = cartao == null
        ? null
        : inicioDoMes(
            d.faturaReferencia ??
                referenciaDaFatura(
                  cartao.diaFechamento,
                  cartao.diaVencimento,
                  d.dataOperacao,
                ),
          );
    await _validarLigacoes(
      clienteId: clienteId,
      fornecedorId: d.fornecedorId,
      servicoId: d.servicoId,
      contaId: d.contaId,
      formaId: formaId,
      responsavelId: d.responsavelId,
    );

    final modo = await modoCompetencia();
    final competenciaBase = inicioDoMes(d.competencia ?? d.dataOperacao);
    final primeiroVenc = soData(d.primeiroVencimento ?? d.dataOperacao);
    final recorrenciaId = d.recorrenciaMeses > 1 ? novoId() : null;
    final ids = <String>[];
    final agora = _agora();
    final idPedido = id;

    for (var r = 0; r < d.recorrenciaMeses; r++) {
      final id = r == 0 && idPedido != null ? idPedido : novoId();
      ids.add(id);
      final numero = numerar ? await _db.proximoValor(_tabLanc) : null;
      await _db
          .into(_db.lancamentos)
          .insert(
            LancamentosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              numero: Value(numero),
              tipo: d.tipo.codigo,
              descricao: descricao,
              categoriaId: d.categoriaId,
              subcategoriaId: Value(d.subcategoriaId),
              classificacao: Value(classificacao?.codigo),
              origem:
                  (chaveOrigem != null
                          ? OrigemLancamento.mensalidade
                          : d.origem)
                      .codigo,
              origemId: Value(origemId),
              chaveOrigem: Value(chaveOrigem),
              responsavelId: Value(d.responsavelId ?? executorId),
              dataOperacao: soData(d.dataOperacao),
              competencia: inicioDoMes(somarMeses(competenciaBase, r, dia: 1)),
              valorTotal: d.valorTotal,
              formaPagamentoId: Value(formaId),
              contaId: Value(cartao == null ? d.contaId : null),
              cartaoId: Value(cartao?.id),
              clienteId: Value(clienteId),
              fornecedorId: Value(d.fornecedorId),
              servicoId: Value(d.servicoId),
              finalidade: Value(textoOuNulo(d.finalidade)),
              observacoes: Value(textoOuNulo(d.observacoes)),
              recorrenciaId: Value(recorrenciaId),
              aprovacao: aguardando
                  ? Value(AprovacaoLancamento.aguardando.codigo)
                  : const Value.absent(),
              aprovadoPor: Value(aguardando ? null : executorId),
              aprovadoEm: Value(aguardando ? null : agora),
            ),
          );
      await _criado(_tabLanc, id, executorId);
      await _gravarRateio(executorId, id, d.rateio);

      final valores = dividirEmParcelas(d.valorTotal, d.parcelas);
      final vencs =
          d.vencimentos?.map(soData).toList() ??
          vencimentosMensais(
            somarMeses(primeiroVenc, r, dia: primeiroVenc.day),
            d.parcelas,
          );
      String? primeiraParcela;
      for (var i = 0; i < d.parcelas; i++) {
        final pid = novoId();
        primeiraParcela ??= pid;
        var vencimento = vencs[i];
        String? faturaId;
        if (cartao != null) {
          final f = await _garantirFatura(
            executorId,
            cartao,
            somarMeses(faturaBase!, r + i, dia: 1),
          );
          faturaId = f.id;
          vencimento = f.vencimento;
        }
        await _db
            .into(_db.lancamentoParcelas)
            .insert(
              LancamentoParcelasCompanion.insert(
                id: pid,
                criadoEm: agora,
                atualizadoEm: agora,
                criadoPor: Value(executorId),
                atualizadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
                lancamentoId: id,
                numero: i + 1,
                totalParcelas: d.parcelas,
                valor: valores[i],
                competencia: modo == ModoCompetenciaParcelas.parcela
                    ? somarMeses(competenciaBase, r + i, dia: 1)
                    : somarMeses(competenciaBase, r, dia: 1),
                vencimento: vencimento,
                faturaId: Value(faturaId),
              ),
            );
      }
      if (d.pagoEm != null && r == 0) {
        await _baixar(
          executorId,
          primeiraParcela!,
          DadosBaixa(
            data: d.pagoEm!,
            valor: d.valorPago ?? valores.first,
            contaId: d.contaId,
            formaPagamentoId: d.formaPagamentoId,
          ),
        );
      }
    }
    return ids;
  }

  /// Corrige os dados descritivos de um lançamento (valores e parcelas não
  /// mudam). Lançamento de outra pessoa ou já aprovado de despesa do
  /// técnico exige a permissão de aprovar. Tudo fica no histórico.
  Future<void> alterar(
    String executorId,
    String id,
    AlteracaoLancamento a,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _db.transaction(() async {
      final antes = await _lancamento(id);
      if (antes.canceladoEm != null) {
        throw ErroRegra('Lançamento cancelado não pode ser alterado.');
      }
      if (antes.criadoPor != executorId) {
        await _permissoes.exigir(executorId, P.financeiroAprovar);
      }
      final tipo = TipoLancamento.doCodigo(antes.tipo);
      if (a.descricao.trim().isEmpty) throw ErroRegra('Informe a descrição.');
      if (tipo == TipoLancamento.despesa && a.classificacao == null) {
        throw ErroRegra('Classifique a despesa.');
      }
      await _validarCategoria(tipo, a.categoriaId, a.subcategoriaId);
      await _validarLigacoes(
        clienteId: a.clienteId,
        fornecedorId: a.fornecedorId,
        contaId: a.contaId,
        formaId: a.formaPagamentoId,
        responsavelId: a.responsavelId,
      );
      final novaCompetencia = inicioDoMes(a.competencia);
      if (await _faturaDe(id) != null &&
          (!novaCompetencia.isAtSameMomentAs(antes.competencia) ||
              a.clienteId != antes.clienteId)) {
        throw ErroRegra(
          'O mês e o cliente de uma fatura não mudam. Se estiver errada, '
          'cancele a fatura e gere outra.',
        );
      }
      await (_db.update(_db.lancamentos)..where((l) => l.id.equals(id))).write(
        LancamentosCompanion(
          descricao: Value(a.descricao.trim()),
          categoriaId: Value(a.categoriaId),
          subcategoriaId: Value(a.subcategoriaId),
          classificacao: Value(
            tipo == TipoLancamento.despesa ? a.classificacao?.codigo : null,
          ),
          competencia: Value(novaCompetencia),
          formaPagamentoId: Value(a.formaPagamentoId),
          contaId: Value(a.contaId),
          clienteId: Value(a.clienteId),
          fornecedorId: Value(a.fornecedorId),
          finalidade: Value(textoOuNulo(a.finalidade)),
          observacoes: Value(textoOuNulo(a.observacoes)),
          responsavelId: Value(a.responsavelId ?? antes.responsavelId),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      // Competência mudou: as parcelas acompanham, mantendo a distância.
      if (!novaCompetencia.isAtSameMomentAs(antes.competencia)) {
        final delta =
            (novaCompetencia.year - antes.competencia.year) * 12 +
            novaCompetencia.month -
            antes.competencia.month;
        for (final p in await _parcelas(id)) {
          await _gravarParcela(
            executorId,
            p,
            LancamentoParcelasCompanion(
              competencia: Value(somarMeses(p.competencia, delta, dia: 1)),
            ),
          );
        }
      }
      await _auditoria.registrarAlteracoes(
        tabela: _tabLanc,
        registroId: id,
        antes: antes.toJson(),
        depois: (await _lancamento(id)).toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Ajusta a data de vencimento de uma parcela.
  Future<void> alterarVencimento(
    String executorId,
    String parcelaId,
    DateTime vencimento,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _db.transaction(() async {
      final p = await _parcela(parcelaId);
      final l = await _lancamento(p.lancamentoId);
      if (l.canceladoEm != null) {
        throw ErroRegra('Lançamento cancelado não pode ser alterado.');
      }
      if (p.faturaId != null) {
        throw ErroRegra(
          'Parcela de cartão vence com a fatura. Use "Mudar de fatura".',
        );
      }
      await _gravarParcela(
        executorId,
        p,
        LancamentoParcelasCompanion(vencimento: Value(soData(vencimento))),
      );
      final fatura = await _faturaDe(l.id);
      if (fatura != null) {
        await _gravarFatura(
          executorId,
          fatura,
          FaturasCompanion(vencimento: Value(soData(vencimento))),
        );
      }
    });
  }

  /// Cancela o lançamento (continua guardado, fora dos totais). Só sem
  /// pagamentos válidos: estorne-os antes.
  Future<void> cancelar(String executorId, String id, String motivo) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final l = await _lancamento(id);
      if (l.canceladoEm != null) throw ErroRegra('Já está cancelado.');
      if ((await _parcelas(id)).any((p) => p.valorPago > 0)) {
        throw ErroRegra(
          'Este lançamento tem pagamentos registrados. Estorne os '
          'pagamentos antes de cancelar.',
        );
      }
      final agora = _agora();
      await (_db.update(_db.lancamentos)..where((t) => t.id.equals(id))).write(
        LancamentosCompanion(
          canceladoEm: Value(agora),
          canceladoPor: Value(executorId),
          motivoCancelamento: Value(motivo.trim()),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(l.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabLanc,
        registroId: id,
        antes: {'situacao': 'ATIVO'},
        depois: {'situacao': 'CANCELADO', 'motivoCancelamento': motivo.trim()},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      final fatura = await _faturaDe(id);
      if (fatura != null) {
        await _marcarFaturaCancelada(executorId, fatura, motivo);
      }
    });
  }

  /// Aprova ou recusa (com motivo) uma despesa aguardando aprovação.
  Future<void> decidirAprovacao(
    String executorId,
    String id, {
    required bool aprovar,
    String? motivo,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    if (!aprovar && (motivo ?? '').trim().isEmpty) {
      throw ErroRegra('Informe o motivo da recusa.');
    }
    await _db.transaction(() async {
      final l = await _lancamento(id);
      final novo = aprovar
          ? AprovacaoLancamento.aprovado
          : AprovacaoLancamento.recusado;
      final agora = _agora();
      await (_db.update(_db.lancamentos)..where((t) => t.id.equals(id))).write(
        LancamentosCompanion(
          aprovacao: Value(novo.codigo),
          aprovadoPor: Value(executorId),
          aprovadoEm: Value(agora),
          motivoCancelamento: aprovar
              ? const Value.absent()
              : Value(motivo!.trim()),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(l.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabLanc,
        registroId: id,
        antes: {'aprovacao': l.aprovacao},
        depois: {
          'aprovacao': novo.codigo,
          if (!aprovar) 'motivoRecusa': motivo!.trim(),
        },
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Pagamentos e recebimentos
  // -------------------------------------------------------------------------

  /// Registra o pagamento (ou recebimento) total ou parcial de uma parcela.
  Future<String> baixar(
    String executorId,
    String parcelaId,
    DadosBaixa b,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    return _db.transaction(() => _baixar(executorId, parcelaId, b));
  }

  Future<String> _baixar(
    String executorId,
    String parcelaId,
    DadosBaixa b, {
    String? pagamentoFaturaId,
  }) async {
    final p = await _parcela(parcelaId);
    if (p.faturaId != null && pagamentoFaturaId == null) {
      throw ErroRegra(
        'Esta parcela é de cartão de crédito: ela é paga pela fatura '
        '(Financeiro › Cartões e faturas).',
      );
    }
    final l = await _lancamento(p.lancamentoId);
    if (l.canceladoEm != null) {
      throw ErroRegra('Lançamento cancelado não recebe pagamentos.');
    }
    if (l.aprovacao == AprovacaoLancamento.recusado.codigo) {
      throw ErroRegra('Despesa recusada não recebe pagamentos.');
    }
    if (b.valor <= 0) throw ErroRegra('Informe um valor maior que zero.');
    final restante = p.valor - p.valorPago;
    if (b.valor > restante) {
      throw ErroRegra(
        'O valor passa do que falta nesta parcela '
        '(${formatarDinheiro(restante)}).',
      );
    }
    await _validarLigacoes(contaId: b.contaId, formaId: b.formaPagamentoId);
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.baixas)
        .insert(
          BaixasCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            parcelaId: parcelaId,
            data: soData(b.data),
            valor: b.valor,
            contaId: Value(b.contaId),
            formaPagamentoId: Value(b.formaPagamentoId),
            observacoes: Value(textoOuNulo(b.observacoes)),
            pagamentoFaturaId: Value(pagamentoFaturaId),
          ),
        );
    await _criado(_tabBaixa, id, executorId);
    await _recalcularParcela(executorId, parcelaId);
    return id;
  }

  /// Estorna um pagamento lançado errado (continua guardado, marcado).
  Future<void> estornarBaixa(
    String executorId,
    String baixaId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo do estorno.');
    await _db.transaction(() async {
      final b = await (_db.select(
        _db.baixas,
      )..where((t) => t.id.equals(baixaId))).getSingleOrNull();
      if (b == null) throw ErroRegra('Pagamento não encontrado.');
      if (b.estornadaEm != null) throw ErroRegra('Já foi estornado.');
      if (b.pagamentoFaturaId != null) {
        throw ErroRegra(
          'Este pagamento veio da fatura do cartão: estorne o pagamento da '
          'fatura.',
        );
      }
      if (await _conciliada(b.id)) {
        throw ErroRegra(
          'Este pagamento está conciliado com o extrato do banco. Desfaça a '
          'conciliação primeiro (Financeiro › Conciliação de faturas ou '
          'Extratos).',
        );
      }
      if (b.criadoPor != executorId) {
        await _permissoes.exigir(executorId, P.financeiroAprovar);
      }
      await _estornarBaixa(executorId, b, motivo.trim());
    });
  }

  Future<void> _estornarBaixa(
    String executorId,
    BaixaRow b,
    String motivo,
  ) async {
    final agora = _agora();
    await (_db.update(_db.baixas)..where((t) => t.id.equals(b.id))).write(
      BaixasCompanion(
        estornadaEm: Value(agora),
        estornadaPor: Value(executorId),
        motivoEstorno: Value(motivo),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
        versao: Value(b.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabBaixa,
      registroId: b.id,
      antes: {'situacao': 'VALIDO'},
      depois: {'situacao': 'ESTORNADO', 'motivoEstorno': motivo},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
    await _recalcularParcela(executorId, b.parcelaId);
  }

  Future<void> _recalcularParcela(String executorId, String parcelaId) async {
    final p = await _parcela(parcelaId);
    final validas =
        await (_db.select(_db.baixas)
              ..where(
                (b) => b.parcelaId.equals(parcelaId) & b.estornadaEm.isNull(),
              )
              ..orderBy([(b) => OrderingTerm.asc(b.data)]))
            .get();
    final pago = validas.fold(0, (s, b) => s + b.valor);
    final situacao = pago <= 0
        ? SituacaoParcela.pendente
        : pago >= p.valor
        ? SituacaoParcela.pago
        : SituacaoParcela.parcial;
    await _gravarParcela(
      executorId,
      p,
      LancamentoParcelasCompanion(
        valorPago: Value(pago),
        situacao: Value(situacao.codigo),
        quitadaEm: Value(
          situacao == SituacaoParcela.pago ? validas.last.data : null,
        ),
      ),
    );
  }

  Future<void> _gravarParcela(
    String executorId,
    ParcelaRow antes,
    LancamentoParcelasCompanion mudancas,
  ) async {
    await (_db.update(
      _db.lancamentoParcelas,
    )..where((t) => t.id.equals(antes.id))).write(
      mudancas.copyWith(
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(antes.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabParc,
      registroId: antes.id,
      antes: antes.toJson(),
      depois: (await _parcela(antes.id)).toJson(),
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  // -------------------------------------------------------------------------
  // Consultas
  // -------------------------------------------------------------------------

  /// Parcelas (com os dados do lançamento) que atendem ao filtro, por
  /// vencimento. É a base de "Lançamentos" e de "Contas a pagar e receber".
  Future<List<LinhaFinanceira>> pesquisar(
    String executorId, [
    FiltroLancamentos f = const FiltroLancamentos(),
  ]) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final cat = _db.alias(_db.categoriasFinanceiras, 'cat');
    final sub = _db.alias(_db.categoriasFinanceiras, 'sub');
    final q = _db.select(_db.lancamentoParcelas).join([
      innerJoin(
        _db.lancamentos,
        _db.lancamentos.id.equalsExp(_db.lancamentoParcelas.lancamentoId),
      ),
      leftOuterJoin(cat, cat.id.equalsExp(_db.lancamentos.categoriaId)),
      leftOuterJoin(sub, sub.id.equalsExp(_db.lancamentos.subcategoriaId)),
      leftOuterJoin(
        _db.clientes,
        _db.clientes.id.equalsExp(_db.lancamentos.clienteId),
      ),
      leftOuterJoin(
        _db.fornecedores,
        _db.fornecedores.id.equalsExp(_db.lancamentos.fornecedorId),
      ),
    ]);
    final l = _db.lancamentos;
    final p = _db.lancamentoParcelas;
    Expression<bool> w = l.excluidoEm.isNull() & p.excluidoEm.isNull();
    if (f.tipo != null) w = w & l.tipo.equals(f.tipo!.codigo);
    final campo = f.campoData == CampoDataFiltro.vencimento
        ? p.vencimento
        : p.competencia;
    if (f.de != null) {
      final de = f.campoData == CampoDataFiltro.competencia
          ? inicioDoMes(f.de!)
          : soData(f.de!);
      w = w & campo.isBiggerOrEqualValue(de);
    }
    if (f.ate != null) {
      w =
          w &
          campo.isSmallerThanValue(soData(f.ate!).add(const Duration(days: 1)));
    }
    if (f.clienteId != null) w = w & l.clienteId.equals(f.clienteId!);
    if (f.fornecedorId != null) w = w & l.fornecedorId.equals(f.fornecedorId!);
    if (f.categoriaId != null) {
      w =
          w &
          (l.categoriaId.equals(f.categoriaId!) |
              l.subcategoriaId.equals(f.categoriaId!));
    }
    if (f.classificacao != null) {
      w = w & l.classificacao.equals(f.classificacao!.codigo);
    }
    if (f.cartaoId != null) w = w & l.cartaoId.equals(f.cartaoId!);
    if (f.faturaId != null) w = w & p.faturaId.equals(f.faturaId!);
    final hoje = soData(_agora());
    final aberta = p.situacao.isNotValue(SituacaoParcela.pago.codigo);
    final ativa =
        l.canceladoEm.isNull() &
        l.aprovacao.isNotValue(AprovacaoLancamento.recusado.codigo);
    w =
        w &
        switch (f.situacao) {
          FiltroSituacao.todas => const Constant(true),
          FiltroSituacao.emAberto => ativa & aberta,
          FiltroSituacao.vencidas =>
            ativa & aberta & p.vencimento.isSmallerThanValue(hoje),
          FiltroSituacao.quitadas => ativa & aberta.not(),
          FiltroSituacao.aguardandoAprovacao =>
            l.canceladoEm.isNull() &
                l.aprovacao.equals(AprovacaoLancamento.aguardando.codigo),
          FiltroSituacao.canceladas =>
            l.canceladoEm.isNotNull() |
                l.aprovacao.equals(AprovacaoLancamento.recusado.codigo),
        };
    final termo = f.texto.trim();
    if (termo.isNotEmpty) {
      final digitos = int.tryParse(termo.replaceAll(RegExp(r'\D'), ''));
      Expression<bool> t =
          l.descricao.like('%$termo%') |
          l.finalidade.like('%$termo%') |
          l.observacoes.like('%$termo%') |
          _db.clientes.nome.like('%$termo%') |
          _db.fornecedores.nome.like('%$termo%');
      if (digitos != null) t = t | l.numero.equals(digitos);
      w = w & t;
    }
    q
      ..where(w)
      ..orderBy([
        OrderingTerm.asc(campo),
        OrderingTerm.asc(l.numero),
        OrderingTerm.asc(p.numero),
      ]);
    return [
      for (final r in await q.get())
        LinhaFinanceira(
          parcela: r.readTable(p),
          lancamento: r.readTable(l),
          categoria: r.readTableOrNull(cat)?.nome,
          subcategoria: r.readTableOrNull(sub)?.nome,
          cliente: r.readTableOrNull(_db.clientes)?.nome,
          fornecedor: r.readTableOrNull(_db.fornecedores)?.nome,
        ),
    ];
  }

  Future<DetalheLancamento> detalhe(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final l = await _lancamento(id);
    final parcelas = await _parcelas(id);
    final baixas = <String, List<BaixaRow>>{};
    for (final p in parcelas) {
      baixas[p.id] =
          await (_db.select(_db.baixas)
                ..where((b) => b.parcelaId.equals(p.id))
                ..orderBy([(b) => OrderingTerm.asc(b.data)]))
              .get();
    }
    final comprovantes =
        await (_db.select(_db.comprovantesFinanceiros)
              ..where((c) => c.lancamentoId.equals(id) & c.excluidoEm.isNull())
              ..orderBy([(c) => OrderingTerm.asc(c.criadoEm)]))
            .get();
    final nomes = <String, String>{};
    Future<void> nomeCategoria(String chave, String? cid) async {
      if (cid == null) return;
      final c = await (_db.select(
        _db.categoriasFinanceiras,
      )..where((t) => t.id.equals(cid))).getSingleOrNull();
      if (c != null) nomes[chave] = c.nome;
    }

    await nomeCategoria('categoria', l.categoriaId);
    await nomeCategoria('subcategoria', l.subcategoriaId);
    if (l.clienteId != null) {
      final c = await (_db.select(
        _db.clientes,
      )..where((t) => t.id.equals(l.clienteId!))).getSingleOrNull();
      if (c != null) nomes['cliente'] = c.nome;
    }
    if (l.fornecedorId != null) {
      final f = await (_db.select(
        _db.fornecedores,
      )..where((t) => t.id.equals(l.fornecedorId!))).getSingleOrNull();
      if (f != null) nomes['fornecedor'] = f.nome;
    }
    if (l.contaId != null) {
      final c = await (_db.select(
        _db.contasFinanceiras,
      )..where((t) => t.id.equals(l.contaId!))).getSingleOrNull();
      if (c != null) nomes['conta'] = c.nome;
    }
    if (l.formaPagamentoId != null) {
      final f = await (_db.select(
        _db.formasPagamento,
      )..where((t) => t.id.equals(l.formaPagamentoId!))).getSingleOrNull();
      if (f != null) nomes['forma'] = f.nome;
    }
    if (l.servicoId != null) {
      final s = await (_db.select(
        _db.servicos,
      )..where((t) => t.id.equals(l.servicoId!))).getSingleOrNull();
      if (s != null) {
        nomes['os'] =
            '${formatarNumeroOs(s.numeroOs)} · ${s.descricao ?? 'Serviço'} de '
            '${s.data.day.toString().padLeft(2, '0')}/'
            '${s.data.month.toString().padLeft(2, '0')}/${s.data.year}';
      }
    }
    if (l.cartaoId != null) {
      final c = await (_db.select(
        _db.cartoesCredito,
      )..where((t) => t.id.equals(l.cartaoId!))).getSingleOrNull();
      if (c != null) {
        nomes['cartao'] = c.finalDigitos == null
            ? c.nome
            : '${c.nome} (final ${c.finalDigitos})';
      }
    }
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    void usuario(String chave, String? uid) {
      if (uid != null && usuarios[uid] != null) nomes[chave] = usuarios[uid]!;
    }

    usuario('responsavel', l.responsavelId);
    usuario('criador', l.criadoPor);
    usuario('aprovador', l.aprovadoPor);
    usuario('cancelador', l.canceladoPor);
    for (final lista in baixas.values) {
      for (final b in lista) {
        usuario('baixa:${b.id}', b.criadoPor);
        usuario('estorno:${b.id}', b.estornadaPor);
      }
    }
    final contas = {
      for (final c in await _db.select(_db.contasFinanceiras).get())
        c.id: c.nome,
    };
    final formas = {
      for (final f in await _db.select(_db.formasPagamento).get()) f.id: f.nome,
    };
    for (final lista in baixas.values) {
      for (final b in lista) {
        if (b.contaId != null && contas[b.contaId] != null) {
          nomes['conta:${b.id}'] = contas[b.contaId]!;
        }
        if (b.formaPagamentoId != null && formas[b.formaPagamentoId] != null) {
          nomes['forma:${b.id}'] = formas[b.formaPagamentoId]!;
        }
      }
    }
    final recorrentes = l.recorrenciaId == null
        ? <LancamentoRow>[]
        : await (_db.select(_db.lancamentos)
                ..where(
                  (t) =>
                      t.recorrenciaId.equals(l.recorrenciaId!) &
                      t.id.isNotValue(id),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.competencia)]))
              .get();
    return DetalheLancamento(
      lancamento: l,
      parcelas: parcelas,
      baixas: baixas,
      comprovantes: comprovantes,
      nomes: nomes,
      recorrentes: recorrentes,
    );
  }

  /// Histórico de alterações do lançamento, das parcelas e dos pagamentos.
  Future<List<ItemHistoricoFinanceiro>> historico(
    String executorId,
    String id,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    return _montarHistorico(await _historicoLancamento(id));
  }

  Future<List<(AuditoriaRow, String)>> _historicoLancamento(String id) async {
    final parcelas = await _parcelas(id);
    final itens = <(AuditoriaRow, String)>[];
    for (final r in await _auditoria.historico(_tabLanc, id)) {
      itens.add((r, 'Lançamento'));
    }
    for (final p in parcelas) {
      final rotulo = 'Parcela ${p.numero}/${p.totalParcelas}';
      for (final r in await _auditoria.historico(_tabParc, p.id)) {
        itens.add((r, rotulo));
      }
      final baixas = await (_db.select(
        _db.baixas,
      )..where((b) => b.parcelaId.equals(p.id))).get();
      for (final b in baixas) {
        for (final r in await _auditoria.historico(_tabBaixa, b.id)) {
          itens.add((r, '$rotulo · pagamento de ${formatarDinheiro(b.valor)}'));
        }
      }
      itens.addAll(
        await _historicoConciliacoes([for (final b in baixas) b.id]),
      );
    }
    final comprovantes = [
      for (final c in await (_db.select(
        _db.comprovantesFinanceiros,
      )..where((c) => c.lancamentoId.equals(id))).get())
        c.id,
    ];
    for (final cid in comprovantes) {
      for (final r in await _auditoria.historico(
        'comprovantes_financeiros',
        cid,
      )) {
        itens.add((r, 'Comprovante'));
      }
    }
    return itens;
  }

  /// Totais do mês para o painel. Separa o que já entrou/saiu de fato
  /// (caixa) do que pertence ao mês (competência) e do que está em aberto.
  Future<ResumoFinanceiro> resumo(String executorId, DateTime mes) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final ini = inicioDoMes(mes);
    final fim = somarMeses(ini, 1, dia: 1);
    final hoje = soData(_agora());

    final lancs = {
      for (final l in await (_db.select(
        _db.lancamentos,
      )..where((t) => t.excluidoEm.isNull())).get())
        l.id: l,
    };
    bool valido(LancamentoRow? l) =>
        l != null &&
        l.canceladoEm == null &&
        l.aprovacao == AprovacaoLancamento.aprovado.codigo;

    final parcelas = await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.excluidoEm.isNull())).get();
    final parcelaPorId = {for (final p in parcelas) p.id: p};

    var recebido = 0, pago = 0;
    final baixas = await (_db.select(
      _db.baixas,
    )..where((b) => b.estornadaEm.isNull() & b.excluidoEm.isNull())).get();
    final saldos = <String, int>{};
    final contas = await (_db.select(
      _db.contasFinanceiras,
    )..where((c) => c.excluidoEm.isNull())).get();
    for (final c in contas) {
      saldos[c.id] = c.saldoInicial;
    }
    for (final b in baixas) {
      final p = parcelaPorId[b.parcelaId];
      final l = p == null ? null : lancs[p.lancamentoId];
      if (l == null || l.canceladoEm != null) continue;
      final entrada = l.tipo == TipoLancamento.receita.codigo;
      if (!b.data.isBefore(ini) && b.data.isBefore(fim)) {
        if (entrada) {
          recebido += b.valor;
        } else {
          pago += b.valor;
        }
      }
      if (b.contaId != null && saldos.containsKey(b.contaId)) {
        final conta = contas.firstWhere((c) => c.id == b.contaId);
        if (conta.saldoInicialEm == null ||
            !b.data.isBefore(conta.saldoInicialEm!)) {
          saldos[b.contaId!] =
              saldos[b.contaId]! + (entrada ? b.valor : -b.valor);
        }
      }
    }

    var receitasComp = 0, despesasComp = 0;
    var aReceber = 0, aPagar = 0, recVencidas = 0, despVencidas = 0;
    var aguardando = 0;
    final aguardandoIds = <String>{};
    final porClass = {for (final c in ClassificacaoDespesa.values) c: 0};
    final porCatDesp = <String, int>{};
    final porCatRec = <String, int>{};
    final nomesCat = {
      for (final c in await _db.select(_db.categoriasFinanceiras).get())
        c.id: c.nome,
    };
    for (final p in parcelas) {
      final l = lancs[p.lancamentoId];
      if (l == null || l.canceladoEm != null) continue;
      final receita = l.tipo == TipoLancamento.receita.codigo;
      if (l.aprovacao == AprovacaoLancamento.aguardando.codigo) {
        if (!p.competencia.isBefore(ini) && p.competencia.isBefore(fim)) {
          aguardando += p.valor;
          aguardandoIds.add(l.id);
        }
        continue;
      }
      if (!valido(l)) continue;
      if (!p.competencia.isBefore(ini) && p.competencia.isBefore(fim)) {
        final cat = nomesCat[l.categoriaId] ?? '—';
        if (receita) {
          receitasComp += p.valor;
          porCatRec[cat] = (porCatRec[cat] ?? 0) + p.valor;
        } else {
          despesasComp += p.valor;
          porCatDesp[cat] = (porCatDesp[cat] ?? 0) + p.valor;
          final c = ClassificacaoDespesa.doCodigo(l.classificacao);
          if (c != null) porClass[c] = porClass[c]! + p.valor;
        }
      }
      final aberto = p.valor - p.valorPago;
      if (aberto <= 0) continue;
      if (!p.vencimento.isBefore(ini) && p.vencimento.isBefore(fim)) {
        if (receita) {
          aReceber += aberto;
        } else {
          aPagar += aberto;
        }
      }
      if (p.vencimento.isBefore(hoje)) {
        if (receita) {
          recVencidas += aberto;
        } else {
          despVencidas += aberto;
        }
      }
    }
    List<(String, int)> ordenar(Map<String, int> m) =>
        [for (final e in m.entries) (e.key, e.value)]
          ..sort((a, b) => b.$2.compareTo(a.$2));
    return ResumoFinanceiro(
      mes: ini,
      recebido: recebido,
      pago: pago,
      receitasCompetencia: receitasComp,
      despesasCompetencia: despesasComp,
      despesasPorClassificacao: porClass,
      aReceberNoMes: aReceber,
      aPagarNoMes: aPagar,
      receitasVencidas: recVencidas,
      despesasVencidas: despVencidas,
      aguardandoAprovacao: aguardando,
      quantidadeAguardando: aguardandoIds.length,
      despesasPorCategoria: ordenar(porCatDesp),
      receitasPorCategoria: ordenar(porCatRec),
      saldosContas: [
        for (final c in contas)
          if (c.ativa) (c, saldos[c.id]!),
      ],
    );
  }

  /// Sugestão para agilizar o preenchimento: o último lançamento com a
  /// mesma descrição (categoria, classificação, forma, conta, fornecedor).
  Future<LancamentoRow?> ultimoParecido(
    String executorId,
    TipoLancamento tipo,
    String descricao,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    final d = descricao.trim();
    if (d.length < 3) return null;
    return (_db.select(_db.lancamentos)
          ..where(
            (l) =>
                l.tipo.equals(tipo.codigo) &
                l.excluidoEm.isNull() &
                l.canceladoEm.isNull() &
                l.descricao.like('$d%'),
          )
          ..orderBy([(l) => OrderingTerm.desc(l.criadoEm)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Descrições já usadas (mais recentes primeiro), para autocompletar.
  Future<List<String>> descricoesUsadas(
    String executorId,
    TipoLancamento tipo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    final linhas =
        await (_db.select(_db.lancamentos)
              ..where((l) => l.tipo.equals(tipo.codigo) & l.excluidoEm.isNull())
              ..orderBy([(l) => OrderingTerm.desc(l.criadoEm)])
              ..limit(300))
            .get();
    final vistos = <String>{};
    return [
      for (final l in linhas)
        if (vistos.add(normalizarTexto(l.descricao))) l.descricao,
    ];
  }

  // -------------------------------------------------------------------------
  // Comprovantes
  // -------------------------------------------------------------------------

  Future<String> adicionarComprovante(
    String executorId,
    String lancamentoId, {
    required TipoComprovante tipo,
    required String nomeArquivo,
    required List<int> bytes,
    String? legenda,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _lancamento(lancamentoId);
    return _gravarComprovante(
      executorId,
      lancamentoId,
      tipo: tipo,
      nomeArquivo: nomeArquivo,
      bytes: bytes,
      legenda: legenda,
    );
  }

  Future<String> _gravarComprovante(
    String executorId,
    String lancamentoId, {
    required TipoComprovante tipo,
    required String nomeArquivo,
    required List<int> bytes,
    String? legenda,
  }) async {
    if (bytes.isEmpty) throw ErroRegra('O arquivo está vazio.');
    if (bytes.length > 30 * 1024 * 1024) {
      throw ErroRegra('O arquivo passa de 30 MB.');
    }
    final nome = nomeArquivo.split(RegExp(r'[\\/]')).last;
    final ponto = nome.lastIndexOf('.');
    final extensao = ponto < 0
        ? ''
        : nome
              .substring(ponto + 1)
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final hash = sha256.convert(bytes).toString();
    final destino = File(_caminho(hash, extensao));
    if (!await destino.exists()) {
      await destino.parent.create(recursive: true);
      final temp = File('${destino.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(destino.path);
    }
    final id = novoId();
    final agora = _agora();
    await _db.transaction(() async {
      await _db
          .into(_db.comprovantesFinanceiros)
          .insert(
            ComprovantesFinanceirosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              lancamentoId: lancamentoId,
              tipo: tipo.codigo,
              nomeOriginal: nome,
              hash: hash,
              extensao: extensao,
              tamanho: bytes.length,
              legenda: Value(textoOuNulo(legenda)),
            ),
          );
      await _criado('comprovantes_financeiros', id, executorId);
    });
    return id;
  }

  /// Esconde um comprovante anexado por engano (o arquivo fica guardado).
  Future<void> removerComprovante(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    final agora = _agora();
    await _db.transaction(() async {
      await (_db.update(
        _db.comprovantesFinanceiros,
      )..where((c) => c.id.equals(id))).write(
        ComprovantesFinanceirosCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: 'comprovantes_financeiros',
        registroId: id,
        operacao: OperacaoAuditoria.exclusao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  File arquivoComprovante(ComprovanteRow c) =>
      File(_caminho(c.hash, c.extensao));

  String _caminho(String hash, String extensao) {
    final sep = Platform.pathSeparator;
    final nome = extensao.isEmpty ? hash : '$hash.$extensao';
    return '$pastaAnexos$sep${hash.substring(0, 2)}$sep$nome';
  }

  // -------------------------------------------------------------------------
  // Mensalidades do mês
  // -------------------------------------------------------------------------

  /// Agilidade: na primeira abertura do Financeiro no mês, quantas
  /// mensalidades deste mês ainda não foram geradas (para oferecer gerar,
  /// com prévia). Oferece só uma vez por mês: depois devolve 0. Também 0
  /// para quem não pode gerar.
  Future<int> mensalidadesParaOferecer(String executorId) async {
    if (!await _permissoes.temPermissao(executorId, P.financeiroLancar) ||
        !await _permissoes.temPermissao(executorId, P.mensalidadesGerenciar)) {
      return 0;
    }
    final mes = inicioDoMes(_agora());
    final chave = '${mes.year}-${mes.month.toString().padLeft(2, '0')}';
    if (await _db.lerConfiguracao(
          ChavesConfig.financeiroMensalidadesOferecidas,
        ) ==
        chave) {
      return 0;
    }
    await _db
        .into(_db.configuracoes)
        .insertOnConflictUpdate(
          ConfiguracoesCompanion.insert(
            chave: ChavesConfig.financeiroMensalidadesOferecidas,
            valor: chave,
            atualizadoEm: _agora(),
          ),
        );
    return (await previaMensalidades(
      executorId,
      mes,
    )).where((p) => !p.jaGerada).length;
  }

  /// Clientes fixos e temporários ativos com mensalidade vigente no
  /// vencimento do [mes], indicando os que já foram gerados.
  Future<List<PreviaMensalidade>> previaMensalidades(
    String executorId,
    DateTime mes,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _permissoes.exigir(executorId, P.mensalidadesGerenciar);
    final ini = inicioDoMes(mes);
    final clientes =
        await (_db.select(_db.clientes)
              ..where(
                (c) =>
                    c.excluidoEm.isNull() &
                    c.arquivadoEm.isNull() &
                    c.tipo.isIn(['FIXO', 'TEMPORARIO']),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.indiceBusca)]))
            .get();
    final todas =
        await (_db.select(_db.mensalidades)
              ..where((m) => m.excluidoEm.isNull())
              ..orderBy([
                (m) => OrderingTerm.desc(m.vigenteDesde),
                (m) => OrderingTerm.desc(m.criadoEm),
              ]))
            .get();
    final ehInverno = (await lerPeriodoInverno(_db)).contem(ini);
    final previa = <PreviaMensalidade>[];
    for (final c in clientes) {
      final venc = somarMeses(
        ini,
        0,
        dia: c.diaVencimento ?? diaVencimentoPadrao,
      );
      MensalidadeRow? vigenteDe(bool inverno) => todas
          .where(
            (m) =>
                m.clienteId == c.id &&
                m.inverno == inverno &&
                !m.vigenteDesde.isAfter(venc),
          )
          .firstOrNull;
      final normal = vigenteDe(false);
      final deInverno = ehInverno ? vigenteDe(true) : null;
      final vigente = deInverno != null && deInverno.valor > 0
          ? deInverno
          : normal;
      if (vigente == null) continue;
      final anteriores =
          await (_db.select(_db.faturas)..where(
                (f) =>
                    f.clienteId.equals(c.id) &
                    f.competencia.equals(ini) &
                    f.tipo.equals(TipoFatura.mensal.codigo) &
                    f.excluidoEm.isNull(),
              ))
              .get();
      final ativa = anteriores
          .where((f) => f.situacao != SituacaoFaturaCliente.cancelada.codigo)
          .firstOrNull;
      previa.add(
        PreviaMensalidade(
          cliente: c,
          valor: (vigente.valor * 100).round(),
          vencimento: venc,
          faturaExistente: ativa?.id,
          canceladaAntes: ativa == null && anteriores.isNotEmpty,
          mensalidadeId: vigente.id,
          inverno: vigente.inverno,
        ),
      );
    }
    return previa;
  }

  static String _chaveMensalidade(String clienteId, DateTime mes) =>
      'MENSALIDADE/$clienteId/${mes.year}-${mes.month.toString().padLeft(2, '0')}';

  // -------------------------------------------------------------------------
  // Auxiliares
  // -------------------------------------------------------------------------

  Future<void> _exigirAlgum(String executorId, List<String> codigos) async {
    for (final c in codigos) {
      if (await _permissoes.temPermissao(executorId, c)) return;
    }
    await _permissoes.exigir(executorId, codigos.first);
  }

  Future<void> _criado(String tabela, String id, String executorId) =>
      _auditoria.registrarOperacao(
        tabela: tabela,
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );

  Future<void> _validarCategoria(
    TipoLancamento tipo,
    String categoriaId,
    String? subcategoriaId,
  ) async {
    final c = await _categoria(categoriaId);
    if (c.tipo != tipo.codigo) {
      throw ErroRegra(
        'A categoria escolhida não é de ${tipo.nome.toLowerCase()}.',
      );
    }
    if (c.paiId != null) {
      throw ErroRegra(
        'Escolha uma categoria principal (a subcategoria vem depois).',
      );
    }
    if (subcategoriaId != null) {
      final s = await _categoria(subcategoriaId);
      if (s.paiId != categoriaId) {
        throw ErroRegra('A subcategoria não pertence à categoria escolhida.');
      }
    }
  }

  Future<void> _validarLigacoes({
    String? clienteId,
    String? fornecedorId,
    String? servicoId,
    String? contaId,
    String? formaId,
    String? responsavelId,
  }) async {
    if (clienteId != null &&
        await (_db.select(
                  _db.clientes,
                )..where((c) => c.id.equals(clienteId) & c.excluidoEm.isNull()))
                .getSingleOrNull() ==
            null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    if (fornecedorId != null &&
        await (_db.select(_db.fornecedores)..where(
                  (c) => c.id.equals(fornecedorId) & c.excluidoEm.isNull(),
                ))
                .getSingleOrNull() ==
            null) {
      throw ErroRegra('Fornecedor não encontrado.');
    }
    if (servicoId != null &&
        await (_db.select(
                  _db.servicos,
                )..where((c) => c.id.equals(servicoId) & c.excluidoEm.isNull()))
                .getSingleOrNull() ==
            null) {
      throw ErroRegra('Ordem de Serviço não encontrada.');
    }
    if (contaId != null &&
        await (_db.select(_db.contasFinanceiras)
                  ..where((c) => c.id.equals(contaId) & c.excluidoEm.isNull()))
                .getSingleOrNull() ==
            null) {
      throw ErroRegra('Conta não encontrada.');
    }
    if (formaId != null &&
        await (_db.select(_db.formasPagamento)
                  ..where((c) => c.id.equals(formaId) & c.excluidoEm.isNull()))
                .getSingleOrNull() ==
            null) {
      throw ErroRegra('Forma de pagamento não encontrada.');
    }
    if (responsavelId != null &&
        await (_db.select(
              _db.usuarios,
            )..where((c) => c.id.equals(responsavelId))).getSingleOrNull() ==
            null) {
      throw ErroRegra('Responsável não encontrado.');
    }
  }

  Future<CategoriaFinanceiraRow> _categoria(String id) async {
    final c = await (_db.select(
      _db.categoriasFinanceiras,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Categoria não encontrada.');
    }
    return c;
  }

  Future<LancamentoRow> _lancamento(String id) async {
    final l = await (_db.select(
      _db.lancamentos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (l == null || l.excluidoEm != null) {
      throw ErroRegra('Lançamento não encontrado.');
    }
    return l;
  }

  Future<ParcelaRow> _parcela(String id) async {
    final p = await (_db.select(
      _db.lancamentoParcelas,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (p == null || p.excluidoEm != null) {
      throw ErroRegra('Parcela não encontrada.');
    }
    return p;
  }

  Future<List<ParcelaRow>> _parcelas(String lancamentoId) =>
      (_db.select(_db.lancamentoParcelas)
            ..where(
              (p) =>
                  p.lancamentoId.equals(lancamentoId) & p.excluidoEm.isNull(),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.numero)]))
          .get();
}
