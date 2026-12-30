import 'package:flutter/material.dart';

import '../../icons/icono.dart';
import '../../icons/trazo_de_icono.dart';
import '../../tokens/colores.dart';
import '../../tokens/dimensiones.dart';
import 'tocable.dart';

Color? _fondo(Set<WidgetState> estados) => estados.elegir(
  normal: null,
  hover: Colores.fondoSuperficieHover,
  presionado: Colores.fondoHundido,
  deshabilitado: null,
);

/// El botón chico con borde que va dentro de un aviso o un toast.
class BotonDeAccion extends StatelessWidget {
  const BotonDeAccion({
    super.key,
    required this.texto,
    required this.estilo,
    required this.borde,
    required this.relleno,
    required this.alTocar,
  });

  final String texto;
  final TextStyle estilo;
  final Color borde;
  final EdgeInsets relleno;
  final VoidCallback alTocar;

  static const double alto = 42;

  /// Lo que le falta arriba y abajo para llegar a la zona de toque. Quien lo
  /// contiene lo descuenta de su propio espacio.
  static const double holgura = (Tamanos.toque - alto) / 2;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => Padding(
        padding: const EdgeInsets.symmetric(vertical: holgura),
        child: AnilloDeFoco(
          visible: estados.enfocado,
          radio: Radios.completo,
          child: Container(
            constraints: const BoxConstraints(minHeight: alto),
            padding: relleno,
            decoration: BoxDecoration(
              color: _fondo(estados),
              borderRadius: BorderRadius.circular(Radios.completo),
              border: Border.all(color: borde),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(texto, textAlign: TextAlign.center, style: estilo),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Un ícono suelto que se toca, como la X de una hoja: 48 × 48 y sin fondo.
class BotonDeIcono extends StatelessWidget {
  const BotonDeIcono({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.alTocar,
  });

  final TrazoDeIcono icono;
  final String etiqueta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: etiqueta,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.completo,
        child: Container(
          width: Tamanos.toque,
          height: Tamanos.toque,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _fondo(estados),
            shape: BoxShape.circle,
          ),
          child: Icono(icono, color: Colores.iconoPrincipal),
        ),
      ),
    ),
  );
}
