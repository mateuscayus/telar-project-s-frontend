import 'package:flutter/material.dart';

/// Cuánto tarda en cambiar lo que se elige: suave, pero rápido. Nada si el
/// teléfono pide reducir el movimiento.
Duration duracionSuave(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : kThemeAnimationDuration;

const curvaSuave = Curves.easeInOut;

/// Una caja que pasa de un color o un borde a otro sin saltar.
class CajaSuave extends StatelessWidget {
  const CajaSuave({super.key, required this.decoracion, required this.child});

  final Decoration decoracion;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Decoration>(
    tween: DecorationTween(end: decoracion),
    duration: duracionSuave(context),
    curve: curvaSuave,
    builder: (_, actual, child) =>
        DecoratedBox(decoration: actual, child: child),
    child: child,
  );
}

/// Un texto que pasa de un color a otro sin saltar.
class TextoSuave extends StatelessWidget {
  const TextoSuave(this.texto, {super.key, required this.estilo});

  final String texto;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) => AnimatedDefaultTextStyle(
    style: DefaultTextStyle.of(context).style.merge(estilo),
    duration: duracionSuave(context),
    curve: curvaSuave,
    child: Text(texto, textAlign: TextAlign.center),
  );
}

/// Lo que aparece al elegir y se va al dejar de elegir, como un check: crece y
/// se aclara, o al revés.
class Aparece extends StatelessWidget {
  const Aparece({
    super.key,
    required this.visible,
    required this.child,
    this.abreLugar = false,
  });

  final bool visible;
  final Widget child;

  /// Si empuja a lo que tiene al lado, el lugar también se abre de a poco.
  final bool abreLugar;

  static const double _desde = 0.6;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: duracionSuave(context),
    switchInCurve: curvaSuave,
    switchOutCurve: curvaSuave,
    transitionBuilder: (child, animacion) {
      final dibujo = FadeTransition(
        opacity: animacion,
        child: ScaleTransition(
          scale: Tween(begin: _desde, end: 1.0).animate(animacion),
          child: child,
        ),
      );
      return abreLugar
          ? SizeTransition(
              sizeFactor: animacion,
              axis: Axis.horizontal,
              child: dibujo,
            )
          : dibujo;
    },
    child: visible ? child : null,
  );
}
