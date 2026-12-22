import 'package:flutter/material.dart';

/// Tema gris de Material, solo para que la base se pueda abrir.
///
/// No es una decisión de diseño: se reemplaza entero cuando existan los
/// tokens del proyecto.
abstract final class TemaProvisional {
  static ThemeData crear() => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.grey,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    ),
  );
}
