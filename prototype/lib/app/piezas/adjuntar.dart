import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Un borde de rayitas alrededor de lo que contiene.
class BordePunteado extends StatelessWidget {
  const BordePunteado({
    super.key,
    required this.child,
    this.grosor = Bordes.grosor,
    this.raya = Espacios.e1,
  });

  final Widget child;
  final double grosor;

  /// Lo que mide cada raya, y el espacio entre una y otra.
  final double raya;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _Rayitas(grosor, raya), child: child);
}

class _Rayitas extends CustomPainter {
  const _Rayitas(this.grosor, this.raya);

  final double grosor;
  final double raya;

  @override
  void paint(Canvas canvas, Size size) {
    final borde = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(grosor / 2),
          const Radius.circular(Radios.md),
        ),
      );
    final pincel = Paint()
      ..color = Colores.bordeControl
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    for (final tramo in borde.computeMetrics()) {
      for (var d = 0.0; d < tramo.length; d += raya * 2) {
        canvas.drawPath(tramo.extractPath(d, d + raya), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Rayitas anterior) =>
      grosor != anterior.grosor || raya != anterior.raya;
}

/// La caja de rayitas donde se agregan fotos.
class ZonaParaAdjuntar extends StatelessWidget {
  const ZonaParaAdjuntar({
    super.key,
    required this.texto,
    required this.alTocar,
    this.ayuda,
  });

  final String texto;
  final String? ayuda;
  final VoidCallback alTocar;

  static const double _alto = 180;

  @override
  Widget build(BuildContext context) => _Caja(
    alTocar: alTocar,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _alto),
      child: Padding(
        padding: const EdgeInsets.all(Espacios.e4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Espacios.e2,
          children: [
            const Icono(Iconos.camara, tamano: Espacios.e8),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Tipografia.cuerpo16Fuerte.copyWith(
                color: Colores.textoPrincipal,
              ),
            ),
            if (ayuda != null)
              Text(
                ayuda!,
                textAlign: TextAlign.center,
                style: Tipografia.cuerpo14.copyWith(
                  color: Colores.textoSecundario,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// La casilla de rayitas al final de una cuadrícula de fotos.
class CasillaParaAgregar extends StatelessWidget {
  const CasillaParaAgregar({super.key, required this.alTocar});

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => _Caja(
    alTocar: alTocar,
    child: AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(Espacios.e2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Espacios.e1,
            children: [
              const Icono(Iconos.mas),
              Text(
                'Agregar',
                style: Tipografia.cuerpo14Fuerte.copyWith(
                  color: Colores.textoPrincipal,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Caja extends StatelessWidget {
  const _Caja({required this.alTocar, required this.child});

  final VoidCallback alTocar;
  final Widget child;

  static const double _grosor = 1.5;
  static const double _raya = 6;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.md,
        child: BordePunteado(
          grosor: _grosor,
          raya: _raya,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: estados.elegir(
                normal: null,
                hover: Colores.fondoSuperficie,
                presionado: Colores.fondoHundido,
                deshabilitado: null,
              ),
              borderRadius: BorderRadius.circular(Radios.md),
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
