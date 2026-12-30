import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'cadencia.dart';

/// Qué está haciendo la IA. Cada fase se mueve distinto:
///
/// - `hablando`: la voz nace al medio y se abre hacia los lados.
/// - `escuchando`: respira en silencio; cuando la persona habla, su voz entra
///   por la derecha y corre hacia la izquierda, como en una grabadora.
/// - `pensando`: puntos quietos y dos pulsos que se cruzan, como los hilos en
///   el telar.
/// - `cargando`: una ola que pasa de lado a lado.
enum FaseDeOnda { hablando, escuchando, pensando, cargando }

/// Las barras que se mueven mientras la IA habla, escucha, piensa o trabaja.
/// Es un adorno: lo que pasa se dice siempre con un texto al lado.
class Onda extends StatefulWidget {
  const Onda(this.fase, {super.key, this.voz, this.alto = 200});

  final FaseDeOnda fase;

  /// Lo que se está diciendo, si alguien habla: las barras siguen su ritmo.
  final Cadencia? voz;
  final double alto;

  static const _tamano = Size(354, 200);

  @override
  State<Onda> createState() => _OndaState();
}

class _OndaState extends State<Onda> with SingleTickerProviderStateMixin {
  late final Ticker _reloj = createTicker(_avanzar);
  late final _barras = _Barras();

  /// Cuándo empezó la fase, y el último cuadro dibujado.
  Duration _inicio = Duration.zero;
  Duration _ultimo = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reloj.stop();
      _quieta();
    } else if (!_reloj.isActive) {
      _inicio = _ultimo = Duration.zero;
      _reloj.start();
    }
  }

  @override
  void didUpdateWidget(Onda anterior) {
    super.didUpdateWidget(anterior);
    if (widget.fase == anterior.fase && widget.voz == anterior.voz) return;
    _inicio = _ultimo;
    if (!_reloj.isActive) _quieta();
  }

  @override
  void dispose() {
    _reloj.dispose();
    _barras.dispose();
    super.dispose();
  }

  /// Cada barra persigue el alto que le toca: sube rápido y baja más lento.
  /// Así también se pasa de una fase a otra sin saltos.
  void _avanzar(Duration ahora) {
    final paso =
        (ahora - _ultimo).inMicroseconds / Duration.microsecondsPerSecond;
    _ultimo = ahora;
    final ms = (ahora - _inicio).inMicroseconds / 1000;
    final altos = _barras.altos;
    for (var i = 0; i < _Barras.cuantas; i++) {
      final meta = _alto(i, ms, (t) => widget.voz?.voz(t) ?? 0);
      final prisa = meta > altos[i] ? 30 : 12;
      altos[i] += (meta - altos[i]) * (1 - math.exp(-paso * prisa));
    }
    _barras.redibujar();
  }

  /// Con «reducir movimiento», una forma fija por fase.
  void _quieta() {
    for (var i = 0; i < _Barras.cuantas; i++) {
      _barras.altos[i] = _alto(i, 700, (_) => 0.7);
    }
    _barras.redibujar();
  }

  static const _medio = (_Barras.cuantas - 1) / 2;

  /// De 0 a 1: que ninguna barra se mueva igual que la de al lado.
  static double _azar(num i, double t) =>
      0.5 +
      0.25 * math.sin(i * 2.7 + t * 9.1) +
      0.25 * math.sin(i * 1.3 - t * 6.3);

  static double _pulso(double distancia, double ancho) =>
      math.exp(-math.pow(distancia / ancho, 2));

  /// El alto que le toca a una barra, en una caja de 200.
  double _alto(int i, double ms, double Function(double ms) voz) {
    final t = ms / 1000;
    final lejos = (i - _medio).abs();
    switch (widget.fase) {
      case FaseDeOnda.hablando:
        // Lo que está más lejos del medio suena un poco después.
        final forma = math.pow(
          math.cos(lejos / (_medio + 1) * math.pi / 2),
          1.2,
        );
        return 8 +
            180 * voz(ms - lejos * 14) * forma * (0.3 + 0.7 * _azar(i, t));
      case FaseDeOnda.escuchando:
        // Cada barra repite lo que sonó en la de su derecha un momento antes.
        final antes = ms - (_Barras.cuantas - 1 - i) * 38;
        final golpe = 0.1 + 0.9 * _azar((antes / 38).floorToDouble(), 0);
        final respiro = math.sin(t * 2.2 - lejos * 0.35);
        return 11 +
            (5 + 3 * respiro) * _pulso(lejos, 9) +
            150 * voz(antes) * golpe;
      case FaseDeOnda.pensando:
        final vaiven = _medio * 0.9 * math.sin(t * 2.4);
        return 6 +
            44 * _pulso(i - _medio - vaiven, 2.2) +
            44 * _pulso(i - _medio + vaiven, 2.2);
      case FaseDeOnda.cargando:
        const fuera = 7;
        final donde = t / 1.7 % 1 * (_Barras.cuantas - 1 + fuera * 2) - fuera;
        return 6 + 110 * _pulso(i - donde, 4);
    }
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: widget.alto,
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _Dibujo(_barras)),
      ),
    ),
  );
}

/// El alto que tiene ahora cada barra.
class _Barras extends ChangeNotifier {
  static const cuantas = 23;

  final altos = List<double>.filled(cuantas, 6);

  void redibujar() => notifyListeners();
}

class _Dibujo extends CustomPainter {
  _Dibujo(this.barras) : super(repaint: barras);

  final _Barras barras;

  static const double _ancho = 4;
  static const double _paso = 15;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = math.min(
      1.0,
      math.min(
        size.width / Onda._tamano.width,
        size.height / Onda._tamano.height,
      ),
    );
    final pincel = Paint()..color = Colores.fondoBase;
    for (final (i, alto) in barras.altos.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              size.width / 2 + (i - _OndaState._medio) * _paso * escala,
              size.height / 2,
            ),
            width: _ancho * escala,
            height: alto * escala,
          ),
          const Radius.circular(_ancho / 2),
        ),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(_Dibujo anterior) => barras != anterior.barras;
}
