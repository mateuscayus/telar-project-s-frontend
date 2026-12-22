import 'package:flutter/widgets.dart';

/// Avisa qué pantalla está a la vista, por el nombre de su ruta. Los diálogos
/// y las hojas no cuentan.
class ObservadorDePantalla extends NavigatorObserver {
  final ValueNotifier<String?> actual = ValueNotifier(null);

  final List<PageRoute<dynamic>> _abiertas = [];

  // La ruta puede cambiar mientras se construye la app: se avisa después.
  void _avisar() => WidgetsBinding.instance.addPostFrameCallback(
    (_) => actual.value = _abiertas.lastOrNull?.settings.name,
  );

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) {
      _abiertas.add(route);
      _avisar();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _quitar(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _quitar(route);

  void _quitar(Route<dynamic> route) {
    if (_abiertas.remove(route)) _avisar();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = _abiertas.indexWhere((r) => r == oldRoute);
    if (newRoute is PageRoute) {
      i < 0 ? _abiertas.add(newRoute) : _abiertas[i] = newRoute;
    } else if (i >= 0) {
      _abiertas.removeAt(i);
    }
    _avisar();
  }
}
