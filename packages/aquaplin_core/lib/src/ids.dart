import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Gera um identificador universal (UUID v7) para um novo registro.
///
/// O UUID v7 é ordenável pelo momento de criação e pode ser gerado sem
/// conexão em qualquer dispositivo (PC ou celular) sem risco prático de
/// colisão. É o identificador estável usado pela sincronização offline.
String novoId() => _uuid.v7();

/// Indica se [valor] é um UUID em formato canônico.
bool idValido(String valor) => Uuid.isValidUUID(fromString: valor);

/// Identificador fixo (UUID v5) para registros padrão do sistema, como as
/// categorias iniciais de equipamento. É igual em todas as instalações, de
/// modo que PC e celular nunca criam duas cópias do mesmo item padrão.
String idFixo(String chave) =>
    _uuid.v5(Namespace.url.value, 'https://aquaplin.local/$chave');
