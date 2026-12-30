import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'componentes/componentes.dart';
import 'fundamentos.dart';
import 'viewports.dart';

void main() => runApp(const Catalogo());

/// El catálogo del design system. Cada componente nuevo suma aquí su entrada.
class Catalogo extends StatelessWidget {
  const Catalogo({super.key, this.ruta = '/'});

  /// La entrada con la que abre, por ejemplo para una prueba.
  final String ruta;

  @override
  Widget build(BuildContext context) => Widgetbook.material(
    initialRoute: ruta,
    addons: [
      MaterialThemeAddon(
        themes: [WidgetbookTheme(name: 'Telar', data: TemaTelar.crear())],
      ),
      ViewportAddon(viewports),
      TextScaleAddon(min: 1, max: 2),
      // Cada entrada tiene su propia app: así lo que se abre encima queda
      // dentro del equipo elegido y con su tamaño de texto.
      BuilderAddon(
        name: 'App',
        builder: (_, entrada) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: TemaTelar.crear(),
          home: entrada,
        ),
      ),
    ],
    directories: [fundamentos, componentes],
  );
}
