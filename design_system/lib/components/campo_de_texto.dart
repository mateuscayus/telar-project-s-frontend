import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../tokens/colores.dart';
import '../tokens/tipografia.dart';
import 'base/marco_de_campo.dart';
import 'base/tocable.dart';

/// Para escribir un dato: el nombre del taller, el precio o un enlace.
class CampoDeTexto extends StatefulWidget {
  const CampoDeTexto({
    super.key,
    required this.etiqueta,
    this.controlador,
    this.foco,
    this.ejemplo,
    this.ayuda,
    this.error,
    this.opcional = false,
    this.habilitado = true,
    this.lineas = 1,
    this.teclado,
    this.accionDelTeclado,
    this.mayusculas = TextCapitalization.none,
    this.formato,
    this.alCambiar,
    this.alEnviar,
  });

  /// Siempre visible, arriba.
  final String etiqueta;
  final TextEditingController? controlador;
  final FocusNode? foco;

  /// Lo que se ve en gris mientras está vacío, por ejemplo «Ej. Taller Vargas».
  final String? ejemplo;
  final String? ayuda;

  /// Cómo arreglar lo que está mal. Reemplaza a la ayuda.
  final String? error;

  /// Suma «(opcional)» a la etiqueta.
  final bool opcional;
  final bool habilitado;

  /// Con más de una, la caja empieza así de alta y crece con el texto.
  final int lineas;

  /// Precio y medidas van con `TextInputType.numberWithOptions(decimal: true)`.
  final TextInputType? teclado;
  final TextInputAction? accionDelTeclado;
  final TextCapitalization mayusculas;
  final List<TextInputFormatter>? formato;
  final ValueChanged<String>? alCambiar;
  final ValueChanged<String>? alEnviar;

  @override
  State<CampoDeTexto> createState() => _CampoDeTextoState();
}

class _CampoDeTextoState extends State<CampoDeTexto> {
  TextEditingController? _controladorPropio;
  FocusNode? _focoPropio;
  bool _hover = false;

  TextEditingController get _controlador =>
      widget.controlador ?? (_controladorPropio ??= TextEditingController());

  FocusNode get _foco => widget.foco ?? (_focoPropio ??= FocusNode());

  @override
  void dispose() {
    _controladorPropio?.dispose();
    _focoPropio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: ListenableBuilder(
      listenable: Listenable.merge([_controlador, _foco]),
      builder: (context, _) {
        final estados = {
          if (!widget.habilitado) WidgetState.disabled,
          if (widget.habilitado && _hover) WidgetState.hovered,
          if (widget.habilitado && _foco.hasFocus) WidgetState.focused,
          ...EstadosDeMuestra.de(context),
        };
        return MarcoDeCampo(
          etiqueta: widget.etiqueta,
          opcional: widget.opcional,
          ayuda: widget.ayuda,
          error: widget.error,
          estados: estados,
          conValor: _controlador.text.isNotEmpty,
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              label: widget.opcional
                  ? '${widget.etiqueta} (opcional)'
                  : widget.etiqueta,
              hint: widget.error ?? widget.ayuda,
              validationResult: widget.error == null
                  ? SemanticsValidationResult.none
                  : SemanticsValidationResult.invalid,
              child: _campo(estados.deshabilitado),
            ),
          ),
        );
      },
    ),
  );

  Widget _campo(bool apagado) => TextField(
    controller: _controlador,
    focusNode: _foco,
    enabled: widget.habilitado,
    keyboardType: widget.teclado,
    textInputAction: widget.accionDelTeclado,
    textCapitalization: widget.mayusculas,
    inputFormatters: widget.formato,
    onChanged: widget.alCambiar,
    onSubmitted: widget.alEnviar,
    minLines: widget.lineas,
    maxLines: widget.lineas == 1 ? 1 : null,
    style: (apagado ? Tipografia.cuerpo16 : Tipografia.cuerpo16Fuerte).copyWith(
      color: apagado ? Colores.textoDeshabilitado : Colores.textoPrincipal,
    ),
    decoration: InputDecoration(
      isDense: true,
      border: InputBorder.none,
      contentPadding: MarcoDeCampo.relleno,
      hintText: widget.ejemplo,
      hintStyle: Tipografia.cuerpo16.copyWith(
        color: apagado ? Colores.textoDeshabilitado : Colores.textoTerciario,
      ),
    ),
  );
}
