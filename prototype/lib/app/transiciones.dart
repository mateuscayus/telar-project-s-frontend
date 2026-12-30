import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Cómo entra una pantalla cuando no se empuja desde el costado.
enum Transicion { disolver, revelar }

class RutaConTransicion<T> extends PageRouteBuilder<T> {
  RutaConTransicion({
    required super.settings,
    required WidgetBuilder construir,
    required Transicion transicion,
  }) : super(
         pageBuilder: (context, _, _) => construir(context),
         transitionDuration: transicion == Transicion.disolver
             ? const Duration(milliseconds: 350)
             : const Duration(milliseconds: 700),
         transitionsBuilder: (context, animacion, _, child) =>
             MediaQuery.disableAnimationsOf(context)
             ? child
             : transicion == Transicion.disolver
             ? FadeTransition(opacity: animacion, child: child)
             : ClipPath(
                 clipper: _Circulo(
                   CurvedAnimation(parent: animacion, curve: Curves.easeInOut),
                 ),
                 child: child,
               ),
       );
}

/// Un círculo que crece desde el centro hasta cubrir la pantalla.
class _Circulo extends CustomClipper<Path> {
  _Circulo(this.animacion) : super(reclip: animacion);

  final Animation<double> animacion;

  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(
        center: size.center(Offset.zero),
        radius:
            math.sqrt(size.width * size.width + size.height * size.height) /
            2 *
            animacion.value,
      ),
    );

  @override
  bool shouldReclip(_Circulo anterior) => animacion != anterior.animacion;
}
