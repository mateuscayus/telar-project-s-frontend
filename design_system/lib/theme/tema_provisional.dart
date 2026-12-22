import 'package:flutter/material.dart';

/// Tema gris de Material, solo para que la base se pueda abrir.
///
/// No es una decisión de diseño: se reemplaza entero cuando existan los
/// tokens del proyecto.
abstract final class TemaProvisional {
  static ThemeData claro() => _crear(Brightness.light);

  static ThemeData oscuro() => _crear(Brightness.dark);

  static ThemeData _crear(Brightness brillo) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.grey,
      brightness: brillo,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    ),
  );
}
