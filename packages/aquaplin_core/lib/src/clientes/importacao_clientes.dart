/// Importação de clientes a partir de uma planilha do Excel (.xlsx), por
/// exemplo a exportada do antigo app AquaPlin GESTÃO.
///
/// Funciona em duas etapas, como a importação de produtos: [analisar] lê a
/// planilha e mostra o que será feito (prévia), sem gravar nada; [importar]
/// grava só as linhas escolhidas, tudo de uma vez (ou nada, se der erro).
library;

import '../banco/banco.dart';
import '../piscinas/calculo_volume.dart';
import '../piscinas/servico_piscinas.dart';
import '../produtos/leitor_xlsx.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'servico_clientes.dart';
import 'validacoes.dart';

/// Colunas reconhecidas. A primeira linha da planilha traz os títulos; a
/// ordem das colunas não importa e maiúsculas/acentos são ignorados.
const _colunas = <String, List<String>>{
  'nome': ['nome', 'cliente', 'nome do cliente', 'razao social'],
  'tipo': ['tipo', 'tipo de cliente', 'tipo do cliente'],
  'situacao': ['situacao', 'status'],
  'interessado': ['interessado', 'interessado (ainda nao cliente)'],
  'documento': ['cpf/cnpj', 'cpf', 'cnpj', 'documento'],
  'whatsapp': ['whatsapp', 'whats'],
  'telefone1': ['telefone', 'telefone 1', 'fone', 'celular'],
  'telefone2': ['telefone 2'],
  'email': ['e-mail', 'email'],
  'responsavel': ['responsavel', 'contato'],
  'cep': ['cep'],
  'logradouro': ['rua', 'logradouro', 'endereco'],
  'numero': ['numero', 'n', 'no', 'n.'],
  'complemento': ['complemento'],
  'bairro': ['bairro'],
  'cidade': ['cidade', 'municipio'],
  'uf': ['uf', 'estado'],
  'tipoPiscina': ['tipo de piscina', 'piscina', 'tipo da piscina'],
  'volume': ['volume (m3)', 'volume (m³)', 'volume', 'volume m3'],
  'comprimento': ['comprimento', 'comprimento (m)'],
  'largura': ['largura', 'largura (m)'],
  'profundidadeMedia': [
    'prof. media',
    'profundidade media',
    'profundidade media (m)',
  ],
  'observacoes': ['observacoes', 'observacao', 'obs'],
};

/// Situação de uma linha na prévia.
enum SituacaoLinhaImportacao {
  /// Cliente novo, pronto para importar.
  nova,

  /// Parece um cliente que já existe (mesmo telefone ou nome parecido).
  /// Fica desmarcada; o usuário decide.
  possivelRepetido,

  /// Tem erro de preenchimento ou o mesmo CPF/CNPJ de outro cliente: não
  /// pode ser importada.
  comProblema,
}

/// Uma linha da planilha já interpretada.
class LinhaImportacaoCliente {
  LinhaImportacaoCliente({
    required this.linha,
    required this.dados,
    required this.inativo,
    required this.piscina,
    required this.problemas,
    required this.avisos,
  });

  /// Número da linha na planilha (como o Excel mostra).
  final int linha;
  final DadosCliente dados;

  /// "Inativo" na planilha: é importado e já fica arquivado.
  final bool inativo;

  /// Piscina com medidas completas (é cadastrada junto). `null` quando a
  /// planilha não traz as medidas.
  final DadosPiscina? piscina;

  final List<String> problemas;
  final List<AvisoDuplicidade> avisos;

  SituacaoLinhaImportacao get situacao {
    if (problemas.isNotEmpty || avisos.any((a) => a.impede)) {
      return SituacaoLinhaImportacao.comProblema;
    }
    if (avisos.isNotEmpty) return SituacaoLinhaImportacao.possivelRepetido;
    return SituacaoLinhaImportacao.nova;
  }

  bool get podeImportar => situacao != SituacaoLinhaImportacao.comProblema;

  /// Texto curto para a coluna "Situação" da prévia.
  String get descricaoSituacao => switch (situacao) {
    SituacaoLinhaImportacao.nova => 'Novo',
    SituacaoLinhaImportacao.possivelRepetido =>
      'Possível repetido: ${avisos.map((a) => '${a.motivo} de ${a.existente.nome} (${a.codigo})').join('; ')}',
    SituacaoLinhaImportacao.comProblema => [
      ...problemas,
      for (final a in avisos.where((a) => a.impede))
        '${a.motivo} de ${a.existente.nome} (${a.codigo})',
    ].join(' '),
  };
}

/// Resultado da leitura da planilha (nada foi gravado ainda).
class AnaliseImportacaoClientes {
  AnaliseImportacaoClientes(this.linhas);

  final List<LinhaImportacaoCliente> linhas;

  int contar(SituacaoLinhaImportacao s) =>
      linhas.where((l) => l.situacao == s).length;

  /// Linhas marcadas de início: só os clientes novos.
  Set<int> get marcadasDeInicio => {
    for (final l in linhas)
      if (l.situacao == SituacaoLinhaImportacao.nova) l.linha,
  };
}

/// O que foi gravado.
class ResultadoImportacaoClientes {
  const ResultadoImportacaoClientes({
    required this.clientes,
    required this.arquivados,
    required this.piscinas,
  });

  final int clientes;
  final int arquivados;
  final int piscinas;
}

/// Importação de clientes por planilha. Usa os mesmos serviços do cadastro
/// manual, então código, histórico e temporadas funcionam igual.
class ServicoImportacaoClientes {
  ServicoImportacaoClientes(
    this._db, {
    DateTime Function()? relogio,
    String? dispositivoId,
  }) : _clientes = ServicoClientes(
         _db,
         relogio: relogio,
         dispositivoId: dispositivoId,
       ),
       _piscinas = ServicoPiscinas(
         _db,
         relogio: relogio,
         dispositivoId: dispositivoId,
       );

  final AquaplinDb _db;
  final ServicoClientes _clientes;
  final ServicoPiscinas _piscinas;
  late final _permissoes = ServicoPermissoes(_db);

  /// Permissões necessárias para importar.
  static const permissoes = [
    P.clientesEditar,
    P.clientesArquivar,
    P.piscinasEditar,
  ];

  Future<void> _exigir(String executorId) async {
    for (final p in permissoes) {
      await _permissoes.exigir(executorId, p);
    }
  }

  /// Lê a planilha e monta a prévia. Não grava nada.
  Future<AnaliseImportacaoClientes> analisar(
    String executorId,
    List<int> bytes,
  ) async {
    await _exigir(executorId);
    final abas = lerXlsx(bytes);
    final aba = abas.firstWhere(
      (a) => a.linhas.isNotEmpty,
      orElse: () => throw ErroPlanilha('A planilha está vazia.'),
    );
    final indices = _indicesColunas(aba.linhas.first);
    if (!indices.containsKey('nome')) {
      throw ErroPlanilha(
        'Não encontrei a coluna "Nome" na primeira linha da aba '
        '"${aba.nome}". A primeira linha deve ter os títulos das colunas.',
      );
    }

    final linhas = <LinhaImportacaoCliente>[];
    final nomesNaPlanilha = <String, int>{};
    for (var i = 1; i < aba.linhas.length; i++) {
      final valores = aba.linhas[i];
      String? v(String campo) {
        final c = indices[campo];
        if (c == null || c >= valores.length) return null;
        return textoOuNulo(valores[c]);
      }

      if (valores.every((x) => textoOuNulo(x) == null)) continue;
      final numeroLinha = i + 1;
      final problemas = <String>[];

      final tipo = _tipo(v('tipo'));
      if (tipo == null) {
        problemas.add(
          v('tipo') == null
              ? 'Falta o tipo (Fixo, Temporário ou Avulso).'
              : 'Tipo "${v('tipo')}" não reconhecido (use Fixo, Temporário '
                    'ou Avulso).',
        );
      }

      // Medidas da piscina.
      double? numero(String campo) {
        try {
          return lerDecimal(v(campo));
        } on FormatException {
          problemas.add('O valor "${v(campo)}" não é um número.');
          return null;
        }
      }

      final comprimento = numero('comprimento');
      final largura = numero('largura');
      final profundidade = numero('profundidadeMedia');
      final volume = numero('volume');
      final tipoPiscina = v('tipoPiscina');
      DadosPiscina? piscina;
      if (comprimento != null && largura != null && profundidade != null) {
        piscina = DadosPiscina(
          identificacao: 'Piscina principal',
          medidas: MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: comprimento,
            largura: largura,
            profundidadeMediaInformada: profundidade,
          ),
          material: _material(tipoPiscina),
          revestimento: _revestimento(tipoPiscina),
          observacoes: 'Importada da planilha (app Gestão).',
        );
        problemas.addAll(piscina.problemas());
      }

      // Observações: o que não tem campo próprio vai para cá.
      final obs = <String>[
        ?v('observacoes'),
        if (v('responsavel') case final r?) 'Responsável: $r.',
        if (_sim(v('interessado')))
          'Era "interessado" no app Gestão (ainda não era cliente).',
        if (piscina == null && ((volume ?? 0) > 0 || tipoPiscina != null))
          'Piscina no app Gestão: ${[?tipoPiscina, if ((volume ?? 0) > 0) '${_volume(volume!)} m³'].join(', ')}. Cadastre as medidas na aba Piscinas.',
      ];

      final nome = v('nome') ?? '';
      final dados = DadosCliente(
        nome: nome,
        tipo: tipo ?? TipoCliente.avulso,
        documento: v('documento'),
        telefone1: v('telefone1'),
        telefone2: v('telefone2'),
        whatsapp: v('whatsapp'),
        email: v('email'),
        observacoes: obs.isEmpty ? null : obs.join('\n'),
        cep: v('cep'),
        logradouro: v('logradouro'),
        numero: v('numero'),
        complemento: v('complemento'),
        bairro: v('bairro'),
        cidade: v('cidade'),
        uf: v('uf'),
      );
      problemas.addAll(dados.problemas());
      if (nome.length > 160) problemas.add('O nome tem mais de 160 letras.');

      final chave = normalizarTexto(nome);
      if (chave.isNotEmpty && nomesNaPlanilha.containsKey(chave)) {
        problemas.add(
          'Nome repetido na própria planilha (linha '
          '${nomesNaPlanilha[chave]}).',
        );
      } else if (chave.isNotEmpty) {
        nomesNaPlanilha[chave] = numeroLinha;
      }

      linhas.add(
        LinhaImportacaoCliente(
          linha: numeroLinha,
          dados: dados,
          inativo: _inativo(v('situacao')),
          piscina: piscina,
          problemas: problemas,
          avisos: nome.isEmpty
              ? const []
              : await _clientes.verificarDuplicidade(executorId, dados),
        ),
      );
    }
    if (linhas.isEmpty) {
      throw ErroPlanilha(
        'A planilha não tem nenhum cliente abaixo dos títulos.',
      );
    }
    return AnaliseImportacaoClientes(linhas);
  }

  /// Grava as linhas escolhidas (pelo número da linha). Tudo ou nada.
  Future<ResultadoImportacaoClientes> importar(
    String executorId,
    AnaliseImportacaoClientes analise,
    Set<int> escolhidas,
  ) async {
    await _exigir(executorId);
    final linhas = [
      for (final l in analise.linhas)
        if (escolhidas.contains(l.linha) && l.podeImportar) l,
    ];
    if (linhas.isEmpty) throw ErroRegra('Nenhum cliente marcado.');
    var clientes = 0, arquivados = 0, piscinas = 0;
    await _db.transaction(() async {
      for (final l in linhas) {
        final id = await _clientes.criar(executorId, l.dados);
        clientes++;
        if (l.piscina case final p?) {
          await _piscinas.criar(executorId, id, p);
          piscinas++;
        }
        if (l.inativo) {
          await _clientes.arquivar(
            executorId,
            id,
            motivo: 'Inativo no app Gestão',
          );
          arquivados++;
        }
      }
    });
    return ResultadoImportacaoClientes(
      clientes: clientes,
      arquivados: arquivados,
      piscinas: piscinas,
    );
  }

  static Map<String, int> _indicesColunas(List<String?> titulos) {
    final r = <String, int>{};
    for (var i = 0; i < titulos.length; i++) {
      final t = normalizarTexto(titulos[i] ?? '');
      if (t.isEmpty) continue;
      for (final MapEntry(:key, :value) in _colunas.entries) {
        if (!r.containsKey(key) && value.contains(t)) {
          r[key] = i;
          break;
        }
      }
    }
    return r;
  }

  static String _volume(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : formatarNumero(v).replaceFirst(RegExp(r'0+$'), '');

  static TipoCliente? _tipo(String? texto) {
    final t = normalizarTexto(texto ?? '');
    if (t.startsWith('fix')) return TipoCliente.fixo;
    if (t.startsWith('tempor')) return TipoCliente.temporario;
    if (t.startsWith('avuls')) return TipoCliente.avulso;
    return null;
  }

  static bool _inativo(String? texto) =>
      normalizarTexto(texto ?? '').startsWith('inativ');

  static bool _sim(String? texto) => const {
    'sim',
    's',
    'true',
    't',
    '1',
    'x',
  }.contains(normalizarTexto(texto ?? ''));

  static String? _material(String? tipoPiscina) =>
      switch (normalizarTexto(tipoPiscina ?? '')) {
        'fibra' || 'fibra de vidro' => 'Fibra de vidro',
        'vinil' => 'Vinil',
        'azulejo' => 'Alvenaria',
        _ => null,
      };

  static String? _revestimento(String? tipoPiscina) =>
      switch (normalizarTexto(tipoPiscina ?? '')) {
        'azulejo' => 'Azulejo',
        'vinil' => 'Vinil',
        _ => null,
      };
}
