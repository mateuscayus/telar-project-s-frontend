import 'dart:ui';

/// El dibujo de un ícono: líneas dentro de una caja de 24 × 24.
class TrazoDeIcono {
  const TrazoDeIcono(this.nombre, this.trazos);

  /// Cómo se llama en Figma.
  final String nombre;

  /// Las líneas en formato SVG, solo con los comandos M, L, H, V, C y Z.
  final String trazos;

  static const double caja = 24;

  static final _listos = <String, Path>{};
  static final _partes = RegExp(r'[A-Z]|-?\d*\.?\d+');

  /// El dibujo listo para pintar. Se arma una sola vez por ícono.
  Path get path => _listos[trazos] ??= _armar();

  Path _armar() {
    final path = Path();
    final partes = [for (final p in _partes.allMatches(trazos)) p[0]!];
    var i = 0;
    var comando = '';
    var x = 0.0;
    var y = 0.0;
    double numero() => double.parse(partes[i++]);
    while (i < partes.length) {
      if (double.tryParse(partes[i]) == null) comando = partes[i++];
      switch (comando) {
        case 'M':
          path.moveTo(x = numero(), y = numero());
          // Lo que sigue a un M sin otra letra son líneas.
          comando = 'L';
        case 'L':
          path.lineTo(x = numero(), y = numero());
        case 'H':
          path.lineTo(x = numero(), y);
        case 'V':
          path.lineTo(x, y = numero());
        case 'C':
          path.cubicTo(
            numero(),
            numero(),
            numero(),
            numero(),
            x = numero(),
            y = numero(),
          );
        case 'Z':
          path.close();
          comando = '';
        default:
          throw FormatException('Comando desconocido en $nombre', trazos);
      }
    }
    return path;
  }
}
