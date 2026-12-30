import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'esperas.dart';

/// Confirma algo que acaba de pasar y se va a los 3 segundos.
class AvisoBreve extends StatefulWidget {
  const AvisoBreve(this.texto, {super.key});

  final String texto;

  @override
  State<AvisoBreve> createState() => _AvisoBreveState();
}

class _AvisoBreveState extends State<AvisoBreve> with ConEsperas {
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    esperar(3000, () => setState(() => _visible = false));
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Durations.medium2,
      curve: Curves.easeIn,
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Espacios.e4,
            vertical: Espacios.e3,
          ),
          decoration: BoxDecoration(
            color: Colores.fondoSuperficie,
            borderRadius: BorderRadius.circular(Radios.md),
            boxShadow: Sombras.flotante,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Espacios.e2,
            children: [
              const Icono(Iconos.check, color: Colores.iconoExito),
              Flexible(
                child: Text(
                  widget.texto,
                  style: Tipografia.cuerpo16Fuerte.copyWith(
                    color: Colores.textoPrincipal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
