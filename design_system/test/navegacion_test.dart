import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

void main() {
  group('Tabs', () {
    Widget tabs({double texto = 1}) => en(
      texto: texto,
      SizedBox(
        width: 312,
        child: ConValor(
          0,
          (activa, cambiar) => Tabs(
            textos: const ['Piezas', 'Borradores', 'Vendidas'],
            activa: activa,
            alCambiar: cambiar,
          ),
        ),
      ),
    );

    testWidgets('cambia y anuncia cuál es la activa', (t) async {
      await t.pumpWidget(tabs());
      expect(colorDelTexto(t, 'Piezas'), Colores.textoInverso);
      await t.tap(find.text('Vendidas'));
      await t.pumpAndSettle();
      expect(colorDelTexto(t, 'Piezas'), Colores.textoSecundario);
      expect(colorDelTexto(t, 'Vendidas'), Colores.textoInverso);
      final nodo = t.getSemantics(find.text('Vendidas'));
      expect(nodo, isSemantics(label: 'Vendidas', isSelected: true));
      expect(nodo.role, SemanticsRole.tab);
    });

    testWidgets('tres entran en fila en el ancho de Figma', (t) async {
      await t.pumpWidget(
        en(
          SizedBox(
            width: Tamanos.anchoMaximo,
            child: Tabs(
              // La letra de las pruebas es más ancha: con esta van 6 letras.
              textos: const ['Piezas', 'Ventas', 'Listas'],
              activa: 1,
              alCambiar: (_) {},
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(Tabs)).height, Tamanos.toque);
    });

    testWidgets('con texto al 200 % se apilan antes que partirse', (t) async {
      pantalla(t, 360, 640);
      await t.pumpWidget(tabs(texto: 2));
      expect(t.takeException(), isNull);
      expect(
        t.getTopLeft(find.text('Borradores')).dy,
        greaterThan(t.getBottomLeft(find.text('Piezas')).dy),
      );
    });

    test('van 2 o 3', () {
      for (final textos in [
        ['a'],
        ['a', 'b', 'c', 'd'],
      ]) {
        expect(
          () => Tabs(textos: textos, activa: 0, alCambiar: (_) {}),
          throwsAssertionError,
        );
      }
    });
  });

  group('FilaDeLista', () {
    testWidgets('mide lo de Figma y corta los textos largos', (t) async {
      await t.pumpWidget(
        en(
          SizedBox(
            width: 290,
            child: FilaDeLista.conChevron(
              titulo: 'Taller',
              descripcion: 'Taller Vargas',
              icono: Iconos.taller,
              alTocar: () {},
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(FilaDeLista)), const Size(290, 71));
      const largo = 'Un texto muy largo que no entra en una fila de este ancho';
      await t.pumpWidget(
        en(
          const SizedBox(
            width: 290,
            child: FilaDeLista(titulo: largo, descripcion: '$largo. $largo'),
          ),
        ),
      );
      expect(t.getSize(find.text(largo)).height, 24);
      expect(t.getSize(find.text('$largo. $largo')).height, 40);
      // Con la letra agrandada se lee completo.
      await t.pumpWidget(
        en(
          texto: 2,
          const SizedBox(
            width: 290,
            child: FilaDeLista(titulo: 'Mostrar el precio'),
          ),
        ),
      );
      final titulo = t.widget<Text>(find.text('Mostrar el precio'));
      expect(titulo.maxLines, isNull);
      expect(titulo.overflow, isNull);
    });

    testWidgets('el chevron solo va si abre otra pantalla', (t) async {
      var toques = 0;
      await t.pumpWidget(
        en(FilaDeLista.conChevron(titulo: 'Taller', alTocar: () => toques++)),
      );
      expect(find.byType(Icono), findsOneWidget);
      await t.tap(find.byType(FilaDeLista));
      expect(toques, 1);
      await t.pumpWidget(en(const FilaDeLista(titulo: 'Taller')));
      expect(find.byType(Icono), findsNothing);
      expect(
        t.getSemantics(find.byType(FilaDeLista)),
        isSemantics(label: 'Taller', isButton: false, hasTapAction: false),
      );
    });

    testWidgets('con switch cambia tocando toda la fila', (t) async {
      await t.pumpWidget(
        en(
          ConValor(
            true,
            (v, cambiar) => FilaDeLista.conSwitch(
              titulo: 'Mostrar el precio',
              descripcion: 'Visible para compradores',
              activo: v,
              alCambiar: cambiar,
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(FilaDeLista)).height, 73);
      await t.tap(find.text('Mostrar el precio'));
      await t.pumpAndSettle();
      expect(
        t.getSemantics(find.byType(FilaDeLista)),
        isSemantics(
          label: 'Mostrar el precio\nVisible para compradores',
          hasToggledState: true,
          isToggled: false,
        ),
      );
    });
  });

  group('Paginadores', () {
    testWidgets('en los puntos, el actual se alarga', (t) async {
      await t.pumpWidget(en(const PaginadorDePuntos(actual: 2, total: 4)));
      expect(t.getSize(find.byType(PaginadorDePuntos)), const Size(72, 8));
      final puntos = find.byType(AnimatedContainer);
      expect(
        [for (var i = 0; i < 4; i++) t.getSize(puntos.at(i)).width],
        [8, 24, 8, 8],
      );
      expect(find.bySemanticsLabel('Página 2 de 4'), findsOneWidget);
      await t.pumpWidget(
        en(const PaginadorDePuntos(actual: 2, total: 4, pasos: true)),
      );
      expect(find.text('Paso 2 de 4'), findsOneWidget);
    });

    test('los números nunca pasan de 7 lugares y muestran la actual', () {
      expect(PaginadorNumerico.lugares(1, 10), [1, 2, 3, null, 10]);
      expect(PaginadorNumerico.lugares(5, 10), [1, null, 5, null, 10]);
      expect(PaginadorNumerico.lugares(9, 10), [1, null, 8, 9, 10]);
      expect(PaginadorNumerico.lugares(2, 3), [1, 2, 3]);
      for (final angosto in [false, true]) {
        for (var total = 1; total <= 40; total++) {
          for (var actual = 1; actual <= total; actual++) {
            final l = PaginadorNumerico.lugares(
              actual,
              total,
              angosto: angosto,
            );
            expect(l.length, lessThanOrEqualTo(5));
            expect(l, containsAll({1, actual, total}));
            final n = l.nonNulls.toList();
            expect(n, [...n]..sort());
            expect(n.toSet(), hasLength(n.length));
          }
        }
      }
    });

    testWidgets('avanza, retrocede y entra en una línea', (t) async {
      for (final ancho in [272.0, 312.0, 354.0]) {
        await t.pumpWidget(
          en(
            SizedBox(
              key: ValueKey(ancho),
              width: ancho,
              child: ConValor(
                1,
                (actual, cambiar) => PaginadorNumerico(
                  actual: actual,
                  total: 10,
                  alCambiar: cambiar,
                ),
              ),
            ),
          ),
        );
        expect(t.getSize(find.byType(PaginadorNumerico)).height, 48);
        expect(
          t.getSemantics(find.bySemanticsLabel('Página anterior')),
          isSemantics(hasEnabledState: true, isEnabled: false),
        );
        await t.tap(find.bySemanticsLabel('Página siguiente'));
        await t.pump();
        expect(
          t.getSemantics(find.bySemanticsLabel('Página 2')),
          isSemantics(isSelected: true),
        );
        await t.tap(find.bySemanticsLabel('Página 10'));
        await t.pump();
        expect(
          t.getSemantics(find.bySemanticsLabel('Página 10')),
          isSemantics(isSelected: true),
        );
      }
    });
  });
}
