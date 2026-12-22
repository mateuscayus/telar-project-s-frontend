import 'package:flutter/material.dart';

import 'dispositivos.dart';

/// Teclado dibujado, para ver cuánto espacio le queda a la pantalla. No
/// escribe: el texto se ingresa con el teclado de la computadora.
class TecladoSimulado extends StatelessWidget {
  const TecladoSimulado({
    super.key,
    required this.pantalla,
    required this.plataforma,
    required this.oscuro,
    required this.numerico,
  });

  final Pantalla pantalla;
  final Plataforma plataforma;
  final bool oscuro;
  final bool numerico;

  /// Alto total, con el área segura de abajo.
  static double altoPara(Pantalla p) {
    if (p.esBaja) return 180 + p.areas.bottom;
    return (p.ancho >= 600 ? 300 : 260) + p.areas.bottom;
  }

  static const _letras = ['qwertyuiop', 'asdfghjklñ', '⇧zxcvbnm⌫'];
  static const _numeros = ['123', '456', '789', ' 0⌫'];

  @override
  Widget build(BuildContext context) {
    final ios = plataforma == Plataforma.ios;
    final fondo = oscuro ? const Color(0xFF2B2B2D) : const Color(0xFFD5D7DC);
    final tecla = oscuro ? const Color(0xFF5A5A5D) : Colors.white;
    final tinta = oscuro ? Colors.white : Colors.black;

    Widget boton(String t, {int flex = 1}) => Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t == ' ' && numerico ? null : tecla,
          borderRadius: BorderRadius.circular(ios ? 5 : 8),
        ),
        child: Text(
          t,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: TextStyle(color: tinta, fontSize: t.length > 1 ? 14 : 20),
        ),
      ),
    );

    // TextFieldTapRegion: tocar el teclado no le quita el foco al campo.
    return TextFieldTapRegion(
      child: ExcludeSemantics(
        child: AbsorbPointer(
          child: Material(
            color: fondo,
            child: SizedBox(
              height: altoPara(pantalla),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  pantalla.areas.left + 4,
                  8,
                  pantalla.areas.right + 4,
                  pantalla.areas.bottom + 4,
                ),
                child: Column(
                  children: [
                    for (final fila in numerico ? _numeros : _letras)
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [for (final t in fila.split('')) boton(t)],
                        ),
                      ),
                    if (!numerico)
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            boton('123', flex: 2),
                            boton('espacio', flex: 6),
                            boton('intro', flex: 2),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
