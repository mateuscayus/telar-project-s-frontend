import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/boton_de_accion.dart';

enum TipoDeAviso {
  informacion(
    'Información',
    Iconos.informacion,
    Colores.fondoHundido,
    Colores.textoPrincipal,
  ),
  exito('Éxito', Iconos.exito, Colores.fondoExito, Colores.textoExito),
  advertencia(
    'Advertencia',
    Iconos.advertencia,
    Colores.fondoAdvertencia,
    Colores.textoAdvertencia,
  ),
  error('Error', Iconos.alerta, Colores.fondoError, Colores.textoError);

  const TipoDeAviso(this._nombre, this._icono, this._fondo, this._color);

  final String _nombre;
  final TrazoDeIcono _icono;
  final Color _fondo;
  final Color _color;
}

/// Mensaje fijo que explica algo importante antes de seguir. Uno por pantalla
/// y cerca de lo que explica.
class Aviso extends StatelessWidget {
  const Aviso({
    super.key,
    required this.titulo,
    this.descripcion,
    this.tipo = TipoDeAviso.informacion,
    this.accion,
    this.alTocarAccion,
  }) : assert(
         (accion == null) == (alTocarAccion == null),
         'La acción lleva su texto y lo que hace.',
       );

  /// Lo que pasa.
  final String titulo;

  /// Qué hacer, en una línea. Sin ella, el título lo dice todo.
  final String? descripcion;
  final TipoDeAviso tipo;

  /// El texto del botón, si lleva.
  final String? accion;
  final VoidCallback? alTocarAccion;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      Espacios.e4,
      Espacios.e4,
      Espacios.e4,
      Espacios.e4 - (accion == null ? 0 : BotonDeAccion.holgura),
    ),
    decoration: BoxDecoration(
      color: tipo._fondo,
      borderRadius: BorderRadius.circular(Radios.md),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espacios.e3,
      children: [
        Icono(tipo._icono, color: tipo._color, etiqueta: tipo._nombre),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espacios.e1,
                  children: [
                    Text(
                      titulo,
                      style: Tipografia.cuerpo16Fuerte.copyWith(
                        color: tipo._color,
                      ),
                    ),
                    if (descripcion != null)
                      Text(
                        descripcion!,
                        style: Tipografia.cuerpo14.copyWith(
                          color: Colores.textoPrincipal,
                        ),
                      ),
                  ],
                ),
              ),
              if (accion != null)
                Padding(
                  padding: const EdgeInsets.only(
                    top: Espacios.e1 - BotonDeAccion.holgura,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: BotonDeAccion(
                      texto: accion!,
                      estilo: Tipografia.cuerpo14Fuerte.copyWith(
                        color: tipo._color,
                      ),
                      borde: tipo._color,
                      relleno: const EdgeInsets.symmetric(
                        horizontal: Espacios.e4,
                        vertical: 10,
                      ),
                      alTocar: alTocarAccion!,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
