import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/iconos.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/boton_de_accion.dart';
import 'base/medir.dart';
import 'base/texto_corto.dart';

enum TipoDeToast {
  neutro(Iconos.informacion, Colores.iconoPrincipal),
  exito(Iconos.exito, Colores.iconoExitoMedio),
  error(Iconos.alerta, Colores.iconoErrorMedio);

  const TipoDeToast(this._icono, this._color);

  final TrazoDeIcono _icono;
  final Color _color;
}

/// Mensaje breve que confirma algo que acaba de pasar. Se muestra con
/// `mostrarToast` y desaparece solo; si hay que decidir, va un `Modal`.
class Toast extends StatelessWidget {
  const Toast({
    super.key,
    required this.mensaje,
    this.tipo = TipoDeToast.neutro,
    this.accion,
    this.alTocarAccion,
  }) : assert(
         (accion == null) == (alTocarAccion == null),
         'La acción lleva su texto y lo que hace.',
       );

  /// Mejor en una línea; pasando de dos se corta.
  final String mensaje;
  final TipoDeToast tipo;

  /// El texto del botón, por ejemplo «Deshacer».
  final String? accion;
  final VoidCallback? alTocarAccion;

  static const double _alto = 60;
  static const _rellenoDeAccion = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: Espacios.e2,
  );

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: _alto),
    padding: const EdgeInsets.fromLTRB(
      Espacios.e4,
      Espacios.e2 - BotonDeAccion.holgura,
      Espacios.e2,
      Espacios.e2 - BotonDeAccion.holgura,
    ),
    decoration: BoxDecoration(
      color: Colores.fondoSuperficie,
      borderRadius: BorderRadius.circular(Radios.md),
      border: Border.all(color: Colores.bordeSutil),
      boxShadow: Sombras.flotante,
    ),
    child: accion == null
        ? _mensaje()
        : LayoutBuilder(
            builder: (context, limites) =>
                _entranJuntos(context, limites.maxWidth)
                ? Row(
                    spacing: Espacios.e3,
                    children: [
                      Expanded(child: _mensaje()),
                      _boton(context),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [_mensaje(), _boton(context)],
                  ),
          ),
  );

  /// Con el texto muy grande, el botón deja al mensaje sin lugar: baja a su
  /// propia línea antes que partir una palabra.
  bool _entranJuntos(BuildContext context, double ancho) {
    final boton =
        medir(context, accion!, Tipografia.cuerpo16Fuerte, (m) => m.width) +
        _rellenoDeAccion.horizontal +
        Bordes.grosor * 2;
    final palabra = medir(
      context,
      mensaje,
      Tipografia.cuerpo16,
      (m) => m.minIntrinsicWidth,
    );
    return palabra <= ancho - Tamanos.icono - Espacios.e3 * 2 - boton;
  }

  Widget _mensaje() => Row(
    spacing: Espacios.e3,
    children: [
      Icono(tipo._icono, color: tipo._color),
      Expanded(
        child: TextoCorto(
          mensaje,
          lineas: 2,
          estilo: Tipografia.cuerpo16.copyWith(color: Colores.textoPrincipal),
        ),
      ),
    ],
  );

  Widget _boton(BuildContext context) => BotonDeAccion(
    texto: accion!,
    estilo: Tipografia.cuerpo16Fuerte.copyWith(color: Colores.textoPrincipal),
    borde: Colores.bordeControl,
    relleno: _rellenoDeAccion,
    alTocar: () {
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      alTocarAccion!();
    },
  );
}

/// Muestra un `Toast` abajo durante 6 segundos. Si había otro, lo reemplaza.
void mostrarToast(BuildContext context, Toast toast) {
  // Quien usa un lector de pantalla necesita más tiempo para llegar al botón.
  final espera =
      toast.accion != null && MediaQuery.accessibleNavigationOf(context);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        duration: espera
            ? const Duration(minutes: 1)
            : const Duration(seconds: 6),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(Espacios.e6),
        clipBehavior: Clip.none,
        hitTestBehavior: HitTestBehavior.deferToChild,
        content: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
            child: toast,
          ),
        ),
      ),
    );
}
