import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'botones.dart';
import 'pantalla.dart';

/// El cierre de un flujo: qué quedó hecho y a dónde seguir.
class PantallaFinal extends StatelessWidget {
  const PantallaFinal({
    super.key,
    required this.titulo,
    required this.boton,
    required this.alTocar,
    this.texto,
  });

  final String titulo;
  final String? texto;
  final String boton;
  final VoidCallback alTocar;

  static const double _circulo = 80;
  static const double _check = 36;

  @override
  Widget build(BuildContext context) => Pantalla(
    oscura: true,
    centrada: true,
    contenido: [
      Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : Durations.medium3,
          curve: Curves.easeOutBack,
          builder: (_, valor, child) =>
              Transform.scale(scale: valor, child: child),
          child: Container(
            width: _circulo,
            height: _circulo,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colores.fondoBase,
              shape: BoxShape.circle,
            ),
            child: const Icono(
              Iconos.check,
              tamano: _check,
              aEscala: true,
              color: Colores.iconoPrincipal,
            ),
          ),
        ),
      ),
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          titulo,
          textAlign: TextAlign.center,
          // Más chico con la letra agrandada, para no partir las palabras.
          style:
              (letraAgrandada(context)
                      ? Tipografia.titulo26
                      : Tipografia.titulo32)
                  .copyWith(color: Colores.textoInverso),
        ),
      ),
      if (texto != null)
        Text(
          texto!,
          textAlign: TextAlign.center,
          style: Tipografia.cuerpo16.copyWith(color: Colores.fondoIndicador),
        ),
    ],
    acciones: [BotonContorno(texto: boton, alTocar: alTocar)],
  );
}
