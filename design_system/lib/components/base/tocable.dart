import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../tokens/colores.dart';
import '../../tokens/dimensiones.dart';

/// Lo que comparte todo lo que se toca: hover, presionado, foco con teclado y
/// deshabilitado. Cada componente dibuja lo suyo según esos estados.
class Tocable extends StatefulWidget {
  const Tocable({super.key, required this.alTocar, required this.dibujar});

  /// Vacío, queda deshabilitado.
  final VoidCallback? alTocar;
  final Widget Function(Set<WidgetState> estados) dibujar;

  @override
  State<Tocable> createState() => _TocableState();
}

class _TocableState extends State<Tocable> {
  bool _hover = false;
  bool _presionado = false;
  bool _foco = false;

  late final _acciones = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _tocar()),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) => _tocar(),
    ),
  };

  void _tocar() {
    Feedback.forTap(context);
    widget.alTocar?.call();
  }

  void _presionar(bool valor) => setState(() => _presionado = valor);

  @override
  void didUpdateWidget(Tocable anterior) {
    super.didUpdateWidget(anterior);
    if (widget.alTocar == null) _presionado = false;
  }

  @override
  Widget build(BuildContext context) {
    final habilitado = widget.alTocar != null;
    return MouseRegion(
      cursor: habilitado ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: FocusableActionDetector(
        enabled: habilitado,
        mouseCursor: MouseCursor.defer,
        actions: _acciones,
        onShowFocusHighlight: (v) => setState(() => _foco = v),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: habilitado ? (_) => _presionar(true) : null,
          onTapUp: habilitado ? (_) => _presionar(false) : null,
          onTapCancel: habilitado ? () => _presionar(false) : null,
          onTap: habilitado ? _tocar : null,
          child: widget.dibujar({
            if (!habilitado) WidgetState.disabled,
            if (habilitado && _hover) WidgetState.hovered,
            if (habilitado && _presionado) WidgetState.pressed,
            if (habilitado && _foco) WidgetState.focused,
            ...EstadosDeMuestra.de(context),
          }),
        ),
      ),
    );
  }
}

/// Fuerza estados en lo que tiene dentro, para verlos quietos en el catálogo.
class EstadosDeMuestra extends InheritedWidget {
  const EstadosDeMuestra({
    super.key,
    required this.estados,
    required super.child,
  });

  final Set<WidgetState> estados;

  static Set<WidgetState> de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstadosDeMuestra>()?.estados ??
      const {};

  @override
  bool updateShouldNotify(EstadosDeMuestra anterior) =>
      !setEquals(estados, anterior.estados);
}

extension EligePorEstado on Set<WidgetState> {
  bool get deshabilitado => contains(WidgetState.disabled);
  bool get enfocado => contains(WidgetState.focused);
  bool get conHover => contains(WidgetState.hovered);

  /// El valor del estado que manda. El foco no cambia colores: suma su anillo.
  T elegir<T>({
    required T normal,
    required T hover,
    required T presionado,
    required T deshabilitado,
  }) {
    if (contains(WidgetState.disabled)) return deshabilitado;
    if (contains(WidgetState.pressed)) return presionado;
    if (contains(WidgetState.hovered)) return hover;
    return normal;
  }
}

/// El anillo naranja del foco. Se dibuja por fuera, sin mover nada.
class AnilloDeFoco extends StatelessWidget {
  const AnilloDeFoco({
    super.key,
    required this.visible,
    required this.radio,
    required this.child,
  });

  final bool visible;

  /// El radio de lo que rodea; el anillo se abre lo que está separado.
  final double radio;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: visible ? _Anillo(radio) : null,
    child: child,
  );
}

class _Anillo extends CustomPainter {
  const _Anillo(this.radio);

  final double radio;

  @override
  void paint(Canvas canvas, Size size) {
    const afuera = Bordes.separacionFoco + Bordes.grosorFoco / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(afuera),
        Radius.circular(radio + afuera),
      ),
      Paint()
        ..color = Colores.bordeFoco
        ..style = PaintingStyle.stroke
        ..strokeWidth = Bordes.grosorFoco,
    );
  }

  @override
  bool shouldRepaint(_Anillo anterior) => radio != anterior.radio;
}
