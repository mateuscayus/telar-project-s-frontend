import 'package:dev_panel/dev_panel.dart';
import 'package:widgetbook/widgetbook.dart';

/// Lo que mide el lado corto de los equipos en que la app gira.
const double _giraDesde = 600;

/// Los mismos equipos de la mesa de revisión, para no mantener dos listas.
final List<ViewportData> viewports = [
  Viewports.none,
  for (final d in dispositivos)
    for (final postura in d.posturas)
      for (final giro in Giro.values)
        if (giro == Giro.vertical || d.gira(postura, _giraDesde))
          _viewport(d, postura, giro),
];

ViewportData _viewport(Dispositivo d, Postura postura, Giro giro) {
  final p = d.pantalla(postura, giro);
  return ViewportData(
    name: [
      d.nombre,
      if (postura != Postura.fija) postura.name,
      giro.name,
    ].join(' · '),
    width: p.ancho,
    height: p.alto,
    pixelRatio: 3,
    platform: d.plataforma.target,
    safeAreas: p.areas,
  );
}
