import 'package:flutter/material.dart';

import 'barra_de_estado.dart';
import 'dispositivos.dart';

/// El cuerpo del equipo con la app adentro. Dibuja lo que pone el sistema:
/// barra de estado, cámara, indicador de inicio y pliegue. Nada de eso recibe
/// toques.
class MarcoDeDispositivo extends StatelessWidget {
  const MarcoDeDispositivo({
    super.key,
    required this.dispositivo,
    required this.pantalla,
    required this.barra,
    required this.mostrarAreas,
    required this.child,
    this.teclado,
    this.barraClara = false,
    this.inicioClaro = false,
  });

  final Dispositivo dispositivo;
  final Pantalla pantalla;
  final BarraAndroid barra;
  final bool mostrarAreas;
  final Widget child;

  /// El teclado simulado, si está abierto. Va sobre la app y bajo la barra
  /// de inicio.
  final Widget? teclado;

  /// Con la app oscura, la barra de estado y la de inicio van en blanco.
  final bool barraClara;
  final bool inicioClaro;

  static const double _bisel = 12;
  static const double _biselConBoton = 84;

  static EdgeInsets _cuerpo(Dispositivo d, Pantalla p) {
    if (!d.botonInicio) return const EdgeInsets.all(_bisel);
    return p.ancho < p.alto
        ? const EdgeInsets.symmetric(
            horizontal: _bisel,
            vertical: _biselConBoton,
          )
        : const EdgeInsets.symmetric(
            horizontal: _biselConBoton,
            vertical: _bisel,
          );
  }

  /// Tamaño total, con el bisel.
  static Size tamano(Dispositivo d, Pantalla p) =>
      _cuerpo(d, p).inflateSize(p.tamano);

  @override
  Widget build(BuildContext context) {
    final cuerpo = _cuerpo(dispositivo, pantalla);
    return SizedBox.fromSize(
      size: tamano(dispositivo, pantalla),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(
            dispositivo.botonInicio ? 48 : dispositivo.radio + _bisel,
          ),
          border: Border.all(color: const Color(0xFF4A4A4A), width: 2),
        ),
        child: Stack(
          children: [
            if (dispositivo.botonInicio) _botonDeInicio(),
            Padding(
              padding: cuerpo,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(dispositivo.radio),
                child: Stack(
                  children: [
                    Positioned.fill(child: child),
                    if (teclado != null)
                      Positioned(left: 0, right: 0, bottom: 0, child: teclado!),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ExcludeSemantics(child: _sistema()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonDeInicio() => Align(
    alignment: pantalla.ancho < pantalla.alto
        ? const Alignment(0, 0.965)
        : const Alignment(0.965, 0),
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF4A4A4A), width: 2),
      ),
    ),
  );

  Widget _sistema() => Stack(
    children: [
      if (mostrarAreas) ..._areas(),
      if (pantalla.areas.top > 0)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: pantalla.areas.top,
          child: BarraDeEstado(
            dispositivo: dispositivo,
            pantalla: pantalla,
            color: barraClara ? Colors.white : Colors.black,
          ),
        ),
      if (pantalla.isla) _isla(),
      if (pantalla.camara case final c?)
        Positioned(
          left: c.dx - 11,
          top: c.dy - 11,
          child: const _Negro(ancho: 22, alto: 22),
        ),
      if (pantalla.pliegue case final eje?)
        Positioned.fill(child: CustomPaint(painter: _LineaDePliegue(eje))),
      ..._inicio(),
    ],
  );

  List<Widget> _areas() {
    const color = Color(0x5500A3FF);
    final a = pantalla.areas;
    return [
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: a.top,
        child: const ColoredBox(color: color),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: a.bottom,
        child: const ColoredBox(color: color),
      ),
      Positioned(
        left: 0,
        top: a.top,
        bottom: a.bottom,
        width: a.left,
        child: const ColoredBox(color: color),
      ),
      Positioned(
        right: 0,
        top: a.top,
        bottom: a.bottom,
        width: a.right,
        child: const ColoredBox(color: color),
      ),
    ];
  }

  Widget _isla() {
    const largo = 125.0;
    const grosor = 37.0;
    const borde = 14.0;
    if (pantalla.ancho < pantalla.alto) {
      return Positioned(
        top: borde,
        left: (pantalla.ancho - largo) / 2,
        child: const _Negro(ancho: largo, alto: grosor),
      );
    }
    return Positioned(
      left: borde,
      top: (pantalla.alto - largo) / 2,
      child: const _Negro(ancho: grosor, alto: largo),
    );
  }

  List<Widget> _inicio() {
    if (dispositivo.botonInicio) return const [];
    final android = dispositivo.plataforma == Plataforma.android;
    final color = inicioClaro ? Colors.white : Colors.black;
    if (android && barra == BarraAndroid.botones) {
      final iconos = [
        for (final i in const [
          Icons.arrow_back_ios_new,
          Icons.circle_outlined,
          Icons.crop_square,
        ])
          Icon(i, size: 18, color: color),
      ];
      const grosor = Dispositivo.altoBarraDeBotones;
      return [
        if (pantalla.esBaja)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: grosor,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: iconos.reversed.toList(),
            ),
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: grosor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: iconos,
            ),
          ),
      ];
    }
    return [
      Positioned(
        left: 0,
        right: 0,
        bottom: 8,
        child: Center(
          child: Container(
            width: android ? 108 : (pantalla.ancho >= 600 ? 240 : 144),
            height: android ? 4 : 5,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ];
  }
}

class _Negro extends StatelessWidget {
  const _Negro({required this.ancho, required this.alto});

  final double ancho;
  final double alto;

  @override
  Widget build(BuildContext context) => Container(
    width: ancho,
    height: alto,
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(ancho < alto ? ancho / 2 : alto / 2),
    ),
  );
}

class _LineaDePliegue extends CustomPainter {
  const _LineaDePliegue(this.eje);

  final Axis eje;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = const Color(0x66808080)
      ..strokeWidth = 1;
    final vertical = eje == Axis.vertical;
    final largo = vertical ? size.height : size.width;
    for (var i = 0.0; i < largo; i += 12) {
      canvas.drawLine(
        vertical ? Offset(size.width / 2, i) : Offset(i, size.height / 2),
        vertical
            ? Offset(size.width / 2, i + 6)
            : Offset(i + 6, size.height / 2),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(_LineaDePliegue anterior) => eje != anterior.eje;
}
