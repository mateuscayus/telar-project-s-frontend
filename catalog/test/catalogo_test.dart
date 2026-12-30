import 'package:catalog/componentes/componentes.dart';
import 'package:catalog/fundamentos.dart';
import 'package:catalog/main.dart';
import 'package:catalog/viewports.dart';
import 'package:design_system/design_system.dart';
import 'package:dev_panel/dev_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  testWidgets('el catálogo abre', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1440, 900);
    addTearDown(t.view.reset);
    await t.pumpWidget(const Catalogo());
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Fundamentos'), findsWidgets);
    expect(find.text('Componentes'), findsWidgets);
  });

  // La entrada con controles necesita al catálogo alrededor; las demás se
  // prueban solas, en los equipos extremos y con el texto al 200 %.
  final entradas = [
    for (final carpeta in [fundamentos, componentes])
      for (final c in carpeta.children!.cast<WidgetbookComponent>())
        for (final u in c.useCases)
          if (u.name != 'Tamaño y color') ('${c.name} · ${u.name}', u.builder),
  ];

  // El tamaño del texto también llega a lo que se abre encima.
  Widget entrada(WidgetBuilder construir, {double texto = 1}) => MaterialApp(
    theme: TemaTelar.crear(),
    builder: (_, app) =>
        MediaQuery.withClampedTextScaling(minScaleFactor: texto, child: app!),
    home: Builder(builder: construir),
  );

  // El teléfono más angosto, el más bajo y la tablet más grande, en vertical y
  // horizontal.
  const extremos = [
    Size(360, 780),
    Size(780, 360),
    Size(375, 667),
    Size(667, 375),
    Size(1032, 1376),
    Size(1376, 1032),
  ];

  void pantalla(WidgetTester t, Size tamano) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = tamano;
    addTearDown(t.view.reset);
  }

  Future<void> cumple(WidgetTester t) async {
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
  }

  for (final (nombre, construir) in entradas) {
    testWidgets('$nombre entra en los extremos con texto al 200 %', (t) async {
      for (final tamano in extremos) {
        pantalla(t, tamano);
        await t.pumpWidget(entrada(construir, texto: 2));
        expect(t.takeException(), isNull, reason: '$tamano');
      }
    });

    testWidgets('$nombre se puede tocar, leer y anunciar', (t) async {
      pantalla(t, const Size(1200, 2400));
      await t.pumpWidget(entrada(construir));
      await cumple(t);
    });
  }

  // Lo que se abre al tocar: se abre cada uno en cada extremo.
  for (final (nombre, tipo) in [
    ('Modal', Boton),
    ('Bottom sheet', Boton),
    ('Toast', Boton),
    ('Tooltip', TooltipTelar),
    ('Menú y selector', Selector<String>),
    ('Menú y selector', Boton),
  ]) {
    testWidgets('$nombre se abre bien en los extremos ($tipo)', (t) async {
      final construir = entradas
          .firstWhere((e) => e.$1 == '$nombre · En uso')
          .$2;
      final disparador = find.byType(tipo);
      for (final tamano in extremos) {
        for (final texto in [1.0, 2.0]) {
          pantalla(t, tamano);
          await t.pumpWidget(entrada(construir, texto: texto));
          final cuantos = t.widgetList(disparador).length;
          expect(cuantos, greaterThan(0));
          for (var i = 0; i < cuantos; i++) {
            await t.pumpWidget(
              KeyedSubtree(
                key: UniqueKey(),
                child: entrada(construir, texto: texto),
              ),
            );
            final este = disparador.at(i);
            await t.ensureVisible(este);
            await t.pump();
            final antes = t.allWidgets.length;
            await t.tap(este);
            await t.pump();
            await t.pump(const Duration(milliseconds: 600));
            final donde = '$tamano, texto $texto, n.º ${i + 1}';
            expect(t.takeException(), isNull, reason: donde);
            expect(t.allWidgets.length, greaterThan(antes), reason: donde);
            await cumple(t);
          }
        }
      }
      // Deja vencer el tiempo del toast.
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }

  test('ofrece todos los equipos de la mesa', () {
    for (final d in dispositivos) {
      expect(viewports.any((v) => v.name.startsWith(d.nombre)), isTrue);
    }
  });
}
