import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;
import 'produtos_test.dart' show planilha;

const titulos = [
  'Nome',
  'Tipo',
  'Situação',
  'Interessado (ainda não cliente)',
  'WhatsApp',
  'Telefone',
  'Responsável',
  'CEP',
  'Rua',
  'Número',
  'Complemento',
  'Bairro',
  'Cidade',
  'UF',
  'Tipo de piscina',
  'Volume (m³)',
  'Comprimento',
  'Largura',
  'Prof. média',
  'Observações',
];

List<String?> linha(
  String nome, {
  String tipo = 'Fixo',
  String situacao = 'Ativo',
  String interessado = 'Não',
  String? whatsapp,
  String? piscina,
  String? volume,
  String? comprimento,
  String? largura,
  String? profundidade,
}) => [
  nome,
  tipo,
  situacao,
  interessado,
  whatsapp,
  null,
  null,
  '88130-000',
  'Rua das Flores',
  '10',
  null,
  'Centro',
  'Palhoça',
  'SC',
  piscina,
  volume,
  comprimento,
  largura,
  profundidade,
  null,
];

void main() {
  late AquaplinDb db;
  late String adm;
  late String tecnico;
  late ServicoImportacaoClientes servico;
  final hoje = DateTime(2026, 12, 9, 10);

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    servico = ServicoImportacaoClientes(db, relogio: () => hoje);
  });
  tearDown(() => db.close());

  test('prévia não grava; importa clientes, piscina e inativos', () async {
    final bytes = planilha({
      'Clientes': [
        titulos,
        linha(
          'Ana Souza',
          whatsapp: '48 99999 0001',
          piscina: 'Fibra',
          volume: '22.5',
          comprimento: '6',
          largura: '2.5',
          profundidade: '1.5',
        ),
        linha(
          'Bruno Lima',
          tipo: 'TEMPORADA',
          whatsapp: '48 99999 0002',
          piscina: 'Azulejo',
          volume: '30',
        ),
        linha('Carla Dias', tipo: 'Avulso', situacao: 'Inativo'),
        linha('Davi Interessado', interessado: 'Sim'),
        linha('Erro', tipo: 'Qualquer'),
      ],
    });
    final a = await servico.analisar(adm, bytes);
    expect(a.linhas, hasLength(5));
    expect(await db.clientes.count().getSingle(), 0);
    expect(a.marcadasDeInicio, {2, 3, 4, 5});
    expect(a.linhas.last.situacao, SituacaoLinhaImportacao.comProblema);
    expect(a.linhas[1].dados.tipo, TipoCliente.temporario);
    expect(a.linhas[1].piscina, isNull);
    expect(a.linhas[1].dados.observacoes, contains('Azulejo, 30 m³'));
    expect(a.linhas[3].dados.observacoes, contains('interessado'));

    final r = await servico.importar(adm, a, {2, 3, 4, 5, 6});
    expect(r.clientes, 4);
    expect(r.piscinas, 1);
    expect(r.arquivados, 1);

    final clientes = ServicoClientes(db, relogio: () => hoje);
    final ativos = await clientes.pesquisar(adm);
    expect(ativos.itens.map((c) => c.cliente.nome), [
      'Ana Souza',
      'Bruno Lima',
      'Davi Interessado',
    ]);
    final ana = ativos.itens.first;
    expect(ana.cliente.whatsapp, '48999990001');
    expect(ana.endereco!.cidade, 'Palhoça');
    final piscinas = await ServicoPiscinas(db).listar(adm, ana.id);
    expect(piscinas.single.piscina.volumeM3, closeTo(22.5, 0.001));
    expect(piscinas.single.piscina.material, 'Fibra de vidro');

    // Importar de novo: todos aparecem como possíveis repetidos.
    final a2 = await servico.analisar(adm, bytes);
    expect(a2.marcadasDeInicio, isEmpty);
    expect(a2.linhas.first.situacao, SituacaoLinhaImportacao.possivelRepetido);
  });

  test('planilha sem coluna Nome e permissão', () async {
    expect(
      () => servico.analisar(
        adm,
        planilha({
          'A': [
            ['Cliente X'],
          ],
        }),
      ),
      throwsA(isA<ErroPlanilha>()),
    );
    expect(
      () => servico.analisar(
        tecnico,
        planilha({
          'A': [titulos, linha('Ana')],
        }),
      ),
      throwsA(isA<AcessoNegado>()),
    );
  });
}
