import 'package:flutter/material.dart';

import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/tipografia.dart';

/// El tema de Telar: lleva los tokens a los nombres que usa Material, para que
/// un widget de Flutter sin componente propio no salga con otros colores.
///
/// Hay un solo modo, el claro.
abstract final class TemaTelar {
  static ThemeData crear() => ThemeData(
    colorScheme: _colores,
    scaffoldBackgroundColor: Colores.fondoBase,
    dividerColor: Colores.bordeSutil,
    disabledColor: Colores.textoDeshabilitado,
    textTheme: _textos,
    iconTheme: const IconThemeData(
      color: Colores.iconoPrincipal,
      size: Tamanos.icono,
    ),
    // En una computadora Flutter achica los controles. Aquí todo mide lo mismo
    // que en el teléfono.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );

  static const _colores = ColorScheme.light(
    primary: Colores.fondoAccion,
    onPrimary: Colores.textoInverso,
    primaryContainer: Colores.fondoHundido,
    onPrimaryContainer: Colores.textoPrincipal,
    secondary: Colores.fondoAccion,
    onSecondary: Colores.textoInverso,
    secondaryContainer: Colores.fondoHundido,
    onSecondaryContainer: Colores.textoPrincipal,
    tertiary: Colores.fondoAccion,
    onTertiary: Colores.textoInverso,
    tertiaryContainer: Colores.fondoHundido,
    onTertiaryContainer: Colores.textoPrincipal,
    error: Colores.fondoPeligro,
    onError: Colores.textoInverso,
    errorContainer: Colores.fondoError,
    onErrorContainer: Colores.textoError,
    surface: Colores.fondoBase,
    onSurface: Colores.textoPrincipal,
    onSurfaceVariant: Colores.textoSecundario,
    surfaceContainerLowest: Colores.fondoSuperficie,
    surfaceContainerLow: Colores.fondoSuperficie,
    surfaceContainer: Colores.fondoSuperficie,
    surfaceContainerHigh: Colores.fondoSuperficie,
    surfaceContainerHighest: Colores.fondoHundido,
    outline: Colores.bordeControl,
    outlineVariant: Colores.bordeSutil,
    inverseSurface: Colores.fondoInverso,
    onInverseSurface: Colores.textoInverso,
    inversePrimary: Colores.fondoSuperficie,
    scrim: Colores.fondoVelo,
    shadow: Colores.fondoInverso,
    surfaceTint: Color(0x00000000),
  );

  static final _textos =
      const TextTheme(
        displayLarge: Tipografia.titulo40,
        displayMedium: Tipografia.titulo40,
        displaySmall: Tipografia.titulo32,
        headlineLarge: Tipografia.titulo32,
        headlineMedium: Tipografia.titulo26,
        headlineSmall: Tipografia.titulo26,
        titleLarge: Tipografia.titulo22,
        titleMedium: Tipografia.titulo18,
        titleSmall: Tipografia.cuerpo16Fuerte,
        bodyLarge: Tipografia.cuerpo16,
        bodyMedium: Tipografia.cuerpo16,
        bodySmall: Tipografia.cuerpo14,
        labelLarge: Tipografia.cuerpo16Fuerte,
        labelMedium: Tipografia.cuerpo14Fuerte,
        labelSmall: Tipografia.cuerpo14Fuerte,
      ).apply(
        bodyColor: Colores.textoPrincipal,
        displayColor: Colores.textoPrincipal,
      );
}
