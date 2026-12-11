import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../tema.dart';

/// Só os dígitos, com o 55 do Brasil na frente quando faltar.
/// "(48) 99999-1234" → "5548999991234". `null` se não parece telefone.
String? telefoneInternacional(String? texto) {
  var d = (texto ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('0')) d = d.replaceFirst(RegExp('^0+'), '');
  if (d.length == 10 || d.length == 11) d = '55$d';
  return d.length >= 12 && d.length <= 13 ? d : null;
}

/// Ligação pelo discador do celular.
Uri? uriLigar(String? telefone) {
  final d = (telefone ?? '').replaceAll(RegExp(r'[^\d+]'), '');
  return d.length < 8 ? null : Uri(scheme: 'tel', path: d);
}

/// Conversa no WhatsApp.
Uri? uriWhatsApp(String? telefone) {
  final d = telefoneInternacional(telefone);
  return d == null ? null : Uri.https('wa.me', '/$d');
}

/// Endereço no mapa (Google Maps ou o app de mapas do celular).
Uri? uriMapa(String? endereco) {
  final e = (endereco ?? '').trim();
  return e.isEmpty
      ? null
      : Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': e});
}

/// Botões "Ligar", "WhatsApp" e "Mapa" da ficha do cliente no celular.
class BotoesContato extends StatelessWidget {
  const BotoesContato({super.key, this.telefone, this.whatsapp, this.endereco});

  final String? telefone;
  final String? whatsapp;
  final String? endereco;

  Future<void> _abrir(BuildContext context, Uri uri) async {
    final mensageiro = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      ok = false;
    }
    if (!ok) {
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir. O app está instalado?'),
          backgroundColor: CoresAquaplin.erro,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ligar = uriLigar(telefone ?? whatsapp);
    final zap = uriWhatsApp(whatsapp ?? telefone);
    final mapa = uriMapa(endereco);
    if (ligar == null && zap == null && mapa == null) {
      return const SizedBox.shrink();
    }
    Widget botao(String chave, IconData icone, String rotulo, Uri? uri) =>
        Expanded(
          child: OutlinedButton.icon(
            key: ValueKey('contato.$chave'),
            onPressed: uri == null ? null : () => _abrir(context, uri),
            icon: Icon(icone, size: 18),
            label: Text(rotulo),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          botao('ligar', Icons.call, 'Ligar', ligar),
          const SizedBox(width: 6),
          botao('whatsapp', Icons.chat, 'WhatsApp', zap),
          const SizedBox(width: 6),
          botao('mapa', Icons.map_outlined, 'Mapa', mapa),
        ],
      ),
    );
  }
}
