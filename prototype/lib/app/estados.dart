import 'package:flutter/foundation.dart';

/// Los estados que toda pantalla con datos tiene que contemplar.
enum Carga {
  listo('Listo'),
  cargando('Cargando'),
  vacio('Vacío'),
  error('Error'),
  sinConexion('Sin conexión');

  const Carga(this.nombre);
  final String nombre;
}

/// Largo de los textos de ejemplo, para probar que nada se rompa.
enum Textos {
  normales('Normales'),
  largos('Largos');

  const Textos(this.nombre);
  final String nombre;
}

/// Estados que hoy se eligen desde el panel y que en un producto real
/// vendrían del servidor.
abstract final class Estados {
  static final carga = ValueNotifier(Carga.listo);
  static final textos = ValueNotifier(Textos.normales);
}
