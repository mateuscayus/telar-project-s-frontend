import 'package:dev_panel/sistema.dart';
import 'package:dev_panel/src/dispositivos.dart';
import 'package:dev_panel/src/sistema_simulado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fotos = ['fotos/una.jpg', 'fotos/dos.jpg', 'fotos/tres.jpg'];

  late SistemaSimulado sistema;

  setUp(() {
    sistema = SistemaSimulado(
      nombreDeLaApp: 'Prueba',
      galeria: fotos,
      escena: 'fotos/escena.jpg',
    );
  });

  /// Toca un botón que hace [pedir] y devuelve dónde queda la respuesta.
  Future<List<T>> tocar<T>(
    WidgetTester t,
    Future<T> Function(BuildContext) pedir,
  ) async {
    final respuestas = <T>[];
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => respuestas.add(await pedir(c)),
            child: const Text('pedir'),
          ),
        ),
      ),
    );
    await t.tap(find.text('pedir'));
    await t.pumpAndSettle();
    return respuestas;
  }

  group('Galería', () {
    testWidgets('devuelve las marcadas, con las que ya venían', (t) async {
      final semantica = t.ensureSemantics();
      final respuestas = await tocar(
        t,
        (c) => sistema.elegirFotos(c, varias: true, elegidas: [fotos[1]]),
      );
      expect(find.text('1 seleccionada'), findsOneWidget);
      // La que ya venía elegida va primero.
      await t.tap(find.bySemanticsLabel('Foto 2'));
      await t.pump();
      expect(find.text('2 seleccionadas'), findsOneWidget);
      await t.tap(find.byTooltip('Agregar'));
      await t.pumpAndSettle();
      expect(respuestas.single, [fotos[1], fotos[0]]);
      semantica.dispose();
    });

    testWidgets('de a una, la segunda reemplaza a la primera', (t) async {
      final semantica = t.ensureSemantics();
      final respuestas = await tocar(t, sistema.elegirFotos);
      await t.tap(find.bySemanticsLabel('Foto 1'));
      await t.tap(find.bySemanticsLabel('Foto 3'));
      await t.pump();
      await t.tap(find.byTooltip('Agregar'));
      await t.pumpAndSettle();
      expect(respuestas.single, [fotos[2]]);
      semantica.dispose();
    });

    testWidgets('al cerrarla no devuelve nada', (t) async {
      final respuestas = await tocar(
        t,
        (c) => sistema.elegirFotos(c, elegidas: [fotos[0]]),
      );
      await t.tap(find.byTooltip('Cerrar'));
      await t.pumpAndSettle();
      expect(respuestas.single, isEmpty);
    });
  });

  group('Cámara', () {
    testWidgets('con permiso, la foto es la escena', (t) async {
      final semantica = t.ensureSemantics();
      final respuestas = await tocar(t, sistema.tomarFoto);
      await t.tap(find.text('Permitir'));
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Tomar foto'));
      await t.pumpAndSettle();
      expect(respuestas.single, 'fotos/escena.jpg');
      semantica.dispose();
    });

    testWidgets('sin permiso no se abre', (t) async {
      sistema.permisos[Permiso.camara]!.value = RespuestaDePermiso.denegado;
      expect(await tocar(t, sistema.tomarFoto), [null]);
      expect(find.text('Cancelar'), findsNothing);
    });
  });

  group('Cada sistema con lo suyo', () {
    for (final plataforma in Plataforma.values) {
      final android = plataforma == Plataforma.android;

      testWidgets('el permiso y su motivo, en ${plataforma.name}', (t) async {
        sistema.plataforma = plataforma;
        final respuestas = await tocar(
          t,
          (c) => sistema.pedirPermiso(
            c,
            Permiso.microfono,
            motivo: 'Para escucharte.',
          ),
        );
        expect(find.text('Para escucharte.'), findsOneWidget);
        expect(
          find.text(
            android
                ? '¿Permitir que Prueba acceda al micrófono?'
                : '“Prueba” quiere acceder al micrófono',
          ),
          findsOneWidget,
        );
        expect(find.byType(AlertDialog), android ? findsOne : findsNothing);
        await t.tap(find.text('Permitir'));
        await t.pumpAndSettle();
        expect(respuestas.single, isTrue);
      });
    }

    testWidgets('la galería de Android es de Material 3', (t) async {
      final semantica = t.ensureSemantics();
      sistema.plataforma = Plataforma.android;
      final respuestas = await tocar(
        t,
        (c) => sistema.elegirFotos(c, varias: true, elegidas: [fotos[1]]),
      );
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('Agregar (1)'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Foto 3'));
      await t.pumpAndSettle();
      expect(find.text('2 seleccionadas'), findsOneWidget);
      await t.tap(find.text('Agregar (2)'));
      await t.pumpAndSettle();
      expect(respuestas.single, [fotos[1], fotos[2]]);
      semantica.dispose();
    });
  });
}
