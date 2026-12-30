import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

const _categorias = ['Textiles', 'Cerámica', 'Joyería', 'Madera', 'Cuero'];

List<OpcionDeMenu<String>> _opciones(List<String> textos) => [
  for (final t in textos) OpcionDeMenu(valor: t, texto: t),
];

Widget _selector(List<String> textos) => ConValor<String?>(
  null,
  (elegida, elegir) => Selector(
    etiqueta: 'Categoría',
    ejemplo: 'Elige una',
    opciones: _opciones(textos),
    elegida: elegida,
    alElegir: elegir,
  ),
);

void main() {
  group('CampoDeTexto', () {
    testWidgets('la caja mide 52 y pasa de beige a blanco al escribir', (
      t,
    ) async {
      await t.pumpWidget(
        en(
          const SizedBox(
            width: 354,
            child: CampoDeTexto(
              etiqueta: 'Nombre del taller',
              ejemplo: 'Ej. Taller Vargas',
              ayuda: 'Así te verán.',
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(TextField)), const Size(354, 52));
      expect(t.getSize(find.byType(CampoDeTexto)).height, 108);
      expect(decoracionDe(t, CampoDeTexto).color, Colores.fondoHundido);
      await t.enterText(find.byType(TextField), 'Taller Vargas');
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(decoracionDe(t, CampoDeTexto).color, Colores.fondoSuperficie);
      expect(
        t.widget<TextField>(find.byType(TextField)).style!.fontWeight,
        Tipografia.negrita,
      );
    });

    testWidgets('el error reemplaza a la ayuda y se anuncia', (t) async {
      await t.pumpWidget(
        en(
          const CampoDeTexto(
            etiqueta: 'Precio (S/)',
            ayuda: 'En soles.',
            error: 'Escribe el precio con números, por ejemplo 120.',
          ),
        ),
      );
      expect(find.text('En soles.'), findsNothing);
      final caja = decoracionDe(t, CampoDeTexto);
      expect(caja.border!.top.color, Colores.bordeError);
      expect(
        t.getSemantics(find.byType(TextField)),
        isSemantics(
          label: 'Precio (S/)',
          hint: 'Escribe el precio con números, por ejemplo 120.',
          isTextField: true,
        ),
      );
    });

    testWidgets('«(opcional)» va en la etiqueta y en el anuncio', (t) async {
      await t.pumpWidget(
        en(const CampoDeTexto(etiqueta: 'Enlace', opcional: true)),
      );
      expect(find.text('(opcional)'), findsOneWidget);
      expect(
        t.getSemantics(find.byType(TextField)),
        isSemantics(label: 'Enlace (opcional)', isTextField: true),
      );
    });

    testWidgets('el foco muestra el anillo', (t) async {
      await t.pumpWidget(en(const CampoDeTexto(etiqueta: 'Nombre')));
      expect(anillo, findsNothing);
      await t.tap(find.byType(TextField));
      await t.pump();
      expect(anillo, findsOneWidget);
      await t.pump(const Duration(milliseconds: 300));
      expect(decoracionDe(t, CampoDeTexto).color, Colores.fondoSuperficie);
    });
  });

  group('Selector', () {
    testWidgets('con 5 abre un menú del mismo ancho y elige', (t) async {
      pantalla(t, 402, 874);
      await t.pumpWidget(
        en(SizedBox(width: 354, child: _selector(_categorias))),
      );
      expect(t.getSize(find.byType(Selector<String>)), const Size(354, 80));
      await t.tap(find.byType(Selector<String>));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheetTelar), findsNothing);
      final campo = t.getRect(find.byType(Selector<String>));
      final menu = t.getRect(find.byType(Menu<String>));
      expect(menu.width, 354);
      expect(menu.left, campo.left);
      expect(menu.top, campo.bottom + 8);
      await t.tap(find.text('Joyería'));
      await t.pumpAndSettle();
      expect(find.byType(Menu<String>), findsNothing);
      expect(
        t.getSemantics(find.byType(Selector<String>)),
        isSemantics(label: 'Categoría', value: 'Joyería', isButton: true),
      );
    });

    testWidgets('con 6 abre una hoja', (t) async {
      await t.pumpWidget(en(_selector([..._categorias, 'Otra'])));
      await t.tap(find.byType(Selector<String>));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheetTelar), findsOneWidget);
      await t.ensureVisible(find.text('Otra'));
      await t.pumpAndSettle();
      await t.tap(find.text('Otra'));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheetTelar), findsNothing);
      expect(find.text('Otra'), findsOneWidget);
    });

    testWidgets('tocar fuera lo cierra sin elegir', (t) async {
      await t.pumpWidget(en(_selector(_categorias)));
      await t.tap(find.byType(Selector<String>));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      expect(find.byType(Menu<String>), findsNothing);
      expect(find.text('Elige una'), findsOneWidget);
    });
  });

  group('mostrarMenu', () {
    Widget conBoton(Alignment donde, ValueChanged<String?> alCerrar) => en(
      Align(
        alignment: donde,
        child: Builder(
          builder: (context) => Boton.soloIcono(
            icono: Iconos.masOpciones,
            etiqueta: 'Más opciones',
            alTocar: () async => alCerrar(
              await mostrarMenu(
                context,
                opciones: const [
                  OpcionDeMenu(
                    valor: 'editar',
                    texto: 'Editar pieza',
                    icono: Iconos.editar,
                  ),
                  OpcionDeMenu(
                    valor: 'archivar',
                    texto: 'Archivar',
                    icono: Iconos.archivar,
                    habilitada: false,
                  ),
                  OpcionDeMenu(
                    valor: 'eliminar',
                    texto: 'Eliminar',
                    icono: Iconos.eliminar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('nunca se sale de la pantalla', (t) async {
      pantalla(t, 360, 640);
      for (final donde in [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.bottomLeft,
        Alignment.bottomRight,
      ]) {
        await t.pumpWidget(conBoton(donde, (_) {}));
        await t.tap(find.byType(Boton));
        await t.pumpAndSettle();
        final menu = t.getRect(find.byType(Menu<String>));
        expect(menu.left, greaterThanOrEqualTo(8), reason: '$donde');
        expect(menu.right, lessThanOrEqualTo(352), reason: '$donde');
        expect(menu.top, greaterThanOrEqualTo(8), reason: '$donde');
        expect(menu.bottom, lessThanOrEqualTo(632), reason: '$donde');
        expect(
          menu.overlaps(t.getRect(find.byType(Boton))),
          isFalse,
          reason: '$donde',
        );
        await t.tap(find.text('Eliminar'));
        await t.pumpAndSettle();
      }
    });

    testWidgets('sigue al botón si la pantalla gira', (t) async {
      pantalla(t, 360, 640);
      await t.pumpWidget(conBoton(Alignment.topRight, (_) {}));
      await t.tap(find.byType(Boton));
      await t.pumpAndSettle();
      t.view.physicalSize = const Size(640, 360);
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byType(Menu<String>)).right,
        t.getRect(find.byType(Boton)).right.clamp(0, 632),
      );
    });

    testWidgets('se recorre y se elige con el teclado; Esc cierra', (t) async {
      final cierres = <String?>[];
      await t.pumpWidget(conBoton(Alignment.center, cierres.add));
      await t.tap(find.byType(Boton));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(cierres, ['eliminar']);
      await t.tap(find.byType(Boton));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(cierres, ['eliminar', null]);
    });

    test('pasa de 5 opciones a una hoja', () {
      expect(
        () => Menu(
          opciones: _opciones([..._categorias, 'Otra']),
          alElegir: (_) {},
        ),
        throwsAssertionError,
      );
    });
  });
}
