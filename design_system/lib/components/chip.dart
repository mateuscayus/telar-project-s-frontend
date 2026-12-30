import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/suave.dart';
import 'base/tocable.dart';

/// Opción corta que se toca para elegirla, entre pocas que se ven a la vez.
class ChipTelar extends StatelessWidget {
  const ChipTelar({
    super.key,
    required this.texto,
    required this.elegido,
    required this.alCambiar,
  });

  final String texto;
  final bool elegido;

  /// Vacío, queda deshabilitado.
  final ValueChanged<bool>? alCambiar;

  static const double _alto = 44;
  static const double _check = 20;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: elegido,
    enabled: alCambiar != null,
    child: Tocable(
      alTocar: alCambiar == null ? null : () => alCambiar!(!elegido),
      dibujar: (estados) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: (Tamanos.toque - _alto) / 2,
        ),
        child: AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.completo,
          child: AnimatedContainer(
            duration: duracionSuave(context),
            curve: curvaSuave,
            constraints: const BoxConstraints(
              minWidth: Tamanos.toque,
              minHeight: _alto,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Espacios.e4,
              vertical: Espacios.e2,
            ),
            decoration: BoxDecoration(
              color: elegido
                  ? estados.elegir(
                      normal: Colores.fondoAccion,
                      hover: Colores.fondoAccionHover,
                      presionado: Colores.fondoAccionPresionado,
                      deshabilitado: Colores.iconoDeshabilitado,
                    )
                  : estados.elegir(
                      normal: Colores.fondoSuperficie,
                      hover: Colores.fondoSuperficieHover,
                      presionado: Colores.fondoHundido,
                      deshabilitado: Colores.fondoDeshabilitado,
                    ),
              borderRadius: BorderRadius.circular(Radios.completo),
              border: elegido
                  ? null
                  : Border.all(
                      color: estados.elegir(
                        normal: Colores.bordeControl,
                        hover: Colores.bordeFuerte,
                        presionado: Colores.bordeControl,
                        deshabilitado: Colores.bordeSutil,
                      ),
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Aparece(
                  visible: elegido,
                  abreLugar: true,
                  child: const Padding(
                    padding: EdgeInsets.only(right: Espacios.e1),
                    child: Icono(
                      Iconos.check,
                      tamano: _check,
                      color: Colores.iconoInverso,
                    ),
                  ),
                ),
                Flexible(
                  child: TextoSuave(
                    texto,
                    estilo:
                        (estados.deshabilitado
                                ? Tipografia.cuerpo14
                                : Tipografia.cuerpo14Fuerte)
                            .copyWith(
                              color: elegido
                                  ? Colores.textoInverso
                                  : estados.deshabilitado
                                  ? Colores.textoDeshabilitado
                                  : Colores.textoPrincipal,
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
