import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../tokens/dimensiones.dart';

/// Algo que flota junto a lo que se tocó: el menú y el tooltip.
///
/// Se cierra al tocar fuera, con Esc o con atrás, y sigue a su ancla si la
/// pantalla gira o cambia de tamaño.
class RutaAnclada<T> extends PopupRoute<T> {
  RutaAnclada({required this.ancla, required this.construir});

  final BuildContext ancla;
  final Widget Function(BuildContext context, Rect ancla) construir;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => 'Cerrar';

  @override
  Duration get transitionDuration =>
      MediaQuery.disableAnimationsOf(navigator!.context)
      ? Duration.zero
      : kThemeAnimationDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => FadeTransition(
    opacity: animation,
    child: Material(
      type: MaterialType.transparency,
      child: _Anclado(ancla: ancla, construir: construir),
    ),
  );
}

class _Anclado extends StatefulWidget {
  const _Anclado({required this.ancla, required this.construir});

  final BuildContext ancla;
  final Widget Function(BuildContext context, Rect ancla) construir;

  @override
  State<_Anclado> createState() => _AncladoState();
}

class _AncladoState extends State<_Anclado> {
  late Rect _ancla = _medir();

  Rect _medir() {
    final caja = widget.ancla.findRenderObject()! as RenderBox;
    final capa =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    return MatrixUtils.transformRect(
      caja.getTransformTo(capa),
      Offset.zero & caja.size,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con otro tamaño de pantalla o el teclado, el ancla se mueve en este
    // mismo cuadro: se vuelve a medir cuando ya está en su lugar.
    MediaQuery.sizeOf(context);
    MediaQuery.viewInsetsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.ancla.mounted) return;
      final nueva = _medir();
      if (nueva != _ancla) setState(() => _ancla = nueva);
    });
  }

  @override
  Widget build(BuildContext context) => widget.construir(context, _ancla);
}

/// Pone el contenido debajo del ancla, o arriba si ahí hay más lugar.
class JuntoAlAncla extends SingleChildLayoutDelegate {
  const JuntoAlAncla({
    required this.ancla,
    required this.seguro,
    required this.anchoDelAncla,
  });

  final Rect ancla;

  /// Lo que tapan la barra de estado, la cámara y el teclado.
  final EdgeInsets seguro;

  /// Si mide lo mismo que el ancla o lo que pida su contenido.
  final bool anchoDelAncla;

  static const double _aire = Espacios.e2;

  double _abajo(Size pantalla) =>
      pantalla.height - seguro.bottom - _aire - (ancla.bottom + _aire);

  double get _arriba => ancla.top - _aire - (seguro.top + _aire);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final ancho = math.max<double>(
      0,
      constraints.maxWidth - seguro.horizontal - _aire * 2,
    );
    final alto = math.max<double>(
      0,
      math.max(_abajo(constraints.biggest), _arriba),
    );
    return anchoDelAncla
        ? BoxConstraints.tightFor(width: ancla.width)
              .copyWith(minHeight: 0, maxHeight: alto)
        : BoxConstraints(maxWidth: ancho, maxHeight: alto);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final abajo = childSize.height <= _abajo(size) || _abajo(size) >= _arriba;
    final limite = size.width - seguro.right - _aire;
    final x = ancla.left + childSize.width > limite
        ? ancla.right - childSize.width
        : ancla.left;
    return Offset(
      anchoDelAncla
          ? ancla.left
          : x.clamp(
              seguro.left + _aire,
              math.max(seguro.left + _aire, limite - childSize.width),
            ),
      abajo ? ancla.bottom + _aire : ancla.top - _aire - childSize.height,
    );
  }

  @override
  bool shouldRelayout(JuntoAlAncla anterior) =>
      ancla != anterior.ancla ||
      seguro != anterior.seguro ||
      anchoDelAncla != anterior.anchoDelAncla;
}
