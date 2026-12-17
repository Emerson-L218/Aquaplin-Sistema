import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'leitor_xlsx.dart';

/// Unidades de medida aceitas para os produtos.
const unidadesProduto = ['kg', 'g', 'L', 'mL', 'un'];

/// Situação de cada linha da planilha na análise da importação.
enum SituacaoLinha {
  /// Produto que ainda não existe na base: será criado.
  novo('Novo'),

  /// Já existe exatamente igual: nada muda.
  igual('Sem mudança'),

  /// Já existe (mesma marca + produto), mas algo está diferente. Só muda
  /// com a confirmação do administrador.
  divergente('Diferente da base'),

  /// Linha com problema: não é importada.
  rejeitada('Rejeitada');

  const SituacaoLinha(this.nome);
  final String nome;
}

/// Uma linha da planilha analisada.
class LinhaImportacao {
  LinhaImportacao({
    required this.numero,
    required this.marca,
    required this.categoria,
    required this.produto,
    required this.funcao,
    required this.situacao,
    this.motivo,
    this.existente,
    this.diferencas = const [],
  });

  /// Número da linha no Excel (1 = cabeçalho).
  final int numero;
  final String marca;
  final String categoria;
  final String produto;
  final String? funcao;
  final SituacaoLinha situacao;

  /// Motivo da rejeição.
  final String? motivo;
  final ProdutoComCategoria? existente;

  /// Ex.: 'Função: "Eleva pH" → "Eleva o pH"'.
  final List<String> diferencas;

  String get chave => chaveProduto(marca, produto);
}

/// Resultado da análise (prévia) da planilha, antes de gravar.
class AnaliseImportacao {
  AnaliseImportacao({
    required this.arquivo,
    required this.hash,
    required this.aba,
    required this.linhas,
    required this.ausentes,
    this.jaImportado,
  });

  final String arquivo;
  final String hash;
  final String aba;
  final List<LinhaImportacao> linhas;

  /// Produtos da base oficial que não estão nesta planilha. Não são
  /// apagados; aparecem só para conferência.
  final List<ProdutoComCategoria> ausentes;

  /// Importação anterior do mesmo arquivo (mesmo conteúdo), se houver.
  final ImportacaoProdutosRow? jaImportado;

  Iterable<LinhaImportacao> com(SituacaoLinha s) =>
      linhas.where((l) => l.situacao == s);
  int contar(SituacaoLinha s) => com(s).length;
}

/// Resumo do que a importação gravou.
class ResultadoImportacao {
  ResultadoImportacao({
    required this.importacaoId,
    required this.criados,
    required this.atualizados,
    required this.iguais,
    required this.divergenciasMantidas,
    required this.rejeitadas,
  });

  final String importacaoId;
  final int criados;
  final int atualizados;
  final int iguais;

  /// Divergências que o administrador preferiu não aplicar.
  final int divergenciasMantidas;
  final int rejeitadas;
}

/// Produto com o nome da categoria.
class ProdutoComCategoria {
  ProdutoComCategoria(this.produto, this.categoria);

  final ProdutoRow produto;
  final CategoriaProdutoRow categoria;

  String get id => produto.id;
  bool get ativo => produto.arquivadoEm == null;
  bool get manual => produto.origem == 'MANUAL';

  /// Ex.: "Barrilha (elevador de pH) – Hidroazul".
  String get descricao => '${produto.nome} – ${produto.marca}';
}

/// Dados de um produto cadastrado manualmente (procedimento autorizado).
class DadosProduto {
  const DadosProduto({
    required this.marca,
    required this.categoria,
    required this.nome,
    this.funcao,
    this.unidade,
  });

  final String marca;
  final String categoria;
  final String nome;
  final String? funcao;
  final String? unidade;

  List<String> problemas() => [
    if (marca.trim().isEmpty) 'Informe a marca.',
    if (categoria.trim().isEmpty) 'Informe a categoria.',
    if (nome.trim().isEmpty) 'Informe o nome do produto.',
    if (unidade != null && !unidadesProduto.contains(unidade))
      'Unidade inválida.',
  ];
}

class FiltroProdutos {
  const FiltroProdutos({
    this.texto = '',
    this.marca,
    this.categoriaId,
    this.incluirInativos = false,
    this.limite = 100,
    this.deslocamento = 0,
  });

  final String texto;
  final String? marca;
  final String? categoriaId;
  final bool incluirInativos;
  final int limite;
  final int deslocamento;
}

class PaginaProdutos {
  PaginaProdutos(this.itens, this.total);

  final List<ProdutoComCategoria> itens;
  final int total;
}

/// Chave de um produto: marca + nome, sem acentos, maiúsculas ou espaços
/// repetidos. É o que identifica o produto na reimportação.
String chaveProduto(String marca, String produto) =>
    '${normalizarTexto(marca)}|${normalizarTexto(produto)}';

/// Base oficial de produtos: importação da planilha, consulta e cadastro
/// autorizado. Toda operação confere a permissão de quem executa.
class ServicoProdutos {
  ServicoProdutos(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'produtos';

  /// Colunas lidas da planilha (só estas 4 são usadas; as demais são
  /// ignoradas, como combinado com o Emerson).
  static const colunas = ['Marca', 'Categoria', 'Produto', 'Função'];

  // -------------------------------------------------------------------------
  // Importação
  // -------------------------------------------------------------------------

  /// Lê a planilha e compara com a base, sem gravar nada.
  Future<AnaliseImportacao> analisar(
    String executorId,
    List<int> bytes, {
    required String arquivo,
  }) async {
    await _permissoes.exigir(executorId, P.produtosImportar);
    final abas = lerXlsx(bytes);
    final (aba, cabecalho, indices) = _localizarTabela(abas);
    final existentes = {
      for (final p in await _todos(incluirInativos: true)) p.produto.chave: p,
    };

    final linhas = <LinhaImportacao>[];
    final vistas = <String, int>{};
    for (var i = cabecalho + 1; i < aba.linhas.length; i++) {
      final valores = aba.linhas[i];
      String celula(int c) => c < valores.length ? _limpo(valores[c]) : '';
      final marca = celula(indices[0]);
      final categoria = celula(indices[1]);
      final produto = celula(indices[2]);
      final funcao = textoOuNulo(celula(indices[3]));
      if (marca.isEmpty && categoria.isEmpty && produto.isEmpty) continue;
      final numero = i + 1;

      LinhaImportacao rejeitar(String motivo) => LinhaImportacao(
        numero: numero,
        marca: marca,
        categoria: categoria,
        produto: produto,
        funcao: funcao,
        situacao: SituacaoLinha.rejeitada,
        motivo: motivo,
      );

      final faltando = [
        if (marca.isEmpty) 'marca',
        if (categoria.isEmpty) 'categoria',
        if (produto.isEmpty) 'produto',
      ];
      if (faltando.isNotEmpty) {
        linhas.add(rejeitar('Sem ${faltando.join(', ')}.'));
        continue;
      }
      final chave = chaveProduto(marca, produto);
      final repetida = vistas[chave];
      if (repetida != null) {
        linhas.add(
          rejeitar('Mesma marca e produto da linha $repetida da planilha.'),
        );
        continue;
      }
      vistas[chave] = numero;

      final ex = existentes[chave];
      if (ex == null) {
        linhas.add(
          LinhaImportacao(
            numero: numero,
            marca: marca,
            categoria: categoria,
            produto: produto,
            funcao: funcao,
            situacao: SituacaoLinha.novo,
          ),
        );
        continue;
      }
      final p = ex.produto;
      final diferencas = [
        if (p.marca != marca) 'Marca: "${p.marca}" → "$marca"',
        if (p.nome != produto) 'Produto: "${p.nome}" → "$produto"',
        if (ex.categoria.nome != categoria)
          'Categoria: "${ex.categoria.nome}" → "$categoria"',
        if ((p.funcao ?? '') != (funcao ?? ''))
          'Função: "${p.funcao ?? ''}" → "${funcao ?? ''}"',
      ];
      linhas.add(
        LinhaImportacao(
          numero: numero,
          marca: marca,
          categoria: categoria,
          produto: produto,
          funcao: funcao,
          situacao: diferencas.isEmpty
              ? SituacaoLinha.igual
              : SituacaoLinha.divergente,
          existente: ex,
          diferencas: diferencas,
        ),
      );
    }
    if (linhas.isEmpty) {
      throw ErroPlanilha('A aba "${aba.nome}" não tem nenhum produto.');
    }

    final ausentes = [
      for (final p in existentes.values)
        if (!vistas.containsKey(p.produto.chave) && !p.manual && p.ativo) p,
    ]..sort((a, b) => a.descricao.compareTo(b.descricao));

    final hash = sha256.convert(bytes).toString();
    final anterior =
        await (_db.select(_db.importacoesProdutos)
              ..where((i) => i.hashArquivo.equals(hash))
              ..orderBy([(i) => OrderingTerm.desc(i.criadoEm)])
              ..limit(1))
            .getSingleOrNull();
    return AnaliseImportacao(
      arquivo: arquivo,
      hash: hash,
      aba: aba.nome,
      linhas: linhas,
      ausentes: ausentes,
      jaImportado: anterior,
    );
  }

  /// Grava a importação analisada. Produtos novos são criados; os iguais
  /// ficam como estão; os divergentes só mudam se a linha estiver em
  /// [aplicarDivergencias] (números das linhas). Nada é apagado.
  Future<ResultadoImportacao> confirmar(
    String executorId,
    AnaliseImportacao analise, {
    Set<int> aplicarDivergencias = const {},
  }) async {
    await _permissoes.exigir(executorId, P.produtosImportar);
    final id = novoId();
    var criados = 0;
    var atualizados = 0;
    final relatorio = <String>[];
    await _db.transaction(() async {
      final agora = _agora();
      for (final l in analise.linhas) {
        switch (l.situacao) {
          case SituacaoLinha.novo:
            // Confere de novo: a base pode ter mudado desde a análise.
            if (await _porChave(l.chave) != null) continue;
            final categoriaId = await _categoria(executorId, l.categoria);
            final produtoId = novoId();
            await _db
                .into(_db.produtos)
                .insert(
                  ProdutosCompanion.insert(
                    id: produtoId,
                    criadoEm: agora,
                    atualizadoEm: agora,
                    criadoPor: Value(executorId),
                    atualizadoPor: Value(executorId),
                    dispositivoOrigem: Value(dispositivoId),
                    marca: l.marca,
                    categoriaId: categoriaId,
                    nome: l.produto,
                    funcao: Value(l.funcao),
                    chave: l.chave,
                    importacaoId: Value(id),
                    indiceBusca: _indice(
                      l.marca,
                      l.categoria,
                      l.produto,
                      l.funcao,
                    ),
                  ),
                );
            await _auditoria.registrarOperacao(
              tabela: _tabela,
              registroId: produtoId,
              operacao: OperacaoAuditoria.criacao,
              usuarioId: executorId,
              dispositivoId: dispositivoId,
            );
            criados++;
          case SituacaoLinha.divergente:
            final ex = l.existente!;
            if (!aplicarDivergencias.contains(l.numero)) {
              relatorio.add(
                'Linha ${l.numero} mantida como estava: '
                '${l.diferencas.join('; ')}',
              );
              continue;
            }
            final categoriaId = await _categoria(executorId, l.categoria);
            await (_db.update(
              _db.produtos,
            )..where((t) => t.id.equals(ex.id))).write(
              ProdutosCompanion(
                marca: Value(l.marca),
                nome: Value(l.produto),
                categoriaId: Value(categoriaId),
                funcao: Value(l.funcao),
                importacaoId: Value(id),
                indiceBusca: Value(
                  _indice(l.marca, l.categoria, l.produto, l.funcao),
                ),
                atualizadoEm: Value(agora),
                atualizadoPor: Value(executorId),
                versao: Value(ex.produto.versao + 1),
              ),
            );
            await _auditoria.registrarAlteracoes(
              tabela: _tabela,
              registroId: ex.id,
              antes: {
                'marca': ex.produto.marca,
                'nome': ex.produto.nome,
                'categoria': ex.categoria.nome,
                'funcao': ex.produto.funcao,
              },
              depois: {
                'marca': l.marca,
                'nome': l.produto,
                'categoria': l.categoria,
                'funcao': l.funcao,
              },
              usuarioId: executorId,
              dispositivoId: dispositivoId,
            );
            relatorio.add(
              'Linha ${l.numero} atualizada (autorizado): '
              '${l.diferencas.join('; ')}',
            );
            atualizados++;
          case SituacaoLinha.rejeitada:
            relatorio.add('Linha ${l.numero} rejeitada: ${l.motivo}');
          case SituacaoLinha.igual:
            break;
        }
      }
      await _db
          .into(_db.importacoesProdutos)
          .insert(
            ImportacoesProdutosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              arquivo: analise.arquivo,
              hashArquivo: analise.hash,
              aba: analise.aba,
              linhasLidas: analise.linhas.length,
              criados: criados,
              atualizados: atualizados,
              iguais: analise.contar(SituacaoLinha.igual),
              rejeitadas: analise.contar(SituacaoLinha.rejeitada),
              relatorio: relatorio.join('\n'),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'importacoes_produtos',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    final divergentes = analise.contar(SituacaoLinha.divergente);
    return ResultadoImportacao(
      importacaoId: id,
      criados: criados,
      atualizados: atualizados,
      iguais: analise.contar(SituacaoLinha.igual),
      divergenciasMantidas: divergentes - atualizados,
      rejeitadas: analise.contar(SituacaoLinha.rejeitada),
    );
  }

  /// Importações já feitas, da mais recente à mais antiga.
  Future<List<ImportacaoProdutosRow>> importacoes(String executorId) async {
    await _permissoes.exigir(executorId, P.produtosVer);
    return (_db.select(
      _db.importacoesProdutos,
    )..orderBy([(i) => OrderingTerm.desc(i.criadoEm)])).get();
  }

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  /// Pesquisa por nome, marca, categoria ou função (cada palavra digitada
  /// precisa aparecer em algum desses campos).
  Future<PaginaProdutos> pesquisar(
    String executorId, [
    FiltroProdutos filtro = const FiltroProdutos(),
  ]) async {
    await _permissoes.exigir(executorId, P.produtosVer);
    Expression<bool> condicao($ProdutosTable p) {
      Expression<bool> e = p.excluidoEm.isNull();
      if (!filtro.incluirInativos) e = e & p.arquivadoEm.isNull();
      if (filtro.marca != null) e = e & p.marca.equals(filtro.marca!);
      if (filtro.categoriaId != null) {
        e = e & p.categoriaId.equals(filtro.categoriaId!);
      }
      for (final termo in normalizarTexto(
        filtro.texto,
      ).split(' ').where((t) => t.isNotEmpty)) {
        e = e & p.indiceBusca.like('%$termo%');
      }
      return e;
    }

    final total = await _db.produtos.count(where: condicao).getSingle();
    final linhas =
        await (_db.select(_db.produtos).join([
                innerJoin(
                  _db.categoriasProduto,
                  _db.categoriasProduto.id.equalsExp(_db.produtos.categoriaId),
                ),
              ])
              ..where(condicao(_db.produtos))
              ..orderBy([
                OrderingTerm.asc(_db.produtos.marca),
                OrderingTerm.asc(_db.produtos.nome),
              ])
              ..limit(filtro.limite, offset: filtro.deslocamento))
            .get();
    return PaginaProdutos([
      for (final l in linhas)
        ProdutoComCategoria(
          l.readTable(_db.produtos),
          l.readTable(_db.categoriasProduto),
        ),
    ], total);
  }

  Future<ProdutoComCategoria> produto(String executorId, String id) async {
    await _permissoes.exigir(executorId, P.produtosVer);
    final p = await _porId(id);
    if (p == null) throw ErroRegra('Produto não encontrado.');
    return p;
  }

  /// Marcas existentes (para o filtro).
  Future<List<String>> marcas(String executorId) async {
    await _permissoes.exigir(executorId, P.produtosVer);
    final q = _db.selectOnly(_db.produtos, distinct: true)
      ..addColumns([_db.produtos.marca])
      ..where(_db.produtos.excluidoEm.isNull())
      ..orderBy([OrderingTerm.asc(_db.produtos.marca)]);
    return [for (final r in await q.get()) r.read(_db.produtos.marca)!];
  }

  Future<List<CategoriaProdutoRow>> categorias(String executorId) async {
    await _permissoes.exigir(executorId, P.produtosVer);
    return (_db.select(_db.categoriasProduto)
          ..where((c) => c.excluidoEm.isNull())
          ..orderBy([(c) => OrderingTerm.asc(c.chave)]))
        .get();
  }

  // -------------------------------------------------------------------------
  // Cadastro autorizado
  // -------------------------------------------------------------------------

  /// Cadastra um produto fora da planilha (só com permissão do
  /// administrador). Fica marcado como "manual".
  Future<String> cadastrarManual(String executorId, DadosProduto d) async {
    await _permissoes.exigir(executorId, P.produtosCadastrar);
    final p = d.problemas();
    if (p.isNotEmpty) throw ErroRegra(p.join('\n'));
    final marca = _limpo(d.marca);
    final nome = _limpo(d.nome);
    final categoria = _limpo(d.categoria);
    final funcao = textoOuNulo(_limpo(d.funcao ?? ''));
    final chave = chaveProduto(marca, nome);
    final id = novoId();
    await _db.transaction(() async {
      final ex = await _porChave(chave);
      if (ex != null) {
        throw ErroRegra(
          'Já existe na base: ${ex.descricao}'
          '${ex.ativo ? '' : ' (desativado — reative em vez de cadastrar)'}.',
        );
      }
      final agora = _agora();
      await _db
          .into(_db.produtos)
          .insert(
            ProdutosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              marca: marca,
              categoriaId: await _categoria(executorId, categoria),
              nome: nome,
              funcao: Value(funcao),
              unidadeMedida: Value(d.unidade),
              chave: chave,
              origem: const Value('MANUAL'),
              indiceBusca: _indice(marca, categoria, nome, funcao),
            ),
          );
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

  /// Define a unidade de medida (complemento do administrador; não altera
  /// os campos oficiais da planilha).
  Future<void> definirUnidade(
    String executorId,
    String produtoId,
    String? unidade,
  ) async {
    await _permissoes.exigir(executorId, P.produtosCadastrar);
    if (unidade != null && !unidadesProduto.contains(unidade)) {
      throw ErroRegra('Unidade inválida.');
    }
    await _db.transaction(() async {
      final p = await _porId(produtoId);
      if (p == null) throw ErroRegra('Produto não encontrado.');
      if (p.produto.unidadeMedida == unidade) return;
      await (_db.update(
        _db.produtos,
      )..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          unidadeMedida: Value(unidade),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(p.produto.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: produtoId,
        antes: {'unidade_medida': p.produto.unidadeMedida},
        depois: {'unidade_medida': unidade},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Define a dose usual por m³ de água (na unidade do produto), usada
  /// para sugerir a quantidade no serviço. `null` apaga a dose.
  Future<void> definirDose(
    String executorId,
    String produtoId,
    double? dosePorM3,
  ) async {
    await _permissoes.exigir(executorId, P.produtosCadastrar);
    if (dosePorM3 != null && (dosePorM3.isNaN || dosePorM3 <= 0)) {
      throw ErroRegra('A dose deve ser maior que zero.');
    }
    await _db.transaction(() async {
      final p = await _porId(produtoId);
      if (p == null) throw ErroRegra('Produto não encontrado.');
      if (p.produto.unidadeMedida == null && dosePorM3 != null) {
        throw ErroRegra('Defina primeiro a unidade do produto.');
      }
      if (p.produto.dosePorM3 == dosePorM3) return;
      await (_db.update(
        _db.produtos,
      )..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          dosePorM3: Value(dosePorM3),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(p.produto.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: produtoId,
        antes: {'dose_por_m3': p.produto.dosePorM3},
        depois: {'dose_por_m3': dosePorM3},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Define como o produto corrige a água (T1): [dosePorM3] (na unidade do
  /// produto) muda o [parametro] em [efeito] (positivo sobe, negativo
  /// baixa). Com [parametro] `null` apaga a correção.
  Future<void> definirCorrecao(
    String executorId,
    String produtoId, {
    required String? parametro,
    double? dosePorM3,
    double? efeito,
  }) async {
    await _permissoes.exigir(executorId, P.produtosCadastrar);
    if (parametro != null) {
      if (dosePorM3 == null || dosePorM3.isNaN || dosePorM3 <= 0) {
        throw ErroRegra('A quantidade deve ser maior que zero.');
      }
      if (efeito == null || efeito.isNaN || efeito == 0) {
        throw ErroRegra('Informe quanto o produto muda o parâmetro.');
      }
    } else {
      dosePorM3 = null;
      efeito = null;
    }
    await _db.transaction(() async {
      final p = await _porId(produtoId);
      if (p == null) throw ErroRegra('Produto não encontrado.');
      if (p.produto.unidadeMedida == null && parametro != null) {
        throw ErroRegra('Defina primeiro a unidade do produto.');
      }
      final pr = p.produto;
      if (pr.correcaoParametro == parametro &&
          pr.correcaoDosePorM3 == dosePorM3 &&
          pr.correcaoEfeito == efeito) {
        return;
      }
      await (_db.update(
        _db.produtos,
      )..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          correcaoParametro: Value(parametro),
          correcaoDosePorM3: Value(dosePorM3),
          correcaoEfeito: Value(efeito),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(pr.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: produtoId,
        antes: {
          'correcao_parametro': pr.correcaoParametro,
          'correcao_dose_por_m3': pr.correcaoDosePorM3,
          'correcao_efeito': pr.correcaoEfeito,
        },
        depois: {
          'correcao_parametro': parametro,
          'correcao_dose_por_m3': dosePorM3,
          'correcao_efeito': efeito,
        },
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Desativa (some das pesquisas) ou reativa um produto. Nada é apagado:
  /// estoques e históricos continuam apontando para ele.
  Future<void> definirAtivo(
    String executorId,
    String produtoId, {
    required bool ativo,
  }) async {
    await _permissoes.exigir(executorId, P.produtosCadastrar);
    await _db.transaction(() async {
      final p = await _porId(produtoId);
      if (p == null) throw ErroRegra('Produto não encontrado.');
      if (p.ativo == ativo) return;
      await (_db.update(
        _db.produtos,
      )..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          arquivadoEm: Value(ativo ? null : _agora()),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(p.produto.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: produtoId,
        operacao: ativo
            ? OperacaoAuditoria.restauracao
            : OperacaoAuditoria.arquivamento,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Apoio
  // -------------------------------------------------------------------------

  /// Encontra a aba e a linha de cabeçalho com as 4 colunas. Dá preferência
  /// à aba "Produtos".
  (AbaPlanilha, int, List<int>) _localizarTabela(List<AbaPlanilha> abas) {
    final ordem = [
      ...abas.where((a) => normalizarTexto(a.nome) == 'produtos'),
      ...abas.where((a) => normalizarTexto(a.nome) != 'produtos'),
    ];
    final procuradas = [for (final c in colunas) normalizarTexto(c)];
    for (final aba in ordem) {
      for (var i = 0; i < aba.linhas.length && i < 10; i++) {
        final cab = [for (final v in aba.linhas[i]) normalizarTexto(v ?? '')];
        final indices = [for (final c in procuradas) cab.indexOf(c)];
        if (!indices.contains(-1)) return (aba, i, indices);
      }
    }
    throw ErroPlanilha(
      'Não encontrei na planilha as colunas Marca, Categoria, Produto e '
      'Função. Confira se é a planilha oficial de produtos.',
    );
  }

  Future<String> _categoria(String executorId, String nome) async {
    final chave = normalizarTexto(nome);
    final ex = await (_db.select(
      _db.categoriasProduto,
    )..where((c) => c.chave.equals(chave))).getSingleOrNull();
    if (ex != null) return ex.id;
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.categoriasProduto)
        .insert(
          CategoriasProdutoCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            nome: nome,
            chave: chave,
          ),
        );
    return id;
  }

  Future<List<ProdutoComCategoria>> _todos({
    bool incluirInativos = false,
  }) async {
    final linhas =
        await (_db.select(_db.produtos).join([
              innerJoin(
                _db.categoriasProduto,
                _db.categoriasProduto.id.equalsExp(_db.produtos.categoriaId),
              ),
            ])..where(
              _db.produtos.excluidoEm.isNull() &
                  (incluirInativos
                      ? const Constant(true)
                      : _db.produtos.arquivadoEm.isNull()),
            ))
            .get();
    return [
      for (final l in linhas)
        ProdutoComCategoria(
          l.readTable(_db.produtos),
          l.readTable(_db.categoriasProduto),
        ),
    ];
  }

  Future<ProdutoComCategoria?> _porChave(String chave) async =>
      _primeiro(_db.produtos.chave.equals(chave));

  Future<ProdutoComCategoria?> _porId(String id) async =>
      _primeiro(_db.produtos.id.equals(id));

  Future<ProdutoComCategoria?> _primeiro(Expression<bool> onde) async {
    final l =
        await (_db.select(_db.produtos).join([
                innerJoin(
                  _db.categoriasProduto,
                  _db.categoriasProduto.id.equalsExp(_db.produtos.categoriaId),
                ),
              ])
              ..where(onde & _db.produtos.excluidoEm.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (l == null) return null;
    return ProdutoComCategoria(
      l.readTable(_db.produtos),
      l.readTable(_db.categoriasProduto),
    );
  }

  static String _limpo(String? v) =>
      (v ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');

  static String _indice(
    String marca,
    String categoria,
    String nome,
    String? funcao,
  ) => normalizarTexto('$nome $marca $categoria ${funcao ?? ''}');
}
