import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/medir.dart';
import 'base/suave.dart';
import 'base/tocable.dart';

/// Cambia entre 2 o 3 vistas del mismo nivel dentro de una pantalla.
class Tabs extends StatelessWidget {
  const Tabs({
    super.key,
    required this.textos,
    required this.activa,
    required this.alCambiar,
  }) : assert(textos.length == 2 || textos.length == 3, 'Van 2 o 3 pestañas.');

  final List<String> textos;

  /// La posición de la que se está viendo, desde 0.
  final int activa;
  final ValueChanged<int> alCambiar;

  /// Lo justo para que tres pestañas entren en fila en el teléfono, como en
  /// Figma: el texto va al centro y no toca el borde.
  static const double _relleno = Espacios.e1 + Bordes.grosor;

  @override
  Widget build(BuildContext context) {
    final pestanas = [
      for (final (i, texto) in textos.indexed)
        _Pestana(
          texto: texto,
          activa: i == activa,
          alTocar: () => alCambiar(i),
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      child: LayoutBuilder(
        builder: (context, limites) {
          final cada =
              (limites.maxWidth - Espacios.e2 * (textos.length - 1)) /
              textos.length;
          if (_palabraMasAncha(context) + _relleno * 2 <= cada) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espacios.e2,
                children: [for (final p in pestanas) Expanded(child: p)],
              ),
            );
          }
          // Con el texto muy grande una palabra puede no entrar: antes que
          // partirla, van una debajo de la otra.
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e2,
            children: pestanas,
          );
        },
      ),
    );
  }

  double _palabraMasAncha(BuildContext context) => [
    for (final texto in textos)
      medir(
        context,
        texto,
        Tipografia.cuerpo16Fuerte,
        (m) => m.minIntrinsicWidth,
      ),
  ].reduce(math.max);
}

class _Pestana extends StatelessWidget {
  const _Pestana({
    required this.texto,
    required this.activa,
    required this.alTocar,
  });

  final String texto;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    role: SemanticsRole.tab,
    selected: activa,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.md,
        child: AnimatedContainer(
          duration: duracionSuave(context),
          curve: curvaSuave,
          constraints: const BoxConstraints(minHeight: Tamanos.toque),
          padding: const EdgeInsets.symmetric(
            horizontal: Tabs._relleno,
            vertical: Espacios.e2,
          ),
          decoration: ShapeDecoration(
            color: activa
                ? estados.elegir(
                    normal: Colores.fondoAccion,
                    hover: Colores.fondoAccionHover,
                    presionado: Colores.fondoAccionHover,
                    deshabilitado: Colores.fondoAccion,
                  )
                : estados.elegir(
                    normal: Colores.fondoSuperficie,
                    hover: Colores.fondoSuperficieHover,
                    presionado: Colores.fondoSuperficieHover,
                    deshabilitado: Colores.fondoSuperficie,
                  ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radios.md),
              side: activa
                  ? BorderSide.none
                  : BorderSide(
                      color: estados.elegir(
                        normal: Colores.bordeControl,
                        hover: Colores.bordeFuerte,
                        presionado: Colores.bordeFuerte,
                        deshabilitado: Colores.bordeControl,
                      ),
                    ),
            ),
          ),
          child: Center(
            heightFactor: 1,
            child: TextoSuave(
              texto,
              estilo: activa
                  ? Tipografia.cuerpo16Fuerte.copyWith(
                      color: Colores.textoInverso,
                    )
                  : Tipografia.cuerpo16.copyWith(
                      color: Colores.textoSecundario,
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
