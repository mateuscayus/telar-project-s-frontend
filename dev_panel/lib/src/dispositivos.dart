import 'package:flutter/widgets.dart';

enum Plataforma {
  ios('iOS', TargetPlatform.iOS),
  android('Android', TargetPlatform.android);

  const Plataforma(this.nombre, this.target);
  final String nombre;
  final TargetPlatform target;
}

enum GrupoDeDispositivos {
  base('Base'),
  telefono('Teléfonos'),
  plegable('Plegables'),
  tablet('Tablets');

  const GrupoDeDispositivos(this.nombre);
  final String nombre;
}

/// Cómo está un plegable. Los demás equipos son siempre [fija].
enum Postura { fija, cerrado, abierto }

enum Giro { vertical, horizontal }

/// Barra del sistema en Android. iOS solo tiene gestos.
enum BarraAndroid { gestos, botones }

/// Una pantalla concreta: un equipo en una postura y un giro. Todo está en
/// píxeles lógicos (pt en iOS, dp en Android).
@immutable
class Pantalla {
  const Pantalla(
    this.ancho,
    this.alto, {
    this.areas = EdgeInsets.zero,
    this.isla = false,
    this.camara,
    this.pliegue,
  });

  final double ancho;
  final double alto;

  /// Áreas seguras.
  final EdgeInsets areas;

  /// Dynamic Island, centrada en el lado de la cámara.
  final bool isla;

  /// Centro de la cámara perforada.
  final Offset? camara;

  /// Dirección de la línea del pliegue, en los plegables abiertos.
  final Axis? pliegue;

  Size get tamano => Size(ancho, alto);

  /// Teléfono acostado: poco alto para el contenido.
  bool get esBaja => alto < 480;

  Pantalla conAreas(EdgeInsets nuevas) => Pantalla(
    ancho,
    alto,
    areas: nuevas,
    isla: isla,
    camara: camara,
    pliegue: pliegue,
  );
}

typedef ParDePantallas = ({Pantalla vertical, Pantalla horizontal});

@immutable
class Dispositivo {
  const Dispositivo({
    required this.id,
    required this.nombre,
    required this.grupo,
    required this.plataforma,
    required this.pantallas,
    this.radio = 0,
    this.botonInicio = false,
    this.estimado = false,
  });

  /// Nombre corto para la URL (`?d=iphone-17`).
  final String id;
  final String nombre;
  final GrupoDeDispositivos grupo;
  final Plataforma plataforma;
  final Map<Postura, ParDePantallas> pantallas;

  /// Radio aproximado de las esquinas de la pantalla.
  final double radio;

  /// Bisel grueso con botón de inicio (iPhone SE).
  final bool botonInicio;

  /// Medidas por confirmar en un equipo o un emulador.
  final bool estimado;

  List<Postura> get posturas => pantallas.keys.toList();

  /// La pantalla pedida. Si el equipo no tiene esa postura, usa la primera.
  Pantalla pantalla(
    Postura postura,
    Giro giro, {
    BarraAndroid barra = BarraAndroid.gestos,
  }) {
    final par = pantallas[postura] ?? pantallas.values.first;
    final base = giro == Giro.vertical ? par.vertical : par.horizontal;
    if (plataforma == Plataforma.ios || barra == BarraAndroid.gestos) {
      return base;
    }
    // En un teléfono acostado los botones van al costado derecho.
    return base.conAreas(
      base.esBaja
          ? base.areas.copyWith(bottom: 0, right: altoBarraDeBotones)
          : base.areas.copyWith(bottom: altoBarraDeBotones),
    );
  }

  /// Si en esa postura el lado corto llega a [desde], lo que pide la app para
  /// dejarse girar. Null: gira siempre.
  bool gira(Postura postura, double? desde) =>
      desde == null ||
      pantalla(postura, Giro.vertical).tamano.shortestSide >= desde;

  static const double altoBarraDeBotones = 48;
}

/// Teléfono de Android: cámara centrada arriba, 52 arriba y 24 abajo.
ParDePantallas _telefonoAndroid(
  double ancho,
  double alto, {
  bool flip = false,
}) => (
  vertical: Pantalla(
    ancho,
    alto,
    areas: const EdgeInsets.only(top: 52, bottom: 24),
    camara: Offset(ancho / 2, 26),
    pliegue: flip ? Axis.horizontal : null,
  ),
  horizontal: Pantalla(
    alto,
    ancho,
    areas: const EdgeInsets.only(left: 52, top: 24, bottom: 24),
    camara: Offset(26, ancho / 2),
    pliegue: flip ? Axis.vertical : null,
  ),
);

/// iPhone con Dynamic Island. [borde] es el área segura del lado de la isla.
ParDePantallas _iphoneConIsla(double ancho, double alto, double borde) => (
  vertical: Pantalla(
    ancho,
    alto,
    areas: EdgeInsets.only(top: borde, bottom: 34),
    isla: true,
  ),
  horizontal: Pantalla(
    alto,
    ancho,
    areas: EdgeInsets.only(left: borde, right: borde, bottom: 21),
    isla: true,
  ),
);

ParDePantallas _tablet(double ancho, double alto, double abajo) => (
  vertical: Pantalla(
    ancho,
    alto,
    areas: EdgeInsets.only(top: 24, bottom: abajo),
  ),
  horizontal: Pantalla(
    alto,
    ancho,
    areas: EdgeInsets.only(top: 24, bottom: abajo),
  ),
);

/// El equipo con el que abre la mesa si la URL no dice otro.
Dispositivo get dispositivoInicial => dispositivos.first;

/// Todos los equipos. Para sumar uno, se agrega aquí y aparece solo en el
/// panel y en el catálogo.
final List<Dispositivo> dispositivos = List.unmodifiable([
  Dispositivo(
    id: 'iphone-17',
    nombre: 'iPhone 17',
    grupo: GrupoDeDispositivos.base,
    plataforma: Plataforma.ios,
    radio: 55,
    pantallas: {Postura.fija: _iphoneConIsla(402, 874, 62)},
  ),
  Dispositivo(
    id: 'android',
    nombre: 'Android medio',
    grupo: GrupoDeDispositivos.base,
    plataforma: Plataforma.android,
    radio: 48,
    pantallas: {Postura.fija: _telefonoAndroid(412, 917)},
  ),
  const Dispositivo(
    id: 'iphone-se-3',
    nombre: 'iPhone SE 3',
    grupo: GrupoDeDispositivos.telefono,
    plataforma: Plataforma.ios,
    botonInicio: true,
    pantallas: {
      Postura.fija: (
        vertical: Pantalla(375, 667, areas: EdgeInsets.only(top: 20)),
        horizontal: Pantalla(667, 375),
      ),
    },
  ),
  Dispositivo(
    id: 'galaxy-s26',
    nombre: 'Galaxy S26',
    grupo: GrupoDeDispositivos.telefono,
    plataforma: Plataforma.android,
    radio: 40,
    estimado: true,
    pantallas: {Postura.fija: _telefonoAndroid(360, 780)},
  ),
  Dispositivo(
    id: 'iphone-18-pro-max',
    nombre: 'iPhone 18 Pro Max',
    grupo: GrupoDeDispositivos.telefono,
    plataforma: Plataforma.ios,
    radio: 62,
    pantallas: {Postura.fija: _iphoneConIsla(440, 956, 62)},
  ),
  Dispositivo(
    id: 'pixel-11-pro-xl',
    nombre: 'Pixel 11 Pro XL',
    grupo: GrupoDeDispositivos.telefono,
    plataforma: Plataforma.android,
    radio: 48,
    pantallas: {Postura.fija: _telefonoAndroid(448, 997)},
  ),
  // Abierto es más ancho que alto: «vertical» es como queda al abrirlo sin
  // girar el equipo.
  const Dispositivo(
    id: 'iphone-duo',
    nombre: 'iPhone Duo',
    grupo: GrupoDeDispositivos.plegable,
    plataforma: Plataforma.ios,
    radio: 44,
    pantallas: {
      Postura.cerrado: (
        vertical: Pantalla(
          466,
          678,
          areas: EdgeInsets.only(top: 48, bottom: 34),
          camara: Offset(440, 26),
        ),
        horizontal: Pantalla(
          678,
          466,
          areas: EdgeInsets.only(left: 48, bottom: 21),
          camara: Offset(26, 26),
        ),
      ),
      Postura.abierto: (
        vertical: Pantalla(
          951,
          669,
          areas: EdgeInsets.only(top: 24, bottom: 21),
          pliegue: Axis.vertical,
        ),
        horizontal: Pantalla(
          669,
          951,
          areas: EdgeInsets.only(top: 24, bottom: 21),
          pliegue: Axis.horizontal,
        ),
      ),
    },
  ),
  Dispositivo(
    id: 'galaxy-z-fold-8-ultra',
    nombre: 'Galaxy Z Fold 8 Ultra',
    grupo: GrupoDeDispositivos.plegable,
    plataforma: Plataforma.android,
    radio: 32,
    estimado: true,
    pantallas: {
      Postura.cerrado: _telefonoAndroid(360, 840),
      Postura.abierto: const (
        vertical: Pantalla(
          752,
          835,
          areas: EdgeInsets.only(top: 36, bottom: 24),
          camara: Offset(564, 18),
          pliegue: Axis.vertical,
        ),
        horizontal: Pantalla(
          835,
          752,
          areas: EdgeInsets.only(left: 36, top: 36, bottom: 24),
          camara: Offset(18, 188),
          pliegue: Axis.horizontal,
        ),
      ),
    },
  ),
  Dispositivo(
    id: 'galaxy-z-flip-8',
    nombre: 'Galaxy Z Flip 8',
    grupo: GrupoDeDispositivos.plegable,
    plataforma: Plataforma.android,
    radio: 40,
    estimado: true,
    pantallas: {Postura.abierto: _telefonoAndroid(412, 960, flip: true)},
  ),
  Dispositivo(
    id: 'ipad-mini',
    nombre: 'iPad mini',
    grupo: GrupoDeDispositivos.tablet,
    plataforma: Plataforma.ios,
    radio: 22,
    pantallas: {Postura.fija: _tablet(744, 1133, 21)},
  ),
  Dispositivo(
    id: 'galaxy-tab-a11',
    nombre: 'Galaxy Tab A11',
    grupo: GrupoDeDispositivos.tablet,
    plataforma: Plataforma.android,
    radio: 16,
    estimado: true,
    pantallas: {Postura.fija: _tablet(600, 1005, 24)},
  ),
  Dispositivo(
    id: 'ipad-pro-13',
    nombre: 'iPad Pro 13"',
    grupo: GrupoDeDispositivos.tablet,
    plataforma: Plataforma.ios,
    radio: 20,
    pantallas: {Postura.fija: _tablet(1032, 1376, 21)},
  ),
  Dispositivo(
    id: 'galaxy-tab-s12-ultra',
    nombre: 'Galaxy Tab S12 Ultra',
    grupo: GrupoDeDispositivos.tablet,
    plataforma: Plataforma.android,
    radio: 20,
    estimado: true,
    pantallas: {Postura.fija: _tablet(924, 1480, 24)},
  ),
]);
