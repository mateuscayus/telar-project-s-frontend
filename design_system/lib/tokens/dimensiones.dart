/// Separaciones, en múltiplos de 4.
abstract final class Espacios {
  static const double e1 = 4;
  static const double e2 = 8;
  static const double e3 = 12;
  static const double e4 = 16;
  static const double e5 = 20;
  static const double e6 = 24;
  static const double e8 = 32;

  /// Todos, con el nombre que tienen en Figma.
  static const todos = <String, double>{
    'espacio/1': e1,
    'espacio/2': e2,
    'espacio/3': e3,
    'espacio/4': e4,
    'espacio/5': e5,
    'espacio/6': e6,
    'espacio/8': e8,
  };
}

/// Radios de esquina.
abstract final class Radios {
  /// Badges y checkbox.
  static const double sm = 4;

  /// Campos y tarjetas.
  static const double md = 12;

  /// Modal y hoja inferior.
  static const double lg = 20;

  /// Botones y chips.
  static const double completo = 999;

  /// Todos, con el nombre que tienen en Figma.
  static const todos = <String, double>{
    'radio/sm': sm,
    'radio/md': md,
    'radio/lg': lg,
    'radio/completo': completo,
  };
}

/// Medidas fijas de los controles.
abstract final class Tamanos {
  /// Lo mínimo que mide la zona de toque de cualquier control.
  static const double toque = 48;
  static const double boton = 52;
  static const double icono = 24;

  /// Hasta dónde crecen el modal, el toast y el estado vacío en una pantalla
  /// ancha: es lo que miden en Figma.
  static const double anchoMaximo = 354;
}

/// Grosor de los bordes.
abstract final class Bordes {
  static const double grosor = 1;
  static const double grosorFoco = 2;

  /// El aire entre un control y su anillo de foco.
  static const double separacionFoco = 3;
}
