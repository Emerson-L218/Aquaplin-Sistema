import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'lembrar_pagamento.dart';

/// Financeiro › Gerar mensalidades do mês: prévia dos clientes com
/// mensalidade e geração das contas a receber (sem nunca duplicar).
class TelaMensalidadesMes extends ConsumerStatefulWidget {
  const TelaMensalidadesMes({super.key});

  @override
  ConsumerState<TelaMensalidadesMes> createState() =>
      _TelaMensalidadesMesState();
}

class _TelaMensalidadesMesState extends ConsumerState<TelaMensalidadesMes> {
  DateTime _mes = inicioDoMes(DateTime.now());
  List<PreviaMensalidade>? _previa;
  final Set<String> _marcados = {};
  Object? _erro;
  bool _gerando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _previa = null);
    try {
      final p = await ref
          .read(servicoFinanceiroProvider)
          .previaMensalidades(ref.read(sessaoProvider)!.usuarioId, _mes);
      if (mounted) {
        setState(() {
          _previa = p;
          _erro = null;
          _marcados
            ..clear()
            ..addAll([
              for (final i in p)
                if (!i.jaGerada) i.cliente.id,
            ]);
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _gerar() async {
    setState(() => _gerando = true);
    try {
      final n = await ref
          .read(servicoFinanceiroProvider)
          .gerarMensalidades(
            ref.read(sessaoProvider)!.usuarioId,
            _mes,
            _marcados,
          );
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      if (mounted) {
        mostrarAviso(
          context,
          n == 1
              ? '1 mensalidade gerada em contas a receber.'
              : '$n mensalidades geradas em contas a receber.',
        );
      }
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previa = _previa;
    final pendentes = previa?.where((p) => !p.jaGerada).toList() ?? const [];
    final totalMarcado = [
      for (final p in pendentes)
        if (_marcados.contains(p.cliente.id)) p.valor,
    ].fold(0, (a, b) => a + b);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Gerar mensalidades do mês',
        icone: Icons.event_repeat,
        preencher: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SeletorMes(
                  mes: _mes,
                  aoMudar: (m) {
                    _mes = m;
                    _carregar();
                  },
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Clientes fixos e temporários ativos com mensalidade '
                    'informada. Confira, desmarque quem não deve pagar neste '
                    'mês e clique em Gerar. O vencimento é o dia escolhido na '
                    'ficha do cliente (padrão: dia 10). Quem já foi gerado '
                    'não é gerado de novo.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _erro != null
                  ? Text('Não foi possível carregar: $_erro')
                  : previa == null
                  ? const Center(child: CircularProgressIndicator())
                  : previa.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum cliente com mensalidade informada. Informe a '
                        'mensalidade na ficha do cliente (aba Dados).',
                      ),
                    )
                  : Material(
                      type: MaterialType.transparency,
                      child: ListView(
                        children: [
                          for (final p in previa)
                            CheckboxListTile(
                              key: ValueKey('mensalidade.${p.cliente.codigo}'),
                              dense: true,
                              value:
                                  p.jaGerada ||
                                  _marcados.contains(p.cliente.id),
                              onChanged: p.jaGerada
                                  ? null
                                  : (v) => setState(() {
                                      if (v == true) {
                                        _marcados.add(p.cliente.id);
                                      } else {
                                        _marcados.remove(p.cliente.id);
                                      }
                                    }),
                              title: Text(
                                '${p.cliente.nome} '
                                '(${formatarCodigoCliente(p.cliente.codigo)})',
                              ),
                              subtitle: Text(
                                'Vence ${formatarData(p.vencimento)}'
                                '${p.jaGerada ? ' · já gerada' : ''}',
                              ),
                              secondary: Text(
                                formatarDinheiro(p.valor),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: p.jaGerada
                                      ? CoresAquaplin.textoSecundario
                                      : CoresAquaplin.sucesso,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_marcados.length} de ${pendentes.length} a gerar · '
                    'total ${formatarDinheiro(totalMarcado)}',
                    key: const ValueKey('mensalidades.total'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('mensalidades.lembrar'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => DialogoLembrarPagamentos(mes: _mes),
                  ),
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text('Lembrar pagamentos'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const ValueKey('mensalidades.gerar'),
                  onPressed: _gerando || _marcados.isEmpty ? null : _gerar,
                  icon: const Icon(Icons.playlist_add_check, size: 18),
                  label: const Text('Gerar contas a receber'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
