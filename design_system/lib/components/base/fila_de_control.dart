import 'package:flutter/material.dart';

import '../../tokens/colores.dart';
import '../../tokens/dimensiones.dart';
import '../../tokens/tipografia.dart';
import 'tocable.dart';

/// Un checkbox o un radio con su texto: se toca la fila entera.
class FilaDeControl extends StatelessWidget {
  const FilaDeControl({
    super.key,
    required this.texto,
    required this.conTexto,
    required this.radio,
    required this.alTocar,
    required this.dibujar,
  });

  final String texto;
  final bool conTexto;
  final double radio;
  final VoidCallback? alTocar;
  final Widget Function(Set<WidgetState> estados) dibujar;

  @override
  Widget build(BuildContext context) => Tocable(
    alTocar: alTocar,
    dibujar: (estados) => ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: Tamanos.toque,
        minHeight: Tamanos.toque,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: conTexto
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        spacing: Espacios.e3,
        children: [
          AnilloDeFoco(
            visible: estados.enfocado,
            radio: radio,
            child: dibujar(estados),
          ),
          if (conTexto)
            Flexible(
              child: Text(
                texto,
                style: Tipografia.cuerpo16.copyWith(
                  color: estados.deshabilitado
                      ? Colores.textoDeshabilitado
                      : Colores.textoPrincipal,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// El fondo y el borde de la casilla del checkbox y del círculo del radio.
BoxDecoration decoracionDeControl(
  Set<WidgetState> estados, {
  required bool marcado,
  required bool error,
  required double radio,
}) {
  final esquinas = BorderRadius.circular(radio);
  final conError = error && !estados.deshabilitado;
  if (marcado) {
    return BoxDecoration(
      color: conError
          ? Colores.fondoErrorFuerte
          : estados.elegir(
              normal: Colores.fondoAccion,
              hover: Colores.fondoAccionHover,
              presionado: Colores.fondoAccionHover,
              deshabilitado: Colores.iconoDeshabilitado,
            ),
      borderRadius: esquinas,
    );
  }
  return BoxDecoration(
    color: estados.elegir(
      normal: Colores.fondoSuperficie,
      hover: Colores.fondoSuperficieHover,
      presionado: Colores.fondoSuperficieHover,
      deshabilitado: Colores.fondoDeshabilitado,
    ),
    borderRadius: esquinas,
    border: conError
        ? Border.all(color: Colores.bordeError, width: Bordes.grosorFoco)
        : Border.all(
            color: estados.elegir(
              normal: Colores.bordeControl,
              hover: Colores.bordeFuerte,
              presionado: Colores.bordeFuerte,
              deshabilitado: Colores.bordeSutil,
            ),
          ),
  );
}
