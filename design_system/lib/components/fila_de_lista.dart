import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/pista_de_switch.dart';
import 'base/texto_corto.dart';
import 'base/tocable.dart';

/// Una fila que muestra un dato, abre otra pantalla o activa un ajuste.
class FilaDeLista extends StatelessWidget {
  /// Muestra un dato. Si además hace algo sin abrir otra pantalla, lleva
  /// `alTocar`.
  const FilaDeLista({
    super.key,
    required this.titulo,
    this.descripcion,
    this.icono,
    this.alTocar,
  }) : _chevron = false,
       _activo = null,
       _alCambiar = null;

  /// Abre otra pantalla.
  const FilaDeLista.conChevron({
    super.key,
    required this.titulo,
    this.descripcion,
    this.icono,
    required VoidCallback this.alTocar,
  }) : _chevron = true,
       _activo = null,
       _alCambiar = null;

  /// Activa un ajuste al instante. Sin `alCambiar`, queda deshabilitada.
  const FilaDeLista.conSwitch({
    super.key,
    required this.titulo,
    this.descripcion,
    this.icono,
    required bool this._activo,
    required this._alCambiar,
  }) : _chevron = false,
       alTocar = null;

  /// Se corta en una línea, salvo con la letra agrandada.
  final String titulo;

  /// Se corta en dos líneas, salvo con la letra agrandada.
  final String? descripcion;

  /// Solo si ayuda a reconocer la opción.
  final TrazoDeIcono? icono;
  final VoidCallback? alTocar;
  final bool _chevron;
  final bool? _activo;
  final ValueChanged<bool>? _alCambiar;

  static const double _altoMinimo = 56;

  @override
  Widget build(BuildContext context) {
    final activo = _activo;
    final alCambiar = _alCambiar;
    if (activo != null) {
      return Semantics(
        container: true,
        toggled: activo,
        enabled: alCambiar != null,
        child: Tocable(
          alTocar: alCambiar == null ? null : () => alCambiar(!activo),
          dibujar: _dibujar,
        ),
      );
    }
    if (alTocar == null) {
      return MergeSemantics(child: _dibujar(EstadosDeMuestra.de(context)));
    }
    return Semantics(
      container: true,
      button: true,
      enabled: true,
      child: Tocable(alTocar: alTocar, dibujar: _dibujar),
    );
  }

  Widget _dibujar(Set<WidgetState> estados) {
    final fondo = estados.elegir(
      normal: null,
      hover: Colores.fondoSuperficieHover,
      presionado: Colores.fondoHundido,
      deshabilitado: null,
    );
    final conLinea = fondo == null && !estados.enfocado;
    return AnilloDeFoco(
      visible: estados.enfocado,
      radio: Radios.md,
      child: Container(
        constraints: const BoxConstraints(minHeight: _altoMinimo),
        padding: const EdgeInsets.all(Espacios.e3).copyWith(
          bottom: conLinea ? Espacios.e3 : Espacios.e3 + Bordes.grosor,
        ),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: conLinea ? null : BorderRadius.circular(Radios.md),
          border: conLinea
              ? const Border(bottom: BorderSide(color: Colores.bordeSutil))
              : null,
        ),
        child: Row(
          spacing: Espacios.e3,
          children: [
            if (icono != null) Icono(icono!, color: Colores.iconoPrincipal),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espacios.e1 / 2,
                children: [
                  TextoCorto(
                    titulo,
                    lineas: 1,
                    estilo: Tipografia.cuerpo16Fuerte.copyWith(
                      color: Colores.textoPrincipal,
                    ),
                  ),
                  if (descripcion != null)
                    TextoCorto(
                      descripcion!,
                      lineas: 2,
                      estilo: Tipografia.cuerpo14.copyWith(
                        color: Colores.textoSecundario,
                      ),
                    ),
                ],
              ),
            ),
            if (_chevron)
              const Icono(Iconos.chevronDerecha, color: Colores.iconoSecundario)
            else if (_activo != null)
              SizedBox(
                height: Tamanos.toque,
                child: Center(
                  widthFactor: 1,
                  // La fila ya muestra que se está tocando: el switch no cambia.
                  child: PistaDeSwitch(
                    activo: _activo,
                    estados: {if (estados.deshabilitado) WidgetState.disabled},
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
