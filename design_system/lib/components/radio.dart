import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import 'base/fila_de_control.dart';
import 'base/suave.dart';

/// Elige una sola opción de una lista de 2 a 5. Con 6 o más, va `Selector`.
class RadioTelar extends StatelessWidget {
  const RadioTelar({
    super.key,
    required this.texto,
    required this.marcado,
    required this.alElegir,
    this.error = false,
  });

  final String texto;
  final bool marcado;

  /// Vacío, queda deshabilitado.
  final VoidCallback? alElegir;
  final bool error;

  static const double _punto = 9;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    checked: marcado,
    inMutuallyExclusiveGroup: true,
    enabled: alElegir != null,
    validationResult: error
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none,
    child: FilaDeControl(
      texto: texto,
      conTexto: true,
      radio: Radios.completo,
      alTocar: alElegir,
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
          radio: Radios.completo,
        ),
        child: Aparece(
          visible: marcado,
          child: const SizedBox.square(
            dimension: _punto,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colores.fondoSuperficie,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
