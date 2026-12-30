import 'package:flutter/painting.dart';

/// Los estilos de texto. El número es el tamaño.
///
/// No llevan color: lo pone el tema o quien los usa. Nada va más chico que 14,
/// ni en cursiva, ni en mayúsculas sostenidas.
abstract final class Tipografia {
  static const familia = 'Informe';
  static const normal = FontWeight.w400;
  static const negrita = FontWeight.w700;

  /// Bienvenidas y pantallas de inicio de flujo.
  static const titulo40 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 40,
    height: 48 / 40,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Preguntas de la IA y títulos principales de pantalla.
  static const titulo32 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 32,
    height: 40 / 32,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Títulos de modal y de sección.
  static const titulo26 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 26,
    height: 32 / 26,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Nombre del taller o de la pieza y títulos de hoja inferior.
  static const titulo22 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Encabezado de bloque o acordeón.
  static const titulo18 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Texto de lectura.
  static const cuerpo16 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: normal,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Botones, opciones y énfasis.
  static const cuerpo16Fuerte = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Ayudas, descripciones y metadatos. Es el tamaño mínimo.
  static const cuerpo14 = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: normal,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Badges, etiquetas de campo y chips pequeños.
  static const cuerpo14Fuerte = TextStyle(
    fontFamily: familia,
    package: _paquete,
    fontWeight: negrita,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Todos, con el nombre que tienen en Figma.
  static const todos = <String, TextStyle>{
    'Título/40': titulo40,
    'Título/32': titulo32,
    'Título/26': titulo26,
    'Título/22': titulo22,
    'Título/18': titulo18,
    'Cuerpo/16': cuerpo16,
    'Cuerpo/16 fuerte': cuerpo16Fuerte,
    'Cuerpo/14': cuerpo14,
    'Cuerpo/14 fuerte': cuerpo14Fuerte,
  };

  static const _paquete = 'design_system';
}
