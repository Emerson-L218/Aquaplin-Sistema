import 'package:drift/drift.dart';

import '../agua/parametros_agua.dart';
import '../equipamentos/consumo.dart';
import '../financeiro/catalogo_financeiro.dart';
import '../servicos/tipos_servico.dart';
import '../ids.dart';
import '../modulos/registro_modulos.dart';
import '../seguranca/permissoes.dart';
import 'tabelas.dart';
import 'tabelas_agua.dart';
import 'tabelas_clientes.dart';
import 'tabelas_equipamentos.dart';
import 'tabelas_estoque.dart';
import 'tabelas_financeiro.dart';
import 'tabelas_piscinas.dart';
import 'tabelas_produtos.dart';
import 'tabelas_servicos.dart';

part 'banco.g.dart';

/// Banco de dados do AquaPlin Sistemas.
///
/// A mesma estrutura é usada no PC central (Windows) e no celular do técnico
/// (Android). A forma de abrir o arquivo fica a cargo do aplicativo, que
/// entrega um [QueryExecutor] pronto.
@DriftDatabase(
  tables: [
    Perfis,
    Permissoes,
    PerfilPermissoes,
    Usuarios,
    UsuarioPermissoes,
    Sessoes,
    Dispositivos,
    Auditoria,
    Modulos,
    Configuracoes,
    Sequencias,
    Clientes,
    Enderecos,
    Temporadas,
    ClienteTemporadas,
    Mensalidades,
    Piscinas,
    CategoriasEquipamento,
    Equipamentos,
    RegimesFuncionamento,
    TarifasEnergia,
    CategoriasProduto,
    Produtos,
    ImportacoesProdutos,
    ItensEstoque,
    Compras,
    CompraItens,
    LotesEstoque,
    MovimentacoesEstoque,
    MovimentacaoLotes,
    PendenciasEstoque,
    TiposServico,
    Servicos,
    EquipamentosServico,
    ServicoMateriais,
    AplicacoesProduto,
    Manutencoes,
    Anexos,
    FilaSincronizacao,
    OperacoesRecebidas,
    ContasFinanceiras,
    CategoriasFinanceiras,
    FormasPagamento,
    Fornecedores,
    Lancamentos,
    LancamentoParcelas,
    Baixas,
    ComprovantesFinanceiros,
    CartoesCredito,
    FaturasCartao,
    PagamentosFatura,
    LancamentoRateios,
    Faturas,
    FaturaAjustes,
    PagadoresConhecidos,
    CreditosClientes,
    ExtratosImportados,
    ExtratoTransacoes,
    Conciliacoes,
    ComprasEmpresa,
    CompraEmpresaItens,
    MovimentacoesEmpresa,
    Orcamentos,
    OrcamentoItens,
    OrcamentoModelos,
    FaixasAgua,
    MedicoesAgua,
    AvisosReposicao,
  ],
)
class AquaplinDb extends _$AquaplinDb {
  AquaplinDb(super.executor);

  /// Versão do esquema. Cada alteração de estrutura incrementa este número
  /// e acrescenta um passo em [migration] — nunca se recria o banco.
  @override
  int get schemaVersion => versaoEsquemaAtual;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Entrega 3: cadastro de clientes.
        await m.createTable(clientes);
        await m.createTable(enderecos);
        await m.createTable(temporadas);
        await m.createTable(clienteTemporadas);
        await m.createIndex(idxClientesBusca);
        await m.createIndex(idxEnderecosCliente);
        await m.createIndex(idxClienteTemporada);
      }
      if (from < 3) {
        // Entrega 4: piscinas.
        await m.createTable(piscinas);
        await m.createIndex(idxPiscinasCliente);
      }
      if (from < 4) {
        // Entrega 5: equipamentos e consumo de energia.
        await m.createTable(categoriasEquipamento);
        await m.createTable(equipamentos);
        await m.createTable(regimesFuncionamento);
        await m.createTable(tarifasEnergia);
        await m.createIndex(idxCategoriasEquipamentoNome);
        await m.createIndex(idxEquipamentosCliente);
        await m.createIndex(idxRegimesEquipamento);
        await m.createIndex(idxTarifasCliente);
      }
      if (from < 5) {
        // Entrega 6: base oficial de produtos.
        await m.createTable(categoriasProduto);
        await m.createTable(produtos);
        await m.createTable(importacoesProdutos);
        await m.createIndex(idxProdutosBusca);
      }
      if (from < 6) {
        // Entrega 7: estoque dos clientes.
        await m.createTable(itensEstoque);
        await m.createTable(compras);
        await m.createTable(compraItens);
        await m.createTable(lotesEstoque);
        await m.createTable(movimentacoesEstoque);
        await m.createTable(movimentacaoLotes);
        await m.createTable(pendenciasEstoque);
        for (final i in [
          idxItensEstoqueClienteProduto,
          idxComprasCliente,
          idxCompraItensCompra,
          idxLotesClienteProduto,
          idxMovimentacoesClienteProduto,
          idxMovimentacaoLotesLote,
          idxMovimentacaoLotesMov,
          idxPendenciasCliente,
        ]) {
          await m.createIndex(i);
        }
      }
      if (from < 7) {
        // Entrega 8: serviços, manutenções, fotos e documentos.
        await m.createTable(tiposServico);
        await m.createTable(servicos);
        await m.createTable(equipamentosServico);
        await m.createTable(servicoMateriais);
        await m.createTable(aplicacoesProduto);
        await m.createTable(manutencoes);
        await m.createTable(anexos);
        for (final i in [
          idxServicosCliente,
          idxServicoEquipamentos,
          idxServicoMateriais,
          idxAplicacoesServico,
          idxManutencoesEquipamento,
          idxAnexosCliente,
          idxAnexosEntidade,
        ]) {
          await m.createIndex(i);
        }
      }
      if (from < 8) {
        // Entrega 10: sincronização com o celular do técnico.
        await m.addColumn(dispositivos, dispositivos.chave);
        await m.addColumn(dispositivos, dispositivos.chavePareamento);
        await m.addColumn(dispositivos, dispositivos.pareamentoExpiraEm);
        await m.createTable(filaSincronizacao);
        await m.createTable(operacoesRecebidas);
      }
      if (from < 9) {
        // Dias de atendimento e mensalidade com histórico.
        // Bancos anteriores à Entrega 3 acabaram de criar `clientes` já com
        // a coluna nova (bloco `from < 2`).
        if (from >= 2) await m.addColumn(clientes, clientes.diasAtendimento);
        await m.createTable(mensalidades);
        await m.createIndex(idxMensalidadesCliente);
      }
      if (from < 10) {
        // Financeiro (Entrega F1). Só acrescenta: nada existente muda.
        if (!await _temColuna('clientes', 'dia_vencimento')) {
          await m.addColumn(clientes, clientes.diaVencimento);
        }
        for (final t in <TableInfo>[
          contasFinanceiras,
          categoriasFinanceiras,
          formasPagamento,
          fornecedores,
          lancamentos,
          lancamentoParcelas,
          baixas,
          comprovantesFinanceiros,
        ]) {
          await m.createTable(t);
        }
        for (final i in [
          idxFornecedoresBusca,
          idxLancamentosCliente,
          idxLancamentosFornecedor,
          idxLancamentosCompetencia,
          idxParcelasLancamento,
          idxParcelasVencimento,
          idxBaixasParcela,
          idxComprovantesLancamento,
        ]) {
          await _criarIndice(i);
        }
      }
      if (from < 11) {
        // Dosagem pelo volume da piscina. Bancos anteriores à Entrega 6
        // acabaram de criar `produtos` já com a coluna.
        if (!await _temColuna('produtos', 'dose_por_m3')) {
          await m.addColumn(produtos, produtos.dosePorM3);
        }
      }
      if (from < 12) {
        // Cartões de crédito e faturas (Entrega F2). Só acrescenta.
        for (final t in <TableInfo>[
          cartoesCredito,
          faturasCartao,
          pagamentosFatura,
        ]) {
          await m.createTable(t);
        }
        if (!await _temColuna('lancamentos', 'cartao_id')) {
          await m.addColumn(lancamentos, lancamentos.cartaoId);
        }
        if (!await _temColuna('lancamento_parcelas', 'fatura_id')) {
          await m.addColumn(lancamentoParcelas, lancamentoParcelas.faturaId);
        }
        if (!await _temColuna('baixas', 'pagamento_fatura_id')) {
          await m.addColumn(baixas, baixas.pagamentoFaturaId);
        }
        for (final i in [
          idxFaturasCartao,
          idxPagamentosFatura,
          idxParcelasFatura,
        ]) {
          await _criarIndice(i);
        }
      }
      if (from < 13) {
        // Número de OS e rateio entre OS (Entrega F3). Só acrescenta.
        if (!await _temColuna('servicos', 'numero_os')) {
          // SQLite não acrescenta coluna UNIQUE: a unicidade vem do índice.
          await customStatement(
            'ALTER TABLE servicos ADD COLUMN numero_os INTEGER',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_servicos_numero_os '
            'ON servicos (numero_os)',
          );
        }
        await m.createTable(lancamentoRateios);
        for (final i in [idxRateiosLancamento, idxRateiosServico]) {
          await _criarIndice(i);
        }
        await _numerarOsAntigas();
      }
      if (from < 14) {
        // Agenda (Entrega F4): duração, check-in/out e chave da rotina.
        for (final (coluna, tipo) in [
          ('duracao_min', 'INTEGER'),
          ('checkin_em', 'INTEGER'),
          ('checkout_em', 'INTEGER'),
          ('chave_agenda', 'TEXT'),
        ]) {
          if (!await _temColuna('servicos', coluna)) {
            await customStatement(
              'ALTER TABLE servicos ADD COLUMN $coluna $tipo',
            );
          }
        }
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_servicos_chave_agenda '
          'ON servicos (chave_agenda)',
        );
        await _criarIndice(idxServicosData);
        if (!await _temColuna('clientes', 'frequencia_visita')) {
          await customStatement(
            'ALTER TABLE clientes ADD COLUMN frequencia_visita TEXT',
          );
        }
        if (!await _temColuna('clientes', 'referencia_visita')) {
          await customStatement(
            'ALTER TABLE clientes ADD COLUMN referencia_visita INTEGER',
          );
        }
      }
      if (from < 15) {
        // Extratos e conciliação (Entrega F5). Só acrescenta.
        await m.createTable(extratosImportados);
        await m.createTable(extratoTransacoes);
        await m.createTable(conciliacoes);
        for (final i in [
          idxExtratosConta,
          idxExtratoTransacoesContaData,
          idxExtratoTransacoesExtrato,
          idxConciliacoesTransacao,
          idxConciliacoesBaixa,
        ]) {
          await _criarIndice(i);
        }
      }
      if (from < 16) {
        // Estoque da empresa e compras de fornecedor (Entrega F6).
        await m.createTable(comprasEmpresa);
        await m.createTable(compraEmpresaItens);
        await m.createTable(movimentacoesEmpresa);
        for (final i in [
          idxComprasEmpresaData,
          idxCompraEmpresaItensCompra,
          idxMovEmpresaProduto,
        ]) {
          await _criarIndice(i);
        }
        if (!await _temColuna('compras', 'lancamento_id')) {
          await customStatement(
            'ALTER TABLE compras ADD COLUMN lancamento_id TEXT',
          );
        }
        if (!await _temColuna('compras', 'pago_por')) {
          await customStatement('ALTER TABLE compras ADD COLUMN pago_por TEXT');
        }
      }
      if (from < 17) {
        // Orçamentos (Entrega F7).
        await m.createTable(orcamentos);
        await m.createTable(orcamentoItens);
        await m.createTable(orcamentoModelos);
        await _criarIndice(idxOrcamentosCliente);
        await _criarIndice(idxOrcamentoItensOrcamento);
      }
      if (from < 18) {
        // Parâmetros da água (Entrega T1). Só acrescenta.
        await m.createTable(faixasAgua);
        await m.createTable(medicoesAgua);
        await _criarIndice(idxMedicoesAguaCliente);
        for (final (coluna, tipo) in [
          ('correcao_parametro', 'TEXT'),
          ('correcao_dose_por_m3', 'REAL'),
          ('correcao_efeito', 'REAL'),
        ]) {
          if (!await _temColuna('produtos', coluna)) {
            await customStatement(
              'ALTER TABLE produtos ADD COLUMN $coluna $tipo',
            );
          }
        }
      }
      if (from < 19) {
        // App do técnico T2: tarefas por tipo de serviço e avisos de
        // reposição. Só acrescenta.
        for (final tabela in ['tipos_servico', 'servicos']) {
          if (!await _temColuna(tabela, 'tarefas')) {
            await customStatement(
              'ALTER TABLE $tabela ADD COLUMN tarefas TEXT',
            );
          }
        }
        await m.createTable(avisosReposicao);
        await _criarIndice(idxAvisosReposicaoCliente);
        for (final MapEntry(key: nome, value: lista) in tarefasPadrao.entries) {
          await customStatement(
            'UPDATE tipos_servico SET tarefas = ? '
            'WHERE id = ? AND tarefas IS NULL',
            [lista.join('\n'), idFixo('tipo-servico/$nome')],
          );
        }
      }
      if (from < 20) {
        // Composições de preço: o item do orçamento guarda de qual
        // composição veio. Só acrescenta.
        if (!await _temColuna('orcamento_itens', 'composicao_id')) {
          await customStatement(
            'ALTER TABLE orcamento_itens ADD COLUMN composicao_id TEXT',
          );
        }
      }
      if (from < 21) {
        // Inverno: frequência de visita e mensalidade próprias nos meses
        // do inverno. Só acrescenta.
        if (!await _temColuna('clientes', 'frequencia_inverno')) {
          await customStatement(
            'ALTER TABLE clientes ADD COLUMN frequencia_inverno TEXT',
          );
        }
        if (!await _temColuna('mensalidades', 'inverno')) {
          await customStatement(
            'ALTER TABLE mensalidades ADD COLUMN inverno INTEGER NOT NULL '
            'DEFAULT 0 CHECK (inverno IN (0, 1))',
          );
        }
      }
      if (from < 22) {
        // Faturas de clientes. Só acrescenta: as mensalidades já geradas
        // ganham a fatura correspondente, com os mesmos valores.
        await m.createTable(faturas);
        await m.createTable(faturaAjustes);
        await _criarIndice(idxFaturasCompetencia);
        await _criarIndice(idxFaturasCliente);
        await _criarIndice(idxFaturaAjustesFatura);
        await _faturasDasMensalidades();
      }
      if (from < 23) {
        // Conciliação de faturas. Só acrescenta.
        if (!await _temColuna('extrato_transacoes', 'duplicidade_de')) {
          await customStatement(
            'ALTER TABLE extrato_transacoes ADD COLUMN duplicidade_de TEXT',
          );
        }
        if (!await _temColuna('conciliacoes', 'baixa_criada')) {
          await customStatement(
            'ALTER TABLE conciliacoes ADD COLUMN baixa_criada INTEGER '
            'NOT NULL DEFAULT 0 CHECK (baixa_criada IN (0, 1))',
          );
        }
        // Recebimentos que as versões anteriores criaram ao conciliar.
        await customStatement(
          'UPDATE conciliacoes SET baixa_criada = 1 WHERE baixa_id IN ('
          "SELECT b.id FROM baixas b WHERE b.observacoes LIKE "
          "'Conciliado com o extrato: %' UNION "
          'SELECT b.id FROM baixas b '
          'JOIN lancamento_parcelas p ON p.id = b.parcela_id '
          'JOIN lancamentos l ON l.id = p.lancamento_id '
          "WHERE l.origem = 'EXTRATO')",
        );
        await m.createTable(pagadoresConhecidos);
        await m.createTable(creditosClientes);
        await _criarIndice(idxPagadoresChave);
        await _criarIndice(idxCreditosCliente);
      }
      if (from < 24) {
        // Fatura avulsa. Só acrescenta: as que existem são mensais.
        if (!await _temColuna('faturas', 'tipo')) {
          await customStatement(
            "ALTER TABLE faturas ADD COLUMN tipo TEXT NOT NULL "
            "DEFAULT 'MENSAL'",
          );
        }
      }
      if (from < 25) {
        // Fatura para pessoa sem cadastro: o cliente passa a ser opcional.
        // O SQLite só permite isso recriando a tabela; todas as linhas são
        // copiadas como estão.
        if (!await _temColuna('faturas', 'pessoa_nome')) {
          await m.alterTable(
            TableMigration(
              faturas,
              newColumns: [
                faturas.pessoaNome,
                faturas.pessoaDocumento,
                faturas.pessoaWhatsapp,
              ],
            ),
          );
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await sincronizarCatalogo();
    },
  );

  /// Garante que perfis, permissões, módulos e configurações básicas
  /// existam. É idempotente e roda a cada abertura, de modo que versões
  /// novas do programa acrescentam seus itens sem tocar nos existentes.
  ///
  /// Permissões novas recebem os perfis padrão; permissões já existentes não
  /// têm suas atribuições alteradas (preserva ajustes do administrador).
  Future<void> sincronizarCatalogo() => transaction(() async {
    final agora = DateTime.now();

    for (final perfil in Perfil.values) {
      await into(perfis).insertOnConflictUpdate(
        PerfisCompanion.insert(codigo: perfil.codigo, nome: perfil.nome),
      );
    }

    final existentes = (await select(
      permissoes,
    ).get()).map((p) => p.codigo).toSet();
    for (final def in catalogoPermissoes) {
      await into(permissoes).insertOnConflictUpdate(
        PermissoesCompanion.insert(
          codigo: def.codigo,
          modulo: def.modulo,
          descricao: def.descricao,
          restrita: Value(def.restrita),
        ),
      );
      if (!existentes.contains(def.codigo)) {
        for (final perfil in def.perfisPadrao) {
          await into(perfilPermissoes).insert(
            PerfilPermissoesCompanion.insert(
              perfil: perfil.codigo,
              permissao: def.codigo,
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
    }

    for (final mod in modulosRegistrados) {
      await into(modulos).insert(
        ModulosCompanion.insert(
          codigo: mod.codigo,
          nome: mod.nome,
          habilitado: Value(mod.situacao != SituacaoModulo.futuro),
          instaladoEm: Value(
            mod.situacao != SituacaoModulo.futuro ? agora : null,
          ),
        ),
        onConflict: DoUpdate(
          (_) => ModulosCompanion(
            nome: Value(mod.nome),
            habilitado: Value(mod.situacao != SituacaoModulo.futuro),
          ),
        ),
      );
    }

    // Categorias padrão de equipamento, com ID fixo (iguais no PC e no
    // celular). Não altera categorias existentes.
    for (final MapEntry(key: grupo, value: nomes) in categoriasPadrao.entries) {
      for (final nome in nomes) {
        await into(categoriasEquipamento).insert(
          CategoriasEquipamentoCompanion.insert(
            id: idFixo('categoria-equipamento/${grupo.codigo}/$nome'),
            criadoEm: agora,
            atualizadoEm: agora,
            grupo: grupo.codigo,
            nome: nome,
            padrao: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    }

    // Tipos de serviço padrão (documento, item 10.1), com ID fixo.
    for (final nome in tiposServicoPadrao) {
      await into(tiposServico).insert(
        TiposServicoCompanion.insert(
          id: idFixo('tipo-servico/$nome'),
          criadoEm: agora,
          atualizadoEm: agora,
          nome: nome,
          chave: chaveTipoServico(nome),
          padrao: const Value(true),
          tarefas: Value(tarefasPadrao[nome]?.join('\n')),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    await semearCatalogoFinanceiro(this, agora);

    // Faixas padrão dos parâmetros da água (não muda as já ajustadas).
    for (final p in ParametroAgua.values) {
      final f = p.faixaPadrao;
      await into(faixasAgua).insert(
        FaixasAguaCompanion.insert(
          parametro: p.codigo,
          minIdeal: f.minIdeal,
          maxIdeal: f.maxIdeal,
          minAceitavel: f.minAceitavel,
          maxAceitavel: f.maxAceitavel,
          atualizadoEm: agora,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    await into(configuracoes).insert(
      ConfiguracoesCompanion.insert(
        chave: ChavesConfig.idInstalacao,
        valor: novoId(),
        atualizadoEm: agora,
      ),
      mode: InsertMode.insertOrIgnore,
    );
    await into(configuracoes).insert(
      ConfiguracoesCompanion.insert(
        chave: ChavesConfig.criadoEm,
        valor: agora.toUtc().toIso8601String(),
        atualizadoEm: agora,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  });

  /// Dá número de OS aos serviços que ainda não têm (na ordem da data),
  /// continuando a sequência `os`.
  Future<void> _numerarOsAntigas() async {
    final semNumero = await customSelect(
      'SELECT id FROM servicos WHERE numero_os IS NULL '
      'ORDER BY data, criado_em, id',
    ).get();
    for (final r in semNumero) {
      final n = await proximoValor('os');
      await customStatement('UPDATE servicos SET numero_os = ? WHERE id = ?', [
        n,
        r.read<String>('id'),
      ]);
    }
  }

  /// Uma fatura emitida (ou cancelada) para cada mensalidade já gerada. Os
  /// lançamentos não mudam; a fatura usa o mesmo id para nunca repetir.
  Future<void> _faturasDasMensalidades() async {
    final linhas = await customSelect(
      'SELECT l.id, l.numero, l.chave_origem, l.cancelado_em, '
      "l.descricao LIKE '%(inverno)' AS inverno FROM lancamentos l "
      "WHERE l.origem = 'MENSALIDADE' AND l.excluido_em IS NULL "
      'AND l.cliente_id IS NOT NULL AND l.chave_origem IS NOT NULL '
      'AND l.id NOT IN (SELECT id FROM faturas) '
      'ORDER BY l.competencia, l.numero',
    ).get();
    for (final r in linhas) {
      final cancelada = r.data['cancelado_em'] != null;
      await customStatement(
        'INSERT INTO faturas (id, criado_em, criado_por, atualizado_em, '
        'atualizado_por, versao, dispositivo_origem, numero, cliente_id, '
        'competencia, chave, descricao, valor_original, valor_final, '
        'vencimento, emitida_em, situacao, lancamento_id, mensalidade_id, '
        'inverno, cancelada_em, motivo_cancelamento) '
        'SELECT l.id, l.criado_em, l.criado_por, l.atualizado_em, '
        'l.atualizado_por, 1, l.dispositivo_origem, ?, l.cliente_id, '
        'l.competencia, ?, ?, l.valor_total, l.valor_total, '
        'COALESCE((SELECT MIN(p.vencimento) FROM lancamento_parcelas p '
        'WHERE p.lancamento_id = l.id), l.data_operacao), l.criado_em, ?, '
        'l.id, (SELECT m.id FROM mensalidades m WHERE m.id = l.origem_id), '
        '?, l.cancelado_em, l.motivo_cancelamento '
        'FROM lancamentos l WHERE l.id = ?',
        [
          await proximoValor('faturas'),
          cancelada
              ? null
              : r.read<String>('chave_origem').replaceFirst('MENSALIDADE/', ''),
          'Limpeza e tratamento da piscina',
          cancelada ? 'CANCELADA' : 'EMITIDA',
          r.read<int>('inverno'),
          r.read<String>('id'),
        ],
      );
    }
  }

  Future<bool> _temColuna(String tabela, String coluna) async {
    final linhas = await customSelect('PRAGMA table_info($tabela)').get();
    return linhas.any((l) => l.read<String>('name') == coluna);
  }

  /// Cria o índice se ainda não existir (bancos de teste podem já tê-lo).
  Future<void> _criarIndice(Index i) => customStatement(
    i.createStatementsByDialect[SqlDialect.sqlite]!.replaceFirst(
      'CREATE INDEX ',
      'CREATE INDEX IF NOT EXISTS ',
    ),
  );

  /// Lê uma configuração, ou `null` se não existir.
  Future<String?> lerConfiguracao(String chave) async {
    final linha = await (select(
      configuracoes,
    )..where((c) => c.chave.equals(chave))).getSingleOrNull();
    return linha?.valor;
  }

  /// Próximo valor de uma sequência de códigos legíveis (atômico).
  Future<int> proximoValor(String nomeSequencia) => transaction(() async {
    await into(sequencias).insert(
      SequenciasCompanion.insert(nome: nomeSequencia),
      mode: InsertMode.insertOrIgnore,
    );
    await customUpdate(
      'UPDATE sequencias SET ultimo_valor = ultimo_valor + 1 '
      'WHERE nome = ?',
      variables: [Variable.withString(nomeSequencia)],
      updates: {sequencias},
    );
    final linha = await (select(
      sequencias,
    )..where((s) => s.nome.equals(nomeSequencia))).getSingle();
    return linha.ultimoValor;
  });
}

/// Versão atual da estrutura do banco (gravada em `PRAGMA user_version`).
const versaoEsquemaAtual = 25;

/// Chaves conhecidas da tabela de configurações.
abstract final class ChavesConfig {
  /// Identificador desta instalação (usado como ID do dispositivo).
  static const idInstalacao = 'sistema.id_instalacao';

  /// Chave Pix da empresa, usada nos lembretes de pagamento.
  static const empresaPix = 'empresa.pix';

  /// Data de criação do banco.
  static const criadoEm = 'sistema.criado_em';

  /// Início da temporada de verão, no formato `MM-DD` (padrão 11-01).
  static const temporadaInicio = 'clientes.temporada_inicio';

  /// Fim da temporada de verão, no formato `MM-DD` (padrão 04-30).
  static const temporadaFim = 'clientes.temporada_fim';

  /// Como as compras parceladas entram no resultado por competência:
  /// `PARCELA` (padrão: cada parcela no seu mês) ou `COMPRA` (tudo no mês
  /// da compra).
  static const financeiroCompetenciaParcelas =
      'financeiro.competencia_parcelas';

  /// Último mês (`AAAA-MM`) em que o programa ofereceu gerar as
  /// mensalidades ao abrir o Financeiro (oferece uma vez por mês).
  static const financeiroMensalidadesOferecidas =
      'financeiro.mensalidades_oferecidas';

  /// Primeiro mês do inverno (1 a 12; padrão 4 = abril).
  static const invernoMesInicio = 'agenda.inverno_mes_inicio';

  /// Último mês do inverno (1 a 12; padrão 9 = setembro).
  static const invernoMesFim = 'agenda.inverno_mes_fim';
}
