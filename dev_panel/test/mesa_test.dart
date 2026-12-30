import 'package:dev_panel/dev_panel.dart';
import 'package:dev_panel/src/piezas.dart';
import 'package:dev_panel/src/teclado.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MediaQueryData medio;
  late Entorno entorno;

  Widget mesa([
    Map<String, String> url = const {},
    List<SeccionDePanel> secciones = const [],
    double? giraDesde,
  ]) => MesaRevision(
    key: UniqueKey(),
    titulo: 'Prueba',
    url: url,
    secciones: secciones,
    giraDesde: giraDesde,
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

  testWidgets('con giraDesde, los teléfonos quedan en vertical', (t) async {
    ventana(t, const Size(1280, 800));
    for (final (d, postura, gira) in [
      ('iphone-17', 'fija', false),
      ('galaxy-z-fold-8-ultra', 'cerrado', false),
      ('galaxy-z-fold-8-ultra', 'abierto', true),
      ('iphone-duo', 'abierto', true),
      ('ipad-mini', 'fija', true),
    ]) {
      final url = {'d': d, 'postura': postura};
      await t.pumpWidget(mesa({...url, 'giro': 'horizontal'}, [], 600));
      await t.pump();
      final girado = medio.size;
      await t.pumpWidget(mesa(url, [], 600));
      await t.pump();
      expect(girado != medio.size, gira, reason: '$d $postura');
    }

    // El panel tampoco deja girarlo.
    await t.pumpWidget(mesa({'panel': 'equipo'}, [], 600));
    await t.pump();
    await t.ensureVisible(find.text('Horizontal'));
    await t.tap(find.text('Horizontal'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(medio.size, const Size(402, 874));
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
    // Sube de a poco, y la pantalla se achica con él.
    await t.pump(const Duration(milliseconds: 140));
    expect(medio.viewInsets.bottom, inExclusiveRange(20, 273));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 293);
    expect(medio.padding.bottom, 0);
    // El teclado se ve, pegado al borde de abajo del equipo.
    final tecla = t.getRect(find.text('q'));
    expect(find.text('q').hitTestable(), findsOneWidget);
    final campo = t.getRect(find.byType(TextField));
    expect(tecla.top, greaterThan(campo.bottom));
    expect(t.getSize(find.byType(TecladoSimulado)), const Size(402, 293));

    // Perder y recuperar el foco en el mismo cuadro no lo cierra.
    final foco = FocusManager.instance.primaryFocus!;
    foco.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) => foco.requestFocus());
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(medio.viewInsets.bottom, 293);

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

  testWidgets('las teclas del teclado simulado escriben en el campo', (
    t,
  ) async {
    ventana(t, const Size(1280, 1000));
    await t.pumpWidget(mesa());
    final campo = find.byType(TextField);
    await t.tap(campo);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    String escrito() =>
        t.widget<EditableText>(find.byType(EditableText)).controller.text;

    for (final tecla in ['h', 'o', 'l', 'a', '123', '!', 'ABC']) {
      await t.tap(find.text(tecla));
      await t.pumpAndSettle();
    }
    expect(escrito(), 'hola!');
    await t.tap(find.byIcon(Icons.backspace_outlined));
    await t.pumpAndSettle();
    expect(escrito(), 'hola');
    expect(find.byType(TecladoSimulado), findsOneWidget);

    // Enter termina, y el teclado se guarda.
    await t.tap(find.byIcon(Icons.keyboard_return));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(find.byType(TecladoSimulado), findsNothing);
  });

  testWidgets('en Android el teclado es el de Material 3, y escribe', (
    t,
  ) async {
    ventana(t, const Size(1280, 1000));
    await t.pumpWidget(mesa({'d': 'galaxy-s26'}));
    await t.tap(find.byType(TextField));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    // El alto del kit, con la barra de gestos.
    expect(medio.viewInsets.bottom, 338);
    for (final tecla in ['s', 'i', ',', '?123', '1', 'ABC', '.']) {
      await t.tap(find.text(tecla));
      await t.pumpAndSettle();
    }
    expect(
      t.widget<EditableText>(find.byType(EditableText)).controller.text,
      'si,1.',
    );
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

  testWidgets('las barras del equipo toman el color que pide la app', (
    t,
  ) async {
    ventana(t, const Size(1280, 1000));
    final estilo = ValueNotifier(SystemUiOverlayStyle.dark);
    await t.pumpWidget(
      MesaRevision(
        titulo: 'Prueba',
        app: (_, _) => ValueListenableBuilder(
          valueListenable: estilo,
          builder: (_, valor, _) => AnnotatedRegion(
            value: valor,
            child: const ColoredBox(
              color: Colors.grey,
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Color? reloj() => t.widget<Text>(find.text('9:41')).style!.color;
    expect(reloj(), Colors.black);
    estilo.value = SystemUiOverlayStyle.light;
    await t.pumpAndSettle();
    expect(reloj(), Colors.white);
  });

  testWidgets('el reloj va a la izquierda de la isla, o al medio sin ella', (
    t,
  ) async {
    ventana(t, const Size(1280, 1000));
    for (final (d, corrido) in const [
      ('iphone-17', true),
      ('iphone-se-3', false),
    ]) {
      await t.pumpWidget(mesa({'d': d}));
      await t.pumpAndSettle();
      final reloj = t.getCenter(find.text('9:41')).dx;
      final medioDeLaPantalla = t.getCenter(find.byType(Scaffold).last).dx;
      expect(
        reloj,
        corrido
            ? lessThan(medioDeLaPantalla - 100)
            : moreOrLessEquals(medioDeLaPantalla, epsilon: 1),
        reason: d,
      );
    }
  });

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
