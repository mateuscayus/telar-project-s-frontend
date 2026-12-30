import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'dispositivos.dart';

/// La hora, la señal, el wifi y la batería, como los pone cada sistema.
class BarraDeEstado extends StatelessWidget {
  const BarraDeEstado({
    super.key,
    required this.dispositivo,
    required this.pantalla,
    required this.color,
  });

  final Dispositivo dispositivo;
  final Pantalla pantalla;
  final Color color;

  /// Lo que se achica todo en las barras bajas: iPhone SE y tablets.
  static const double _bajas = 0.72;

  @override
  Widget build(BuildContext context) {
    if (dispositivo.plataforma == Plataforma.android) return _android();
    if (pantalla.isla) return _conIsla();
    if (dispositivo.botonInicio) return _conBotonDeInicio();
    return _aLosLados();
  }

  /// La hora y los íconos, cada uno al medio de su lado de la isla.
  Widget _conIsla() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 3, 8, 0),
    child: Row(
      children: [
        Expanded(child: Center(child: _hora(18.67))),
        const SizedBox(width: 95),
        Expanded(
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8.67,
              children: [for (final g in _Glifo.values) _glifo(g)],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _conBotonDeInicio() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Row(
      children: [
        Expanded(
          child: Row(
            spacing: 5,
            children: [
              _glifo(_Glifo.senal, _bajas),
              _glifo(_Glifo.wifi, _bajas),
            ],
          ),
        ),
        _hora(12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: _glifo(_Glifo.bateria, _bajas),
          ),
        ),
      ],
    ),
  );

  Widget _aLosLados() {
    final escala = pantalla.areas.top > 24 ? 1.0 : _bajas;
    return Padding(
      padding: EdgeInsets.only(left: 24, right: _aire(24)),
      child: Row(
        spacing: 8 * escala,
        children: [
          _hora(17 * escala),
          const Spacer(),
          _glifo(_Glifo.senal, escala),
          _glifo(_Glifo.wifi, escala),
          _glifo(_Glifo.bateria, escala),
        ],
      ),
    );
  }

  Widget _android() => Padding(
    padding: EdgeInsets.only(left: pantalla.areas.left + 24, right: _aire(24)),
    child: Row(
      spacing: 4,
      children: [
        _hora(14, FontWeight.w500),
        const Spacer(),
        for (final i in const [
          Icons.wifi,
          Icons.signal_cellular_4_bar,
          Icons.battery_full,
        ])
          Icon(i, size: 16, color: color),
      ],
    ),
  );

  /// Con la cámara en la esquina, los íconos le dejan lugar.
  double _aire(double normal) {
    final c = pantalla.camara;
    return c != null && c.dx > pantalla.ancho - 80
        ? pantalla.ancho - c.dx + 20
        : normal;
  }

  Widget _hora(double tamano, [FontWeight peso = FontWeight.w600]) => Text(
    '9:41',
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      color: color,
      fontSize: tamano,
      fontWeight: peso,
      decoration: TextDecoration.none,
    ),
  );

  Widget _glifo(_Glifo g, [double escala = 1]) =>
      CustomPaint(size: g.tamano * escala, painter: _DibujoDeGlifo(g, color));
}

/// Los íconos de la barra de estado de iOS, con lo que miden a tamaño real.
enum _Glifo {
  senal(Size(20.33, 15)),
  wifi(Size(20.67, 15)),
  bateria(Size(32, 15));

  const _Glifo(this.tamano);
  final Size tamano;
}

class _DibujoDeGlifo extends CustomPainter {
  const _DibujoDeGlifo(this.glifo, this.color);

  final _Glifo glifo;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / glifo.tamano.width);
    final lleno = Paint()..color = color;
    switch (glifo) {
      case _Glifo.senal:
        for (final (i, alto) in const [7.0, 9.67, 12.33, 15.0].indexed) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(i * 5.67, 15 - alto, 3.33, alto),
              const Radius.circular(1.4),
            ),
            lleno,
          );
        }
      case _Glifo.wifi:
        _wifi(canvas, lleno);
      case _Glifo.bateria:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 29, 15),
            const Radius.circular(4),
          ),
          lleno,
        );
        canvas.drawArc(
          const Rect.fromLTWH(28, 5, 4, 5),
          -math.pi / 2,
          math.pi,
          false,
          lleno,
        );
    }
  }

  /// Dos arcos y la punta de abajo.
  void _wifi(Canvas canvas, Paint lleno) {
    final trazo = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (centro, radio, mitad) in const [
      (14.6, 13.2, 0.75),
      (15.0, 8.2, 0.68),
    ]) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(10.33, centro), radius: radio),
        -math.pi / 2 - mitad,
        mitad * 2,
        false,
        trazo,
      );
    }
    final punta = Path()
      ..moveTo(10.33, 14.4)
      ..arcTo(
        Rect.fromCircle(center: const Offset(10.33, 14.4), radius: 2.8),
        -math.pi / 2 - 0.75,
        1.5,
        false,
      )
      ..close();
    canvas
      ..drawPath(punta, lleno)
      ..drawPath(punta, trazo..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(_DibujoDeGlifo anterior) =>
      glifo != anterior.glifo || color != anterior.color;
}
