import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/app/piezas/cadencia.dart';

void main() {
  final cadencia = Cadencia('¡Hola! Tejo mantas.');

  test('las palabras entran una por una y al final se ven todas', () {
    expect(cadencia.yaEntro(0, 0), isFalse);
    var antes = 0;
    for (var ms = 0.0; ms <= cadencia.milisegundos; ms += 10) {
      final van = [0, 1, 2].where((i) => cadencia.yaEntro(i, ms)).length;
      expect(van - antes, inInclusiveRange(0, 1));
      antes = van;
    }
    for (final i in [0, 1, 2]) {
      expect(cadencia.seVe(i, cadencia.milisegundos.toDouble()), 1);
    }
  });

  test('hay voz mientras se dice una palabra y silencio en las pausas', () {
    expect(cadencia.voz(0), 0);
    expect(cadencia.voz(350), greaterThan(0));
    // «¡Hola!» termina en 530 y la pausa dura hasta 790.
    expect(cadencia.voz(600), 0);
    expect(cadencia.voz(850), greaterThan(0));
    expect(cadencia.voz(cadencia.milisegundos.toDouble()), 0);
  });
}
