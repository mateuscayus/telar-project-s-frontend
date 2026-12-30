/// Lo que la app le pide al teléfono. Es lo único de este paquete que la app
/// puede importar: así no depende del panel, y el día que haya funciones
/// reales solo se cambia quién implementa [Sistema].
library;

import 'package:flutter/widgets.dart';

/// Permisos que muestra el sistema operativo.
enum Permiso {
  camara('Cámara', 'acceder a la cámara', 'acceda a la cámara'),
  microfono('Micrófono', 'acceder al micrófono', 'acceda al micrófono'),
  fotos('Fotos', 'acceder a tus fotos', 'acceda a tus fotos'),
  notificaciones(
    'Notificaciones',
    'enviarte notificaciones',
    'te envíe notificaciones',
  );

  const Permiso(this.nombre, this.pedido, this.permitirQue);
  final String nombre;

  /// Lo que la app quiere hacer, como lo dice iOS: «quiere acceder a…».
  final String pedido;

  /// Lo mismo, como lo pregunta Android: «¿Permitir que acceda a…?».
  final String permitirQue;
}

abstract interface class Sistema {
  /// Pide [permiso] y devuelve si quedó concedido. Si ya se respondió antes,
  /// no vuelve a preguntar, como en un teléfono. El [motivo] se lee debajo de
  /// la pregunta.
  Future<bool> pedirPermiso(
    BuildContext context,
    Permiso permiso, {
    String? motivo,
  });

  /// Abre el selector de archivos. Vacío si se cancela.
  Future<List<String>> elegirArchivos(
    BuildContext context, {
    bool varios = false,
  });

  /// Abre las fotos del teléfono, con las [elegidas] ya marcadas. Vacío si se
  /// cancela.
  Future<List<String>> elegirFotos(
    BuildContext context, {
    bool varias = false,
    List<String> elegidas = const [],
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
