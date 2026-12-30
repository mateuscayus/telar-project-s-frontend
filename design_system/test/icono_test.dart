import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget en(Widget hijo) => MaterialApp(
    theme: TemaTelar.crear(),
    home: Material(child: Center(child: hijo)),
  );

  Finder dibujo() => find.descendant(
    of: find.byType(Icono),
    matching: find.byType(CustomPaint),
  );

  test('los 91 íconos se dibujan dentro de su caja', () {
    expect(Iconos.todos, hasLength(91));
    expect({for (final i in Iconos.todos) i.nombre}, hasLength(91));
    final caja = const Rect.fromLTWH(0, 0, 24, 24).inflate(0.01);
    for (final i in Iconos.todos) {
      final b = i.path.getBounds();
      expect(b.longestSide, greaterThan(0), reason: i.nombre);
      expect(caja.expandToInclude(b), caja, reason: '${i.nombre}: $b');
    }
  });

  testWidgets('mide 24 y toma el color del tema', (t) async {
    await t.pumpWidget(en(const Icono(Iconos.menos)));
    expect(t.getSize(dibujo()), const Size.square(24));
    expect(dibujo(), paints..path(color: Colores.iconoPrincipal));
  });

  testWidgets('el tamaño y el color se pueden cambiar', (t) async {
    await t.pumpWidget(
      en(const Icono(Iconos.menos, tamano: 48, color: Colores.iconoError)),
    );
    expect(t.getSize(dibujo()), const Size.square(48));
    expect(dibujo(), paints..path(color: Colores.iconoError));
  });

  testWidgets('el trazo mide 2, salvo que vaya a escala', (t) async {
    // El lienzo ya va al doble: un trazo de 1 se ve de 2, y uno de 2, de 4.
    for (final (aEscala, trazo) in const [(false, 1.0), (true, 2.0)]) {
      await t.pumpWidget(en(Icono(Iconos.menos, tamano: 48, aEscala: aEscala)));
      expect(dibujo(), paints..path(strokeWidth: trazo));
    }
  });

  testWidgets('sin etiqueta no se anuncia; con etiqueta, sí', (t) async {
    await t.pumpWidget(en(const Icono(Iconos.cerrar)));
    expect(find.bySemanticsLabel('Cerrar'), findsNothing);
    await t.pumpWidget(en(const Icono(Iconos.cerrar, etiqueta: 'Cerrar')));
    expect(find.bySemanticsLabel('Cerrar'), findsOneWidget);
  });
}
