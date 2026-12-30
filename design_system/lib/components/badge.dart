import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';

enum TipoDeBadge {
  neutro(null, Colores.fondoHundido, Colores.textoPrincipal),

  /// Solo para lo que sugiere la IA.
  ia(Iconos.destellosIa, Colores.fondoAcento, Colores.textoAcento),
  exito(Iconos.exito, Colores.fondoExito, Colores.textoExito),
  advertencia(
    Iconos.advertencia,
    Colores.fondoAdvertencia,
    Colores.textoAdvertencia,
  ),
  error(Iconos.alerta, Colores.fondoError, Colores.textoError),

  /// Lo que tiene un valor extra, como «Pieza certificada».
  destacado(Iconos.premio, Colores.fondoDestacado, Colores.textoDestacado);

  const TipoDeBadge(this._icono, this._fondo, this._color);

  final TrazoDeIcono? _icono;
  final Color _fondo;
  final Color _color;
}

/// Etiqueta corta que describe una pieza o un estado. No se toca: para eso
/// está `ChipTelar`.
class BadgeTelar extends StatelessWidget {
  const BadgeTelar(
    this.texto, {
    super.key,
    this.tipo = TipoDeBadge.neutro,
    this.icono,
  }) : assert(
         icono == null || tipo == TipoDeBadge.neutro,
         'Solo el neutro elige su ícono; los demás ya traen el suyo.',
       );

  /// Una o dos palabras.
  final String texto;
  final TipoDeBadge tipo;

  /// El ícono del neutro, que es el único que puede ir sin ninguno.
  final TrazoDeIcono? icono;

  static const double _icono = 16;

  @override
  Widget build(BuildContext context) {
    final dibujo = icono ?? tipo._icono;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Espacios.e2,
        vertical: Espacios.e1,
      ),
      decoration: BoxDecoration(
        color: tipo._fondo,
        borderRadius: BorderRadius.circular(Radios.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Espacios.e1,
        children: [
          if (dibujo != null) Icono(dibujo, tamano: _icono, color: tipo._color),
          Flexible(
            child: Text(
              texto,
              style: Tipografia.cuerpo14Fuerte.copyWith(color: tipo._color),
            ),
          ),
        ],
      ),
    );
  }
}
