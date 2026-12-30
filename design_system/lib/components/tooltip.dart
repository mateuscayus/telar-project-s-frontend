import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/medir.dart';
import 'base/ruta_anclada.dart';
import 'base/tocable.dart';

/// Un término con su ícono de ayuda. Al tocarlo se abre un globo corto que lo
/// explica. Nunca lleva información necesaria para seguir.
class TooltipTelar extends StatefulWidget {
  const TooltipTelar({
    super.key,
    required this.termino,
    required this.texto,
    this.conTermino = true,
  });

  final String termino;

  /// La explicación, en dos líneas como máximo.
  final String texto;

  /// Sin él solo se ve el ícono; el lector de pantalla igual lee el término.
  final bool conTermino;

  static const double _icono = 20;

  @override
  State<TooltipTelar> createState() => _TooltipTelarState();
}

class _TooltipTelarState extends State<TooltipTelar> {
  final _icono = GlobalKey();

  void _abrir() => Navigator.of(context).push(
    RutaAnclada<void>(
      ancla: _icono.currentContext!,
      construir: (context, ancla) => Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: widget.termino,
        child: _GloboAnclado(texto: widget.texto, ancla: ancla),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: 'Ayuda: ${widget.termino}',
    child: Tocable(
      alTocar: _abrir,
      dibujar: (estados) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: Tamanos.toque,
          minHeight: Tamanos.toque,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: widget.conTermino
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          spacing: Espacios.e1,
          children: [
            if (widget.conTermino)
              Flexible(
                child: ExcludeSemantics(
                  child: Text(
                    widget.termino,
                    textWidthBasis: TextWidthBasis.longestLine,
                    style: Tipografia.cuerpo14Fuerte.copyWith(
                      color: Colores.textoPrincipal,
                    ),
                  ),
                ),
              ),
            AnilloDeFoco(
              visible: estados.enfocado,
              radio: Radios.completo,
              child: Icono(
                Iconos.ayuda,
                key: _icono,
                tamano: TooltipTelar._icono,
                color: Colores.iconoPrincipal,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pone el globo arriba del ícono si entra; si no, donde haya más lugar. La
/// flecha va al centro del globo, al inicio o al final.
class _GloboAnclado extends StatelessWidget {
  const _GloboAnclado({required this.texto, required this.ancla});

  final String texto;
  final Rect ancla;

  static const double _aire = Espacios.e2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      final pantalla = limites.biggest;
      final seguro = MediaQuery.paddingOf(context);
      final ancho = math.min(
        GloboDeTooltip.ancho,
        pantalla.width - seguro.horizontal - _aire * 2,
      );

      final arriba = ancla.top - _aire * 2 - seguro.top;
      final abajo = pantalla.height - ancla.bottom - _aire * 2 - seguro.bottom;
      final vaArriba =
          GloboDeTooltip.alto(context, texto, ancho) <= arriba ||
          arriba >= abajo;

      // De dónde sale la flecha, medido desde la izquierda del globo.
      const punta = Espacios.e4 + GloboDeTooltip.anchoDeFlecha / 2;
      const orilla = Radios.sm + GloboDeTooltip.anchoDeFlecha / 2;
      final centro = ancla.center.dx;
      final minimo = seguro.left + _aire;
      final maximo = pantalla.width - seguro.right - _aire - ancho;
      final izquierda = [centro - ancho / 2, centro - punta]
          .followedBy([centro - ancho + punta])
          .firstWhere(
            (x) => x >= minimo && x <= maximo,
            orElse: () => (centro - ancho / 2).clamp(minimo, maximo),
          );

      return Stack(
        children: [
          Positioned(
            left: izquierda,
            width: ancho,
            top: vaArriba ? null : ancla.bottom + _aire,
            bottom: vaArriba ? pantalla.height - ancla.top + _aire : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.max(0, vaArriba ? arriba : abajo),
              ),
              child: GloboDeTooltip(
                texto: texto,
                flechaAbajo: vaArriba,
                flecha: (centro - izquierda).clamp(orilla, ancho - orilla),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// El globo con su flecha.
class GloboDeTooltip extends StatelessWidget {
  const GloboDeTooltip({
    super.key,
    required this.texto,
    this.flechaAbajo = true,
    this.flecha = ancho / 2,
  });

  final String texto;

  /// Abajo cuando el globo va arriba del ícono.
  final bool flechaAbajo;

  /// Dónde está la punta, desde la izquierda.
  final double flecha;

  static const double ancho = 260;
  static const double anchoDeFlecha = 16;
  static const double _altoDeFlecha = 8;
  static const _relleno = EdgeInsets.symmetric(
    horizontal: Espacios.e3,
    vertical: Espacios.e2,
  );

  static double alto(BuildContext context, String texto, double ancho) =>
      medir(
        context,
        texto,
        Tipografia.cuerpo14,
        (m) => m.height,
        ancho: math.max(0, ancho - _relleno.horizontal),
      ) +
      _relleno.vertical +
      _altoDeFlecha;

  @override
  Widget build(BuildContext context) {
    final punta = Padding(
      padding: EdgeInsets.only(left: flecha - anchoDeFlecha / 2),
      child: CustomPaint(
        size: const Size(anchoDeFlecha, _altoDeFlecha),
        painter: _Flecha(haciaAbajo: flechaAbajo),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!flechaAbajo) punta,
        Flexible(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colores.fondoInverso,
              borderRadius: BorderRadius.circular(Radios.sm),
              boxShadow: Sombras.flotante,
            ),
            child: SingleChildScrollView(
              padding: _relleno,
              child: Text(
                texto,
                style: Tipografia.cuerpo14.copyWith(
                  color: Colores.textoInverso,
                ),
              ),
            ),
          ),
        ),
        if (flechaAbajo) punta,
      ],
    );
  }
}

class _Flecha extends CustomPainter {
  const _Flecha({required this.haciaAbajo});

  final bool haciaAbajo;

  @override
  void paint(Canvas canvas, Size size) {
    final base = haciaAbajo ? 0.0 : size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, base)
        ..lineTo(size.width, base)
        ..lineTo(size.width / 2, size.height - base)
        ..close(),
      Paint()..color = Colores.fondoInverso,
    );
  }

  @override
  bool shouldRepaint(_Flecha anterior) => haciaAbajo != anterior.haciaAbajo;
}
