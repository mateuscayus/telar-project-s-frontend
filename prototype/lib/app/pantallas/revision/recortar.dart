import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../piezas/botones.dart';
import '../../piezas/imagen.dart';
import '../../piezas/pantalla.dart';

/// Recortar la foto moviendo sus esquinas. Devuelve la parte que queda.
class PantallaDeRecorte extends StatefulWidget {
  const PantallaDeRecorte({super.key});

  @override
  State<PantallaDeRecorte> createState() => _PantallaDeRecorteState();
}

class _PantallaDeRecorteState extends State<PantallaDeRecorte> {
  static const double _minimo = 0.3;

  /// Ya deja afuera el número de la casa.
  Rect _marco = const Rect.fromLTWH(0, 0, 0.8, 1);

  void _mover(Alignment esquina, Offset cuanto) => setState(() {
    final m = _marco;
    _marco = Rect.fromLTRB(
      esquina.x < 0 ? (m.left + cuanto.dx).clamp(0, m.right - _minimo) : m.left,
      esquina.y < 0 ? (m.top + cuanto.dy).clamp(0, m.bottom - _minimo) : m.top,
      esquina.x > 0
          ? (m.right + cuanto.dx).clamp(m.left + _minimo, 1)
          : m.right,
      esquina.y > 0
          ? (m.bottom + cuanto.dy).clamp(m.top + _minimo, 1)
          : m.bottom,
    );
  });

  @override
  Widget build(BuildContext context) => Pantalla(
    oscura: true,
    separacion: Espacios.e8,
    contenido: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Espacios.e2,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Recorta la foto',
              style: Tipografia.titulo22.copyWith(color: Colores.textoInverso),
            ),
          ),
          Text(
            'Mueve las esquinas hasta que no se vea el número de tu casa.',
            style: Tipografia.cuerpo16.copyWith(color: Colores.textoInverso),
          ),
        ],
      ),
      SizedBox(
        height: MediaQuery.sizeOf(context).height >= 700 ? Espacios.e8 : 0,
      ),
      FotoEntera(
        proporcion: Riesgos.foto.proporcion,
        child: LayoutBuilder(builder: (_, caja) => _editor(caja.biggest)),
      ),
    ],
    acciones: [
      Boton(
        texto: 'Usar recorte',
        tipo: TipoDeBoton.secundario,
        alTocar: () => Navigator.pop(context, _marco),
      ),
      Center(
        child: BotonDeTexto(
          texto: 'Cancelar',
          claro: true,
          alTocar: () => Navigator.pop(context),
        ),
      ),
    ],
  );

  Widget _editor(Size foto) {
    final marco = Rect.fromLTRB(
      _marco.left * foto.width,
      _marco.top * foto.height,
      _marco.right * foto.width,
      _marco.bottom * foto.height,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: Imagen(Riesgos.foto)),
        Positioned.fill(child: CustomPaint(painter: _Marco(marco))),
        for (final (esquina, nombre) in const [
          (Alignment.topLeft, 'Esquina de arriba a la izquierda'),
          (Alignment.topRight, 'Esquina de arriba a la derecha'),
          (Alignment.bottomLeft, 'Esquina de abajo a la izquierda'),
          (Alignment.bottomRight, 'Esquina de abajo a la derecha'),
        ])
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: esquina.withinRect(marco),
              width: Tamanos.toque,
              height: Tamanos.toque,
            ),
            child: Semantics(
              label: nombre,
              child: MouseRegion(
                cursor: SystemMouseCursors.move,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => _mover(
                    esquina,
                    Offset(d.delta.dx / foto.width, d.delta.dy / foto.height),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Oscurece lo que queda afuera y dibuja el marco con sus esquinas.
class _Marco extends CustomPainter {
  const _Marco(this.marco);

  final Rect marco;

  static const double _largo = 26;
  static const double _grosor = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(marco),
      Paint()..color = Colores.fondoVelo,
    );
    final linea = Paint()
      ..color = Colores.fondoSuperficie
      ..style = PaintingStyle.stroke
      ..strokeWidth = Bordes.grosorFoco;
    canvas.drawRect(marco, linea);
    linea.strokeWidth = _grosor;
    for (final e in const [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ]) {
      final p = e.withinRect(marco);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - e.x * _largo, p.dy)
          ..lineTo(p.dx, p.dy)
          ..lineTo(p.dx, p.dy - e.y * _largo),
        linea,
      );
    }
  }

  @override
  bool shouldRepaint(_Marco anterior) => marco != anterior.marco;
}
