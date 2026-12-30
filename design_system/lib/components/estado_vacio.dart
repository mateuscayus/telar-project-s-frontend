import 'package:flutter/material.dart';

import '../icons/icono.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';
import 'boton.dart';

/// Lo que se ve cuando todavía no hay contenido, una búsqueda no encuentra
/// nada o no hay conexión.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.texto,
    this.boton,
  });

  final TrazoDeIcono icono;

  /// Qué pasa.
  final String titulo;

  /// Qué hacer, sin culpar a nadie.
  final String texto;

  /// El siguiente paso, uno solo.
  final Boton? boton;

  static const double _circulo = 72;
  static const double _icono = 32;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Espacios.e8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacios.e4,
          children: [
            Center(
              child: Container(
                width: _circulo,
                height: _circulo,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colores.fondoHundido,
                  shape: BoxShape.circle,
                ),
                child: Icono(
                  icono,
                  tamano: _icono,
                  color: Colores.iconoPrincipal,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Espacios.e2,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: Tipografia.titulo22.copyWith(
                      color: Colores.textoPrincipal,
                    ),
                  ),
                ),
                Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: Tipografia.cuerpo16.copyWith(
                    color: Colores.textoSecundario,
                  ),
                ),
              ],
            ),
            ?boton,
          ],
        ),
      ),
    ),
  );
}
