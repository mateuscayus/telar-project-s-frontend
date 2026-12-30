import 'package:flutter/widgets.dart';

import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import 'trazo_de_icono.dart';

/// Dibuja un ícono de `Iconos`.
///
/// Toma el color y el tamaño del `IconTheme`, así que dentro de un botón ya
/// sale con el color del texto.
class Icono extends StatelessWidget {
  const Icono(
    this.icono, {
    super.key,
    this.tamano,
    this.color,
    this.etiqueta,
    this.aEscala = false,
  });

  final TrazoDeIcono icono;
  final double? tamano;
  final Color? color;

  /// Lo que anuncia el lector de pantalla. Solo si el ícono va sin un texto
  /// al lado; si no, se deja vacía y el lector lo salta.
  final String? etiqueta;

  /// Si el grosor crece con el tamaño, para un ícono que hace de ilustración.
  final bool aEscala;

  @override
  Widget build(BuildContext context) {
    final tema = IconTheme.of(context);
    final dibujo = CustomPaint(
      size: Size.square(tamano ?? tema.size ?? Tamanos.icono),
      painter: _Pintor(
        icono,
        color ?? tema.color ?? Colores.iconoPrincipal,
        aEscala: aEscala,
      ),
    );
    return etiqueta == null
        ? ExcludeSemantics(child: dibujo)
        : Semantics(label: etiqueta, image: true, child: dibujo);
  }
}

class _Pintor extends CustomPainter {
  const _Pintor(this.icono, this.color, {required this.aEscala});

  final TrazoDeIcono icono;
  final Color color;
  final bool aEscala;

  /// El mismo en todos los tamaños, salvo que vaya a escala.
  static const _grosor = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.shortestSide / TrazoDeIcono.caja;
    canvas.scale(escala);
    canvas.drawPath(
      icono.path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = aEscala ? _grosor : _grosor / escala
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Pintor anterior) =>
      icono != anterior.icono ||
      color != anterior.color ||
      aEscala != anterior.aEscala;
}
