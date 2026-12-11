import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'validacoes.dart';

/// Endereço devolvido pela consulta de CEP.
class EnderecoCep {
  const EnderecoCep({
    required this.cep,
    this.logradouro,
    this.bairro,
    this.cidade,
    this.uf,
  });

  final String cep;
  final String? logradouro;
  final String? bairro;
  final String? cidade;
  final String? uf;
}

/// Resultado da consulta: endereço encontrado, ou o motivo de não ter sido.
/// Em qualquer caso o cadastro continua permitido com preenchimento manual.
class ResultadoCep {
  const ResultadoCep.encontrado(EnderecoCep this.endereco) : mensagem = null;
  const ResultadoCep.falha(String this.mensagem) : endereco = null;

  final EnderecoCep? endereco;
  final String? mensagem;
}

/// Busca o corpo de uma URL (substituível nos testes).
typedef BuscarUrl = Future<String> Function(Uri url);

/// Consulta de CEP no serviço gratuito ViaCEP (https://viacep.com.br).
class ServicoCep {
  ServicoCep({BuscarUrl? buscar, this.tempoLimite = const Duration(seconds: 6)})
    : _buscar = buscar ?? buscarHttp;

  final BuscarUrl _buscar;
  final Duration tempoLimite;

  Future<ResultadoCep> consultar(String cep) async {
    final d = somenteDigitos(cep);
    if (d.length != 8) {
      return const ResultadoCep.falha('O CEP tem 8 dígitos.');
    }
    final String corpo;
    try {
      corpo = await _buscar(Uri.https('viacep.com.br', '/ws/$d/json/'))
          .timeout(tempoLimite);
    } on Object {
      return const ResultadoCep.falha(
        'Não foi possível consultar o CEP agora (sem internet ou serviço '
        'fora do ar). Preencha o endereço manualmente.',
      );
    }
    try {
      final dados = jsonDecode(corpo);
      if (dados is! Map || dados['erro'] != null) {
        return const ResultadoCep.falha(
          'CEP não encontrado. Confira o número ou preencha manualmente.',
        );
      }
      String? campo(String k) => textoOuNulo(dados[k]?.toString());
      return ResultadoCep.encontrado(
        EnderecoCep(
          cep: d,
          logradouro: campo('logradouro'),
          bairro: campo('bairro'),
          cidade: campo('localidade'),
          uf: campo('uf'),
        ),
      );
    } on FormatException {
      return const ResultadoCep.falha(
        'Resposta inesperada do serviço de CEP. Preencha manualmente.',
      );
    }
  }

  /// Busca padrão (HTTP de verdade), também usada pela consulta de CNPJ.
  static Future<String> buscarHttp(Uri url) async {
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5);
    try {
      final pedido = await cliente.getUrl(url);
      final resposta = await pedido.close();
      if (resposta.statusCode != 200) {
        throw HttpException('HTTP ${resposta.statusCode}', uri: url);
      }
      return await resposta.transform(utf8.decoder).join();
    } finally {
      cliente.close(force: true);
    }
  }
}
