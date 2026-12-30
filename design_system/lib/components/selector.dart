import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/marco_de_campo.dart';
import 'base/tocable.dart';
import 'bottom_sheet.dart';
import 'menu.dart';

/// Un campo que abre una lista para elegir una opción.
///
/// Hasta 5 opciones abre un `Menu`; con 6 o más, un `BottomSheetTelar`.
class Selector<T extends Object> extends StatefulWidget {
  const Selector({
    super.key,
    required this.etiqueta,
    required this.ejemplo,
    required this.opciones,
    required this.elegida,
    required this.alElegir,
    this.error,
  });

  final String etiqueta;

  /// Lo que se ve en gris mientras no hay nada elegido.
  final String ejemplo;
  final List<OpcionDeMenu<T>> opciones;
  final T? elegida;

  /// Vacío, queda deshabilitado.
  final ValueChanged<T>? alElegir;

  /// Cómo arreglar lo que está mal.
  final String? error;

  @override
  State<Selector<T>> createState() => _SelectorState<T>();
}

class _SelectorState<T extends Object> extends State<Selector<T>> {
  final _caja = GlobalKey();
  bool _abierto = false;

  Future<void> _abrir() async {
    setState(() => _abierto = true);
    final T? valor;
    if (widget.opciones.length <= Menu.maximo) {
      valor = await mostrarMenu(
        _caja.currentContext!,
        opciones: widget.opciones,
        elegida: widget.elegida,
        anchoDelAncla: true,
      );
    } else {
      valor = await mostrarBottomSheet<T>(
        context,
        (context) => BottomSheetTelar(
          titulo: widget.etiqueta,
          contenido: ListaDeOpciones<T>(
            opciones: widget.opciones,
            elegida: widget.elegida,
            alElegir: (valor) => Navigator.pop(context, valor),
          ),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _abierto = false);
    if (valor != null) widget.alElegir?.call(valor);
  }

  @override
  Widget build(BuildContext context) {
    final elegida = widget.opciones
        .where((o) => o.valor == widget.elegida)
        .firstOrNull;
    return Semantics(
      container: true,
      button: true,
      enabled: widget.alElegir != null,
      expanded: _abierto,
      label: widget.etiqueta,
      value: elegida?.texto ?? widget.ejemplo,
      hint: widget.error,
      validationResult: widget.error == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Tocable(
        alTocar: widget.alElegir == null ? null : _abrir,
        dibujar: (propios) {
          final estados = {...propios, if (_abierto) WidgetState.focused};
          return MarcoDeCampo(
            etiqueta: widget.etiqueta,
            error: widget.error,
            estados: estados,
            conValor: elegida != null,
            child: ExcludeSemantics(
              key: _caja,
              child: _contenido(elegida, estados.deshabilitado),
            ),
          );
        },
      ),
    );
  }

  Widget _contenido(OpcionDeMenu<T>? elegida, bool apagado) => Padding(
    padding: MarcoDeCampo.relleno,
    child: Row(
      spacing: Espacios.e2,
      children: [
        Expanded(
          child: Text(
            elegida?.texto ?? widget.ejemplo,
            style:
                (elegida == null || apagado
                        ? Tipografia.cuerpo16
                        : Tipografia.cuerpo16Fuerte)
                    .copyWith(
                      color: apagado
                          ? Colores.textoDeshabilitado
                          : elegida == null
                          ? Colores.textoTerciario
                          : Colores.textoPrincipal,
                    ),
          ),
        ),
        Icono(
          _abierto ? Iconos.chevronArriba : Iconos.chevronAbajo,
          color: apagado ? Colores.iconoDeshabilitado : Colores.iconoPrincipal,
        ),
      ],
    ),
  );
}
