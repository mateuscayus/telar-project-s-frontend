import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'base/tocable.dart';

/// Puntos para un carrusel corto o para los pasos de un flujo. No se tocan.
class PaginadorDePuntos extends StatelessWidget {
  const PaginadorDePuntos({
    super.key,
    required this.actual,
    required this.total,
    this.pasos = false,
  }) : assert(total <= maximo, 'Con más de 5 va un PaginadorNumerico.'),
       assert(actual >= 1 && actual <= total, 'La actual va de 1 al total.');

  /// Desde 1.
  final int actual;
  final int total;

  /// En un flujo de pasos suma el texto «Paso 2 de 4».
  final bool pasos;

  static const int maximo = 5;
  static const double _punto = 8;
  static const double _largo = 24;

  @override
  Widget build(BuildContext context) {
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final texto = '${pasos ? 'Paso' : 'Página'} $actual de $total';
    return Semantics(
      container: true,
      label: texto,
      excludeSemantics: true,
      child: Wrap(
        spacing: Espacios.e2,
        runSpacing: Espacios.e2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Espacios.e2,
            children: [
              for (var i = 1; i <= total; i++)
                AnimatedContainer(
                  duration: sinMovimiento
                      ? Duration.zero
                      : kThemeAnimationDuration,
                  width: i == actual ? _largo : _punto,
                  height: _punto,
                  decoration: BoxDecoration(
                    color: i == actual
                        ? Colores.fondoAccion
                        : Colores.fondoIndicador,
                    borderRadius: BorderRadius.circular(Radios.completo),
                  ),
                ),
            ],
          ),
          if (pasos)
            Text(
              texto,
              style: Tipografia.cuerpo14.copyWith(
                color: Colores.textoSecundario,
              ),
            ),
        ],
      ),
    );
  }
}

/// Números para listas largas, como el catálogo.
class PaginadorNumerico extends StatelessWidget {
  const PaginadorNumerico({
    super.key,
    required this.actual,
    required this.total,
    required this.alCambiar,
  }) : assert(actual >= 1 && actual <= total, 'La actual va de 1 al total.');

  /// Desde 1.
  final int actual;
  final int total;
  final ValueChanged<int> alCambiar;

  static const double _salto = 24;

  /// Los números que se ven; `null` es un salto, «…». Con las flechas son 7
  /// lugares como máximo, y uno menos si la pantalla es angosta.
  static List<int?> lugares(int actual, int total, {bool angosto = false}) {
    if (total <= (angosto ? 4 : 5)) {
      return [for (var i = 1; i <= total; i++) i];
    }
    final junto = angosto ? 2 : 3;
    if (actual <= junto) {
      return [for (var i = 1; i <= junto; i++) i, null, total];
    }
    if (actual > total - junto) {
      return [1, null, for (var i = total - junto + 1; i <= total; i++) i];
    }
    return [1, null, actual, null, total];
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      double ancho(List<int?> l, double aire) =>
          Tamanos.toque * 2 +
          l.fold(0.0, (w, n) => w + (n == null ? _salto : Tamanos.toque)) +
          aire * (l.length + 1);

      var visibles = lugares(actual, total);
      if (ancho(visibles, 0) > limites.maxWidth) {
        visibles = lugares(actual, total, angosto: true);
      }
      return Wrap(
        spacing: ancho(visibles, Espacios.e1) <= limites.maxWidth
            ? Espacios.e1
            : 0,
        runSpacing: Espacios.e1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Lugar(
            etiqueta: 'Página anterior',
            icono: Iconos.chevronIzquierda,
            alTocar: actual > 1 ? () => alCambiar(actual - 1) : null,
          ),
          for (final n in visibles)
            if (n == null)
              const _Salto()
            else
              _Lugar(
                etiqueta: 'Página $n',
                numero: n,
                actual: n == actual,
                alTocar: () => alCambiar(n),
              ),
          _Lugar(
            etiqueta: 'Página siguiente',
            icono: Iconos.chevronDerecha,
            alTocar: actual < total ? () => alCambiar(actual + 1) : null,
          ),
        ],
      );
    },
  );
}

class _Salto extends StatelessWidget {
  const _Salto();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: PaginadorNumerico._salto,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '…',
          style: Tipografia.cuerpo16Fuerte.copyWith(
            color: Colores.textoSecundario,
          ),
        ),
      ),
    ),
  );
}

class _Lugar extends StatelessWidget {
  const _Lugar({
    required this.etiqueta,
    required this.alTocar,
    this.numero,
    this.icono,
    this.actual = false,
  });

  final String etiqueta;
  final VoidCallback? alTocar;
  final int? numero;
  final TrazoDeIcono? icono;
  final bool actual;

  @override
  Widget build(BuildContext context) {
    if (actual) {
      return Semantics(
        container: true,
        selected: true,
        label: etiqueta,
        child: _dibujar(EstadosDeMuestra.de(context)),
      );
    }
    return Semantics(
      container: true,
      button: true,
      enabled: alTocar != null,
      label: etiqueta,
      child: Tocable(alTocar: alTocar, dibujar: _dibujar),
    );
  }

  Widget _dibujar(Set<WidgetState> estados) => AnilloDeFoco(
    visible: estados.enfocado,
    radio: Radios.md,
    child: Container(
      width: Tamanos.toque,
      height: Tamanos.toque,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: actual
            ? Colores.fondoAccion
            : estados.elegir(
                normal: Colores.fondoSuperficie,
                hover: Colores.fondoSuperficieHover,
                presionado: Colores.fondoSuperficieHover,
                deshabilitado: Colores.fondoDeshabilitado,
              ),
        borderRadius: BorderRadius.circular(Radios.md),
        border: actual || estados.deshabilitado
            ? null
            : Border.all(
                color: estados.elegir(
                  normal: Colores.bordeControl,
                  hover: Colores.bordeFuerte,
                  presionado: Colores.bordeFuerte,
                  deshabilitado: Colores.bordeSutil,
                ),
              ),
      ),
      child: icono != null
          ? Icono(
              icono!,
              color: estados.deshabilitado
                  ? Colores.iconoDeshabilitado
                  : Colores.iconoPrincipal,
            )
          // Con el texto muy grande, un número largo se achica para entrar.
          : ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$numero',
                  style: Tipografia.cuerpo16Fuerte.copyWith(
                    color: actual
                        ? Colores.textoInverso
                        : Colores.textoPrincipal,
                  ),
                ),
              ),
            ),
    ),
  );
}
