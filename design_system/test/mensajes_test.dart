import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

const _modal = Modal(
  icono: Iconos.advertencia,
  titulo: '¿Descartar los cambios?',
  texto: 'Perderás lo que escribiste de esta pieza.',
  aceptar: 'Descartar',
  cancelar: 'Seguir editando',
  peligro: true,
);

/// Un botón «Abrir» que hace algo con su contexto.
Widget _abrir(void Function(BuildContext context) alTocar) => en(
  Builder(
    builder: (context) =>
        Boton(texto: 'Abrir', alTocar: () => alTocar(context)),
  ),
);

void main() {
  testWidgets('Aviso: la acción se toca en 48 sin cambiar el alto', (t) async {
    var toques = 0;
    await t.pumpWidget(
      en(
        SizedBox(
          width: 354,
          child: Aviso(
            tipo: TipoDeAviso.advertencia,
            titulo: 'Falta el precio',
            descripcion: 'Agrégalo.',
            accion: 'Agregar precio',
            alTocarAccion: () => toques++,
          ),
        ),
      ),
    );
    // 16 + 24 + 4 + 20 + 4 + 42 + 16
    expect(t.getSize(find.byType(Aviso)).height, 126);
    expect(colorDelTexto(t, 'Falta el precio'), Colores.textoAdvertencia);
    await t.tap(find.text('Agregar precio'));
    expect(toques, 1);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('Aviso: sin descripción queda solo el título', (t) async {
    await t.pumpWidget(
      en(const SizedBox(width: 354, child: Aviso(titulo: 'Falta el precio'))),
    );
    // 16 + 24 + 16
    expect(t.getSize(find.byType(Aviso)).height, 56);
    expect(
      find.descendant(of: find.byType(Aviso), matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  group('Toast', () {
    testWidgets('mide 60 y desaparece solo a los 6 segundos', (t) async {
      pantalla(t, 402, 874);
      await t.pumpWidget(
        _abrir(
          (c) => mostrarToast(
            c,
            const Toast(mensaje: 'Pieza publicada', tipo: TipoDeToast.exito),
          ),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byType(Toast)),
        const Rect.fromLTWH(24, 874 - 24 - 60, 354, 60),
      );
      await t.pump(const Duration(milliseconds: 5500));
      expect(find.byType(Toast), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(find.byType(Toast), findsNothing);
    });

    testWidgets('la acción lo cierra; uno nuevo reemplaza al anterior', (
      t,
    ) async {
      var deshechos = 0;
      var numero = 0;
      await t.pumpWidget(
        _abrir(
          (c) => mostrarToast(
            c,
            Toast(
              mensaje: 'Archivada ${++numero}',
              accion: 'Deshacer',
              alTocarAccion: () => deshechos++,
            ),
          ),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(find.text('Archivada 1'), findsNothing);
      expect(find.text('Archivada 2'), findsOneWidget);
      await t.tap(find.text('Deshacer'));
      await t.pumpAndSettle();
      expect(deshechos, 1);
      expect(find.byType(Toast), findsNothing);
    });
  });

  testWidgets('Toast: con texto al 200 % la acción baja', (t) async {
    pantalla(t, 360, 640);
    for (final (texto, junto) in [(1.0, true), (2.0, false)]) {
      await t.pumpWidget(
        en(
          texto: texto,
          SizedBox(
            width: 312,
            child: Toast(
              mensaje: 'Borrador guardado',
              accion: 'Ver',
              alTocarAccion: () {},
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(
        t.getCenter(find.text('Ver')).dy ==
            t.getCenter(find.text('Borrador guardado')).dy,
        junto,
      );
    }
  });

  group('TooltipTelar', () {
    Widget tooltip(Alignment donde, {double texto = 1}) => en(
      texto: texto,
      Align(
        alignment: donde,
        child: const TooltipTelar(
          termino: 'Pasaporte cultural',
          texto: 'Registro de quién hizo la pieza, dónde y con qué materiales.',
          conTermino: false,
        ),
      ),
    );

    testWidgets('se abre al tocar, apunta al ícono y no se sale', (t) async {
      pantalla(t, 360, 640);
      for (final escala in [1.0, 2.0]) {
        for (final (donde, arriba) in [
          (Alignment.topLeft, false),
          (Alignment.topRight, false),
          (Alignment.center, true),
          (Alignment.bottomCenter, true),
          (Alignment.bottomRight, true),
        ]) {
          await t.pumpWidget(tooltip(donde, texto: escala));
          expect(find.byType(GloboDeTooltip), findsNothing);
          final icono = t.getRect(find.byType(Icono));
          await t.tap(find.byType(TooltipTelar));
          await t.pumpAndSettle();
          final globo = t.getRect(find.byType(GloboDeTooltip));
          final caso = '$donde al $escala';
          expect(globo.width, 260, reason: caso);
          expect(globo.left, greaterThanOrEqualTo(0), reason: caso);
          expect(globo.right, lessThanOrEqualTo(360), reason: caso);
          if (arriba) {
            expect(globo.bottom, icono.top - 8, reason: caso);
          } else {
            expect(globo.top, icono.bottom + 8, reason: caso);
          }
          final w = t.widget<GloboDeTooltip>(find.byType(GloboDeTooltip));
          expect(w.flechaAbajo, arriba, reason: caso);
          expect(globo.left + w.flecha, icono.center.dx, reason: caso);
          await t.tapAt(const Offset(2, 320));
          await t.pumpAndSettle();
          expect(find.byType(GloboDeTooltip), findsNothing, reason: caso);
        }
      }
    });

    testWidgets('anuncia el término', (t) async {
      await t.pumpWidget(tooltip(Alignment.center));
      expect(
        t.getSemantics(find.byType(TooltipTelar)),
        isSemantics(label: 'Ayuda: Pasaporte cultural', isButton: true),
      );
    });
  });

  group('Modal', () {
    testWidgets('dice si se aceptó, se canceló o se cerró sin decidir', (
      t,
    ) async {
      pantalla(t, 402, 874);
      final respuestas = <bool?>[];
      await t.pumpWidget(
        _abrir((c) async => respuestas.add(await mostrarModal(c, _modal))),
      );
      Future<void> responder(Future<void> Function() como) async {
        await t.tap(find.text('Abrir'));
        await t.pumpAndSettle();
        expect(t.getSize(find.byType(Modal)).width, 354);
        await como();
        await t.pumpAndSettle();
        expect(find.byType(Modal), findsNothing);
      }

      await responder(() => t.tap(find.text('Descartar')));
      await responder(() => t.tap(find.text('Seguir editando')));
      await responder(() => t.tapAt(const Offset(5, 5)));
      expect(respuestas, [true, false, null]);
    });

    testWidgets('acostado y con texto al 200 % se desplaza', (t) async {
      pantalla(t, 640, 320);
      await t.pumpWidget(
        en(
          texto: 2,
          Builder(
            builder: (c) =>
                Boton(texto: 'Abrir', alTocar: () => mostrarModal(c, _modal)),
          ),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.text('Seguir editando'));
      await t.pumpAndSettle();
      await t.tap(find.text('Seguir editando'));
      await t.pumpAndSettle();
      expect(find.byType(Modal), findsNothing);
    });
  });

  group('BottomSheetTelar', () {
    BottomSheetTelar hoja(BuildContext context) => BottomSheetTelar(
      titulo: 'Agregar fotos',
      descripcion: 'Elige de dónde.',
      contenido: Column(
        children: [
          FilaDeLista.conChevron(
            titulo: 'Tomar foto',
            descripcion: 'Ahora',
            icono: Iconos.camara,
            alTocar: () => Navigator.pop(context, 'camara'),
          ),
          FilaDeLista.conChevron(
            titulo: 'Elegir de la galería',
            descripcion: 'Las que tienes',
            icono: Iconos.imagen,
            alTocar: () => Navigator.pop(context, 'galeria'),
          ),
        ],
      ),
    );

    testWidgets('mide lo de Figma, elige y se cierra de tres formas', (
      t,
    ) async {
      pantalla(t, 402, 874);
      final respuestas = <String?>[];
      await t.pumpWidget(
        _abrir((c) async => respuestas.add(await mostrarBottomSheet(c, hoja))),
      );
      Future<void> responder(Future<void> Function() como) async {
        await t.tap(find.text('Abrir'));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.byType(BottomSheetTelar)),
          const Rect.fromLTWH(0, 874 - 303, 402, 303),
        );
        await como();
        await t.pumpAndSettle();
        expect(find.byType(BottomSheetTelar), findsNothing);
      }

      await responder(() => t.tap(find.text('Tomar foto')));
      await responder(() => t.tap(find.bySemanticsLabel('Cerrar').last));
      await responder(() => t.tapAt(const Offset(200, 100)));
      await responder(
        () => t.fling(find.text('Agregar fotos'), const Offset(0, 300), 1500),
      );
      expect(respuestas, ['camara', null, null, null]);
    });

    testWidgets('sin la X, se cierra con un botón de la hoja o tocando fuera', (
      t,
    ) async {
      pantalla(t, 402, 874);
      await t.pumpWidget(
        _abrir(
          (c) => mostrarBottomSheet<void>(
            c,
            (context) => BottomSheetTelar(
              titulo: '¿Cómo quieres agregar fotos?',
              conCerrar: false,
              principal: Boton(
                texto: 'Tomar foto',
                alTocar: () => Navigator.pop(context),
              ),
              secundario: Boton(
                texto: 'Cancelar',
                tipo: TipoDeBoton.secundario,
                alTocar: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      );
      for (final cerrar in [
        () => t.tap(find.text('Cancelar')),
        () => t.tapAt(const Offset(200, 100)),
      ]) {
        await t.tap(find.text('Abrir'));
        await t.pumpAndSettle();
        expect(find.byType(BottomSheetTelar), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomSheetTelar),
            matching: find.byType(Icono),
          ),
          findsNothing,
        );
        await cerrar();
        await t.pumpAndSettle();
        expect(find.byType(BottomSheetTelar), findsNothing);
      }
    });

    testWidgets('nunca se abre otra capa encima', (t) async {
      late BuildContext dentro;
      await t.pumpWidget(
        _abrir(
          (c) => mostrarBottomSheet<void>(c, (context) {
            dentro = context;
            return hoja(context);
          }),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(() => mostrarModal(dentro, _modal), throwsAssertionError);
    });

    test('los botones van en pareja', () {
      expect(
        () => BottomSheetTelar(
          titulo: 'a',
          contenido: const SizedBox(),
          principal: Boton(texto: 'b', alTocar: () {}),
        ),
        throwsAssertionError,
      );
    });
  });

  testWidgets('EstadoVacio: mide lo de Figma y no crece de más', (t) async {
    await t.pumpWidget(
      en(
        SizedBox(
          width: 700,
          child: EstadoVacio(
            icono: Iconos.pieza,
            titulo: 'Sin piezas',
            texto: 'Sube la primera.',
            boton: Boton(texto: 'Subir pieza', alTocar: () {}),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(Boton)), const Size(354, 52));
    expect(t.getSize(find.byType(EstadoVacio)).height, 280);
  });
}
