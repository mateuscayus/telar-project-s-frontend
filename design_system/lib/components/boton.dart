import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/suave.dart';
import 'base/tocable.dart';

enum TipoDeBoton {
  /// El paso que sigue. Uno solo por pantalla.
  principal,

  /// La otra opción, con borde.
  secundario,

  /// Solo para borrar, y después de confirmar en un `Modal`.
  peligro,
}

/// Lo que se toca para avanzar o confirmar.
///
/// Mide lo que su texto, o llena el ancho si quien lo contiene se lo da.
class Boton extends StatelessWidget {
  const Boton({
    super.key,
    required String this.texto,
    required this.alTocar,
    this.tipo = TipoDeBoton.principal,
    this.icono,
    this.textoDeApoyo,
    this.ajustado = false,
  }) : etiqueta = null,
       assert(
         textoDeApoyo == null || tipo == TipoDeBoton.secundario,
         'Con texto de apoyo, el botón va con borde: TipoDeBoton.secundario.',
       );

  /// Solo el ícono, para acciones obvias como dictar o cerrar.
  const Boton.soloIcono({
    super.key,
    required TrazoDeIcono this.icono,
    required String this.etiqueta,
    required this.alTocar,
    this.tipo = TipoDeBoton.principal,
  }) : texto = null,
       textoDeApoyo = null,
       ajustado = false;

  final String? texto;

  /// Vacío, queda deshabilitado.
  final VoidCallback? alTocar;
  final TipoDeBoton tipo;
  final TrazoDeIcono? icono;

  /// Debajo del botón: el saldo de créditos o una aclaración breve.
  final String? textoDeApoyo;

  /// Con menos aire a los lados, para que dos en la misma fila no partan su
  /// texto.
  final bool ajustado;

  /// Lo que anuncia el lector de pantalla cuando no hay texto.
  final String? etiqueta;

  @override
  Widget build(BuildContext context) {
    final boton = Semantics(
      container: true,
      button: true,
      enabled: alTocar != null,
      label: etiqueta,
      child: Tocable(
        alTocar: alTocar,
        dibujar: (estados) => _dibujar(context, estados),
      ),
    );
    if (textoDeApoyo == null) return boton;
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espacios.e2,
        children: [
          boton,
          Text(
            textoDeApoyo!,
            textAlign: TextAlign.center,
            style: Tipografia.cuerpo14.copyWith(
              color: alTocar == null
                  ? Colores.textoDeshabilitado
                  : Colores.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dibujar(BuildContext context, Set<WidgetState> estados) {
    final deshabilitado = estados.deshabilitado;
    final color = deshabilitado
        ? Colores.textoDeshabilitado
        : tipo == TipoDeBoton.secundario
        ? Colores.textoPrincipal
        : Colores.textoInverso;
    return AnilloDeFoco(
      visible: estados.enfocado,
      radio: Radios.completo,
      child: AnimatedContainer(
        duration: duracionSuave(context),
        curve: curvaSuave,
        constraints: const BoxConstraints(
          minWidth: Tamanos.boton,
          minHeight: Tamanos.boton,
        ),
        padding: texto == null
            ? null
            : EdgeInsets.symmetric(
                horizontal: ajustado ? Espacios.e3 : Espacios.e6,
                vertical: Espacios.e3,
              ),
        decoration: BoxDecoration(
          color: _fondo(estados),
          borderRadius: BorderRadius.circular(Radios.completo),
          border: deshabilitado
              ? Border.all(color: Colores.bordeSutil)
              : tipo == TipoDeBoton.secundario
              ? Border.all(color: Colores.bordeFuerte)
              : null,
          boxShadow: estados.elegir(
            normal: Sombras.boton,
            hover: Sombras.boton,
            presionado: null,
            deshabilitado: null,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Espacios.e2,
          children: [
            if (icono != null) Icono(icono!, color: color),
            if (texto != null)
              Flexible(
                child: TextoSuave(
                  texto!,
                  estilo:
                      (deshabilitado
                              ? Tipografia.cuerpo16
                              : Tipografia.cuerpo16Fuerte)
                          .copyWith(color: color),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color? _fondo(Set<WidgetState> estados) => switch (tipo) {
    TipoDeBoton.principal => estados.elegir(
      normal: Colores.fondoAccion,
      hover: Colores.fondoAccionHover,
      presionado: Colores.fondoAccionPresionado,
      deshabilitado: Colores.fondoDeshabilitado,
    ),
    TipoDeBoton.secundario => estados.elegir(
      normal: Colores.fondoSuperficie,
      hover: Colores.fondoSuperficieHover,
      presionado: Colores.fondoHundido,
      deshabilitado: null,
    ),
    TipoDeBoton.peligro => estados.elegir(
      normal: Colores.fondoPeligro,
      hover: Colores.fondoPeligroHover,
      presionado: Colores.fondoPeligroPresionado,
      deshabilitado: Colores.fondoDeshabilitado,
    ),
  };
}
