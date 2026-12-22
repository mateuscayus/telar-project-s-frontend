import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'viewports.dart';

void main() => runApp(const Catalogo());

/// El catálogo del design system. Cada componente nuevo suma aquí su entrada.
class Catalogo extends StatelessWidget {
  const Catalogo({super.key});

  @override
  Widget build(BuildContext context) => Widgetbook.material(
    addons: [
      MaterialThemeAddon(
        themes: [
          WidgetbookTheme(name: 'Claro', data: TemaProvisional.claro()),
          WidgetbookTheme(name: 'Oscuro', data: TemaProvisional.oscuro()),
        ],
      ),
      ViewportAddon(viewports),
      TextScaleAddon(min: 1, max: 2),
    ],
    directories: [
      WidgetbookFolder(
        name: 'Base',
        children: [
          WidgetbookComponent(
            name: 'Catálogo vacío',
            useCases: [
              WidgetbookUseCase(
                name: 'Aviso',
                builder: (_) => const Scaffold(
                  body: Center(
                    child: Text('Todavía no hay componentes aprobados.'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
