import 'package:flutter/material.dart';

import '../../icons/icono.dart';
import '../../icons/iconos.dart';
import '../../tokens/colores.dart';
import '../../tokens/dimensiones.dart';
import '../../tokens/tipografia.dart';
import 'suave.dart';
import 'tocable.dart';

/// Lo que comparten el campo de texto y el selector: la etiqueta arriba, la
/// caja con sus estados y la ayuda o el error abajo.
class MarcoDeCampo extends StatelessWidget {
  const MarcoDeCampo({
    super.key,
    required this.etiqueta,
    required this.estados,
    required this.conValor,
    required this.child,
    this.opcional = false,
    this.ayuda,
    this.error,
  });

  final String etiqueta;
  final Set<WidgetState> estados;
  final bool conValor;
  final bool opcional;
  final String? ayuda;
  final String? error;

  /// Lo que va dentro de la caja. Pone su propio espacio, `relleno`.
  final Widget child;

  /// Con el borde y una línea de texto, la caja mide 52.
  static const relleno = EdgeInsets.symmetric(
    horizontal: Espacios.e4 + Bordes.grosor,
    vertical: (Tamanos.boton - 24) / 2,
  );

  static const double _icono = 20;

  @override
  Widget build(BuildContext context) {
    final apagado = estados.deshabilitado;
    final conError = error != null && !apagado;
    final secundario = apagado
        ? Colores.textoDeshabilitado
        : Colores.textoSecundario;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacios.e2,
      children: [
        // El lector de pantalla lee la etiqueta y la ayuda en el control.
        ExcludeSemantics(
          child: Wrap(
            spacing: Espacios.e1,
            children: [
              Text(
                etiqueta,
                style:
                    (apagado ? Tipografia.cuerpo14 : Tipografia.cuerpo14Fuerte)
                        .copyWith(
                          color: apagado
                              ? Colores.textoDeshabilitado
                              : Colores.textoPrincipal,
                        ),
              ),
              if (opcional)
                Text(
                  '(opcional)',
                  style: Tipografia.cuerpo14.copyWith(color: secundario),
                ),
            ],
          ),
        ),
        AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.md,
          child: CajaSuave(
            decoracion: BoxDecoration(
              color: apagado
                  ? Colores.fondoDeshabilitado
                  : conValor || conError || estados.enfocado
                  ? Colores.fondoSuperficie
                  : Colores.fondoHundido,
              borderRadius: BorderRadius.circular(Radios.md),
              border: conError
                  ? Border.all(
                      color: Colores.bordeError,
                      width: Bordes.grosorFoco,
                    )
                  : Border.all(
                      color: apagado
                          ? Colores.bordeSutil
                          : estados.enfocado || estados.conHover
                          ? Colores.bordeFuerte
                          : Colores.bordeControl,
                    ),
            ),
            child: child,
          ),
        ),
        if (conError)
          Semantics(
            container: true,
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espacios.e1,
              children: [
                const Icono(
                  Iconos.alerta,
                  tamano: _icono,
                  color: Colores.iconoError,
                ),
                Expanded(
                  child: Text(
                    error!,
                    style: Tipografia.cuerpo14.copyWith(
                      color: Colores.textoError,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (ayuda != null)
          ExcludeSemantics(
            child: Text(
              ayuda!,
              style: Tipografia.cuerpo14.copyWith(color: secundario),
            ),
          ),
      ],
    );
  }
}
