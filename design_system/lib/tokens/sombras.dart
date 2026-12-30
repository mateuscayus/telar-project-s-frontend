import 'package:flutter/painting.dart';

/// Las sombras. Son suaves para no ensuciar las fotos de las piezas.
///
/// Filas y campos no llevan: van con `Colores.bordeSutil` o `bordeControl`.
abstract final class Sombras {
  /// Botones Principal y Secundario, y tarjetas sobre el fondo crema.
  static const boton = [
    BoxShadow(color: Color(0x141E1E1E), offset: Offset(0, 2), blurRadius: 8),
  ];

  /// Todo lo que flota: menús, tooltips, toasts y modales. El modal además
  /// lleva `Colores.fondoVelo` detrás.
  static const flotante = [
    BoxShadow(color: Color(0x2E1E1E1E), offset: Offset(0, 8), blurRadius: 32),
  ];

  /// Hoja inferior: hacia arriba, porque va pegada al borde de abajo.
  static const hojaInferior = [
    BoxShadow(color: Color(0x1F1E1E1E), offset: Offset(0, -2), blurRadius: 16),
  ];

  /// Todas, con el nombre que tienen en Figma.
  static const todas = <String, List<BoxShadow>>{
    'Elevación/1 · Botones y tarjetas': boton,
    'Elevación/2 · Flotante': flotante,
    'Elevación/3 · Hoja inferior': hojaInferior,
  };
}
