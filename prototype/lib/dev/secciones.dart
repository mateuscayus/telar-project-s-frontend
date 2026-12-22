import 'package:dev_panel/dev_panel.dart';

import '../app/estados.dart';
import '../app/rutas.dart';

/// Los controles propios del proyecto en el panel. Cada pantalla nueva con
/// estados suma aquí su sección, con el nombre de su ruta en `pantallas`.
final secciones = <SeccionDePanel>[
  SeccionDePanel(
    titulo: 'Estado de la pantalla',
    pantallas: const {Rutas.prueba},
    controles: [
      ControlDePanel(
        id: 'carga',
        nombre: 'Carga',
        valor: Estados.carga,
        opciones: {for (final c in Carga.values) c: c.nombre},
      ),
    ],
  ),
  SeccionDePanel(
    titulo: 'Datos de ejemplo',
    pestana: PestanaDelPanel.cuenta,
    controles: [
      ControlDePanel(
        id: 'textos',
        nombre: 'Textos',
        valor: Estados.textos,
        opciones: {for (final t in Textos.values) t: t.nombre},
      ),
    ],
  ),
];
