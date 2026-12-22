import 'package:dev_panel/dev_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app/app.dart';
import 'dev/secciones.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // En web Flutter dibuja en un canvas. Con la semántica encendida, cada
  // botón y cada texto existe también en el HTML y se puede inspeccionar.
  SemanticsBinding.instance.ensureSemantics();
  runApp(Prototipo(url: Uri.base.queryParameters));
}

/// Une la app con la mesa de revisión. Es el único lugar que conoce a las dos.
class Prototipo extends StatelessWidget {
  const Prototipo({super.key, this.url = const {}});

  final Map<String, String> url;

  @override
  Widget build(BuildContext context) => MesaRevision(
    titulo: 'Prototipo',
    url: url,
    secciones: secciones,
    app: (context, entorno) => App(
      plataforma: entorno.plataforma,
      oscuro: entorno.oscuro,
      arrastrarConMouse: entorno.arrastrarConMouse,
      sistema: entorno.sistema,
      observadores: entorno.observadores,
    ),
  );
}
