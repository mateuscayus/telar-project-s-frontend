import 'package:flutter/material.dart';

import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/pista_de_switch.dart';
import 'base/tocable.dart';

/// Activa o desactiva algo al instante.
///
/// Con título y descripción va `FilaDeLista.conSwitch`.
class SwitchTelar extends StatelessWidget {
  const SwitchTelar({
    super.key,
    required this.texto,
    required this.activo,
    required this.alCambiar,
    this.conTexto = true,
  });

  /// En positivo: «Mostrar el precio», no «Ocultar el precio».
  final String texto;
  final bool activo;

  /// Vacío, queda deshabilitado.
  final ValueChanged<bool>? alCambiar;

  /// Sin él solo se ve el switch; el lector de pantalla igual lee el texto.
  final bool conTexto;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    toggled: activo,
    enabled: alCambiar != null,
    label: conTexto ? null : texto,
    child: Tocable(
      alTocar: alCambiar == null ? null : () => alCambiar!(!activo),
      dibujar: (estados) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Tamanos.toque),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: Espacios.e4,
          children: [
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
            AnilloDeFoco(
              visible: estados.enfocado,
              radio: Radios.completo,
              child: PistaDeSwitch(activo: activo, estados: estados),
            ),
          ],
        ),
      ),
    ),
  );
}
