import 'dart:io';

import 'package:dev_panel/dev_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/app/estados.dart';
import 'package:prototype/main.dart';

void main() {
  setUp(() {
    Estados.carga.value = Carga.listo;
    Estados.textos.value = Textos.normales;
  });

  Future<void> abrir(
    WidgetTester t, [
    Map<String, String> url = const {},
  ]) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 1000);
    addTearDown(t.view.reset);
    await t.pumpWidget(Prototipo(key: UniqueKey(), url: url));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tocar(WidgetTester t, String texto) async {
    final boton = find.text(texto);
    await t.ensureVisible(boton);
    await t.pumpAndSettle();
    await t.tap(boton);
    await t.pumpAndSettle();
  }

  testWidgets('nada se desborda en los extremos, con texto al 200 %', (
    t,
  ) async {
    for (final d in ['galaxy-s26', 'iphone-se-3', 'ipad-pro-13']) {
      for (final giro in Giro.values) {
        for (final modo in ['claro', 'oscuro']) {
          for (final carga in Carga.values) {
            await abrir(t, {
              'd': d,
              'giro': giro.name,
              'modo': modo,
              'texto': '200',
              'textos': 'largos',
              'carga': carga.name,
            });
            expect(t.takeException(), isNull, reason: '$d $giro $carga');
          }
        }
      }
    }
  });

  testWidgets('reintentar vuelve al contenido', (t) async {
    await abrir(t, {'carga': 'error'});
    await tocar(t, 'Reintentar');
    expect(find.text('Texto de ejemplo.'), findsOneWidget);
  });

  for (final equipo in ['iphone-17', 'android']) {
    testWidgets('el permiso se pregunta una sola vez en $equipo', (t) async {
      await abrir(t, {'d': equipo});
      await tocar(t, 'Permiso: Cámara');
      await tocar(t, 'No permitir');
      expect(find.text('Cámara: denegado'), findsOneWidget);
      await tocar(t, 'Tomar foto');
      expect(find.text('No permitir'), findsNothing);
      expect(find.text('Sin foto'), findsOneWidget);
    });

    testWidgets('las simulaciones abren y devuelven algo en $equipo', (
      t,
    ) async {
      await abrir(t, {'d': equipo, 'camara': 'permitido'});
      await tocar(t, 'Tomar foto');
      await t.tap(find.bySemanticsLabel('Tomar foto').last);
      await t.pumpAndSettle();
      expect(find.text('foto-de-la-camara.jpg'), findsOneWidget);

      await tocar(t, 'Elegir archivos');
      await tocar(t, 'foto-01.jpg');
      await tocar(t, 'audio.m4a');
      await tocar(t, 'Abrir');
      expect(find.text('foto-01.jpg, audio.m4a'), findsOneWidget);

      await tocar(t, 'Compartir');
      await tocar(t, 'Copiar');
      expect(find.text('Copiar'), findsNothing);

      await tocar(t, 'Abrir enlace');
      expect(find.textContaining('Navegador simulado'), findsOneWidget);
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();

      await tocar(t, 'Abrir otra pantalla');
      expect(find.text('La navegación funciona.'), findsOneWidget);
    });
  }

  test('la app no depende del panel', () {
    final permitido = "import 'package:dev_panel/sistema.dart';";
    for (final f in Directory('lib/app').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final linea in f.readAsLinesSync()) {
        final delPanel =
            linea.contains('package:dev_panel') || linea.contains('/dev/');
        if (linea.startsWith('import') && delPanel) {
          expect(linea, permitido, reason: f.path);
        }
      }
    }
  });
}
