import 'package:dev_panel/dev_panel.dart';
import 'package:dev_panel/src/piezas.dart';
import 'package:dev_panel/src/teclado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MediaQueryData medio;
  late Entorno entorno;

  Widget mesa([
    Map<String, String> url = const {},
    List<SeccionDePanel> secciones = const [],
  ]) => MesaRevision(
    key: UniqueKey(),
    titulo: 'Prueba',
    url: url,
    secciones: secciones,
    app: (_, e) {
      entorno = e;
      return MaterialApp(
        navigatorObservers: e.observadores,
        routes: {
          '/': (context) {
            medio = MediaQuery.of(context);
            return Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    const TextField(),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/dos'),
                      child: const Text('ir'),
                    ),
                  ],
                ),
              ),
            );
          },
          '/dos': (_) => const Scaffold(body: Text('segunda')),
        },
      );
    },
  );

  void ventana(WidgetTester t, Size s) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = s;
    addTearDown(t.view.reset);
  }

  testWidgets('todos los equipos se dibujan y miden lo suyo', (t) async {
    ventana(t, const Size(1280, 800));
    for (final d in dispositivos) {
      for (final postura in d.posturas) {
        for (final giro in Giro.values) {
          for (final barra in BarraAndroid.values) {
            await t.pumpWidget(
              mesa({
                'd': d.id,
                'postura': postura.name,
                'giro': giro.name,
                'barra': barra.name,
                'areas': 'si',
              }),
            );
            await t.pump();
            final p = d.pantalla(postura, giro, barra: barra);
            expect(medio.size, p.tamano, reason: d.id);
            expect(medio.viewPadding, p.areas, reason: d.id);
            expect(entorno.plataforma, d.plataforma.target);
            expect(t.takeException(), isNull, reason: d.id);
          }
        }
      }
    }
  });

  testWidgets('el panel cambia equipo y texto sin cerrar la pantalla', (
    t,
  ) async {
    ventana(t, const Size(1280, 800));
    await t.pumpWidget(mesa());
    await t.tap(find.text('ir'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.tune));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Galaxy S26'));
    await t.pumpAndSettle();
    expect(find.text('segunda'), findsOneWidget);
    expect(entorno.plataforma, TargetPlatform.android);

    await t.tap(find.text('Cuenta'));
    await t.pumpAndSettle();
    await t.tap(find.text('200 %'));
    await t.pumpAndSettle();
    expect(medio.textScaler.scale(10), 20);
    expect(find.text('segunda'), findsOneWidget);
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(find.text('Permisos'), findsNothing);
  });

  testWidgets('cada equipo lleva el logo de su sistema', (t) async {
    ventana(t, const Size(1280, 800));
    await t.pumpWidget(mesa({'panel': 'equipo'}));
    await t.pump();
    for (final d in dispositivos) {
      final boton = find.widgetWithText(BotonDeDispositivo, d.nombre);
      final logo = d.plataforma == Plataforma.ios ? Icons.apple : Icons.android;
      expect(
        find.descendant(of: boton, matching: find.byIcon(logo)),
        findsOneWidget,
        reason: d.id,
      );
    }
  });

  testWidgets('cada pantalla muestra solo sus controles', (t) async {
    ventana(t, const Size(1280, 800));
    final valor = ValueNotifier(false);
    await t.pumpWidget(
      mesa(
        {'panel': 'pantalla', 'x': 'true'},
        [
          SeccionDePanel(
            titulo: 'De la primera',
            pantallas: const {'/'},
            controles: [
              ControlDePanel(
                id: 'x',
                nombre: 'X',
                valor: valor,
                opciones: const {false: 'No', true: 'Sí'},
              ),
            ],
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(valor.value, isTrue, reason: 'lo fija la URL');
    expect(find.text('De la primera'), findsOneWidget);
    await t.tap(find.text('No'));
    expect(valor.value, isFalse);
    await t.tap(find.text('ir'));
    await t.pumpAndSettle();
    expect(find.text('De la primera'), findsNothing);
    expect(find.text('Sin controles'), findsOneWidget);
  });

  testWidgets('el teclado simulado achica la pantalla, solo en táctil', (
    t,
  ) async {
    ventana(t, const Size(1280, 1000));
    await t.pumpWidget(mesa());
    await t.tap(find.byType(TextField));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 294);
    expect(medio.padding.bottom, 0);
    // El teclado se ve, pegado al borde de abajo del equipo.
    final tecla = t.getRect(find.text('espacio'));
    final campo = t.getRect(find.byType(TextField));
    expect(tecla.top, greaterThan(campo.bottom));
    expect(find.text('espacio').hitTestable(), findsNothing);
    expect(t.getSize(find.byType(TecladoSimulado)), const Size(402, 294));

    // Perder y recuperar el foco en el mismo cuadro no lo cierra.
    final foco = FocusManager.instance.primaryFocus!;
    foco.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) => foco.requestFocus());
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 294);

    foco.unfocus();
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 0);

    await t.pumpWidget(mesa({'entrada': 'mouse'}));
    await t.tap(find.byType(TextField));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 0);
  });

  testWidgets(
    'un teléfono abre sin marco, con su tamaño real',
    (t) async {
      ventana(t, const Size(390, 700));
      await t.pumpWidget(mesa());
      await t.pumpAndSettle();
      expect(medio.size, const Size(390, 700));
      await t.pumpWidget(mesa({'marco': 'si'}));
      await t.pumpAndSettle();
      expect(medio.size, const Size(402, 874));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('una computadora angosta mantiene el marco', (t) async {
    ventana(t, const Size(390, 700));
    await t.pumpWidget(mesa());
    await t.pumpAndSettle();
    expect(medio.size, const Size(402, 874));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('la burbuja se arrastra y no sale de la ventana', (t) async {
    ventana(t, const Size(1280, 800));
    await t.pumpWidget(mesa());
    await t.drag(find.byIcon(Icons.tune), const Offset(-5000, -5000));
    await t.pumpAndSettle();
    final caja = t.getRect(find.byIcon(Icons.tune));
    expect(caja.left, greaterThanOrEqualTo(16));
    expect(caja.top, greaterThanOrEqualTo(16));
  });
}
