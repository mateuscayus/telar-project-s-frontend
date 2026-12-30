import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// El contenido que se desplaza y, debajo, lo que queda fijo. Mientras el pie
/// tapa algo lleva una línea y una sombra, para que se note que va encima; al
/// llegar al final se van.
class ConPie extends StatefulWidget {
  const ConPie({
    super.key,
    required this.contenido,
    required this.pie,
    this.montar,
    this.fondo = Colores.fondoBase,
  });

  final Widget contenido;

  /// Vacío, todo el alto es del contenido.
  final Widget? pie;

  /// Lo que envuelve al pie entero, con su fondo: para moverlo.
  final Widget Function(Widget pie)? montar;
  final Color fondo;

  @override
  State<ConPie> createState() => _ConPieState();
}

class _ConPieState extends State<ConPie> {
  bool _tapa = false;

  /// Solo el desplazamiento de la pantalla, no el de un campo de texto.
  bool _revisar(ScrollMetrics medidas, int profundidad) {
    if (profundidad == 0 && medidas.axis == Axis.vertical) {
      final tapa = medidas.extentAfter > Bordes.grosor;
      if (tapa != _tapa) setState(() => _tapa = tapa);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final pie = _pie();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) => _revisar(n.metrics, n.depth),
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) => _revisar(n.metrics, n.depth),
              child: widget.contenido,
            ),
          ),
        ),
        if (pie != null) widget.montar?.call(pie) ?? pie,
      ],
    );
  }

  Widget? _pie() {
    if (widget.pie == null) return null;
    final oscuro = widget.fondo == Colores.fondoInverso;
    return AnimatedContainer(
      duration: duracionSuave(context),
      curve: curvaSuave,
      decoration: BoxDecoration(
        color: widget.fondo,
        boxShadow: _tapa && !oscuro ? Sombras.hojaInferior : null,
      ),
      // Encima: así la línea no mueve nada.
      foregroundDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: !_tapa
                ? Colores.bordeSutil.withValues(alpha: 0)
                : oscuro
                ? Colores.bordeControl
                : Colores.bordeSutil,
          ),
        ),
      ),
      child: widget.pie,
    );
  }
}
