import 'dart:async';

import 'package:flutter/widgets.dart';

/// Para las pantallas que avanzan solas. Al salir, lo pendiente se cancela.
mixin ConEsperas<T extends StatefulWidget> on State<T> {
  final _pendientes = <Timer>[];

  void esperar(int milisegundos, VoidCallback hacer) =>
      _pendientes.add(Timer(Duration(milliseconds: milisegundos), hacer));

  void olvidarEsperas() {
    for (final espera in _pendientes) {
      espera.cancel();
    }
    _pendientes.clear();
  }

  @override
  void dispose() {
    olvidarEsperas();
    super.dispose();
  }
}
