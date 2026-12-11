import 'dart:async';
import 'dart:convert';

import 'cep.dart';
import 'validacoes.dart';

/// Dados de uma empresa devolvidos pela consulta de CNPJ.
class DadosCnpj {
  const DadosCnpj({
    required this.cnpj,
    required this.razaoSocial,
    this.nomeFantasia,
    this.telefone,
    this.email,
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.cidade,
    this.uf,
  });

  final String cnpj;
  final String razaoSocial;
  final String? nomeFantasia;
  final String? telefone;
  final String? email;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final String? cidade;
  final String? uf;
}

class ResultadoCnpj {
  const ResultadoCnpj.encontrado(DadosCnpj this.dados) : mensagem = null;
  const ResultadoCnpj.falha(String this.mensagem) : dados = null;

  final DadosCnpj? dados;
  final String? mensagem;
}

/// Consulta de CNPJ no serviço gratuito BrasilAPI (dados públicos da
/// Receita Federal). Sem internet, o cadastro continua manual.
class ServicoCnpj {
  ServicoCnpj({
    BuscarUrl? buscar,
    this.tempoLimite = const Duration(seconds: 8),
  }) : _buscar = buscar ?? ServicoCep.buscarHttp;

  final BuscarUrl _buscar;
  final Duration tempoLimite;

  Future<ResultadoCnpj> consultar(String cnpj) async {
    final d = somenteDigitos(cnpj);
    if (d.length != 14 || !cnpjValido(d)) {
      return const ResultadoCnpj.falha('CNPJ inválido.');
    }
    final String corpo;
    try {
      corpo = await _buscar(Uri.https('brasilapi.com.br', '/api/cnpj/v1/$d'))
          .timeout(tempoLimite);
    } on Object {
      return const ResultadoCnpj.falha(
        'Não foi possível consultar o CNPJ agora (sem internet ou serviço '
        'fora do ar). Preencha manualmente.',
      );
    }
    try {
      final j = jsonDecode(corpo);
      if (j is! Map || j['razao_social'] == null) {
        return const ResultadoCnpj.falha(
          'CNPJ não encontrado. Confira o número ou preencha manualmente.',
        );
      }
      String? campo(String k) => textoOuNulo(j[k]?.toString());
      final tipoLogradouro = campo('descricao_tipo_de_logradouro');
      final logradouro = campo('logradouro');
      final telefone = campo('ddd_telefone_1');
      return ResultadoCnpj.encontrado(
        DadosCnpj(
          cnpj: d,
          razaoSocial: campo('razao_social')!,
          nomeFantasia: campo('nome_fantasia'),
          telefone: telefone == null || somenteDigitos(telefone).length < 10
              ? null
              : telefone,
          email: campo('email')?.toLowerCase(),
          cep: campo('cep') == null ? null : somenteDigitos(campo('cep')!),
          logradouro: logradouro == null
              ? null
              : tipoLogradouro == null ||
                    logradouro.toUpperCase().startsWith(
                      tipoLogradouro.toUpperCase(),
                    )
              ? logradouro
              : '$tipoLogradouro $logradouro',
          numero: campo('numero'),
          complemento: campo('complemento'),
          bairro: campo('bairro'),
          cidade: campo('municipio'),
          uf: campo('uf'),
        ),
      );
    } on FormatException {
      return const ResultadoCnpj.falha(
        'Resposta inesperada do serviço de CNPJ. Preencha manualmente.',
      );
    }
  }
}
