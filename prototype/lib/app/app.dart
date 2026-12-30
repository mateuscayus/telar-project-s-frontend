import 'package:design_system/design_system.dart';
import 'package:dev_panel/sistema.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'estados.dart';
import 'recorridos.dart';

/// La app. No sabe que existe un panel: solo recibe en qué plataforma corre
/// y a quién pedirle lo del teléfono.
class App extends StatefulWidget {
  const App({
    super.key,
    required this.plataforma,
    required this.sistema,
    this.arrastrarConMouse = false,
    this.observadores = const [],
  });

  final TargetPlatform plataforma;
  final Sistema sistema;
  final bool arrastrarConMouse;
  final List<NavigatorObserver> observadores;

  /// Lo que mide el lado corto de una tablet o un plegable abierto. Con menos,
  /// la app se queda en vertical.
  static const double ladoParaGirar = 600;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navegador = GlobalKey<NavigatorState>();
  final _alEmpezar = Listenable.merge([Estados.flujo, Estados.reinicios]);

  @override
  void initState() {
    super.initState();
    _alEmpezar.addListener(_empezar);
  }

  bool? _gira;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final gira = MediaQuery.sizeOf(context).shortestSide >= App.ladoParaGirar;
    if (gira == _gira) return;
    _gira = gira;
    SystemChrome.setPreferredOrientations(
      gira ? const [] : const [DeviceOrientation.portraitUp],
    );
  }

  @override
  void dispose() {
    _alEmpezar.removeListener(_empezar);
    super.dispose();
  }

  /// Vuelve a la portada del flujo elegido, con todo sin tocar.
  void _empezar() {
    Estados.limpiar();
    _navegador.currentState?.pushNamedAndRemoveUntil(
      Estados.flujo.value.portada,
      (_) => false,
    );
  }

  /// La portada del flujo y, si se pidió una pantalla suya, encima esa.
  List<Route<Object?>> _primeras(String nombre) {
    final portada = Estados.flujo.value.portada;
    final directo =
        nombre != portada &&
        Flujo.deRuta(nombre) == Estados.flujo.value &&
        Recorridos.pantallas.containsKey(nombre);
    Estados.limpiar();
    if (directo) Recorridos.preparar(nombre);
    return [
      Recorridos.ruta(RouteSettings(name: portada))!,
      if (directo) Recorridos.ruta(RouteSettings(name: nombre))!,
    ];
  }

  @override
  Widget build(BuildContext context) => SistemaDelTelefono(
    sistema: widget.sistema,
    child: MaterialApp(
      navigatorKey: _navegador,
      debugShowCheckedModeBanner: false,
      title: 'Telar',
      theme: TemaTelar.crear().copyWith(platform: widget.plataforma),
      navigatorObservers: widget.observadores,
      scrollBehavior: widget.arrastrarConMouse
          ? const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            )
          : null,
      onGenerateRoute: Recorridos.ruta,
      onGenerateInitialRoutes: _primeras,
    ),
  );
}
