import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../icons/iconos.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/boton_de_accion.dart';
import 'base/capas.dart';
import 'boton.dart';

/// Panel que sube desde abajo para una tarea corta sin salir de la pantalla.
/// Se abre con `mostrarBottomSheet`.
///
/// Para 6 opciones o más; con menos va un `Menu`.
class BottomSheetTelar extends StatelessWidget {
  const BottomSheetTelar({
    super.key,
    required this.titulo,
    this.contenido,
    this.descripcion,
    this.principal,
    this.secundario,
    this.conCerrar = true,
  }) : assert(
         (principal == null) == (secundario == null),
         'Si lleva botones, van en pareja.',
       );

  final String titulo;
  final String? descripcion;

  /// Si no entra en la pantalla, se desplaza.
  final Widget? contenido;
  final Boton? principal;
  final Boton? secundario;

  /// La X. Se quita solo si adentro ya hay una forma clara de salir o de
  /// elegir.
  final bool conCerrar;

  static const _asa = Size(40, 5);

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Container(
      decoration: const BoxDecoration(
        color: Colores.fondoSuperficie,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radios.lg)),
        boxShadow: Sombras.hojaInferior,
      ),
      padding: const EdgeInsets.only(top: Espacios.e2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: _asa.width,
              height: _asa.height,
              decoration: BoxDecoration(
                color: Colores.bordeControl,
                borderRadius: BorderRadius.circular(Radios.completo),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacios.e6,
              Espacios.e4,
              Espacios.e6,
              0,
            ),
            child: Row(
              spacing: Espacios.e2,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      titulo,
                      style: Tipografia.titulo22.copyWith(
                        color: Colores.textoPrincipal,
                      ),
                    ),
                  ),
                ),
                if (conCerrar)
                  BotonDeIcono(
                    icono: Iconos.cerrar,
                    etiqueta: 'Cerrar',
                    alTocar: () => Navigator.maybePop(context),
                  ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Espacios.e6,
                Espacios.e4,
                Espacios.e6,
                math.max(Espacios.e8, MediaQuery.paddingOf(context).bottom),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espacios.e4,
                children: [
                  if (descripcion != null)
                    Text(
                      descripcion!,
                      style: Tipografia.cuerpo14.copyWith(
                        color: Colores.textoSecundario,
                      ),
                    ),
                  ?contenido,
                  if (principal != null && secundario != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Espacios.e3,
                      children: [principal!, secundario!],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Abre la hoja. Se cierra con la X, tocando fuera, deslizando hacia abajo o
/// con `Navigator.pop`, que puede devolver un valor.
Future<T?> mostrarBottomSheet<T>(
  BuildContext context,
  BottomSheetTelar Function(BuildContext context) construir,
) {
  unaSolaCapa(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colores.fondoVelo,
    barrierLabel: 'Cerrar',
    sheetAnimationStyle: animacion(context),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: construir(context),
    ),
  );
}
