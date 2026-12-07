import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'calculo_volume.dart';

/// Endereço próprio da piscina (quando não fica no endereço principal do
/// cliente, ex.: casa de praia).
class EnderecoPiscina {
  const EnderecoPiscina({
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.cidade,
    this.uf,
    this.referencia,
  });

  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final String? cidade;
  final String? uf;
  final String? referencia;

  bool get vazio => [
    cep,
    logradouro,
    numero,
    complemento,
    bairro,
    cidade,
    uf,
    referencia,
  ].every((v) => textoOuNulo(v) == null);

  /// Ex.: "Rua A, 10 – Centro, Palhoça/SC".
  String get resumo {
    final rua = [
      textoOuNulo(logradouro),
      textoOuNulo(numero),
    ].nonNulls.join(', ');
    final cidadeUf = [textoOuNulo(cidade), textoOuNulo(uf)].nonNulls.join('/');
    return [
      rua,
      textoOuNulo(bairro),
      cidadeUf,
    ].where((s) => s != null && s.isNotEmpty).join(' – ');
  }
}

/// Dados editáveis de uma piscina.
class DadosPiscina {
  const DadosPiscina({
    required this.identificacao,
    required this.medidas,
    this.tipo,
    this.fabricante,
    this.material,
    this.sistemaTratamento,
    this.revestimento,
    this.tipoAgua,
    this.filtragem,
    this.cloracao,
    this.aquecimento,
    this.hidromassagem = false,
    this.cascata = false,
    this.iluminacao = false,
    this.gerador = false,
    this.outrosAcessorios,
    this.observacoes,
    this.outroEndereco,
  });

  final String identificacao;
  final MedidasPiscina medidas;
  final String? tipo;
  final String? fabricante;
  final String? material;
  final String? sistemaTratamento;
  final String? revestimento;
  final String? tipoAgua;
  final String? filtragem;
  final String? cloracao;
  final String? aquecimento;
  final bool hidromassagem;
  final bool cascata;
  final bool iluminacao;
  final bool gerador;
  final String? outrosAcessorios;
  final String? observacoes;

  /// `null` = a piscina fica no endereço principal do cliente.
  final EnderecoPiscina? outroEndereco;

  List<String> problemas() => [
    if (identificacao.trim().isEmpty)
      'Dê um nome à piscina (ex.: Piscina principal).',
    if (identificacao.trim().length > 80)
      'O nome da piscina deve ter até 80 letras.',
    ...medidas.problemas(),
    if (outroEndereco case final e?) ...[?validarCep(e.cep), ?validarUf(e.uf)],
  ];
}

/// Piscina com o cálculo de volume e o endereço (quando não é o principal).
class FichaPiscina {
  FichaPiscina(this.piscina, this.outroEndereco);

  final PiscinaRow piscina;
  final EnderecoRow? outroEndereco;

  String get id => piscina.id;
  bool get desativada => piscina.arquivadoEm != null;
  FormatoPiscina get formato => FormatoPiscina.porCodigo(piscina.formato);

  MedidasPiscina get medidas => MedidasPiscina(
    formato: formato,
    comprimento: piscina.comprimento,
    largura: piscina.largura,
    diametro: piscina.diametro,
    profundidadeMinima: piscina.profundidadeMinima,
    profundidadeMaxima: piscina.profundidadeMaxima,
    profundidadeMediaInformada: piscina.profundidadeMediaManual
        ? piscina.profundidadeMedia
        : null,
  );

  /// Cálculo refeito a partir das medidas gravadas (igual ao gravado).
  CalculoVolume get calculo => calcularVolume(medidas);

  /// Ex.: "8,00 × 4,00 m · prof. média 1,40 m".
  String get resumoMedidas {
    final f = formatarNumero;
    final p = piscina;
    final dim = switch (formato) {
      FormatoPiscina.retangular ||
      FormatoPiscina.oval => '${f(p.comprimento!)} × ${f(p.largura!)} m',
      FormatoPiscina.quadrada =>
        '${f(p.comprimento!)} × ${f(p.comprimento!)} m',
      FormatoPiscina.circular => 'Ø ${f(p.diametro!)} m',
    };
    return '$dim · prof. média ${f(p.profundidadeMedia)} m';
  }

  DadosPiscina get dados {
    final p = piscina;
    final e = outroEndereco;
    return DadosPiscina(
      identificacao: p.identificacao,
      medidas: medidas,
      tipo: p.tipo,
      fabricante: p.fabricante,
      material: p.material,
      sistemaTratamento: p.sistemaTratamento,
      revestimento: p.revestimento,
      tipoAgua: p.tipoAgua,
      filtragem: p.filtragem,
      cloracao: p.cloracao,
      aquecimento: p.aquecimento,
      hidromassagem: p.hidromassagem,
      cascata: p.cascata,
      iluminacao: p.iluminacao,
      gerador: p.gerador,
      outrosAcessorios: p.outrosAcessorios,
      observacoes: p.observacoes,
      outroEndereco: e == null
          ? null
          : EnderecoPiscina(
              cep: e.cep,
              logradouro: e.logradouro,
              numero: e.numero,
              complemento: e.complemento,
              bairro: e.bairro,
              cidade: e.cidade,
              uf: e.uf,
              referencia: e.referencia,
            ),
    );
  }

  /// Acessórios marcados, para exibição.
  List<String> get acessorios => [
    if (piscina.hidromassagem) 'Hidromassagem',
    if (piscina.cascata) 'Cascata',
    if (piscina.iluminacao) 'Iluminação',
    if (piscina.gerador) 'Gerador',
    ?piscina.outrosAcessorios,
  ];
}

/// Sugestões para os campos de texto (o usuário pode digitar outro valor).
abstract final class SugestoesPiscina {
  static const tipos = [
    'Residencial',
    'Condomínio',
    'Clube / academia',
    'Hotel / pousada',
    'Infantil',
    'Spa / hidromassagem',
  ];
  static const materiais = [
    'Alvenaria',
    'Concreto armado',
    'Fibra de vidro',
    'Vinil',
    'Pré-moldada',
    'Aço / estrutura metálica',
  ];
  static const revestimentos = [
    'Azulejo',
    'Pastilha',
    'Vinil',
    'Gel coat (fibra)',
    'Pedra (hijau / goiás)',
    'Pintura',
  ];
  static const tratamentos = [
    'Cloro manual',
    'Clorador flutuante',
    'Clorador automático',
    'Gerador de cloro (sal)',
    'Ozônio',
    'Ionizador',
    'Ultravioleta (UV)',
  ];
  static const tiposAgua = [
    'Água doce',
    'Água salgada / com sal',
    'Água de poço',
    'Água da rede (tratada)',
  ];
  static const filtragens = [
    'Filtro de areia',
    'Filtro de cartucho',
    'Filtro de vidro',
    'Filtro de zeólita',
    'Sem filtro',
  ];
  static const cloracoes = [
    'Cloro granulado',
    'Pastilha / tablete',
    'Cloro líquido',
    'Gerador de cloro (sal)',
    'Sem cloro',
  ];
  static const aquecimentos = [
    'Sem aquecimento',
    'Solar',
    'Bomba de calor',
    'Aquecedor a gás',
    'Aquecedor elétrico',
  ];
}

/// Cadastro de piscinas. Toda operação confere a permissão de quem executa.
class ServicoPiscinas {
  ServicoPiscinas(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'piscinas';

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  /// Piscinas do cliente (ativas primeiro, depois desativadas), na ordem em
  /// que foram cadastradas.
  Future<List<FichaPiscina>> listar(
    String executorId,
    String clienteId, {
    bool incluirDesativadas = true,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final linhas =
        await (_db.select(_db.piscinas)
              ..where(
                (p) =>
                    p.clienteId.equals(clienteId) &
                    p.excluidoEm.isNull() &
                    (incluirDesativadas
                        ? const Constant(true)
                        : p.arquivadoEm.isNull()),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.criadoEm)]))
            .get();
    final fichas = [for (final l in linhas) await _completar(l)];
    fichas.sort((a, b) => (a.desativada ? 1 : 0) - (b.desativada ? 1 : 0));
    return fichas;
  }

  Future<FichaPiscina> ficha(String executorId, String piscinaId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _ficha(piscinaId);
  }

  /// Soma dos volumes das piscinas ativas do cliente, em m³.
  Future<double> volumeTotal(String executorId, String clienteId) async {
    final lista = await listar(
      executorId,
      clienteId,
      incluirDesativadas: false,
    );
    return lista.fold<double>(0, (s, p) => s + p.piscina.volumeM3);
  }

  /// Histórico de alterações de todas as piscinas do cliente, do mais
  /// recente ao mais antigo. O [ItemHistorico.contexto] traz o nome da
  /// piscina.
  Future<List<ItemHistorico>> historicoDoCliente(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final piscinas = await (_db.select(
      _db.piscinas,
    )..where((p) => p.clienteId.equals(clienteId))).get();
    if (piscinas.isEmpty) return const [];
    final nomesPiscina = {for (final p in piscinas) p.id: p.identificacao};
    final registros =
        await (_db.select(_db.auditoria)
              ..where(
                (a) =>
                    a.tabela.equals(_tabela) &
                    a.registroId.isIn(nomesPiscina.keys),
              )
              ..orderBy([(a) => OrderingTerm.desc(a.seq)]))
            .get();
    final ids = {for (final r in registros) ?r.usuarioId};
    final nomes = {
      for (final u in await (_db.select(
        _db.usuarios,
      )..where((u) => u.id.isIn(ids))).get())
        u.id: u.nome,
    };
    return [
      for (final r in registros)
        ItemHistorico(
          r,
          nomes[r.usuarioId],
          contexto: 'Piscina "${nomesPiscina[r.registroId]}"',
        ),
    ];
  }

  // -------------------------------------------------------------------------
  // Gravação
  // -------------------------------------------------------------------------

  /// Cadastra uma piscina para o cliente e devolve o ID.
  Future<String> criar(
    String executorId,
    String clienteId,
    DadosPiscina dados,
  ) async {
    await _permissoes.exigir(executorId, P.piscinasEditar);
    final calculo = _validar(dados);
    final id = novoId();
    await _db.transaction(() async {
      await _clienteEditavel(clienteId);
      await _nomeLivre(clienteId, dados.identificacao, null);
      final agora = _agora();
      final enderecoId = await _gravarEndereco(
        executorId,
        clienteId,
        null,
        dados.outroEndereco,
      );
      await _db
          .into(_db.piscinas)
          .insert(
            _companion(dados, calculo, enderecoId).copyWith(
              id: Value(id),
              clienteId: Value(clienteId),
              criadoEm: Value(agora),
              criadoPor: Value(executorId),
              atualizadoEm: Value(agora),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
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

  /// Altera a piscina. Cada campo modificado (inclusive o volume) vai para
  /// o histórico.
  Future<void> alterar(
    String executorId,
    String piscinaId,
    DadosPiscina dados,
  ) async {
    await _permissoes.exigir(executorId, P.piscinasEditar);
    final calculo = _validar(dados);
    await _db.transaction(() async {
      final atual = await _ficha(piscinaId);
      final p = atual.piscina;
      if (atual.desativada) {
        throw ErroRegra('Reative a piscina antes de alterar.');
      }
      await _clienteEditavel(p.clienteId);
      await _nomeLivre(p.clienteId, dados.identificacao, piscinaId);
      final enderecoId = await _gravarEndereco(
        executorId,
        p.clienteId,
        atual.outroEndereco,
        dados.outroEndereco,
      );
      await (_db.update(
        _db.piscinas,
      )..where((t) => t.id.equals(piscinaId))).write(
        _companion(dados, calculo, enderecoId).copyWith(
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(p.versao + 1),
        ),
      );
      final novo = await _ficha(piscinaId);
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: piscinaId,
        antes: _mapaAuditoria(atual),
        depois: _mapaAuditoria(novo),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Desativa a piscina (ex.: foi aterrada ou o cliente vendeu o imóvel).
  /// Nada é apagado e ela pode ser reativada.
  Future<void> desativar(
    String executorId,
    String piscinaId, {
    String? motivo,
  }) async {
    await _permissoes.exigir(executorId, P.piscinasEditar);
    await _db.transaction(() async {
      final atual = await _ficha(piscinaId);
      if (atual.desativada) throw ErroRegra('Esta piscina já está desativada.');
      await _clienteEditavel(atual.piscina.clienteId);
      await (_db.update(
        _db.piscinas,
      )..where((t) => t.id.equals(piscinaId))).write(
        PiscinasCompanion(
          arquivadoEm: Value(_agora()),
          motivoArquivamento: Value(textoOuNulo(motivo)),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(atual.piscina.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: piscinaId,
        operacao: OperacaoAuditoria.arquivamento,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Future<void> reativar(String executorId, String piscinaId) async {
    await _permissoes.exigir(executorId, P.piscinasEditar);
    await _db.transaction(() async {
      final atual = await _ficha(piscinaId);
      if (!atual.desativada) throw ErroRegra('Esta piscina já está ativa.');
      await _clienteEditavel(atual.piscina.clienteId);
      await _nomeLivre(
        atual.piscina.clienteId,
        atual.piscina.identificacao,
        piscinaId,
      );
      await (_db.update(
        _db.piscinas,
      )..where((t) => t.id.equals(piscinaId))).write(
        PiscinasCompanion(
          arquivadoEm: const Value(null),
          motivoArquivamento: const Value(null),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(atual.piscina.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: piscinaId,
        operacao: OperacaoAuditoria.restauracao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Exclui uma piscina cadastrada por engano. O registro fica no banco
  /// marcado como excluído (auditoria e sincronização).
  Future<void> excluir(String executorId, String piscinaId) async {
    await _permissoes.exigir(executorId, P.piscinasEditar);
    await _db.transaction(() async {
      final atual = await _ficha(piscinaId);
      await _clienteEditavel(atual.piscina.clienteId);
      final equipamentos = await _db.equipamentos
          .count(
            where: (e) => e.piscinaId.equals(piscinaId) & e.excluidoEm.isNull(),
          )
          .getSingle();
      if (equipamentos > 0) {
        throw ErroRegra(
          'Há equipamentos ligados a esta piscina. Desative a piscina em vez '
          'de excluir (ou exclua antes os equipamentos cadastrados por '
          'engano).',
        );
      }
      // Serviços e aplicações (próximas entregas) acrescentarão aqui a
      // verificação de vínculos que impedem a exclusão.
      final agora = _agora();
      await (_db.update(
        _db.piscinas,
      )..where((t) => t.id.equals(piscinaId))).write(
        PiscinasCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(atual.piscina.versao + 1),
        ),
      );
      if (atual.outroEndereco case final e?) {
        await (_db.update(_db.enderecos)..where((t) => t.id.equals(e.id)))
            .write(EnderecosCompanion(excluidoEm: Value(agora)));
      }
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: piscinaId,
        operacao: OperacaoAuditoria.exclusao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Apoio
  // -------------------------------------------------------------------------

  CalculoVolume _validar(DadosPiscina dados) {
    final problemas = dados.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.join('\n'));
    return calcularVolume(dados.medidas);
  }

  PiscinasCompanion _companion(
    DadosPiscina d,
    CalculoVolume calculo,
    String? enderecoId,
  ) {
    final m = d.medidas;
    final usaComprimento = m.formato.usaComprimento;
    return PiscinasCompanion(
      enderecoId: Value(enderecoId),
      identificacao: Value(d.identificacao.trim()),
      tipo: Value(textoOuNulo(d.tipo)),
      fabricante: Value(textoOuNulo(d.fabricante)),
      material: Value(textoOuNulo(d.material)),
      formato: Value(m.formato.codigo),
      // Só as medidas do formato escolhido são guardadas.
      comprimento: Value(usaComprimento ? m.comprimento : null),
      largura: Value(m.formato.usaLargura ? m.largura : null),
      diametro: Value(m.formato.usaDiametro ? m.diametro : null),
      profundidadeMinima: Value(m.profundidadeMinima),
      profundidadeMaxima: Value(m.profundidadeMaxima),
      profundidadeMedia: Value(calculo.profundidadeMedia),
      profundidadeMediaManual: Value(m.mediaManual),
      volumeM3: Value(calculo.volumeM3),
      memoriaCalculo: Value(calculo.memoria),
      sistemaTratamento: Value(textoOuNulo(d.sistemaTratamento)),
      revestimento: Value(textoOuNulo(d.revestimento)),
      tipoAgua: Value(textoOuNulo(d.tipoAgua)),
      filtragem: Value(textoOuNulo(d.filtragem)),
      cloracao: Value(textoOuNulo(d.cloracao)),
      aquecimento: Value(textoOuNulo(d.aquecimento)),
      hidromassagem: Value(d.hidromassagem),
      cascata: Value(d.cascata),
      iluminacao: Value(d.iluminacao),
      gerador: Value(d.gerador),
      outrosAcessorios: Value(textoOuNulo(d.outrosAcessorios)),
      observacoes: Value(textoOuNulo(d.observacoes)),
    );
  }

  /// Grava (ou remove) o endereço próprio da piscina. Devolve o ID do
  /// endereço, ou `null` se ela fica no endereço principal.
  Future<String?> _gravarEndereco(
    String executorId,
    String clienteId,
    EnderecoRow? atual,
    EnderecoPiscina? novo,
  ) async {
    final agora = _agora();
    if (novo == null || novo.vazio) {
      if (atual != null) {
        await (_db.update(
          _db.enderecos,
        )..where((t) => t.id.equals(atual.id))).write(
          EnderecosCompanion(
            excluidoEm: Value(agora),
            atualizadoEm: Value(agora),
            atualizadoPor: Value(executorId),
            versao: Value(atual.versao + 1),
          ),
        );
      }
      return null;
    }
    final dados = EnderecosCompanion(
      cep: Value(_cep(novo.cep)),
      logradouro: Value(textoOuNulo(novo.logradouro)),
      numero: Value(textoOuNulo(novo.numero)),
      complemento: Value(textoOuNulo(novo.complemento)),
      bairro: Value(textoOuNulo(novo.bairro)),
      cidade: Value(textoOuNulo(novo.cidade)),
      uf: Value(textoOuNulo(novo.uf)?.toUpperCase()),
      referencia: Value(textoOuNulo(novo.referencia)),
      atualizadoEm: Value(agora),
      atualizadoPor: Value(executorId),
    );
    if (atual != null) {
      await (_db.update(_db.enderecos)..where((t) => t.id.equals(atual.id)))
          .write(dados.copyWith(versao: Value(atual.versao + 1)));
      return atual.id;
    }
    final id = novoId();
    await _db
        .into(_db.enderecos)
        .insert(
          dados.copyWith(
            id: Value(id),
            clienteId: Value(clienteId),
            principal: const Value(false),
            criadoEm: Value(agora),
            criadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
          ),
        );
    return id;
  }

  Future<void> _clienteEditavel(String clienteId) async {
    final c = await (_db.select(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    if (c.arquivadoEm != null) {
      throw ErroRegra(
        'O cliente está arquivado. Reative o cliente para alterar as '
        'piscinas.',
      );
    }
  }

  Future<void> _nomeLivre(
    String clienteId,
    String identificacao,
    String? ignorarId,
  ) async {
    final nome = normalizarTexto(identificacao);
    final outras =
        await (_db.select(_db.piscinas)..where(
              (p) =>
                  p.clienteId.equals(clienteId) &
                  p.excluidoEm.isNull() &
                  p.arquivadoEm.isNull(),
            ))
            .get();
    for (final p in outras) {
      if (p.id != ignorarId && normalizarTexto(p.identificacao) == nome) {
        throw ErroRegra(
          'Este cliente já tem uma piscina chamada "${p.identificacao}". '
          'Use outro nome (ex.: Piscina infantil, Casa de praia).',
        );
      }
    }
  }

  Future<FichaPiscina> _ficha(String piscinaId) async {
    final p = await (_db.select(
      _db.piscinas,
    )..where((t) => t.id.equals(piscinaId))).getSingleOrNull();
    if (p == null || p.excluidoEm != null) {
      throw ErroRegra('Piscina não encontrada.');
    }
    return _completar(p);
  }

  Future<FichaPiscina> _completar(PiscinaRow p) async {
    final enderecoId = p.enderecoId;
    EnderecoRow? endereco;
    if (enderecoId != null) {
      endereco =
          await (_db.select(_db.enderecos)
                ..where((e) => e.id.equals(enderecoId) & e.excluidoEm.isNull()))
              .getSingleOrNull();
    }
    return FichaPiscina(p, endereco);
  }

  static String? _cep(String? v) {
    final d = somenteDigitos(v);
    return d.isEmpty ? null : d;
  }

  static Map<String, Object?> _mapaAuditoria(FichaPiscina f) {
    final p = f.piscina;
    final e = f.outroEndereco;
    String? n(double? v) => v == null ? null : formatarNumero(v);
    return {
      'identificacao': p.identificacao,
      'tipo': p.tipo,
      'fabricante': p.fabricante,
      'material': p.material,
      'formato': FormatoPiscina.porCodigo(p.formato).nome,
      'comprimento': n(p.comprimento),
      'largura': n(p.largura),
      'diametro': n(p.diametro),
      'profundidade_minima': n(p.profundidadeMinima),
      'profundidade_maxima': n(p.profundidadeMaxima),
      'profundidade_media': n(p.profundidadeMedia),
      'profundidade_media_manual': p.profundidadeMediaManual ? 'Sim' : 'Não',
      'volume_m3': n(p.volumeM3),
      'sistema_tratamento': p.sistemaTratamento,
      'revestimento': p.revestimento,
      'tipo_agua': p.tipoAgua,
      'filtragem': p.filtragem,
      'cloracao': p.cloracao,
      'aquecimento': p.aquecimento,
      'hidromassagem': p.hidromassagem ? 'Sim' : 'Não',
      'cascata': p.cascata ? 'Sim' : 'Não',
      'iluminacao': p.iluminacao ? 'Sim' : 'Não',
      'gerador': p.gerador ? 'Sim' : 'Não',
      'outros_acessorios': p.outrosAcessorios,
      'observacoes': p.observacoes,
      'local': e == null
          ? 'Endereço principal'
          : EnderecoPiscina(
              logradouro: e.logradouro,
              numero: e.numero,
              bairro: e.bairro,
              cidade: e.cidade,
              uf: e.uf,
            ).resumo,
    };
  }
}
