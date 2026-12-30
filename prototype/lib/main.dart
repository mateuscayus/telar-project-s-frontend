import 'package:design_system/design_system.dart';
import 'package:dev_panel/dev_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app/app.dart';
import 'app/datos.dart';
import 'app/estados.dart';
import 'dev/secciones.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // En web Flutter dibuja en un canvas. Con la semántica encendida, cada
  // botón y cada texto existe también en el HTML y se puede inspeccionar.
  SemanticsBinding.instance.ensureSemantics();
  // Recargar una pantalla abre su flujo, aunque la dirección diga otro.
  final flujo = Flujo.deRuta(Uri.base.fragment)?.name;
  runApp(Prototipo(url: {...Uri.base.queryParameters, 'flujo': ?flujo}));
}

/// Une la app con la mesa de revisión. Es el único lugar que conoce a las dos.
class Prototipo extends StatelessWidget {
  const Prototipo({super.key, this.url = const {}});

  final Map<String, String> url;

  @override
  Widget build(BuildContext context) => MesaRevision(
    titulo: 'Telar',
    url: url,
    secciones: secciones,
    galeria: [for (final f in Foto.galeria) f.ruta],
    escena: Pedido.pieza.ruta,
    tinteDelTeclado: Colores.fondoIndicador,
    giraDesde: App.ladoParaGirar,
    app: (context, entorno) => App(
      plataforma: entorno.plataforma,
      arrastrarConMouse: entorno.arrastrarConMouse,
      sistema: entorno.sistema,
      observadores: entorno.observadores,
    ),
  );
}
