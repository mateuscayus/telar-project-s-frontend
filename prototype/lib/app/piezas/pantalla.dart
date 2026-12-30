import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'botones.dart';
import 'con_pie.dart';
import 'navegacion.dart';

/// De qué color van la hora y los íconos del teléfono sobre la pantalla.
class Barras extends StatelessWidget {
  const Barras({
    super.key,
    required this.child,
    this.arribaClara = false,
    this.abajoClara = false,
  });

  final Widget child;
  final bool arribaClara;
  final bool abajoClara;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: arribaClara ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: arribaClara ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness: abajoClara
          ? Brightness.light
          : Brightness.dark,
    ),
    child: child,
  );
}

/// Si la persona agrandó la letra lo suficiente como para acomodar distinto lo
/// que va lado a lado o en títulos muy grandes.
bool letraAgrandada(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.2;

/// El ancho del contenido: todo el de la pantalla con su margen. En una tablet
/// se detiene donde las líneas de texto ya serían muy largas.
class Columna extends StatelessWidget {
  const Columna({super.key, required this.child});

  final Widget child;

  static const double _pantallaAncha = 600;

  /// Lo más ancho que llega a ser, sin sus márgenes.
  static const double anchoMaximo = 840;

  static bool esAncha(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _pantallaAncha;

  /// Lo que hay entre el borde de la pantalla y la columna, para que lo que
  /// se desliza de lado a lado empiece alineado con el texto.
  static double margen(BuildContext context, [double? ancho]) => math.max(
    Espacios.e6,
    ((ancho ?? MediaQuery.sizeOf(context).width) - anchoMaximo) / 2,
  );

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: anchoMaximo + Espacios.e6 * 2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espacios.e6),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// El esqueleto de casi todas las pantallas: navegación, contenido que se
/// desplaza y acciones abajo.
///
/// Las acciones quedan fijas si hay lugar. Con el teléfono acostado, el
/// teclado abierto o la letra muy grande, se desplazan con el contenido.
class Pantalla extends StatelessWidget {
  const Pantalla({
    super.key,
    required this.contenido,
    this.avance,
    this.acciones = const [],
    this.navegacion,
    this.cabecera,
    this.flotante,
    this.desplazar,
    this.oscura = false,
    this.centrada = false,
    this.separacion = Espacios.e4,
  });

  final List<Widget> contenido;

  /// En qué paso va. Queda arriba aunque el contenido vaya al medio.
  final Widget? avance;
  final List<Widget> acciones;
  final BarraDeNavegacion? navegacion;

  /// Una foto a sangre arriba de todo, detrás de la barra de estado.
  final Widget? cabecera;

  /// Lo que aparece un momento encima de las acciones.
  final Widget? flotante;
  final ScrollController? desplazar;
  final bool oscura;

  /// Si el contenido va al medio de la pantalla: en una tablet, lo que es poco
  /// dejaría un vacío grande debajo. El [Encabezado] queda siempre arriba.
  final bool centrada;
  final double separacion;

  static const double _altoParaFijar = 480;
  static const double _letraParaFijar = 1.3;

  /// Si en ese alto las acciones entran sin tapar el contenido.
  static bool accionesFijas(BuildContext context, double alto) =>
      alto >= _altoParaFijar &&
      MediaQuery.textScalerOf(context).scale(1) <= _letraParaFijar;

  @override
  Widget build(BuildContext context) => Barras(
    arribaClara: oscura || cabecera != null,
    abajoClara: oscura,
    child: Scaffold(
      backgroundColor: oscura ? Colores.fondoInverso : Colores.fondoBase,
      body: GestureDetector(
        // Tocar fuera de un campo guarda el teclado.
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          top: cabecera == null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?navegacion,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, caja) => _cuerpo(context, caja.maxHeight),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _cuerpo(BuildContext context, double alto) {
    final fijas = accionesFijas(context, alto);
    final pie = acciones.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(
              top: Espacios.e2,
              bottom: Espacios.e4,
            ),
            child: Columna(child: GrupoDeAcciones(acciones)),
          );
    final llena =
        contenido.any((w) => w is Protagonista) &&
        fijas &&
        Columna.esAncha(context);
    final desdeArriba = navegacion == null ? Espacios.e6 : Espacios.e2;
    // Lo que no baja con el contenido centrado.
    final titulo = centrada
        ? contenido.whereType<Encabezado>().firstOrNull
        : null;
    final aparte = titulo != null;
    final dentro = Padding(
      padding: EdgeInsets.only(
        top: aparte ? separacion : desdeArriba,
        bottom: Espacios.e4,
      ),
      child: Columna(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: separacion,
          children: [
            if (!aparte) ?avance,
            for (final w in contenido)
              if (llena && w is Protagonista)
                Expanded(child: Center(child: w))
              else if (w != titulo)
                w,
          ],
        ),
      ),
    );
    final lista = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!aparte) ?cabecera,
        if (llena) Expanded(child: dentro) else dentro,
      ],
    );
    return ConPie(
      fondo: oscura ? Colores.fondoInverso : Colores.fondoBase,
      pie: fijas ? pie : null,
      contenido: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (_, caja) => SingleChildScrollView(
                controller: desplazar,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: caja.maxHeight,
                    maxHeight: llena ? caja.maxHeight : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: !centrada || aparte
                        ? MainAxisAlignment.spaceBetween
                        : fijas || pie == null
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.spaceEvenly,
                    children: [
                      if (aparte)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ?cabecera,
                            Padding(
                              padding: EdgeInsets.only(top: desdeArriba),
                              child: Columna(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: separacion,
                                  children: [?avance, titulo],
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (llena) Expanded(child: lista) else lista,
                      // Con algo a cada lado, lo del medio queda al centro.
                      if (!fijas) ?pie else if (aparte) const SizedBox(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (flotante != null)
            Positioned(
              left: Espacios.e6,
              right: Espacios.e6,
              bottom: Espacios.e4,
              child: Center(child: flotante),
            ),
        ],
      ),
    );
  }
}

/// Lo más importante del contenido, como una foto para mirar de cerca. En una
/// pantalla ancha toma todo el alto que queda libre.
class Protagonista extends StatelessWidget {
  const Protagonista({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Título, línea y texto: así empieza cada paso.
class Encabezado extends StatelessWidget {
  const Encabezado(
    this.titulo, {
    super.key,
    this.texto,
    this.enLetraChica = false,
    this.separacion = Espacios.e4,
  });

  final String titulo;
  final String? texto;

  /// El texto en 14, cuando solo aclara lo que sigue.
  final bool enLetraChica;
  final double separacion;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: separacion,
    children: [
      Semantics(
        header: true,
        child: Text(
          titulo,
          style: Tipografia.titulo22.copyWith(color: Colores.textoPrincipal),
        ),
      ),
      const ColoredBox(
        color: Colores.bordeFuerte,
        child: SizedBox(height: Bordes.grosor),
      ),
      if (texto != null)
        Text(
          texto!,
          style: (enLetraChica ? Tipografia.cuerpo14 : Tipografia.cuerpo16)
              .copyWith(color: Colores.textoSecundario),
        ),
    ],
  );
}

/// El saldo de créditos y otras aclaraciones, debajo de los botones.
class NotaAlPie extends StatelessWidget {
  const NotaAlPie(this.texto, {super.key});

  final String texto;

  static String creditos(int n) =>
      n == 1 ? 'Tienes 1 crédito de IA' : 'Tienes $n créditos de IA';

  @override
  Widget build(BuildContext context) => Text(
    texto,
    textAlign: TextAlign.center,
    style: Tipografia.cuerpo14.copyWith(color: Colores.textoSecundario),
  );
}
