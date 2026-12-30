import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pantalla.dart';

/// El botón secundario sobre un fondo oscuro: solo su contorno.
class BotonContorno extends StatelessWidget {
  const BotonContorno({
    super.key,
    required this.texto,
    required this.alTocar,
    this.velado = false,
  });

  final String texto;
  final VoidCallback alTocar;

  /// Encima de una foto, para que el texto se lea.
  final bool velado;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.completo,
        child: Container(
          constraints: const BoxConstraints(minHeight: Tamanos.boton),
          padding: const EdgeInsets.symmetric(
            horizontal: Espacios.e6,
            vertical: Espacios.e3,
          ),
          decoration: BoxDecoration(
            color: estados.elegir(
              normal: velado ? Colores.fondoVelo : null,
              hover: Colores.fondoAccionHover,
              presionado: Colores.fondoAccionPresionado,
              deshabilitado: null,
            ),
            borderRadius: BorderRadius.circular(Radios.completo),
            border: Border.all(color: Colores.textoInverso),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: Tipografia.cuerpo16Fuerte.copyWith(
                color: Colores.textoInverso,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Un texto subrayado que hace algo pequeño, como deshacer un cambio.
class BotonDeTexto extends StatelessWidget {
  const BotonDeTexto({
    super.key,
    required this.texto,
    required this.alTocar,
    this.claro = false,
  });

  final String texto;
  final VoidCallback alTocar;

  /// Sobre un fondo oscuro.
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final color = claro ? Colores.textoInverso : Colores.textoPrincipal;
    return Semantics(
      container: true,
      button: true,
      enabled: true,
      child: Tocable(
        alTocar: alTocar,
        dibujar: (estados) => AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.sm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Tamanos.toque),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                texto,
                style: Tipografia.cuerpo16Fuerte.copyWith(
                  color: color,
                  decoration: TextDecoration.underline,
                  decorationColor: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Los botones de abajo. En el teléfono van uno sobre otro; en una pantalla
/// ancha, lado a lado y en partes iguales, con el principal a la derecha. Cada
/// aclaración va debajo del botón que la precede, y centrada con él.
class GrupoDeAcciones extends StatelessWidget {
  const GrupoDeAcciones(this.children, {super.key});

  final List<Widget> children;

  static bool _esBoton(Widget w) =>
      w is Boton || w is BotonContorno || w is ParDeBotones;

  @override
  Widget build(BuildContext context) {
    // Cada lugar de la fila: un botón y lo que lo aclara.
    final lugares = <(Widget, List<Widget>)>[];
    final aparte = <Widget>[];
    for (final w in children) {
      if (w is ParDeBotones) {
        lugares.addAll([(w.segundo, []), (w.primero, [])]);
      } else if (_esBoton(w)) {
        lugares.add((w, []));
      } else if (w is NotaAlPie && lugares.isNotEmpty) {
        lugares.last.$2.add(w);
      } else {
        aparte.add(w);
      }
    }
    final enFila =
        children.where(_esBoton).length > 1 &&
        Columna.esAncha(context) &&
        !letraAgrandada(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacios.e2,
      children: [
        if (enFila) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Espacios.e3,
              children: [
                for (final (boton, _) in lugares.reversed)
                  Expanded(child: boton),
              ],
            ),
          ),
          if (lugares.any((l) => l.$2.isNotEmpty))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espacios.e3,
              children: [
                for (final (_, notas) in lugares.reversed)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: notas,
                    ),
                  ),
              ],
            ),
          ...aparte,
        ] else
          ...children,
      ],
    );
  }
}

/// Dos botones lado a lado: el segundo toma el ancho que queda y, en una
/// pantalla ancha, son iguales. Con la letra agrandada van uno sobre el otro,
/// para no partir las palabras.
class ParDeBotones extends StatelessWidget {
  const ParDeBotones(this.primero, this.segundo, {super.key});

  final Widget primero;
  final Widget segundo;

  static const double _anchoMinimo = 120;

  @override
  Widget build(BuildContext context) => letraAgrandada(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacios.e2,
          children: [segundo, primero],
        )
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e2,
            children: [
              if (Columna.esAncha(context))
                Expanded(child: primero)
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _anchoMinimo),
                  child: primero,
                ),
              Expanded(child: segundo),
            ],
          ),
        );
}
