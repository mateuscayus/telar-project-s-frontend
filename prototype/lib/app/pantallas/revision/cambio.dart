import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../piezas/adjuntar.dart';
import '../../piezas/imagen.dart';

/// Lo que mide la foto de la pieza en el perfil.
const double _proporcionDeLaFoto = 354 / 144;

/// Cómo estaba un dato: con rayitas, porque ya no va.
class CajaDeAntes extends StatelessWidget {
  const CajaDeAntes({
    super.key,
    required this.child,
    this.relleno = const EdgeInsets.all(Espacios.e3),
  });

  final Widget child;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) => BordePunteado(
    child: Padding(padding: relleno, child: child),
  );
}

/// Cómo queda un dato, ya corregido.
class CajaDeAhora extends StatelessWidget {
  const CajaDeAhora({
    super.key,
    required this.child,
    this.relleno = const EdgeInsets.all(Espacios.e3),
  });

  final Widget child;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) => Container(
    padding: relleno,
    decoration: BoxDecoration(
      color: Colores.fondoSuperficie,
      borderRadius: BorderRadius.circular(Radios.md),
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Radios.md),
      border: Border.all(color: Colores.fondoExitoFuerte),
    ),
    child: child,
  );
}

/// La foto de la pieza, con el número de la casa marcado si se ve.
class FotoDeLaPieza extends StatelessWidget {
  const FotoDeLaPieza({
    super.key,
    this.foto = Riesgos.foto,
    this.recorte,
    this.conMarca = false,
  });

  final Foto foto;
  final Rect? recorte;
  final bool conMarca;

  static const double _marca = 3;

  @override
  Widget build(BuildContext context) => FotoEntera(
    proporcion: _proporcionDeLaFoto,
    child: LayoutBuilder(
      builder: (_, caja) {
        const n = Riesgos.numero;
        const e = Riesgos.encuadre;
        return Stack(
          fit: StackFit.expand,
          children: [
            Imagen(foto, recorte: recorte, radio: Radios.md),
            if (conMarca)
              Positioned(
                left: (n.left - e.left) / e.width * caja.maxWidth,
                top: (n.top - e.top) / e.height * caja.maxHeight,
                width: n.width / e.width * caja.maxWidth,
                height: n.height / e.height * caja.maxHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radios.sm),
                    border: Border.all(
                      color: Colores.fondoPeligro,
                      width: _marca,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
