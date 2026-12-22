import 'package:flutter/material.dart';

import 'ajustes.dart' show PestanaDelPanel;

export 'ajustes.dart' show PestanaDelPanel;

/// Un control del panel: una lista corta de opciones sobre un valor que la
/// app ya escucha. Se puede fijar por URL con su [id] (`?carga=error`).
class ControlDePanel<T extends Object> {
  ControlDePanel({
    required this.id,
    required this.nombre,
    required this.valor,
    required this.opciones,
  });

  final String id;
  final String nombre;
  final ValueNotifier<T> valor;
  final Map<T, String> opciones;

  static String _clave(Object o) => o is Enum ? o.name : '$o';

  void leerDeUrl(Map<String, String> url) {
    for (final opcion in opciones.keys) {
      if (_clave(opcion) == url[id]) valor.value = opcion;
    }
  }

  /// Las opciones listas para pintar, sin exponer el tipo.
  List<({String nombre, bool elegida, VoidCallback elegir})> get botones => [
    for (final o in opciones.entries)
      (
        nombre: o.value,
        elegida: o.key == valor.value,
        elegir: () => valor.value = o.key,
      ),
  ];
}

/// Un botón del panel que hace algo una vez, como volver al inicio.
class AccionDePanel {
  const AccionDePanel(this.nombre, this.alTocar);

  final String nombre;
  final VoidCallback alTocar;
}

/// Un grupo de controles que el proyecto suma al panel.
class SeccionDePanel {
  const SeccionDePanel({
    required this.titulo,
    this.pestana = PestanaDelPanel.pantalla,
    this.pantallas,
    this.controles = const [],
    this.acciones = const [],
    this.nota,
  });

  final String titulo;
  final PestanaDelPanel pestana;

  /// Nombres de las rutas donde aparece. Null: en todas.
  final Set<String>? pantallas;
  final List<ControlDePanel<Object>> controles;
  final List<AccionDePanel> acciones;
  final String? nota;

  bool apareceEn(String? pantalla) =>
      pantallas == null || pantallas!.contains(pantalla);
}
