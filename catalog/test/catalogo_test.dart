import 'package:catalog/main.dart';
import 'package:catalog/viewports.dart';
import 'package:dev_panel/dev_panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el catálogo abre', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1440, 900);
    addTearDown(t.view.reset);
    await t.pumpWidget(const Catalogo());
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Catálogo vacío'), findsWidgets);
  });

  test('ofrece todos los equipos de la mesa', () {
    for (final d in dispositivos) {
      expect(viewports.any((v) => v.name.startsWith(d.nombre)), isTrue);
    }
  });
}
