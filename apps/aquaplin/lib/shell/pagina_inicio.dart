import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';
import '../tema.dart';
import '../ui/painel.dart';
import 'janela_principal.dart' show iconeModulo;
import 'plano_entregas.dart';

/// Página inicial da central. Mostra apenas informações reais: estado do
/// banco de dados, módulos registrados e o andamento do plano de entregas.
class PaginaInicio extends ConsumerWidget {
  const PaginaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Central AquaPlin Sistemas',
        icone: Icons.dashboard_outlined,
        preencher: true,
        child: LayoutBuilder(
          builder: (context, c) {
            final colunas = [
              const _SecaoBanco(),
              const _SecaoModulos(),
              const _SecaoPlano(),
            ];
            if (c.maxWidth < 900) {
              return ListView(
                children: [
                  for (final s in colunas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: s,
                    ),
                ],
              );
            }
            return SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: colunas[0]),
                  const SizedBox(width: 10),
                  Expanded(flex: 4, child: colunas[1]),
                  const SizedBox(width: 10),
                  Expanded(flex: 4, child: colunas[2]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SecaoBanco extends ConsumerWidget {
  const _SecaoBanco();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(infoBancoProvider);
    return Secao(
      titulo: 'Banco de dados central',
      child: info.when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text(
          'Erro ao abrir o banco: $e',
          style: const TextStyle(color: CoresAquaplin.erro),
        ),
        data: (i) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: CoresAquaplin.sucesso,
                  size: 18,
                ),
                SizedBox(width: 6),
                Text(
                  'Banco aberto e verificado',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinhaInfo('Arquivo', i.caminho),
            LinhaInfo('Versão da estrutura', '${i.versaoEsquema}'),
            LinhaInfo(
              'Criado em',
              i.criadoEm == null ? '—' : _dataHora(i.criadoEm!),
            ),
            LinhaInfo('ID da instalação', i.idInstalacao ?? '—'),
            LinhaInfo('Usuários cadastrados', '${i.usuarios}'),
            LinhaInfo('Permissões no catálogo', '${i.permissoes}'),
            LinhaInfo('Módulos habilitados', '${i.modulosHabilitados}'),
          ],
        ),
      ),
    );
  }

  static String _dataHora(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} '
        '${dois(d.hour)}:${dois(d.minute)}';
  }
}

class _SecaoModulos extends StatelessWidget {
  const _SecaoModulos();

  @override
  Widget build(BuildContext context) {
    return Secao(
      titulo: 'Módulos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final m in modulosRegistrados)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    iconeModulo(m.codigo),
                    size: 18,
                    color: m.situacao == SituacaoModulo.futuro
                        ? CoresAquaplin.textoSecundario
                        : CoresAquaplin.marinho,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(m.nome)),
                  _Situacao(m),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Situacao extends StatelessWidget {
  const _Situacao(this.modulo);

  final DescritorModulo modulo;

  @override
  Widget build(BuildContext context) {
    final (texto, cor) = switch (modulo.situacao) {
      SituacaoModulo.disponivel => ('Disponível', CoresAquaplin.sucesso),
      SituacaoModulo.emDesenvolvimento => ('1ª etapa', CoresAquaplin.medio),
      SituacaoModulo.futuro => (
        'Etapa ${modulo.etapa}',
        CoresAquaplin.textoSecundario,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: cor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(texto, style: TextStyle(fontSize: 11, color: cor)),
    );
  }
}

class _SecaoPlano extends StatelessWidget {
  const _SecaoPlano();

  @override
  Widget build(BuildContext context) {
    return Secao(
      titulo: 'Plano de entregas — 1ª etapa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (n, descricao) in planoEntregas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    n < entregaAtual
                        ? Icons.check_circle
                        : n == entregaAtual
                        ? Icons.play_circle_fill
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: n <= entregaAtual
                        ? CoresAquaplin.marinho
                        : CoresAquaplin.borda,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'E$n · $descricao',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: n == entregaAtual
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
