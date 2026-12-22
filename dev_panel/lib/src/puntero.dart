import 'dart:ui';

/// Hace que el mouse llegue a la app como un dedo: arrastra listas y no deja
/// hover. La rueda sigue siendo del mouse.
class PunteroComoDedo {
  PunteroComoDedo(this._despachador);

  final PlatformDispatcher _despachador;
  PointerDataPacketCallback? _original;
  bool _instalado = false;
  bool activo = true;

  /// Mouse que la app vio como mouse y todavía cree presente.
  PointerData? _mouseVisible;

  void instalar() {
    _original = _despachador.onPointerDataPacket;
    _despachador.onPointerDataPacket = _recibir;
    _instalado = true;
  }

  void quitar() {
    if (_instalado) _despachador.onPointerDataPacket = _original;
    _instalado = false;
  }

  /// Al pasar a táctil, retira el mouse para que nada quede con hover.
  void usarDedo(bool dedo) {
    activo = dedo;
    final mouse = _mouseVisible;
    if (dedo && mouse != null) {
      _mouseVisible = null;
      _original?.call(
        PointerDataPacket(
          data: [_copiar(mouse, PointerDeviceKind.mouse, PointerChange.remove)],
        ),
      );
    }
  }

  void _recibir(PointerDataPacket paquete) {
    final salida = <PointerData>[];
    for (final d in paquete.data) {
      final esRueda =
          (d.signalKind ?? PointerSignalKind.none) != PointerSignalKind.none;
      if (d.kind != PointerDeviceKind.mouse || esRueda) {
        salida.add(d);
      } else if (!activo) {
        _mouseVisible = d.change == PointerChange.remove ? null : d;
        salida.add(d);
      } else if (d.change != PointerChange.hover) {
        salida.add(_copiar(d, PointerDeviceKind.touch, d.change));
      }
    }
    if (salida.isNotEmpty) _original?.call(PointerDataPacket(data: salida));
  }

  static PointerData _copiar(
    PointerData d,
    PointerDeviceKind tipo,
    PointerChange cambio,
  ) => PointerData(
    viewId: d.viewId,
    embedderId: d.embedderId,
    timeStamp: d.timeStamp,
    change: cambio,
    kind: tipo,
    device: d.device,
    pointerIdentifier: d.pointerIdentifier,
    physicalX: d.physicalX,
    physicalY: d.physicalY,
    physicalDeltaX: d.physicalDeltaX,
    physicalDeltaY: d.physicalDeltaY,
    buttons: d.buttons,
    synthesized: d.synthesized,
    pressure: d.pressure,
    pressureMin: d.pressureMin,
    pressureMax: d.pressureMax,
  );
}
