import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../datos.dart';
import 'pantalla.dart';

/// Una foto de ejemplo que llena su caja.
class Imagen extends StatelessWidget {
  const Imagen(
    this.foto, {
    super.key,
    this.radio = 0,
    this.recorte,
    this.alineacion = Alignment.center,
    this.decorativa = false,
  });

  final Foto foto;
  final double radio;

  /// La parte de la foto que se ve, de 0 a 1.
  final Rect? recorte;
  final Alignment alineacion;

  /// Si no aporta nada a quien usa un lector de pantalla.
  final bool decorativa;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radio),
    child: recorte == null
        ? SizedBox.expand(child: _imagen(BoxFit.cover))
        : LayoutBuilder(
            builder: (_, caja) {
              final r = recorte!;
              final ancho = math.max(
                caja.maxWidth / r.width,
                caja.maxHeight / r.height * foto.proporcion,
              );
              final alto = ancho / foto.proporcion;
              return Stack(
                children: [
                  Positioned(
                    left: caja.maxWidth / 2 - r.center.dx * ancho,
                    top: caja.maxHeight / 2 - r.center.dy * alto,
                    width: ancho,
                    height: alto,
                    child: _imagen(BoxFit.fill),
                  ),
                ],
              );
            },
          ),
  );

  Widget _imagen(BoxFit ajuste) => Image.asset(
    foto.ruta,
    fit: ajuste,
    alignment: alineacion,
    gaplessPlayback: true,
    semanticLabel: decorativa ? null : foto.descripcion,
    excludeFromSemantics: decorativa,
  );
}

/// Una foto grande que entra completa: en una pantalla ancha y baja, como la de
/// un plegable abierto, se achica en vez de quedar cortada. Si le dan un alto,
/// lo aprovecha entero.
class FotoEntera extends StatelessWidget {
  const FotoEntera({super.key, this.proporcion = 1, required this.child});

  final double proporcion;
  final Widget child;

  static const double _delAlto = 0.46;

  static double altoMaximo(BuildContext context) => Columna.esAncha(context)
      ? math.max(_minimo, MediaQuery.sizeOf(context).height * _delAlto)
      : double.infinity;

  static const double _minimo = 240;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, caja) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: caja.hasBoundedHeight
              ? caja.maxHeight
              : altoMaximo(context),
        ),
        child: AspectRatio(aspectRatio: proporcion, child: child),
      ),
    ),
  );
}

/// Una foto con su nombre encima: «Original» o «Referencia».
class ImagenConNombre extends StatelessWidget {
  const ImagenConNombre(this.foto, this.nombre, {super.key, this.recorte});

  final Foto foto;
  final String nombre;
  final Rect? recorte;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Imagen(foto, radio: Radios.md, recorte: recorte),
      Positioned(
        left: Espacios.e2,
        top: Espacios.e2,
        right: Espacios.e2,
        child: Align(
          alignment: Alignment.centerLeft,
          child: BadgeTelar(nombre),
        ),
      ),
    ],
  );
}

/// El círculo con check de lo que está elegido, o vacío si no lo está.
class MarcaDeElegido extends StatelessWidget {
  const MarcaDeElegido({super.key, required this.elegido});

  final bool elegido;

  static const double lado = 28;
  static const double _check = 18;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: duracionSuave(context),
    curve: curvaSuave,
    width: lado,
    height: lado,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: elegido ? Colores.fondoInverso : null,
      shape: BoxShape.circle,
      border: elegido
          ? Border.all(color: Colores.fondoSuperficie, width: Bordes.grosorFoco)
          : Border.all(color: Colores.bordeControl),
    ),
    child: Aparece(
      visible: elegido,
      child: const Icono(
        Iconos.check,
        tamano: _check,
        aEscala: true,
        color: Colores.iconoInverso,
      ),
    ),
  );
}

/// Una foto cuadrada que se toca para elegirla.
class Miniatura extends StatelessWidget {
  const Miniatura({
    super.key,
    required this.foto,
    required this.elegida,
    required this.alTocar,
  });

  final Foto foto;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: elegida,
      child: Tocable(
        alTocar: alTocar,
        dibujar: (estados) => AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.md,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Imagen(foto, radio: Radios.md),
                AnimatedOpacity(
                  opacity: elegida ? 1 : 0,
                  duration: duracionSuave(context),
                  curve: curvaSuave,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radios.md),
                      border: Border.all(
                        color: Colores.bordeFuerte,
                        width: Bordes.grosorFoco,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: Espacios.e2,
                  top: Espacios.e2,
                  child: Aparece(
                    visible: elegida,
                    child: const MarcaDeElegido(elegido: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Fotos cuadradas de a tres por fila; más, si la pantalla es ancha.
class CuadriculaDeFotos extends StatelessWidget {
  const CuadriculaDeFotos({
    super.key,
    required this.children,
    this.columnas = 3,
    this.separacion = Espacios.e4,
  });

  final List<Widget> children;
  final int columnas;
  final double separacion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, caja) {
      // Un pelo menos, para que el redondeo no baje la última a otra fila.
      final lado =
          (caja.maxWidth - separacion * (columnas - 1)) / columnas - 0.01;
      return Wrap(
        spacing: separacion,
        runSpacing: separacion,
        children: [
          for (final hijo in children) SizedBox(width: lado, child: hijo),
        ],
      );
    },
  );
}
