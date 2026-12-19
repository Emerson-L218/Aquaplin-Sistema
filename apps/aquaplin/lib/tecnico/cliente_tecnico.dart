import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../agua/agua.dart';
import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../estoque/dialogos_estoque.dart';
import '../servicos/anexos.dart' show ListaAnexos, pedirTexto;
import '../servicos/servicos_cliente.dart';
import '../tema.dart';
import 'equipamentos_tecnico.dart';
import '../ui/contato.dart';
import '../ui/dialogo_quantidade.dart';
import '../ui/formatos.dart';

class _DadosCliente {
  _DadosCliente(
    this.ficha,
    this.piscinas,
    this.estoque,
    this.servicos,
    this.ultimaMedicao,
    this.faixas,
    this.equipamentos,
    this.ultimaManutencao,
    this.avisos,
    this.avulsasHoje,
  );
  final FichaCliente ficha;
  final List<FichaPiscina> piscinas;
  final List<LinhaEstoque>? estoque;
  final List<ServicoDetalhe> servicos;
  final MedicaoDetalhe? ultimaMedicao;
  final Map<ParametroAgua, FaixaAgua> faixas;

  /// Equipamentos em uso (T2).
  final List<FichaEquipamento> equipamentos;

  /// Data da última manutenção de cada equipamento.
  final Map<String, DateTime> ultimaManutencao;

  /// Produtos com aviso de reposição em aberto (ideia E).
  final Set<String> avisos;

  /// "Aplicar produto" feito hoje por este técnico, sem serviço (T4: dá
  /// para corrigir a quantidade).
  final List<MovimentacaoEstoqueRow> avulsasHoje;
}

/// Cliente no celular: resumo, piscinas, estoque e serviços.
class TelaClienteTecnico extends ConsumerStatefulWidget {
  const TelaClienteTecnico({super.key, required this.clienteId});

  final String clienteId;

  @override
  ConsumerState<TelaClienteTecnico> createState() => _TelaClienteTecnicoState();
}

class _TelaClienteTecnicoState extends ConsumerState<TelaClienteTecnico> {
  Future<_DadosCliente>? _dados;

  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    final u = _sessao.usuarioId;
    final id = widget.clienteId;
    setState(() {
      _dados = () async {
        return _DadosCliente(
          await ref.read(servicoClientesProvider).ficha(u, id),
          await ref
              .read(servicoPiscinasProvider)
              .listar(u, id, incluirDesativadas: false),
          _sessao.pode(P.estoqueVer)
              ? await ref.read(servicoEstoqueProvider).estoqueDoCliente(u, id)
              : null,
          await ref.read(servicoAtendimentosProvider).listar(u, id),
          await ref.read(servicoAguaProvider).ultima(u, id),
          await ref.read(servicoAguaProvider).faixas(),
          [
            for (final e
                in await ref.read(servicoEquipamentosProvider).listar(u, id))
              if (e.emUso) e,
          ],
          {
            for (final m
                in (await ref
                        .read(servicoAtendimentosProvider)
                        .manutencoesDoCliente(u, id))
                    .reversed)
              m.manutencao.equipamentoId: m.manutencao.data,
          },
          _sessao.pode(P.estoqueVer)
              ? {
                  for (final a
                      in await ref
                          .read(servicoAvisosReposicaoProvider)
                          .abertos(u, clienteId: id))
                    a.aviso.produtoId,
                }
              : const <String>{},
          _sessao.pode(P.estoqueVer)
              ? [
                  for (final m
                      in await ref
                          .read(servicoEstoqueProvider)
                          .movimentacoes(u, id))
                    if (_avulsaDeHoje(m.movimentacao, u)) m.movimentacao,
                ]
              : const <MovimentacaoEstoqueRow>[],
        );
      }();
    });
  }

  static bool _avulsaDeHoje(MovimentacaoEstoqueRow m, String usuario) {
    final hoje = DateTime.now();
    return m.tipo == 'SAIDA' &&
        m.motivo == MotivoMovimentacao.aplicacao.codigo &&
        m.origemTipo == null &&
        m.situacao != 'ESTORNADA' &&
        m.criadoPor == usuario &&
        m.data.year == hoje.year &&
        m.data.month == hoje.month &&
        m.data.day == hoje.day;
  }

  /// Corrige a quantidade de um "Aplicar produto" de hoje.
  Future<void> _corrigirAvulsa(
    MovimentacaoEstoqueRow m,
    LinhaEstoque? l,
  ) async {
    final q = await pedirQuantidade(
      context,
      titulo: 'Corrigir ${l?.produto.produto.nome ?? 'produto'}',
      mensagem: 'O estoque do cliente é acertado sozinho.',
      inicial: m.quantidade,
      unidade: l?.unidade,
      chave: 'corrigirAvulsa',
    );
    if (q == null || q == m.quantidade) return;
    try {
      await ref
          .read(servicoEstoqueProvider)
          .corrigirSaida(_sessao.usuarioId, m.id, q);
      _alterou();
    } on ErroRegra catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  void _alterou() {
    ref.read(versaoCelularProvider.notifier).alterou();
    ref.read(versaoEstoqueProvider.notifier).alterou();
    _carregar();
  }

  Future<void> _registrarServico(NaturezaServico natureza) async {
    final r = await showDialog<ResultadoServico>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoServico(
        clienteId: widget.clienteId,
        natureza: natureza,
        aoMedirAgua: (id) => _medirAgua(servicoId: id),
      ),
    );
    if (r == null) return;
    _alterou();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          r.pendencias > 0
              ? 'Serviço guardado. Algum produto passou do saldo: o '
                    'escritório vai conferir.'
              : 'Serviço guardado no celular. Sincronize no escritório.',
        ),
      ),
    );
  }

  Future<void> _corrigirAgua(MedicaoDetalhe m) async {
    if (await medirAgua(context, clienteId: widget.clienteId, existente: m)) {
      _alterou();
    }
  }

  Future<void> _medirAgua({String? servicoId}) async {
    if (await medirAgua(
      context,
      clienteId: widget.clienteId,
      servicoId: servicoId,
    )) {
      _alterou();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Medição guardada no celular. Sincronize no escritório.',
          ),
        ),
      );
    }
  }

  /// Equipamento do serviço de hoje deste cliente (ideia F).
  String? _equipamentoDeHoje(_DadosCliente d) {
    final hoje = DateTime.now();
    for (final s in d.servicos) {
      final x = s.servico.data;
      if (x.year == hoje.year &&
          x.month == hoje.month &&
          x.day == hoje.day &&
          s.equipamentos.isNotEmpty) {
        final id = s.equipamentos.first.id;
        if (d.equipamentos.any((e) => e.id == id)) return id;
      }
    }
    return null;
  }

  Future<void> _registrarManutencao(_DadosCliente d) async {
    if (await registrarManutencaoCelular(
      context,
      clienteId: widget.clienteId,
      equipamentos: d.equipamentos,
      equipamentoInicial: _equipamentoDeHoje(d),
    )) {
      _alterou();
    }
  }

  Future<void> _abrirEquipamento(FichaEquipamento e, bool podeRegistrar) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaEquipamentoTecnico(
          clienteId: widget.clienteId,
          equipamento: e,
          podeRegistrar: podeRegistrar,
        ),
      ),
    );
    _alterou();
  }

  /// Avisa o escritório que o produto está acabando (ideia E).
  Future<void> _avisarEscritorio(LinhaEstoque l) async {
    final recado = await pedirTexto(
      context,
      titulo: 'Avisar o escritório',
      mensagem:
          '${l.produto.descricao} está acabando na casa do cliente '
          '(${formatarQuantidade(l.atual, l.unidade)}). O escritório '
          'recebe o aviso na próxima sincronização.',
      rotulo: 'Recado (opcional)',
      dica: 'Ex.: dá só para a próxima visita',
      chaveCampo: 'aviso.observacoes',
      chaveOk: 'aviso.enviar',
      acao: 'Avisar',
    );
    if (recado == null || !mounted) return;
    await ref
        .read(servicoAvisosReposicaoProvider)
        .avisar(
          _sessao.usuarioId,
          widget.clienteId,
          l.produto.id,
          observacoes: recado,
        );
    _alterou();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aviso guardado. Vai ao escritório ao sincronizar.'),
      ),
    );
  }

  Future<void> _aplicarProduto([ProdutoComCategoria? produto]) async {
    final r = await showDialog<Object>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoLancamento(
        clienteId: widget.clienteId,
        tipo: TipoLancamentoEstoque.saida,
        produto: produto,
      ),
    );
    if (r != null) _alterou();
  }

  Future<void> _abrirServico(ServicoDetalhe s) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => DialogoServicoDetalhe(
        servicoId: s.id,
        clienteId: widget.clienteId,
        clienteArquivado: false,
      ),
    );
    _alterou();
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        foregroundColor: Colors.white,
        title: const Text('Cliente'),
      ),
      body: FutureBuilder<_DadosCliente>(
        future: _dados,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final d = snap.data;
          if (d == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final c = d.ficha.cliente;
          final e = d.ficha.endereco;
          final arquivado = c.arquivadoEm != null;
          final podeRegistrar = sessao.pode(P.servicosRegistrar) && !arquivado;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _Bloco(
                titulo: c.nome,
                icone: Icons.person_outline,
                children: [
                  _Linha(
                    'Código',
                    '${formatarCodigoCliente(c.codigo)} · '
                        '${TipoCliente.porCodigo(c.tipo).nome}',
                  ),
                  _Linha(
                    'Dias de atendimento',
                    DiaSemana.descrever(d.ficha.diasAtendimento),
                  ),
                  if (c.telefone1 ?? c.whatsapp case final t?)
                    _Linha('Telefone', t),
                  if (e != null && _endereco(e).isNotEmpty)
                    _Linha('Endereço', _endereco(e)),
                  if (e?.referencia case final r?) _Linha('Referência', r),
                  if (c.observacoes case final o?) _Linha('Observações', o),
                  BotoesContato(
                    telefone: c.telefone1 ?? c.telefone2,
                    whatsapp: c.whatsapp,
                    endereco: e == null ? null : _enderecoMapa(e),
                  ),
                  if (arquivado)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Cliente arquivado.',
                        style: TextStyle(color: CoresAquaplin.erro),
                      ),
                    ),
                ],
              ),
              if (podeRegistrar) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('cel.registrarServico'),
                        onPressed: () =>
                            _registrarServico(NaturezaServico.rotina),
                        icon: const Icon(Icons.add_task),
                        label: const Text('Registrar serviço'),
                      ),
                    ),
                    if (d.estoque != null && sessao.pode(P.estoqueAplicar)) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('cel.aplicarProduto'),
                          onPressed: _aplicarProduto,
                          icon: const Icon(Icons.science_outlined),
                          label: const Text('Aplicar produto'),
                        ),
                      ),
                    ],
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('cel.servicoExtra'),
                    onPressed: () => _registrarServico(NaturezaServico.extra),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Registrar serviço extra'),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              _Bloco(
                titulo: 'Água',
                icone: Icons.water_drop_outlined,
                children: [
                  if (d.ultimaMedicao case final m?) ...[
                    Text(
                      'Última medição · ${formatarData(m.medicao.data)}'
                      '${m.tecnicoNome == null ? '' : ' · ${m.tecnicoNome}'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ResumoMedicao(dados: m.dados, faixas: d.faixas),
                    if (podeRegistrar &&
                        m.medicao.criadoPor == sessao.usuarioId)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          key: const ValueKey('cel.corrigirAgua'),
                          onPressed: () => _corrigirAgua(m),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Corrigir'),
                        ),
                      ),
                  ] else
                    const Text('Nenhuma medição ainda.'),
                  if (podeRegistrar) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('cel.medirAgua'),
                      onPressed: _medirAgua,
                      icon: const Icon(Icons.water_drop_outlined),
                      label: const Text('Medir água'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              _Bloco(
                titulo: 'Equipamentos',
                icone: Icons.settings_outlined,
                children: [
                  if (d.equipamentos.isEmpty)
                    const Text('Nenhum equipamento cadastrado.'),
                  for (final e in d.equipamentos)
                    ListTile(
                      key: ValueKey('cel.equip.${e.equipamento.identificacao}'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(e.equipamento.identificacao),
                      subtitle: Text(
                        [
                          e.categoria.nome,
                          ?e.piscinaNome,
                          switch (d.ultimaManutencao[e.id]) {
                            final m? => 'última manutenção ${formatarData(m)}',
                            null => 'sem manutenção registrada',
                          },
                        ].join(' · '),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _abrirEquipamento(e, podeRegistrar),
                    ),
                  if (podeRegistrar && d.equipamentos.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      key: const ValueKey('cel.registrarManutencao'),
                      onPressed: () => _registrarManutencao(d),
                      icon: const Icon(Icons.build_outlined),
                      label: const Text('Registrar manutenção'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              _Bloco(
                titulo: 'Piscinas',
                icone: Icons.pool_outlined,
                children: [
                  if (d.piscinas.isEmpty) const Text('Nenhuma piscina.'),
                  for (final p in d.piscinas)
                    _Linha(
                      p.piscina.identificacao,
                      '${formatarNumero(p.piscina.volumeM3)} m³ · '
                      '${p.resumoMedidas}',
                    ),
                ],
              ),
              if (d.estoque case final estoque?) ...[
                const SizedBox(height: 10),
                _Bloco(
                  titulo: 'Produtos na casa do cliente',
                  icone: Icons.inventory_2_outlined,
                  children: [
                    if (estoque.isEmpty) const Text('Nenhum produto.'),
                    if (estoque
                            .where(
                              (l) => situacoesAcabando.contains(l.situacao),
                            )
                            .length
                        case final n when n > 0)
                      Container(
                        key: const ValueKey('cel.acabando'),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: CoresAquaplin.alerta.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          n == 1
                              ? '1 produto acabando. Toque no sino para '
                                    'avisar o escritório.'
                              : '$n produtos acabando. Toque no sino para '
                                    'avisar o escritório.',
                          style: const TextStyle(
                            color: CoresAquaplin.alerta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    for (final l in estoque)
                      InkWell(
                        onTap: podeRegistrar && sessao.pode(P.estoqueAplicar)
                            ? () => _aplicarProduto(l.produto)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.produto.descricao),
                                    if (situacoesAcabando.contains(l.situacao))
                                      Text(
                                        d.avisos.contains(l.produto.id)
                                            ? '${l.situacao.nome} · '
                                                  'escritório avisado'
                                            : l.situacao.nome,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              l.situacao ==
                                                  SituacaoEstoque.semEstoque
                                              ? CoresAquaplin.erro
                                              : CoresAquaplin.alerta,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (situacoesAcabando.contains(l.situacao) &&
                                  podeRegistrar &&
                                  sessao.pode(P.estoqueAplicar))
                                d.avisos.contains(l.produto.id)
                                    ? const Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Icon(
                                          Icons.mark_chat_read_outlined,
                                          color: CoresAquaplin.sucesso,
                                        ),
                                      )
                                    : IconButton(
                                        key: ValueKey(
                                          'cel.avisar.${l.produto.produto.nome}',
                                        ),
                                        tooltip: 'Avisar o escritório',
                                        onPressed: () => _avisarEscritorio(l),
                                        icon: const Icon(
                                          Icons.notification_add_outlined,
                                          color: CoresAquaplin.alerta,
                                        ),
                                      ),
                              Text(
                                formatarQuantidade(l.atual, l.unidade),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: l.atual <= 0
                                      ? CoresAquaplin.erro
                                      : CoresAquaplin.marinho,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (d.avulsasHoje.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Aplicado hoje (sem serviço)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: CoresAquaplin.marinho,
                        ),
                      ),
                      for (final m in d.avulsasHoje)
                        Builder(
                          builder: (context) {
                            final l = estoque
                                .where((x) => x.produto.id == m.produtoId)
                                .firstOrNull;
                            final nome = l?.produto.produto.nome ?? 'Produto';
                            return Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$nome: '
                                    '${formatarQuantidade(m.quantidade, l?.unidade)}',
                                  ),
                                ),
                                TextButton(
                                  key: ValueKey('cel.corrigirAvulsa.$nome'),
                                  onPressed: () => _corrigirAvulsa(m, l),
                                  child: const Text('Corrigir'),
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 10),
              _Bloco(
                titulo: 'Serviços',
                icone: Icons.history,
                children: [
                  if (d.servicos.isEmpty) const Text('Nenhum serviço ainda.'),
                  for (final s in d.servicos.take(30))
                    ListTile(
                      key: ValueKey('cel.servico.${s.tipo.nome}'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text('${s.tipo.nome} · ${s.natureza.nome}'),
                      subtitle: Text(
                        [
                          formatarData(s.servico.data),
                          ?s.tecnicoNome,
                          if (s.aplicacoes.isNotEmpty)
                            '${s.aplicacoes.length} produto(s)',
                        ].join(' · '),
                      ),
                      trailing: EtiquetaSituacaoServico(s.situacao),
                      onTap: () => _abrirServico(s),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Todas as fotos do cliente, também as tiradas no escritório:
              // as que não estão no celular baixam ao tocar ("Ver foto").
              _Bloco(
                key: const ValueKey('cel.fotos'),
                titulo: 'Fotos',
                icone: Icons.photo_library_outlined,
                children: [
                  ListaAnexos(
                    clienteId: widget.clienteId,
                    podeAnexar: podeRegistrar,
                    mostrarOrigem: true,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bloco extends StatelessWidget {
  const _Bloco({
    super.key,
    required this.titulo,
    required this.icone,
    required this.children,
  });

  final String titulo;
  final IconData icone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icone, color: CoresAquaplin.medio, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          Text(valor),
        ],
      ),
    );
  }
}

String _endereco(EnderecoRow e) => [
  [e.logradouro, e.numero].whereType<String>().join(', '),
  e.complemento,
  e.bairro,
  [e.cidade, e.uf].whereType<String>().join('/'),
].whereType<String>().where((t) => t.trim().isNotEmpty).join(' · ');

/// Endereço no formato que os mapas entendem melhor.
String _enderecoMapa(EnderecoRow e) => [
  [e.logradouro, e.numero].whereType<String>().join(', '),
  e.bairro,
  e.cidade,
  e.uf,
  e.cep,
].whereType<String>().where((t) => t.trim().isNotEmpty).join(', ');
