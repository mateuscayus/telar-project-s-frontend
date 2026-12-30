import 'package:flutter/material.dart';

/// Cambia lo que muestra sin golpe: primero se apaga uno y después se aclara
/// el otro, sin que se crucen. Se distinguen por su `key`.
class Relevo extends StatelessWidget {
  const Relevo({
    super.key,
    required this.child,
    this.alineacion = Alignment.center,
    this.crece = false,
  });

  final Widget? child;
  final Alignment alineacion;

  /// Si además crece desde su lado de abajo, como un globo que sale de ahí.
  final bool crece;

  static const double _desde = 0.9;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2,
    switchInCurve: const Interval(0.5, 1, curve: Curves.easeOut),
    switchOutCurve: const Interval(0.5, 1, curve: Curves.easeOut),
    layoutBuilder: (actual, anteriores) =>
        Stack(alignment: alineacion, children: [...anteriores, ?actual]),
    transitionBuilder: (child, animacion) => FadeTransition(
      opacity: animacion,
      child: crece
          ? ScaleTransition(
              alignment: Alignment.bottomCenter,
              scale: Tween(begin: _desde, end: 1.0).animate(animacion),
              child: child,
            )
          : child,
    ),
    child: child,
  );
}
