import 'package:flutter/material.dart';

import '../../tokens/colores.dart';
import '../../tokens/dimensiones.dart';
import '../../tokens/sombras.dart';
import 'suave.dart';
import 'tocable.dart';

/// Solo el dibujo del switch, para quien ya se toca entero.
class PistaDeSwitch extends StatelessWidget {
  const PistaDeSwitch({super.key, required this.activo, required this.estados});

  final bool activo;
  final Set<WidgetState> estados;

  static const double ancho = 52;
  static const double alto = 32;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: ancho,
    height: alto,
    child: CajaSuave(
      decoracion: BoxDecoration(
        color: activo
            ? estados.elegir(
                normal: Colores.fondoAccion,
                hover: Colores.fondoAccionHover,
                presionado: Colores.fondoAccionHover,
                deshabilitado: Colores.iconoDeshabilitado,
              )
            : estados.deshabilitado
            ? Colores.fondoDeshabilitado
            : Colores.fondoHundido,
        borderRadius: BorderRadius.circular(Radios.completo),
        border: activo
            ? null
            : Border.all(
                color: estados.elegir(
                  normal: Colores.bordeControl,
                  hover: Colores.bordeFuerte,
                  presionado: Colores.bordeFuerte,
                  deshabilitado: Colores.bordeSutil,
                ),
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacios.e1),
        child: AnimatedAlign(
          duration: duracionSuave(context),
          curve: curvaSuave,
          alignment: activo
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: const SizedBox.square(
            dimension: Tamanos.icono,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colores.fondoSuperficie,
                shape: BoxShape.circle,
                boxShadow: Sombras.boton,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
