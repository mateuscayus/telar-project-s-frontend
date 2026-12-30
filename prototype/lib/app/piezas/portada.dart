import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../datos.dart';
import 'imagen.dart';
import 'logo.dart';
import 'pantalla.dart';
import 'velo.dart';

/// La entrada de un flujo: una foto a sangre, qué se va a hacer y «Empezar».
class Portada extends StatelessWidget {
  const Portada({
    super.key,
    required this.titulo,
    required this.texto,
    required this.foto,
    required this.alEmpezar,
    this.recorte,
  });

  final String titulo;
  final String texto;
  final Foto foto;

  /// La parte de la foto que se ve, si no es toda.
  final Rect? recorte;
  final VoidCallback alEmpezar;

  static const double _sobreElLogo = 68;
  static const double _anchoDelTexto = 300;
  static const double _anchoDelTextoAmplio = 480;

  @override
  Widget build(BuildContext context) {
    final pantalla = MediaQuery.sizeOf(context);
    final baja = pantalla.height < 480;
    return Barras(
      arribaClara: true,
      abajoClara: true,
      child: Scaffold(
        backgroundColor: Colores.fondoInverso,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Acostada, el recorte del teléfono casi no mostraría el tejido.
            Imagen(
              foto,
              decorativa: true,
              recorte: pantalla.width > pantalla.height ? null : recorte,
              alineacion: pantalla.width > pantalla.height
                  ? Alignment.bottomCenter
                  : Alignment.center,
            ),
            // Acostada, el tejido queda detrás del texto: se oscurece entero.
            if (pantalla.width > pantalla.height)
              const ColoredBox(color: Colores.fondoVelo)
            else
              const Velo(desde: 0.7, color: Colores.fondoVelo),
            SafeArea(
              child: LayoutBuilder(
                builder: (_, caja) => SingleChildScrollView(
                  child: Columna(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: caja.maxHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              top: baja ? Espacios.e6 : _sobreElLogo,
                              bottom: Espacios.e6,
                            ),
                            child: _textos(baja, Columna.esAncha(context)),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: Espacios.e4),
                            child: Boton(
                              texto: 'Empezar',
                              tipo: TipoDeBoton.secundario,
                              alTocar: alEmpezar,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textos(bool baja, bool ancha) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Logo(),
      SizedBox(height: baja ? Espacios.e4 : Espacios.e8 + Espacios.e6),
      Semantics(
        header: true,
        child: Text(
          titulo,
          style: Tipografia.titulo40.copyWith(
            fontWeight: Tipografia.normal,
            color: Colores.textoInverso,
          ),
        ),
      ),
      const SizedBox(height: Espacios.e4),
      ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ancha ? _anchoDelTextoAmplio : _anchoDelTexto,
        ),
        child: Text(
          texto,
          style: Tipografia.titulo22.copyWith(
            fontWeight: Tipografia.normal,
            color: Colores.textoInverso,
          ),
        ),
      ),
    ],
  );
}
