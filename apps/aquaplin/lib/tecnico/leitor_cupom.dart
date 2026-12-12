import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;

/// Lê o texto de uma foto (cupom fiscal) no próprio celular, sem internet.
/// Devolve `null` onde não há leitor (computador) ou se a leitura falhar.
/// Os testes substituem por um texto fixo.
final lerTextoDaFotoProvider =
    Provider<Future<String?> Function(List<int> bytes, String nome)>(
      (ref) => (bytes, nome) async {
        if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
          return null;
        }
        final pasta = await Directory.systemTemp.createTemp('cupom');
        final leitor = TextRecognizer(script: TextRecognitionScript.latin);
        try {
          final arquivo = File(p.join(pasta.path, p.basename(nome)));
          await arquivo.writeAsBytes(bytes);
          final r = await leitor.processImage(
            InputImage.fromFilePath(arquivo.path),
          );
          return r.text;
        } on Object {
          return null;
        } finally {
          await leitor.close();
          await pasta.delete(recursive: true);
        }
      },
    );
