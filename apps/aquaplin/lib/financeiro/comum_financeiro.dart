import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';

/// Validação de um campo de valor em reais.
String? validarReais(String? texto, {bool obrigatorio = true}) {
  if ((texto ?? '').trim().isEmpty) {
    return obrigatorio ? 'Informe o valor' : null;
  }
  final v = lerReais(texto);
  if (v == null) return 'Só números, ex.: 250,00';
  if (v <= 0) return 'Maior que zero';
  return null;
}

/// Campo de data dd/mm/aaaa com botão de calendário.
class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.controller,
    required this.rotulo,
    this.obrigatorio = true,
    this.aoMudar,
  });

  final TextEditingController controller;
  final String rotulo;
  final bool obrigatorio;
  final VoidCallback? aoMudar;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: obrigatorio ? '$rotulo *' : rotulo,
        hintText: 'dd/mm/aaaa',
        suffixIcon: IconButton(
          tooltip: 'Escolher no calendário',
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: lerData(controller.text) ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(DateTime.now().year + 10),
            );
            if (d != null) {
              controller.text = formatarData(d);
              aoMudar?.call();
            }
          },
        ),
      ),
      onChanged: (_) => aoMudar?.call(),
      validator: (v) {
        if ((v ?? '').trim().isEmpty) {
          return obrigatorio ? 'Informe a data' : null;
        }
        return lerData(v) == null ? 'Use dd/mm/aaaa' : null;
      },
    );
  }
}

/// Seletor de mês (setas + nome do mês).
class SeletorMes extends StatelessWidget {
  const SeletorMes({super.key, required this.mes, required this.aoMudar});

  final DateTime mes;
  final ValueChanged<DateTime> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const ValueKey('mes.anterior'),
          tooltip: 'Mês anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: () => aoMudar(somarMeses(mes, -1, dia: 1)),
        ),
        SizedBox(
          width: 140,
          child: Text(
            nomeMes(mes),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.marinho,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('mes.proximo'),
          tooltip: 'Próximo mês',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => aoMudar(somarMeses(mes, 1, dia: 1)),
        ),
      ],
    );
  }
}

/// Item escolhido num campo de busca (cliente ou fornecedor).
class Escolha {
  const Escolha(this.id, this.nome);
  final String id;
  final String nome;
}

/// Campo que procura enquanto se digita e devolve um item escolhido.
class CampoBusca extends StatefulWidget {
  const CampoBusca({
    super.key,
    required this.rotulo,
    required this.buscar,
    required this.valor,
    required this.aoEscolher,
    this.dica,
    this.aoDigitar,
  });

  final String rotulo;
  final String? dica;

  /// Texto digitado sem escolher da lista (campo que aceita texto livre).
  final ValueChanged<String>? aoDigitar;
  final Future<List<Escolha>> Function(String texto) buscar;
  final Escolha? valor;
  final ValueChanged<Escolha?> aoEscolher;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  @override
  Widget build(BuildContext context) {
    final v = widget.valor;
    if (v != null) {
      return InputDecorator(
        decoration: InputDecoration(labelText: widget.rotulo),
        child: Row(
          children: [
            Expanded(child: Text(v.nome, overflow: TextOverflow.ellipsis)),
            InkWell(
              onTap: () => widget.aoEscolher(null),
              child: const Icon(Icons.close, size: 16),
            ),
          ],
        ),
      );
    }
    return Autocomplete<Escolha>(
      displayStringForOption: (e) => e.nome,
      optionsBuilder: (t) async {
        if (t.text.trim().isEmpty) return const [];
        return widget.buscar(t.text);
      },
      onSelected: widget.aoEscolher,
      fieldViewBuilder: (context, controller, foco, enviar) => TextField(
        controller: controller,
        focusNode: foco,
        onChanged: widget.aoDigitar,
        decoration: InputDecoration(
          labelText: widget.rotulo,
          hintText: widget.dica ?? 'Digite para procurar',
          suffixIcon: const Icon(Icons.search, size: 18),
        ),
      ),
    );
  }
}

/// Busca de clientes para os campos do Financeiro.
Future<List<Escolha>> buscarClientes(WidgetRef ref, String texto) async {
  final sessao = ref.read(sessaoProvider)!;
  final r = await ref
      .read(servicoClientesProvider)
      .pesquisar(sessao.usuarioId, FiltroClientes(texto: texto, limite: 15));
  return [
    for (final c in r.itens)
      Escolha(
        c.cliente.id,
        '${c.cliente.nome} (${formatarCodigoCliente(c.cliente.codigo)})',
      ),
  ];
}

/// Busca de fornecedores para os campos do Financeiro.
Future<List<Escolha>> buscarFornecedores(WidgetRef ref, String texto) async {
  final sessao = ref.read(sessaoProvider)!;
  final r = await ref
      .read(servicoFornecedoresProvider)
      .pesquisar(sessao.usuarioId, texto: texto);
  return [for (final f in r.take(15)) Escolha(f.id, f.nome)];
}

/// Etiqueta colorida de situação.
class EtiquetaSituacao extends StatelessWidget {
  const EtiquetaSituacao(this.texto, this.cor, {super.key});

  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.10),
        border: Border.all(color: cor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(fontSize: 11, color: cor, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Situação de uma parcela para mostrar (texto e cor).
(String, Color) situacaoParcela(LinhaFinanceira l, DateTime hoje) {
  if (l.lancamento.canceladoEm != null) {
    return ('Cancelado', CoresAquaplin.textoSecundario);
  }
  final aprovacao = AprovacaoLancamento.doCodigo(l.lancamento.aprovacao);
  if (aprovacao == AprovacaoLancamento.recusado) {
    return ('Recusado', CoresAquaplin.textoSecundario);
  }
  if (aprovacao == AprovacaoLancamento.aguardando) {
    return ('Aguardando aprovação', CoresAquaplin.alerta);
  }
  final s = SituacaoParcela.doCodigo(l.parcela.situacao);
  if (s == SituacaoParcela.pago) {
    return (s.nomePara(l.tipo), CoresAquaplin.sucesso);
  }
  if (l.vencida(hoje)) {
    return (
      s == SituacaoParcela.parcial ? 'Vencida · parte paga' : 'Vencida',
      CoresAquaplin.erro,
    );
  }
  return (s.nomePara(l.tipo), CoresAquaplin.medio);
}

/// Mostra a mensagem de erro de uma ação do Financeiro.
void mostrarErro(BuildContext context, Object e) {
  final texto = switch (e) {
    ErroRegra(:final mensagem) => mensagem,
    AcessoNegado() => 'Você não tem permissão para esta ação.',
    _ => 'Não foi possível concluir: $e',
  };
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(texto), backgroundColor: CoresAquaplin.erro),
  );
}

void mostrarAviso(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

/// Pede um texto (motivo) e devolve-o, ou `null` se cancelar.
Future<String?> pedirMotivo(
  BuildContext context, {
  required String titulo,
  required String rotulo,
  String? explicacao,
  String confirmar = 'Confirmar',
  String inicial = '',
}) {
  final c = TextEditingController(text: inicial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (explicacao != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(explicacao),
              ),
            TextField(
              key: const ValueKey('pedir.texto'),
              controller: c,
              autofocus: true,
              decoration: InputDecoration(labelText: rotulo),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('pedir.confirmar'),
          onPressed: () {
            if (c.text.trim().isEmpty) return;
            Navigator.pop(context, c.text.trim());
          },
          child: Text(confirmar),
        ),
      ],
    ),
  );
}

/// Agilidade: F7 lança receita e F8 lança despesa nas telas do Financeiro (F2, F3 e F4
/// continuam sendo os atalhos gerais de clientes).
class AtalhosLancamento extends StatelessWidget {
  const AtalhosLancamento({
    super.key,
    required this.ativo,
    required this.aoLancar,
    required this.child,
  });

  final bool ativo;
  final void Function(TipoLancamento) aoLancar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ativo) return child;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f7): () =>
            aoLancar(TipoLancamento.receita),
        const SingleActivator(LogicalKeyboardKey.f8): () =>
            aoLancar(TipoLancamento.despesa),
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
