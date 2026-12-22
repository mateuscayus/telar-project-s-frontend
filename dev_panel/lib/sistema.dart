/// Lo que la app le pide al teléfono. Es lo único de este paquete que la app
/// puede importar: así no depende del panel, y el día que haya funciones
/// reales solo se cambia quién implementa [Sistema].
library;

import 'package:flutter/widgets.dart';

/// Permisos que muestra el sistema operativo.
enum Permiso {
  camara('Cámara'),
  microfono('Micrófono'),
  fotos('Fotos'),
  notificaciones('Notificaciones');

  const Permiso(this.nombre);
  final String nombre;
}

abstract interface class Sistema {
  /// Pide [permiso] y devuelve si quedó concedido. Si ya se respondió antes,
  /// no vuelve a preguntar, como en un teléfono.
  Future<bool> pedirPermiso(BuildContext context, Permiso permiso);

  /// Abre el selector de archivos. Vacío si se cancela.
  Future<List<String>> elegirArchivos(
    BuildContext context, {
    bool varios = false,
  });

  /// Abre la cámara y devuelve el nombre de la foto. Null si se cancela o no
  /// hay permiso.
  Future<String?> tomarFoto(BuildContext context);

  /// Abre la hoja de compartir.
  Future<void> compartir(BuildContext context, String contenido);

  /// Abre [enlace] en el navegador del sistema, sin salir de la app.
  Future<void> abrirEnlace(BuildContext context, Uri enlace);
}

/// Deja el [Sistema] al alcance de todas las pantallas.
class SistemaDelTelefono extends InheritedWidget {
  const SistemaDelTelefono({
    super.key,
    required this.sistema,
    required super.child,
  });

  final Sistema sistema;

  static Sistema of(BuildContext context) {
    final encontrado = context
        .dependOnInheritedWidgetOfExactType<SistemaDelTelefono>();
    assert(encontrado != null, 'Falta SistemaDelTelefono sobre la app.');
    return encontrado!.sistema;
  }

  @override
  bool updateShouldNotify(SistemaDelTelefono anterior) =>
      sistema != anterior.sistema;
}
