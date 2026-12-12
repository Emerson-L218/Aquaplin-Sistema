import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:test/test.dart';

void main() {
  test('pega o TOTAL do cupom, não o subtotal nem tributos', () {
    const cupom = '''
CASA DAS PISCINAS LTDA
CNPJ 12.345.678/0001-90
001 LUVA PVC 50MM  2 UN x 8,90   17,80
002 TE PVC 50MM    1 UN x 17,95  17,95
QTD. TOTAL DE ITENS 2
SUBTOTAL R\$ 35,75
DESCONTO R\$ 0,16
TOTAL R\$ 35,59
Dinheiro 50,00
TROCO R\$ 14,41
Tributos aprox. Lei 12.741 R\$ 9,80
''';
    expect(extrairValorDoCupom(cupom), 3559);
  });

  test(
    '"VALOR A PAGAR" tem prioridade e o valor pode vir na linha seguinte',
    () {
      expect(
        extrairValorDoCupom(
          'VALOR TOTAL R\$ 1.250,00\nVALOR A PAGAR R\$\n1.200,00',
        ),
        120000,
      );
      expect(extrairValorDoCupom('Total\n42,10'), 4210);
    },
  );

  test('sem a palavra total, usa o maior valor', () {
    expect(extrairValorDoCupom('Gasolina 20,00 L\nR\$ 128,40\n6,42/L'), 12840);
    expect(extrairValorDoCupom('sem números'), isNull);
    expect(extrairValorDoCupom(''), isNull);
  });
}
