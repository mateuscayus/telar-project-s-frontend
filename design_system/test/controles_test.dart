import 'package:design_system/components/base/tocable.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

void main() {
  group('Boton', () {
    testWidgets('mide 52, lo que su texto o todo el ancho', (t) async {
      await t.pumpWidget(en(Boton(texto: 'Continuar', alTocar: () {})));
      expect(t.getSize(find.byType(Boton)).height, 52);
      expect(t.getSize(find.byType(Boton)).width, lessThan(400));
      await t.pumpWidget(
        en(
          SizedBox(
            width: 354,
            child: Boton(texto: 'Continuar', alTocar: () {}),
          ),
        ),
      );
      expect(t.getSize(find.byType(Boton)), const Size(354, 52));
    });

    testWidgets('ajustado deja 12 a cada lado del texto', (t) async {
      Future<double> aire({required bool ajustado}) async {
        await t.pumpWidget(
          en(Boton(texto: 'Continuar', ajustado: ajustado, alTocar: () {})),
        );
        await t.pumpAndSettle();
        return t.getRect(find.text('Continuar')).left -
            t.getRect(find.byType(Boton)).left;
      }

      expect(await aire(ajustado: false), 24);
      expect(await aire(ajustado: true), 12);
    });

    testWidgets('cada tipo y estado toma sus colores', (t) async {
      Future<void> revisar(
        TipoDeBoton tipo,
        Set<WidgetState> estados,
        Color? fondo,
        Color texto,
      ) async {
        await t.pumpWidget(
          en(
            EstadosDeMuestra(
              estados: estados,
              child: Boton(texto: 'Continuar', tipo: tipo, alTocar: () {}),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(decoracionDe(t, Boton).color, fondo, reason: '$tipo $estados');
        expect(colorDelTexto(t, 'Continuar'), texto, reason: '$tipo $estados');
      }

      const hover = {WidgetState.hovered};
      const presionado = {WidgetState.hovered, WidgetState.pressed};
      const apagado = {WidgetState.disabled};
      const claro = Colores.textoInverso;
      const oscuro = Colores.textoPrincipal;
      const gris = Colores.textoDeshabilitado;
      const p = TipoDeBoton.principal;
      const s = TipoDeBoton.secundario;
      const x = TipoDeBoton.peligro;
      await revisar(p, {}, Colores.fondoAccion, claro);
      await revisar(p, hover, Colores.fondoAccionHover, claro);
      await revisar(p, presionado, Colores.fondoAccionPresionado, claro);
      await revisar(p, apagado, Colores.fondoDeshabilitado, gris);
      await revisar(s, {}, Colores.fondoSuperficie, oscuro);
      await revisar(s, hover, Colores.fondoSuperficieHover, oscuro);
      await revisar(s, presionado, Colores.fondoHundido, oscuro);
      await revisar(s, apagado, null, gris);
      await revisar(x, {}, Colores.fondoPeligro, claro);
      await revisar(x, hover, Colores.fondoPeligroHover, claro);
      await revisar(x, presionado, Colores.fondoPeligroPresionado, claro);
    });

    testWidgets('responde al dedo, al mouse y al teclado', (t) async {
      var toques = 0;
      await t.pumpWidget(en(Boton(texto: 'Seguir', alTocar: () => toques++)));
      await t.tap(find.byType(Boton));
      expect(toques, 1);

      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(t.getCenter(find.byType(Boton)));
      await t.pumpAndSettle();
      expect(decoracionDe(t, Boton).color, Colores.fondoAccionHover);
      await mouse.down(t.getCenter(find.byType(Boton)));
      await t.pumpAndSettle(kPressTimeout);
      expect(decoracionDe(t, Boton).color, Colores.fondoAccionPresionado);
      await mouse.up();
      expect(toques, 2);

      expect(anillo, findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(anillo, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(toques, 3);
    });

    testWidgets('sin acción queda deshabilitado', (t) async {
      await t.pumpWidget(en(const Boton(texto: 'Seguir', alTocar: null)));
      expect(
        t.getSemantics(find.byType(Boton)),
        isSemantics(
          label: 'Seguir',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });

    testWidgets('solo ícono mide 52 × 52 y anuncia su etiqueta', (t) async {
      await t.pumpWidget(
        en(
          Boton.soloIcono(
            icono: Iconos.microfono,
            etiqueta: 'Dictar',
            alTocar: () {},
          ),
        ),
      );
      expect(t.getSize(find.byType(Boton)), const Size.square(52));
      expect(
        t.getSemantics(find.byType(Boton)),
        isSemantics(label: 'Dictar', isButton: true, hasTapAction: true),
      );
    });

    testWidgets('el texto de apoyo va debajo y no se toca', (t) async {
      var toques = 0;
      await t.pumpWidget(
        en(
          Boton(
            texto: 'Mejorar foto · 1 crédito',
            icono: Iconos.destellosIa,
            tipo: TipoDeBoton.secundario,
            textoDeApoyo: 'Tienes 5 créditos de IA',
            alTocar: () => toques++,
          ),
        ),
      );
      expect(t.getSize(find.byType(Boton)).height, 80);
      await t.tap(find.text('Tienes 5 créditos de IA'));
      expect(toques, 0);
    });

    test('el texto de apoyo solo va en el que tiene borde', () {
      expect(
        () => Boton(texto: 'a', textoDeApoyo: 'b', alTocar: () {}),
        throwsAssertionError,
      );
    });
  });

  group('BadgeTelar', () {
    testWidgets('los de estado siempre llevan ícono; el neutro elige', (
      t,
    ) async {
      for (final tipo in TipoDeBadge.values) {
        await t.pumpWidget(en(BadgeTelar('Falta el precio', tipo: tipo)));
        expect(
          find.byType(Icono),
          tipo == TipoDeBadge.neutro ? findsNothing : findsOneWidget,
        );
        expect(t.getSize(find.byType(BadgeTelar)).height, 28);
      }
      await t.pumpWidget(
        en(const BadgeTelar('Pieza única', icono: Iconos.pieza)),
      );
      expect(find.byType(Icono), findsOneWidget);
      expect(
        () => BadgeTelar('a', tipo: TipoDeBadge.ia, icono: Iconos.pieza),
        throwsAssertionError,
      );
    });
  });

  group('CheckboxTelar', () {
    testWidgets('se marca tocando el texto y anuncia su estado', (t) async {
      await t.pumpWidget(
        en(
          ConValor(
            false,
            (v, cambiar) => CheckboxTelar(
              texto: 'Lana de alpaca',
              marcado: v,
              alCambiar: cambiar,
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(CheckboxTelar)).height, 48);
      expect(find.byType(Icono), findsNothing);
      await t.tap(find.text('Lana de alpaca'));
      await t.pump();
      expect(find.byType(Icono), findsOneWidget);
      expect(
        t.getSemantics(find.byType(CheckboxTelar)),
        isSemantics(
          label: 'Lana de alpaca',
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('el error cambia el borde, o el fondo si está marcado', (
      t,
    ) async {
      Future<BoxDecoration> con({required bool marcado}) async {
        await t.pumpWidget(
          en(
            CheckboxTelar(
              texto: 'Lana',
              marcado: marcado,
              error: true,
              alCambiar: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        return decoracionDe(t, CheckboxTelar);
      }

      final vacio = await con(marcado: false);
      expect(vacio.border!.top.color, Colores.bordeError);
      expect(vacio.border!.top.width, 2);
      expect((await con(marcado: true)).color, Colores.fondoErrorFuerte);
    });

    testWidgets('sin texto conserva la zona de toque y el anuncio', (t) async {
      await t.pumpWidget(
        en(
          CheckboxTelar(
            texto: 'Lana',
            marcado: true,
            conTexto: false,
            alCambiar: (_) {},
          ),
        ),
      );
      expect(t.getSize(find.byType(CheckboxTelar)), const Size.square(48));
      expect(find.bySemanticsLabel('Lana'), findsOneWidget);
    });
  });

  testWidgets('RadioTelar: se elige uno solo del grupo', (t) async {
    const opciones = ['Pieza única', 'En serie', 'Por encargo'];
    await t.pumpWidget(
      en(
        ConValor<String?>(
          null,
          (elegida, elegir) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final o in opciones)
                RadioTelar(
                  texto: o,
                  marcado: o == elegida,
                  alElegir: () => elegir(o),
                ),
            ],
          ),
        ),
      ),
    );
    for (final elegida in ['En serie', 'Por encargo']) {
      await t.tap(find.text(elegida));
      await t.pump();
      for (final o in opciones) {
        expect(
          t.getSemantics(find.widgetWithText(RadioTelar, o)),
          isSemantics(
            label: o,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: o == elegida,
          ),
        );
      }
    }
  });

  group('El cambio de opción', () {
    Widget radios() => en(
      ConValor(
        'Voz',
        (elegida, elegir) => Column(
          children: [
            for (final o in ['Voz', 'Chat'])
              RadioTelar(
                key: ValueKey(o),
                texto: o,
                marcado: o == elegida,
                alElegir: () => elegir(o),
              ),
          ],
        ),
      ),
    );
    Color? fondo(WidgetTester t, String o) =>
        (t
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byKey(ValueKey(o)),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;

    testWidgets('uno se va mientras el otro aparece, en 200 ms', (t) async {
      await t.pumpWidget(radios());
      await t.tap(find.text('Chat'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      for (final o in ['Voz', 'Chat']) {
        expect(
          fondo(t, o),
          isNot(anyOf(Colores.fondoAccion, Colores.fondoSuperficie)),
          reason: o,
        );
      }
      await t.pump(const Duration(milliseconds: 110));
      expect(fondo(t, 'Voz'), Colores.fondoSuperficie);
      expect(fondo(t, 'Chat'), Colores.fondoAccion);
    });

    testWidgets('es directo si el teléfono pide menos movimiento', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await t.pumpWidget(radios());
      await t.tap(find.text('Chat'));
      await t.pump();
      await t.pump();
      expect(fondo(t, 'Voz'), Colores.fondoSuperficie);
      expect(fondo(t, 'Chat'), Colores.fondoAccion);
    });
  });

  testWidgets('SwitchTelar: cambia al tocar cualquier parte', (t) async {
    await t.pumpWidget(
      en(
        SizedBox(
          width: 300,
          child: ConValor(
            false,
            (v, cambiar) => SwitchTelar(
              texto: 'Mostrar el precio',
              activo: v,
              alCambiar: cambiar,
            ),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(SwitchTelar)), const Size(300, 48));
    await t.tap(find.text('Mostrar el precio'));
    await t.pumpAndSettle();
    expect(
      t.getSemantics(find.byType(SwitchTelar)),
      isSemantics(
        label: 'Mostrar el precio',
        hasToggledState: true,
        isToggled: true,
      ),
    );
  });

  testWidgets('ChipTelar: el elegido se pone negro y con check', (t) async {
    await t.pumpWidget(
      en(
        ConValor(
          false,
          (v, cambiar) => ChipTelar(
            texto: 'Telar de cintura',
            elegido: v,
            alCambiar: cambiar,
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(ChipTelar)).height, 48);
    expect(decoracionDe(t, ChipTelar).color, Colores.fondoSuperficie);
    await t.tap(find.byType(ChipTelar));
    await t.pumpAndSettle();
    expect(decoracionDe(t, ChipTelar).color, Colores.fondoAccion);
    expect(find.byType(Icono), findsOneWidget);
    expect(
      t.getSemantics(find.byType(ChipTelar)),
      isSemantics(label: 'Telar de cintura', isSelected: true, isButton: true),
    );
  });
}
