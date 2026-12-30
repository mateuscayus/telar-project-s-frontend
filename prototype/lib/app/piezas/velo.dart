import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Oscurece una foto de a poco, para que se lea lo que va encima.
class Velo extends StatelessWidget {
  const Velo({
    super.key,
    this.haciaArriba = false,
    this.desde = 0,
    this.hasta = 1,
    this.color = Colores.fondoInverso,
    this.suave = false,
  });

  /// Si lo oscuro queda arriba.
  final bool haciaArriba;

  /// Dónde empieza y dónde ya es pleno, de 0 a 1 en esa dirección.
  final double desde;
  final double hasta;
  final Color color;

  /// Si arranca y termina de a poco, para que no se note dónde.
  final bool suave;

  static const _pasos = 8;

  List<double> get _avances =>
      suave ? [for (var i = 0; i <= _pasos; i++) i / _pasos] : const [0, 1];

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: haciaArriba ? Alignment.bottomCenter : Alignment.topCenter,
          end: haciaArriba ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [
            for (final t in _avances)
              color.withValues(
                alpha:
                    color.a * (suave ? Curves.easeInOutSine.transform(t) : t),
              ),
          ],
          stops: [for (final t in _avances) desde + (hasta - desde) * t],
        ),
      ),
    ),
  );
}
