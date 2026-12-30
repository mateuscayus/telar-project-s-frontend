import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Algo nuevo en la pantalla: sube un poco mientras se aclara.
class Entra extends StatelessWidget {
  const Entra({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duracionSuave(context),
    curve: Curves.easeOut,
    builder: (_, avance, child) => Opacity(
      opacity: avance,
      child: Transform.translate(
        offset: Offset(0, Espacios.e3 * (1 - avance)),
        child: child,
      ),
    ),
    child: child,
  );
}
