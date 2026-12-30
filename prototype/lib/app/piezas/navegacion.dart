import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Un ícono que se toca en 48 × 48, sin fondo.
class BotonDeBarra extends StatelessWidget {
  const BotonDeBarra({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.alTocar,
    this.claro = false,
  });

  final TrazoDeIcono icono;
  final String etiqueta;
  final VoidCallback alTocar;

  /// Sobre un fondo oscuro.
  final bool claro;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: etiqueta,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.completo,
        child: SizedBox.square(
          dimension: Tamanos.toque,
          child: Center(
            child: Icono(
              icono,
              color: claro ? Colores.iconoInverso : Colores.iconoPrincipal,
            ),
          ),
        ),
      ),
    ),
  );
}

/// La barra de arriba: volver a la izquierda y, si hace falta, algo al lado.
class BarraDeNavegacion extends StatelessWidget {
  const BarraDeNavegacion({
    super.key,
    this.alVolver,
    this.centro,
    this.claro = false,
  });

  /// Sin esto, vuelve a la pantalla anterior.
  final VoidCallback? alVolver;
  final Widget? centro;
  final bool claro;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Espacios.e3),
    child: Row(
      children: [
        BotonDeBarra(
          icono: Iconos.chevronIzquierda,
          etiqueta: 'Volver',
          claro: claro,
          alTocar: alVolver ?? () => Navigator.maybePop(context),
        ),
        Expanded(child: centro ?? const SizedBox()),
        if (centro == null) const SizedBox(width: Tamanos.toque),
      ],
    ),
  );
}
