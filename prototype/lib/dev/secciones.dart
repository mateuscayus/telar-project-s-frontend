import 'package:dev_panel/dev_panel.dart';

import '../app/estados.dart';

/// Los controles propios del proyecto en el panel. Cada pantalla nueva con
/// estados suma aquí su sección, con el nombre de su ruta en `pantallas`.
final secciones = <SeccionDePanel>[
  SeccionDePanel(
    titulo: 'Recorrido',
    controles: [
      ControlDePanel(
        id: 'flujo',
        nombre: 'Flujo',
        valor: Estados.flujo,
        opciones: {
          for (final f in Flujo.values)
            if (!f.oculto) f: f.nombre,
        },
      ),
    ],
    acciones: [AccionDePanel('Volver a empezar', Estados.reiniciar)],
  ),
];
