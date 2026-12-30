import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../piezas/imagen.dart';
import '../../piezas/velo.dart';

/// Lo que va detrás del nombre del taller: el retrato, o la trama de rombos
/// si no hay fotos.
class FondoDelPerfil extends StatelessWidget {
  const FondoDelPerfil({super.key, required this.conFotos});

  final bool conFotos;

  static const double _desdeArriba = 98;
  static const double _altoDeTrama = 150;

  /// La trama va debajo de la barra, y sube con ella en los equipos sin isla.
  static double _dondeEmpieza(BuildContext context) =>
      math.min(_desdeArriba, MediaQuery.paddingOf(context).top + Tamanos.toque);

  /// Dónde termina la trama: el nombre del taller va siempre más abajo.
  static double finDeLaTrama(BuildContext context) =>
      _dondeEmpieza(context) + _altoDeTrama;

  static const double _caraEnLaFoto = 0.36;
  static const double _caraEnLaCaja = 0.42;

  /// Dónde va el retrato para llenar una caja. En una muy ancha se ve solo una
  /// franja de la foto: se corre hacia arriba para que sea la de la cara.
  static Rect retrato(Size caja) {
    final proporcion = Foto.artesana.proporcion;
    final ancho = math.max(caja.width, caja.height * proporcion);
    final alto = ancho / proporcion;
    final sube = alto * _caraEnLaFoto - caja.height * _caraEnLaCaja;
    return Rect.fromLTWH(
      (caja.width - ancho) / 2,
      -sube.clamp(0.0, math.max<double>(0, alto - caja.height)),
      ancho,
      alto,
    );
  }

  @override
  Widget build(BuildContext context) => conFotos
      ? ClipRect(
          child: LayoutBuilder(
            builder: (_, caja) => Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fromRect(
                  rect: retrato(caja.biggest),
                  child: const Imagen(Foto.artesana),
                ),
                const VeloDelPerfil(),
              ],
            ),
          ),
        )
      : ColoredBox(
          color: Colores.fondoPeligro,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: _dondeEmpieza(context)),
              child: const CustomPaint(
                size: Size(double.infinity, _altoDeTrama),
                painter: _Trama(),
              ),
            ),
          ),
        );
}

/// Oscurece el retrato hacia abajo, donde va el nombre del taller.
class VeloDelPerfil extends StatelessWidget {
  const VeloDelPerfil({super.key});

  @override
  Widget build(BuildContext context) => const Velo(desde: 0.35, hasta: 0.9);
}

/// Una franja de rombos, como la de un tejido.
class _Trama extends CustomPainter {
  const _Trama();

  static const double _paso = 67;
  static const _rombos = [
    (92.0, Colores.fondoAcento),
    (66.0, Colores.fondoPeligro),
    (44.0, Colores.fondoAdvertencia),
    (20.0, Colores.iconoErrorMedio),
  ];
  static const _franjas = [
    (8.0, 5.0, Colores.fondoAdvertencia),
    (20.0, 3.0, Colores.fondoAcento),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    for (final (desde, grosor, color) in _franjas) {
      final pincel = Paint()..color = color;
      canvas
        ..drawRect(Rect.fromLTWH(0, desde, size.width, grosor), pincel)
        ..drawRect(
          Rect.fromLTWH(0, size.height - desde - grosor, size.width, grosor),
          pincel,
        );
    }
    for (var x = 0.0; x <= size.width + _paso; x += _paso) {
      for (final (lado, color) in _rombos) {
        final r = lado / 2;
        final y = size.height / 2;
        canvas.drawPath(
          Path()
            ..moveTo(x, y - r)
            ..lineTo(x + r, y)
            ..lineTo(x, y + r)
            ..lineTo(x - r, y)
            ..close(),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Trama anterior) => false;
}

/// El oficio, el lugar, el nombre y el resumen del taller.
class DatosDelTaller extends StatelessWidget {
  const DatosDelTaller({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Espacios.e3,
    children: [
      const Wrap(
        spacing: Espacios.e2,
        runSpacing: Espacios.e2,
        children: [
          _Pildora(
            icono: Iconos.taller,
            texto: Taller.oficio,
            fondo: Colores.fondoAcento,
            color: Colores.textoAcento,
          ),
          _Pildora(
            icono: Iconos.ubicacion,
            texto: Taller.lugar,
            fondo: Colores.fondoVelo,
            color: Colores.textoInverso,
          ),
        ],
      ),
      Semantics(
        header: true,
        child: Text(
          Taller.nombre,
          style: Tipografia.titulo40.copyWith(color: Colores.textoInverso),
        ),
      ),
      Text(
        Taller.resumen,
        style: Tipografia.cuerpo16.copyWith(color: Colores.textoInverso),
      ),
    ],
  );
}

class _Pildora extends StatelessWidget {
  const _Pildora({
    required this.icono,
    required this.texto,
    required this.fondo,
    required this.color,
  });

  final TrazoDeIcono icono;
  final String texto;
  final Color fondo;
  final Color color;

  static const double _icono = 16;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Espacios.e3,
      vertical: Espacios.e2,
    ),
    decoration: BoxDecoration(
      color: fondo,
      borderRadius: BorderRadius.circular(Radios.completo),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Espacios.e1,
      children: [
        Icono(icono, tamano: _icono, color: color),
        Flexible(
          child: Text(
            texto,
            style: Tipografia.cuerpo14Fuerte.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
