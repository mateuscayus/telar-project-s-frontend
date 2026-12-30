import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import 'base/fila_de_control.dart';
import 'base/suave.dart';

/// Marca una o varias opciones de una lista. Si es una sola, va `RadioTelar`.
class CheckboxTelar extends StatelessWidget {
  const CheckboxTelar({
    super.key,
    required this.texto,
    required this.marcado,
    required this.alCambiar,
    this.error = false,
    this.conTexto = true,
  });

  final String texto;
  final bool marcado;

  /// Vacío, queda deshabilitado.
  final ValueChanged<bool>? alCambiar;
  final bool error;

  /// Sin él solo se ve la casilla; el lector de pantalla igual lee el texto.
  final bool conTexto;

  static const double _check = 18;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    checked: marcado,
    enabled: alCambiar != null,
    label: conTexto ? null : texto,
    validationResult: error
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none,
    child: FilaDeControl(
      texto: texto,
      conTexto: conTexto,
      radio: Radios.sm,
      alTocar: alCambiar == null ? null : () => alCambiar!(!marcado),
      dibujar: (estados) => AnimatedContainer(
        duration: duracionSuave(context),
        curve: curvaSuave,
        width: Tamanos.icono,
        height: Tamanos.icono,
        alignment: Alignment.center,
        decoration: decoracionDeControl(
          estados,
          marcado: marcado,
          error: error,
          radio: Radios.sm,
        ),
        child: Aparece(
          visible: marcado,
          child: const Icono(
            Iconos.check,
            tamano: _check,
            color: Colores.iconoInverso,
          ),
        ),
      ),
    ),
  );
}
