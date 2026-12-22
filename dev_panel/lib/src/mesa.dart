import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../sistema.dart';
import 'ajustes.dart';
import 'controles.dart';
import 'dispositivos.dart';
import 'marco.dart';
import 'observador.dart';
import 'panel.dart';
import 'piezas.dart';
import 'puntero.dart';
import 'sistema_simulado.dart';
import 'teclado.dart';

/// Lo que la mesa le pasa a la app. El tamaño, las áreas seguras, el teclado
/// y la escala del texto no están aquí: llegan por `MediaQuery`, como en un
/// teléfono.
class Entorno {
  const Entorno({
    required this.plataforma,
    required this.oscuro,
    required this.arrastrarConMouse,
    required this.sistema,
    required this.observadores,
  });

  final TargetPlatform plataforma;
  final bool oscuro;
  final bool arrastrarConMouse;
  final Sistema sistema;

  /// Van en el navigator de la app: dicen qué pantalla está abierta.
  final List<NavigatorObserver> observadores;
}

/// La raíz del prototipo: la app dentro de un equipo elegible, y encima la
/// burbuja que abre el panel.
class MesaRevision extends StatelessWidget {
  const MesaRevision({
    super.key,
    required this.titulo,
    required this.app,
    this.secciones = const [],
    this.url = const {},
  });

  final String titulo;
  final Widget Function(BuildContext context, Entorno entorno) app;

  /// Los controles propios del proyecto.
  final List<SeccionDePanel> secciones;

  /// Parámetros de la dirección, para abrir una vista exacta.
  final Map<String, String> url;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: titulo,
    // Sin `home`: la mesa no tiene navigator. Así el de la app es el raíz y
    // sus diálogos quedan dentro del equipo.
    builder: (context, _) => MediaQuery(
      // La semántica va siempre encendida, pero no hay un lector de pantalla.
      data: MediaQuery.of(context).copyWith(accessibleNavigation: false),
      child: _Mesa(titulo: titulo, app: app, secciones: secciones, url: url),
    ),
  );
}

class _Mesa extends StatefulWidget {
  const _Mesa({
    required this.titulo,
    required this.app,
    required this.secciones,
    required this.url,
  });

  final String titulo;
  final Widget Function(BuildContext context, Entorno entorno) app;
  final List<SeccionDePanel> secciones;
  final Map<String, String> url;

  @override
  State<_Mesa> createState() => _MesaState();
}

class _MesaState extends State<_Mesa> {
  /// Con la misma llave, la app conserva lo que tenía abierto al cambiar de
  /// equipo o al quitar el marco.
  final _llaveDeLaApp = GlobalKey();
  final _observador = ObservadorDePantalla();
  late final _puntero = PunteroComoDedo(
    WidgetsBinding.instance.platformDispatcher,
  );
  late final _sistema = SistemaSimulado(nombreDeLaApp: widget.titulo);

  late Ajustes _ajustes = Ajustes.desdeUrl(widget.url);
  late PestanaDelPanel _pestana = PestanaDelPanel.values.firstWhere(
    (p) => p.name == widget.url['panel'],
    orElse: () => PestanaDelPanel.equipo,
  );

  /// `?panel=cuenta` abre el panel en esa pestaña. Si no, arranca cerrado.
  late bool _abierto = widget.url.containsKey('panel');
  Offset? _posicion;

  bool _escribiendo = false;
  bool _numerico = false;
  int _dedos = 0;
  Timer? _esperaDelFoco;

  @override
  void initState() {
    super.initState();
    for (final s in widget.secciones) {
      for (final c in s.controles) {
        c.leerDeUrl(widget.url);
      }
    }
    for (final c in _sistema.controles) {
      c.leerDeUrl(widget.url);
    }
    _puntero.instalar();
    // Cambiar cómo se marca el foco avisa a los botones ya dibujados, y eso
    // no se puede hacer mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _aplicarEntrada();
    });
    FocusManager.instance.addListener(_alCambiarFoco);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_alCambiarFoco);
    _esperaDelFoco?.cancel();
    _puntero.quitar();
    super.dispose();
  }

  void _cambiar(Ajustes nuevos) {
    final otraEntrada = nuevos.entrada != _ajustes.entrada;
    setState(() => _ajustes = nuevos);
    if (otraEntrada) _aplicarEntrada();
  }

  /// Táctil: sin hover ni anillos de foco. Mouse y teclado: con los dos.
  void _aplicarEntrada() {
    final tactil = _ajustes.entrada == Entrada.tactil;
    _puntero.usarDedo(tactil);
    FocusManager.instance.highlightStrategy = tactil
        ? FocusHighlightStrategy.alwaysTouch
        : FocusHighlightStrategy.alwaysTraditional;
  }

  /// En web, abrir el teclado le quita el foco al campo y se lo devuelve
  /// enseguida, incluso dentro del mismo cuadro. Se espera a que se asiente
  /// para que el teclado no parpadee ni se pierda el último cambio.
  void _alCambiarFoco() {
    _esperaDelFoco?.cancel();
    _esperaDelFoco = Timer(const Duration(milliseconds: 80), _revisarFoco);
  }

  /// Abre o cierra el teclado simulado según el campo que tiene el foco.
  void _revisarFoco() {
    final foco = FocusManager.instance.primaryFocus?.context;
    final campo = foco != null && foco.mounted
        ? foco.findAncestorWidgetOfExactType<EditableText>()
        : null;
    final escribiendo = campo != null && !campo.readOnly;
    // Si se cerrara con el dedo todavía apoyado, la pantalla se movería y el
    // toque caería en otro lado. Se cierra al soltar.
    if (!escribiendo && _escribiendo && _dedos > 0) return;
    final numerico = const [
      TextInputType.number,
      TextInputType.phone,
    ].any((t) => t.index == campo?.keyboardType.index);
    if (escribiendo != _escribiendo || numerico != _numerico) {
      setState(() {
        _escribiendo = escribiendo;
        _numerico = numerico;
      });
    }
  }

  void _soltar(PointerEvent _) {
    _dedos = math.max(0, _dedos - 1);
    if (_dedos == 0) _alCambiarFoco();
  }

  /// Un navegador de teléfono en una ventana angosta.
  static bool _esTelefono(Size ventana) =>
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android) &&
      ventana.shortestSide < 600;

  bool _conMarco(Size ventana) => _ajustes.marco ?? !_esTelefono(ventana);

  @override
  Widget build(BuildContext context) {
    final real = MediaQuery.of(context);
    final conMarco = _conMarco(real.size);
    return Material(
      color: const Color(0xFFE4E4E7),
      child: Stack(
        children: [
          // El orden explícito deja la burbuja siempre por encima de la app
          // también para el navegador, que recibe los toques por semántica.
          Positioned.fill(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(0),
              child: conMarco
                  ? SafeArea(child: _lienzo(real))
                  : _sinMarco(real),
            ),
          ),
          Positioned.fill(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(1),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (_, caja) => _capaDelPanel(caja.biggest, real.size),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _app(Plataforma plataforma) {
    _sistema
      ..plataforma = plataforma
      ..oscuro = _ajustes.oscuro;
    return KeyedSubtree(
      key: _llaveDeLaApp,
      child: Builder(
        builder: (context) => widget.app(
          context,
          Entorno(
            plataforma: plataforma.target,
            oscuro: _ajustes.oscuro,
            arrastrarConMouse: _ajustes.entrada == Entrada.tactil,
            sistema: _sistema,
            observadores: [_observador],
          ),
        ),
      ),
    );
  }

  Brightness get _brillo =>
      _ajustes.oscuro ? Brightness.dark : Brightness.light;

  /// Sin marco: tamaño, áreas seguras y teclado reales de la ventana.
  Widget _sinMarco(MediaQueryData real) {
    final plataforma = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => Plataforma.ios,
      TargetPlatform.android => Plataforma.android,
      _ => _ajustes.dispositivo.plataforma,
    };
    return MediaQuery(
      data: real.copyWith(
        platformBrightness: _brillo,
        // En 100 % queda el texto que tenga configurado el teléfono.
        textScaler: _ajustes.texto == 1
            ? real.textScaler
            : TextScaler.linear(_ajustes.texto),
      ),
      child: _app(plataforma),
    );
  }

  Widget _lienzo(MediaQueryData real) {
    final a = _ajustes;
    final p = a.pantalla;
    final conTeclado = _escribiendo && a.entrada == Entrada.tactil;
    final teclado = conTeclado ? TecladoSimulado.altoPara(p) : 0.0;
    final equipo = MarcoDeDispositivo(
      dispositivo: a.dispositivo,
      pantalla: p,
      oscuro: a.oscuro,
      barra: a.barra,
      mostrarAreas: a.areas,
      teclado: conTeclado
          ? TecladoSimulado(
              pantalla: p,
              plataforma: a.dispositivo.plataforma,
              oscuro: a.oscuro,
              numerico: _numerico,
            )
          : null,
      child: Listener(
        onPointerDown: (_) => _dedos++,
        onPointerUp: _soltar,
        onPointerCancel: _soltar,
        child: MediaQuery(
          data: real.copyWith(
            size: p.tamano,
            viewPadding: p.areas,
            padding: conTeclado ? p.areas.copyWith(bottom: 0) : p.areas,
            viewInsets: EdgeInsets.only(bottom: teclado),
            platformBrightness: _brillo,
            textScaler: TextScaler.linear(a.texto),
            displayFeatures: [if (p.pliegue case final eje?) _pliegue(p, eje)],
          ),
          child: _app(a.dispositivo.plataforma),
        ),
      ),
    );
    const margen = EdgeInsets.all(24);
    if (a.zoom == Zoom.ajustar) {
      return Padding(
        padding: margen,
        child: Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: equipo),
        ),
      );
    }
    return LayoutBuilder(
      builder: (_, caja) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: caja.maxWidth,
              minHeight: caja.maxHeight,
            ),
            child: Center(
              child: Padding(padding: margen, child: equipo),
            ),
          ),
        ),
      ),
    );
  }

  static DisplayFeature _pliegue(Pantalla p, Axis eje) => DisplayFeature(
    bounds: eje == Axis.vertical
        ? Rect.fromLTWH(p.ancho / 2, 0, 0, p.alto)
        : Rect.fromLTWH(0, p.alto / 2, p.ancho, 0),
    type: DisplayFeatureType.fold,
    state: DisplayFeatureState.postureFlat,
  );

  Widget _capaDelPanel(Size caja, Size ventana) {
    const margen = 16.0;
    const burbuja = 52.0;
    final conMarco = _conMarco(ventana);
    final tamano = _abierto
        ? Size(
            math.min(340, math.max(0, caja.width - margen * 2)),
            math.min(640, math.max(0, caja.height - margen * 2)),
          )
        : const Size.square(burbuja);
    final limite = Offset(
      math.max(margen, caja.width - tamano.width - margen),
      math.max(margen, caja.height - tamano.height - margen),
    );
    // Sin marco arranca a media altura, lejos de los botones de abajo.
    final pedida =
        _posicion ?? (conMarco ? limite : Offset(limite.dx, caja.height * 0.5));
    final lugar = Offset(
      pedida.dx.clamp(margen, limite.dx),
      pedida.dy.clamp(margen, limite.dy),
    );
    void arrastrar(Offset d) => setState(() => _posicion = lugar + d);

    return Stack(
      children: [
        Positioned(
          left: lugar.dx,
          top: lugar.dy,
          width: tamano.width,
          height: tamano.height,
          child: _abierto
              ? ValueListenableBuilder(
                  valueListenable: _observador.actual,
                  builder: (_, pantalla, _) => Panel(
                    titulo: widget.titulo,
                    resumen: _resumen(conMarco, ventana),
                    ajustes: _ajustes,
                    conMarco: conMarco,
                    pestana: _pestana,
                    pantallaActual: pantalla,
                    secciones: widget.secciones,
                    sistema: _sistema,
                    alCambiar: _cambiar,
                    alCambiarPestana: (p) => setState(() => _pestana = p),
                    alCerrar: () => setState(() => _abierto = false),
                    alArrastrar: arrastrar,
                  ),
                )
              : _burbuja(arrastrar),
        ),
      ],
    );
  }

  Widget _burbuja(ValueChanged<Offset> arrastrar) => Semantics(
    button: true,
    label: 'Abrir panel',
    child: GestureDetector(
      onPanUpdate: (d) => arrastrar(d.delta),
      child: Material(
        color: AspectoDelPanel.fondo,
        shape: const CircleBorder(),
        elevation: 6,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _abierto = true),
          child: const Icon(Icons.tune, color: AspectoDelPanel.texto),
        ),
      ),
    ),
  );

  String _resumen(bool conMarco, Size ventana) {
    final t = conMarco ? _ajustes.pantalla.tamano : ventana;
    return [
      conMarco ? _ajustes.dispositivo.nombre : 'Sin marco',
      '${t.width.round()} × ${t.height.round()}',
      _ajustes.oscuro ? 'Oscuro' : 'Claro',
    ].join(' · ');
  }
}
