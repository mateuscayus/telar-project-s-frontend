import 'package:flutter/foundation.dart';

import 'dispositivos.dart';

/// Con qué se maneja la app. En [tactil] el mouse se comporta como un dedo.
enum Entrada { tactil, mouse }

enum Zoom { ajustar, real }

enum PestanaDelPanel {
  equipo('Equipo'),
  cuenta('Cuenta'),
  pantalla('Pantalla');

  const PestanaDelPanel(this.nombre);
  final String nombre;
}

/// Todo lo que la mesa decide sobre cómo se ve la app.
@immutable
class Ajustes {
  const Ajustes({
    required this.dispositivo,
    this.postura = Postura.fija,
    this.giro = Giro.vertical,
    this.barra = BarraAndroid.gestos,
    this.entrada = Entrada.tactil,
    this.oscuro = false,
    this.texto = 1,
    this.marco,
    this.zoom = Zoom.ajustar,
    this.areas = false,
  });

  /// Lee la vista desde la URL. Lo que falta o no se reconoce queda en su
  /// valor inicial.
  factory Ajustes.desdeUrl(Map<String, String> url) {
    final dispositivo = dispositivos.firstWhere(
      (d) => d.id == url['d'],
      orElse: () => dispositivoInicial,
    );
    return Ajustes(
      dispositivo: dispositivo,
      postura: dispositivo.posturas.firstWhere(
        (p) => p.name == url['postura'],
        orElse: () => dispositivo.posturas.first,
      ),
      giro: url['giro'] == 'horizontal' ? Giro.horizontal : Giro.vertical,
      barra: url['barra'] == 'botones'
          ? BarraAndroid.botones
          : BarraAndroid.gestos,
      entrada: url['entrada'] == 'mouse' ? Entrada.mouse : Entrada.tactil,
      oscuro: url['modo'] == 'oscuro',
      texto: switch (url['texto']) {
        '130' => 1.3,
        '200' => 2,
        _ => 1,
      },
      marco: switch (url['marco']) {
        'si' => true,
        'no' => false,
        _ => null,
      },
      zoom: url['zoom'] == '100' ? Zoom.real : Zoom.ajustar,
      areas: url['areas'] == 'si',
    );
  }

  final Dispositivo dispositivo;
  final Postura postura;
  final Giro giro;
  final BarraAndroid barra;
  final Entrada entrada;
  final bool oscuro;

  /// Escala del texto del sistema: 1, 1.3 o 2.
  final double texto;

  /// Null: nadie eligió. Un teléfono abre sin marco y una computadora, con él.
  final bool? marco;
  final Zoom zoom;
  final bool areas;

  Pantalla get pantalla => dispositivo.pantalla(postura, giro, barra: barra);

  Ajustes copyWith({
    Dispositivo? dispositivo,
    Postura? postura,
    Giro? giro,
    BarraAndroid? barra,
    Entrada? entrada,
    bool? oscuro,
    double? texto,
    bool? marco,
    Zoom? zoom,
    bool? areas,
  }) {
    final equipo = dispositivo ?? this.dispositivo;
    final pedida = postura ?? this.postura;
    return Ajustes(
      dispositivo: equipo,
      postura: equipo.posturas.contains(pedida)
          ? pedida
          : equipo.posturas.first,
      giro: giro ?? this.giro,
      barra: barra ?? this.barra,
      entrada: entrada ?? this.entrada,
      oscuro: oscuro ?? this.oscuro,
      texto: texto ?? this.texto,
      marco: marco ?? this.marco,
      zoom: zoom ?? this.zoom,
      areas: areas ?? this.areas,
    );
  }
}
