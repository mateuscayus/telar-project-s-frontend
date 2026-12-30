import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/ruta_anclada.dart';
import 'base/tocable.dart';

/// Una opción de un `Menu` o de un `Selector`.
class OpcionDeMenu<T extends Object> {
  const OpcionDeMenu({
    required this.valor,
    required this.texto,
    this.icono,
    this.habilitada = true,
  });

  final T valor;
  final String texto;
  final TrazoDeIcono? icono;
  final bool habilitada;
}

/// La lista que flota con las opciones. Se abre con `mostrarMenu`.
///
/// Para acciones van de 3 a 5, con «Eliminar» al final. Con 1 o 2 van botones
/// y con 6 o más, un `BottomSheetTelar`.
class Menu<T extends Object> extends StatelessWidget {
  const Menu({
    super.key,
    required this.opciones,
    required this.alElegir,
    this.elegida,
  }) : assert(
         opciones.length <= maximo,
         'Con 6 opciones o más va un BottomSheetTelar.',
       );

  final List<OpcionDeMenu<T>> opciones;
  final ValueChanged<T> alElegir;
  final T? elegida;

  static const int maximo = 5;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colores.fondoSuperficie,
      borderRadius: BorderRadius.circular(Radios.md),
      boxShadow: Sombras.flotante,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Espacios.e2),
      child: IntrinsicWidth(
        child: ListaDeOpciones(
          opciones: opciones,
          elegida: elegida,
          alElegir: alElegir,
        ),
      ),
    ),
  );
}

/// Las opciones una bajo la otra, sin panel. Las usan el menú y la hoja del
/// selector.
class ListaDeOpciones<T extends Object> extends StatelessWidget {
  const ListaDeOpciones({
    super.key,
    required this.opciones,
    required this.alElegir,
    this.elegida,
  });

  final List<OpcionDeMenu<T>> opciones;
  final ValueChanged<T> alElegir;
  final T? elegida;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e1,
    children: [
      for (final o in opciones)
        _Opcion(
          texto: o.texto,
          icono: o.icono,
          elegida: o.valor == elegida,
          alTocar: o.habilitada ? () => alElegir(o.valor) : null,
        ),
    ],
  );
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.texto,
    required this.icono,
    required this.elegida,
    required this.alTocar,
  });

  final String texto;
  final TrazoDeIcono? icono;
  final bool elegida;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: elegida,
    enabled: alTocar != null,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) {
        final color = estados.deshabilitado
            ? Colores.textoDeshabilitado
            : Colores.textoPrincipal;
        return AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.md,
          child: Container(
            constraints: const BoxConstraints(minHeight: Tamanos.boton),
            padding: const EdgeInsets.symmetric(horizontal: Espacios.e3),
            decoration: BoxDecoration(
              color: elegida
                  ? estados.elegir(
                      normal: Colores.fondoHundido,
                      hover: Colores.fondoHundidoHover,
                      presionado: Colores.fondoHundidoPresionado,
                      deshabilitado: Colores.fondoHundido,
                    )
                  : estados.elegir(
                      normal: null,
                      hover: Colores.fondoSuperficieHover,
                      presionado: Colores.fondoHundido,
                      deshabilitado: null,
                    ),
              borderRadius: BorderRadius.circular(Radios.md),
            ),
            child: Row(
              spacing: Espacios.e3,
              children: [
                if (icono != null) Icono(icono!, color: color),
                Expanded(
                  child: Text(
                    texto,
                    style:
                        (elegida && !estados.deshabilitado
                                ? Tipografia.cuerpo16Fuerte
                                : Tipografia.cuerpo16)
                            .copyWith(color: color),
                  ),
                ),
                if (elegida) Icono(Iconos.check, color: color),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Abre un `Menu` junto a `ancla`, el contexto de lo que se tocó. Devuelve el
/// valor elegido, o nada si se cierra sin elegir.
Future<T?> mostrarMenu<T extends Object>(
  BuildContext ancla, {
  required List<OpcionDeMenu<T>> opciones,
  T? elegida,
  bool anchoDelAncla = false,
}) => Navigator.of(ancla).push(
  RutaAnclada<T>(
    ancla: ancla,
    construir: (context, rect) => CustomSingleChildLayout(
      delegate: JuntoAlAncla(
        ancla: rect,
        seguro:
            MediaQuery.paddingOf(context) + MediaQuery.viewInsetsOf(context),
        anchoDelAncla: anchoDelAncla,
      ),
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
        },
        child: Focus(
          autofocus: true,
          skipTraversal: true,
          child: Menu<T>(
            opciones: opciones,
            elegida: elegida,
            alElegir: (valor) => Navigator.pop(context, valor),
          ),
        ),
      ),
    ),
  ),
);
