import 'package:design_system/design_system.dart';
import 'package:dev_panel/sistema.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'pantallas/detalle.dart';
import 'pantallas/prueba.dart';
import 'rutas.dart';

/// La app. No sabe que existe un panel: solo recibe con qué plataforma y modo
/// corre, y a quién pedirle lo del teléfono.
class App extends StatelessWidget {
  const App({
    super.key,
    required this.plataforma,
    required this.oscuro,
    required this.sistema,
    this.arrastrarConMouse = false,
    this.observadores = const [],
  });

  final TargetPlatform plataforma;
  final bool oscuro;
  final Sistema sistema;
  final bool arrastrarConMouse;
  final List<NavigatorObserver> observadores;

  @override
  Widget build(BuildContext context) {
    final tema = oscuro ? TemaProvisional.oscuro() : TemaProvisional.claro();
    return SistemaDelTelefono(
      sistema: sistema,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Prototipo',
        theme: tema.copyWith(platform: plataforma),
        navigatorObservers: observadores,
        scrollBehavior: arrastrarConMouse
            ? const MaterialScrollBehavior().copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
              )
            : null,
        routes: {
          Rutas.prueba: (_) => const PantallaDePrueba(),
          Rutas.detalle: (_) => const PantallaDeDetalle(),
        },
      ),
    );
  }
}
