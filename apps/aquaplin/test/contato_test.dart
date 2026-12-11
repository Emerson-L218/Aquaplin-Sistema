import 'package:aquaplin/ui/contato.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WhatsApp recebe o número com 55 e só dígitos', () {
    expect(
      uriWhatsApp('(48) 99999-1234').toString(),
      'https://wa.me/5548999991234',
    );
    expect(
      uriWhatsApp('+55 48 3333-4444').toString(),
      'https://wa.me/554833334444',
    );
    expect(
      uriWhatsApp('048 99999-1234').toString(),
      'https://wa.me/5548999991234',
    );
    expect(uriWhatsApp('1234'), isNull);
    expect(uriWhatsApp(null), isNull);
  });

  test('ligar e mapa', () {
    expect(uriLigar('(48) 99999-1234').toString(), 'tel:48999991234');
    expect(uriLigar(''), isNull);
    final m = uriMapa('Rua A, 10, Centro, Palhoça, SC')!;
    expect(m.host, 'www.google.com');
    expect(m.queryParameters['query'], 'Rua A, 10, Centro, Palhoça, SC');
    expect(uriMapa('  '), isNull);
  });
}
