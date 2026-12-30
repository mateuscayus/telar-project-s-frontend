import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:dev_panel/dev_panel.dart' hide Pantalla;
import 'package:dev_panel/src/teclado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/app/datos.dart';
import 'package:prototype/app/estados.dart';
import 'package:prototype/app/pantallas/fotos/estilos.dart';
import 'package:prototype/app/pantallas/perfil/cabecera.dart';
import 'package:prototype/app/pantallas/perfil/fotos.dart';
import 'package:prototype/app/piezas/adjuntar.dart';
import 'package:prototype/app/piezas/avance.dart';
import 'package:prototype/app/piezas/pantalla.dart';
import 'package:prototype/app/piezas/comparador.dart';
import 'package:prototype/app/piezas/con_pie.dart';
import 'package:prototype/app/piezas/imagen.dart';
import 'package:prototype/app/recorridos.dart';
import 'package:prototype/app/rutas.dart';
import 'package:prototype/main.dart';

void main() {
  setUp(() => Estados.flujo.value = Flujo.perfil);

  Future<void> abrir(
    WidgetTester t, {
    Flujo flujo = Flujo.perfil,
    Map<String, String> url = const {},
    String? ruta,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 1000);
    addTearDown(t.view.reset);
    // Directo, para probar también los flujos ocultos.
    Estados.flujo.value = flujo;
    await t.pumpWidget(
      Prototipo(
        key: UniqueKey(),
        url: {'d': 'iphone-17', 'flujo': flujo.name, ...url},
      ),
    );
    await t.pump();
    if (ruta != null) {
      Recorridos.preparar(ruta);
      t
          .state<NavigatorState>(
            find.descendant(
              of: find.byType(MaterialApp).last,
              matching: find.byType(Navigator),
            ),
          )
          .pushNamed(ruta);
      await t.pump();
    }
    await t.pump(const Duration(seconds: 1));
  }

  /// Las ondas de la IA no paran nunca: se avanza por tiempo, no hasta que
  /// todo quede quieto.
  Future<void> esperar(WidgetTester t, [int segundos = 1]) async {
    for (var i = 0; i < segundos * 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tocar(WidgetTester t, String texto) async {
    final boton = find.text(texto).hitTestable();
    if (boton.evaluate().isEmpty) {
      await t.ensureVisible(find.text(texto).last);
      await esperar(t);
    }
    await t.tap(find.text(texto).hitTestable().last);
    await esperar(t);
  }

  for (final (d, giros) in const [
    ('galaxy-s26', [Giro.vertical]),
    ('iphone-se-3', [Giro.vertical]),
    ('iphone-duo', Giro.values),
    ('ipad-pro-13', Giro.values),
  ]) {
    for (final giro in giros) {
      testWidgets('nada se desborda en $d ${giro.name}, con texto al 200 %', (
        t,
      ) async {
        for (final ruta in Recorridos.pantallas.keys) {
          await abrir(
            t,
            flujo: Flujo.deRuta(ruta)!,
            url: {
              'd': d,
              'postura': 'abierto',
              'giro': giro.name,
              'texto': '200',
            },
            ruta: ruta,
          );
          expect(t.takeException(), isNull, reason: ruta);
        }
        // Se van las esperas de la última pantalla.
        await t.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('Crea tu perfil: por voz, con fotos y una corrección', (t) async {
    await abrir(t, url: {'microfono': 'permitido'});
    await tocar(t, 'Empezar');
    await tocar(t, 'Empezar');
    await esperar(t, 60);
    await tocar(t, 'Sí, subir fotos');
    await t.tap(find.byTooltip('Agregar'));
    await esperar(t);
    expect(find.textContaining('Puedes agregar hasta 10.'), findsOneWidget);
    await tocar(t, 'Continuar');
    await esperar(t, 12);
    expect(find.text('Vista previa'), findsOneWidget);
    expect(find.text('Tienes 10 créditos de IA'), findsOneWidget);

    await tocar(t, 'Corregir con la IA · 1 crédito');
    await esperar(t, 40);
    expect(find.text('Tienes 9 créditos de IA'), findsOneWidget);
    await tocar(t, 'Ver historia actualizada');
    expect(find.text('Actualizado').hitTestable(), findsOneWidget);
    await tocar(t, 'Se ve bien, publicar');
    expect(find.text('Perfil publicado'), findsOneWidget);
    await tocar(t, 'Ver mi perfil');
    expect(find.text('Crea tu\nperfil'), findsOneWidget);
  });

  testWidgets('sin permiso para el micrófono, queda elegido el chat', (
    t,
  ) async {
    await abrir(t, url: {'microfono': 'denegado'});
    await tocar(t, 'Empezar');
    await tocar(t, 'Empezar');
    expect(Estados.perfil.modo, Modo.chat);
    expect(find.text('Por chat'), findsOneWidget);
  });

  testWidgets('el chat: vacío, se toca, se escribe y se envía', (t) async {
    await abrir(t, ruta: Rutas.perfilChat);
    await esperar(t);
    expect(find.text('Habla con Telar IA'), findsOneWidget);
    final campo = find.byType(TextField);
    final teclado = find.byType(TecladoSimulado);
    String escrito() => t.widget<TextField>(campo).controller!.text;
    expect(escrito(), isEmpty);
    expect(teclado, findsNothing);
    expect(t.getSize(campo).height, 44);

    // Vacío no se envía.
    await t.tap(find.bySemanticsLabel('Enviar'));
    await esperar(t, 2);
    expect(find.text('Habla con Telar IA'), findsOneWidget);

    await t.tap(campo);
    await esperar(t);
    expect(t.getRect(campo).bottom, lessThan(t.getRect(teclado).top));
    // La primera sale en mayúscula.
    for (final tecla in ['T', 'e', 'j', 'o']) {
      await t.tap(find.text(tecla));
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(escrito(), 'Tejo');

    // Con más texto, el campo crece.
    const respuesta = 'Tejo en telar de cintura, con lana que hilo en casa.';
    await t.enterText(campo, respuesta);
    await esperar(t);
    expect(t.getSize(campo).height, greaterThan(44));

    await t.tap(find.bySemanticsLabel('Enviar'));
    await esperar(t, 6);
    expect(find.text(respuesta), findsOneWidget);
    expect(find.text('Habla con Telar IA'), findsNothing);
    expect(teclado, findsOneWidget);
    expect(escrito(), isEmpty);
    expect(t.getSize(campo).height, 44);
  });

  testWidgets('en tablet, los globos se alargan y las opciones se centran', (
    t,
  ) async {
    const larga =
        'Tejo en telar de cintura, con lana de alpaca que hilo en mi casa.';
    Future<double> globo(String d) async {
      await abrir(t, url: {'d': d}, ruta: Rutas.perfilChat);
      await t.enterText(find.byType(TextField), larga);
      await t.pump();
      await t.tap(find.bySemanticsLabel('Enviar'));
      await esperar(t, 6);
      final ancho = t.getSize(find.text(larga)).width;
      await t.pumpWidget(const SizedBox());
      return ancho;
    }

    expect(await globo('iphone-17'), lessThanOrEqualTo(288));
    expect(await globo('ipad-pro-13'), greaterThan(500));

    await abrir(t, url: {'d': 'ipad-pro-13'}, ruta: Rutas.perfilModo);
    double alto(String texto) => t.getCenter(find.text(texto)).dy;
    final empezar = alto('Empezar');
    expect(alto('Por voz'), greaterThan(empezar * 0.4));
    expect(alto('Por voz'), lessThan(empezar * 0.65));
  });

  testWidgets('en tablet, el antes y después llena el alto y es cuadrado', (
    t,
  ) async {
    for (final giro in ['vertical', 'horizontal']) {
      await abrir(
        t,
        url: {'d': 'ipad-pro-13', 'giro': giro},
        ruta: Rutas.fotosResultado,
      );
      final foto = t.getSize(
        find
            .descendant(
              of: find.byType(Comparador),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(foto.width, moreOrLessEquals(foto.height, epsilon: 0.5));
      // Antes no pasaba del 46 % del alto.
      expect(foto.height, greaterThan(700));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('el saldo va centrado con el botón que gasta el crédito', (
    t,
  ) async {
    for (final d in ['iphone-17', 'ipad-pro-13']) {
      for (final (ruta, boton) in [
        (Rutas.perfilVista, 'Corregir con la IA · 1 crédito'),
        (Rutas.fotosPaso, 'Mejorar iluminación · 1 crédito'),
      ]) {
        await abrir(t, url: {'d': d}, ruta: ruta, flujo: Flujo.deRuta(ruta)!);
        final gasta = t.getRect(find.widgetWithText(Boton, boton));
        final saldo = t.getRect(find.text('Tienes 10 créditos de IA'));
        expect(saldo.center.dx, moreOrLessEquals(gasta.center.dx, epsilon: 1));
        expect(saldo.top, inInclusiveRange(gasta.bottom, gasta.bottom + 16));
        await t.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('en estilos, la foto va arriba y el texto abajo en todo giro', (
    t,
  ) async {
    for (final giro in ['vertical', 'horizontal']) {
      await abrir(
        t,
        url: {'d': 'galaxy-tab-s12-ultra', 'giro': giro},
        ruta: Rutas.fotosEstilos,
        flujo: Flujo.fotos,
      );
      final pantalla = t.getRect(find.byType(PantallaDeEstilos));
      final nombre = t.getCenter(find.text('Catálogo'));
      expect(nombre.dx, moreOrLessEquals(pantalla.center.dx, epsilon: 1));
      expect(nombre.dy, greaterThan(pantalla.top + pantalla.height * 0.7));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('en tablet, el título va arriba y lo que es poco al centro', (
    t,
  ) async {
    Future<void> ir(String ruta) => abrir(
      t,
      url: {'d': 'ipad-pro-13'},
      ruta: ruta,
      flujo: Flujo.deRuta(ruta)!,
    );
    for (final (ruta, opciones) in [
      (Rutas.perfilModo, find.text('Por voz')),
      (Rutas.fotosPaso, find.text('Original')),
      (Rutas.fotosReferencias, find.byType(CuadriculaDeFotos)),
      (Rutas.fotosDescribir, find.byType(TextField)),
      (Rutas.fotosEntendido, find.text('Luz suave y pareja')),
      (Rutas.perfilFotos, find.byType(ZonaParaAdjuntar)),
    ]) {
      await ir(ruta);
      final pantalla = t.getRect(find.byType(Pantalla));
      final foto = find.byType(CabeceraDeFoto);
      final arriba = foto.evaluate().isEmpty
          ? pantalla.top
          : t.getRect(foto).bottom;
      final titulo = t.getRect(find.byType(Encabezado));
      expect(titulo.top - arriba, lessThan(120), reason: ruta);
      final alto = t.getCenter(opciones).dy - pantalla.top;
      expect(alto / pantalla.height, inInclusiveRange(0.3, 0.7), reason: ruta);
      await t.pumpWidget(const SizedBox());
    }
    for (final ruta in [Rutas.fotosTuReferencia, Rutas.fotosSinCambios]) {
      await ir(ruta);
      final foto = t.getSize(find.byType(AspectRatio).first);
      expect(foto.width, moreOrLessEquals(foto.height, epsilon: 0.5));
      expect(foto.height, greaterThan(700), reason: ruta);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'en tablet, al escribir la descripción el campo queda a la vista',
    (t) async {
      for (final d in ['ipad-pro-13', 'ipad-mini', 'galaxy-tab-a11']) {
        for (final giro in ['vertical', 'horizontal']) {
          await abrir(
            t,
            url: {'d': d, 'giro': giro},
            ruta: Rutas.fotosDescribir,
            flujo: Flujo.fotos,
          );
          await t.tap(find.byType(TextField));
          await esperar(t, 2);
          final campo = t.getRect(find.byType(TextField));
          final teclado = t.getRect(find.byType(TecladoSimulado));
          // Al menos donde se empieza a escribir.
          expect(campo.top + 48, lessThan(teclado.top), reason: '$d $giro');
          await t.pumpWidget(const SizedBox());
        }
      }
    },
  );

  testWidgets('por voz, lo que se dice aparece palabra por palabra', (t) async {
    final semantica = t.ensureSemantics();
    await abrir(t, ruta: Rutas.perfilVoz);
    final turno = Guiones.perfilPorVoz.first;

    // El lector de pantalla la lee entera aunque todavía se esté diciendo.
    expect(find.bySemanticsLabel(turno.ia), findsOneWidget);
    await esperar(t, 2);
    expect(find.text('Escuchando…'), findsOneWidget);
    expect(find.text(turno.respuesta), findsNothing);

    // Primero está solo en la medida del globo; al final, también escrita.
    var alInicio = 0;
    for (var i = 0; i < 40 && alInicio == 0; i++) {
      await t.pump(const Duration(milliseconds: 100));
      alInicio = find.text(turno.respuesta).evaluate().length;
    }
    expect(alInicio, 1);
    await esperar(t, 3);
    expect(find.text(turno.respuesta), findsNWidgets(2));

    await esperar(t, 2);
    expect(find.text('Pensando…'), findsOneWidget);
    expect(find.text(turno.ia), findsNothing);
    await t.pumpWidget(const SizedBox());
    semantica.dispose();
  });

  testWidgets('el nombre del taller nunca cae sobre la trama', (t) async {
    for (final d in ['iphone-se-3', 'iphone-17']) {
      await abrir(t, url: {'d': d}, ruta: Rutas.perfilFotos);
      await tocar(t, 'Ahora no');
      await esperar(t, 10);
      final trama = find.descendant(
        of: find.byType(FondoDelPerfil),
        matching: find.byType(CustomPaint),
      );
      expect(
        t.getRect(find.byType(DatosDelTaller)).top,
        greaterThanOrEqualTo(t.getRect(trama).bottom),
        reason: d,
      );
    }
  });

  testWidgets('el avance de las fotos marca solo los pasos hechos', (t) async {
    await abrir(t, flujo: Flujo.fotos, ruta: Rutas.fotosPaso);
    int llenas() => t
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(Avance),
            matching: find.byType(ColoredBox),
          ),
        )
        .where((c) => c.color == Colores.fondoInverso)
        .length;
    expect(llenas(), 0);
    await tocar(t, 'Saltar este paso');
    expect(llenas(), 1);
  });

  testWidgets('sin fotos, el perfil invita a agregarlas', (t) async {
    await abrir(t, ruta: Rutas.perfilFotos);
    await tocar(t, 'Ahora no');
    await esperar(t, 10);
    expect(find.text('Piezas del taller'), findsNothing);
    expect(find.text('Agrega fotos de tus piezas'), findsOneWidget);
  });

  testWidgets('Revisa tu perfil: la IA corrige los tres riesgos', (t) async {
    await abrir(t, flujo: Flujo.revision);
    await tocar(t, 'Empezar');
    await tocar(t, 'Revisar y publicar · 1 crédito');
    await esperar(t, 3);
    expect(find.text('Encontramos 3 riesgos'), findsOneWidget);
    await tocar(t, 'Corregir con la IA · 1 crédito');
    await esperar(t, 3);
    expect(find.text('Quitamos tu dirección exacta.'), findsOneWidget);
    await tocar(t, 'Publicar');
    expect(find.text('Tu perfil ya es más seguro'), findsOneWidget);
  });

  testWidgets('Revisa tu perfil: a mano hay que corregir los tres', (t) async {
    await abrir(t, flujo: Flujo.revision, ruta: Rutas.revisionAMano);
    await t.enterText(find.byType(TextField), 'Tejo en Huamanga.');
    await tocar(t, 'Siguiente');
    await t.enterText(find.byType(TextField), 'Escríbeme por Telar.');
    await tocar(t, 'Siguiente');
    expect(find.text('Te falta 1 corrección para revisar.'), findsOneWidget);
    await tocar(t, 'Recortar foto');
    await tocar(t, 'Usar recorte');
    expect(find.text('Deshacer cambio'), findsOneWidget);
    await tocar(t, 'Revisar de nuevo · 1 crédito');
    await esperar(t, 3);
    expect(find.text('Tejo en Huamanga.'), findsOneWidget);
    expect(find.text('Recortaste el número de tu casa.'), findsOneWidget);
  });

  testWidgets('publicar sin revisar se confirma, y cerrar no publica', (
    t,
  ) async {
    await abrir(t, flujo: Flujo.revision, ruta: Rutas.revisionInicio);
    await tocar(t, 'Publicar sin revisar');
    await t.tapAt(const Offset(640, 200));
    await esperar(t);
    expect(find.text('¿Estás seguro?'), findsNothing);
    expect(find.text('Publicar sin revisar'), findsOneWidget);

    await tocar(t, 'Publicar sin revisar');
    await tocar(t, 'Sí, publicar sin revisar');
    expect(find.textContaining('Lo publicaste sin revisión.'), findsOneWidget);
  });

  testWidgets('Mejora tus fotos: un estilo, con sus dos pasos', (t) async {
    await abrir(t, flujo: Flujo.fotos);
    await tocar(t, 'Empezar');
    await tocar(t, 'Continuar');
    await esperar(t, 3);
    expect(find.text('Catálogo'), findsOneWidget);
    await t.drag(find.text('Catálogo'), const Offset(-200, 0));
    await esperar(t);
    expect(find.text('En tu taller'), findsOneWidget);
    await tocar(t, 'Usar este estilo');
    await tocar(t, 'Mejorar iluminación · 1 crédito');
    await esperar(t, 3);
    expect(find.text('Referencia: En tu taller'), findsOneWidget);
    await tocar(t, 'Seguir con el encuadre');
    expect(find.text('Tienes 9 créditos de IA'), findsOneWidget);
    await tocar(t, 'Omitir y terminar');
    expect(find.text('Tu foto quedó guardada'), findsOneWidget);
  });

  testWidgets('Mejora tus fotos: dictar un pedido y saltar todo', (t) async {
    await abrir(
      t,
      flujo: Flujo.fotos,
      url: {'microfono': 'permitido'},
      ruta: Rutas.fotosDescribir,
    );
    await t.tap(find.bySemanticsLabel('Dictar'));
    await esperar(t, 6);
    await tocar(t, 'Enviar descripción');
    await esperar(t, 3);
    await tocar(t, 'Empezar');
    for (var i = 0; i < 3; i++) {
      await tocar(t, 'Saltar este paso');
    }
    expect(find.text('No se aplicó ningún cambio'), findsOneWidget);
    expect(find.textContaining('Saltaste los tres pasos'), findsOneWidget);
  });

  testWidgets('un flujo oculto no sale en el panel ni por la dirección', (
    t,
  ) async {
    await abrir(t, url: {'panel': 'pantalla', 'flujo': 'revision'});
    expect(find.text('Mejora tus fotos'), findsOneWidget);
    expect(find.text('Revisa tu perfil'), findsNothing);
    expect(find.text('Crea tu\nperfil'), findsOneWidget);
  });

  testWidgets('el panel cambia de flujo y vuelve a empezar', (t) async {
    await abrir(t, url: {'panel': 'pantalla'});
    await tocar(t, 'Empezar');
    await tocar(t, 'Volver a empezar');
    expect(find.text('Crea tu\nperfil'), findsOneWidget);
    await tocar(t, 'Mejora tus fotos');
    expect(find.text('Mejora\ntus fotos'), findsOneWidget);
    await tocar(t, 'Empezar');
    expect(find.text('¿Con qué fotos quieres trabajar?'), findsOneWidget);
  });

  testWidgets('la foto del perfil crece sin estirarse y la hoja sube', (
    t,
  ) async {
    await abrir(t, ruta: Rutas.perfilArmando);
    final retrato = find.byWidgetPredicate(
      (w) => w is Imagen && w.foto == Foto.artesana,
    );
    final titulo = find.text('Piezas del taller');
    final anchos = <double>{};
    final altosDeLaHoja = <double>{};
    for (var i = 0; i < 180; i++) {
      await t.pump(const Duration(milliseconds: 50));
      if (retrato.evaluate().isNotEmpty) {
        final foto = t.getSize(retrato.first);
        expect(
          foto.width / foto.height,
          moreOrLessEquals(Foto.artesana.proporcion, epsilon: 0.001),
        );
        anchos.add(foto.width.roundToDouble());
      }
      if (titulo.evaluate().isNotEmpty) {
        altosDeLaHoja.add(t.getTopLeft(titulo).dy.roundToDouble());
      }
    }
    expect(anchos.length, greaterThan(5));
    expect(altosDeLaHoja.length, greaterThan(5));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('el pie lleva una línea solo mientras tapa contenido', (t) async {
    await abrir(t, ruta: Rutas.perfilVista);
    Color linea() {
      final caja = t.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(ConPie),
          matching: find.byWidgetPredicate(
            (w) => w is AnimatedContainer && w.foregroundDecoration != null,
          ),
        ),
      );
      final borde = (caja.foregroundDecoration! as BoxDecoration).border!;
      return borde.top.color;
    }

    expect(linea(), Colores.bordeSutil);
    await t.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -300),
      9000,
      warnIfMissed: false,
    );
    await esperar(t, 6);
    expect(linea().a, 0);
  });

  for (final (equipo, enFila) in [
    ('iphone-17', false),
    ('ipad-pro-13', true),
  ]) {
    testWidgets('los botones del pie en $equipo', (t) async {
      await abrir(t, url: {'d': equipo}, ruta: Rutas.perfilVista);
      final publicar = t.getRect(
        find.widgetWithText(Boton, 'Se ve bien, publicar'),
      );
      final corregir = t.getRect(
        find.widgetWithText(Boton, 'Corregir con la IA · 1 crédito'),
      );
      expect(publicar.width, moreOrLessEquals(corregir.width, epsilon: 0.5));
      expect(publicar.top == corregir.top, enFila);
      if (enFila) expect(publicar.left, greaterThan(corregir.right));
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
