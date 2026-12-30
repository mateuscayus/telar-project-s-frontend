import 'dart:math' as math;

/// El ritmo con que se dice un texto: cuándo entra cada palabra y con cuánta
/// voz. Lo siguen el texto que se transcribe y la onda, para ir a la par.
class Cadencia {
  Cadencia(this.texto, {double ritmo = 1}) : palabras = texto.split(' ') {
    var ahora = _antes * ritmo;
    for (final palabra in palabras) {
      final dura = (_porPalabra + _porLetra * palabra.length) * ritmo;
      _tramos.add((entra: ahora, dura: dura));
      ahora += dura + _pausa(palabra) * ritmo;
    }
    milisegundos = (ahora + aclarar).ceil();
  }

  final String texto;
  final List<String> palabras;
  final _tramos = <({double entra, double dura})>[];

  /// Lo que tarda en decirse entero, hasta que la última palabra se ve bien.
  late final int milisegundos;

  static const _antes = 300;
  static const _porPalabra = 110;
  static const _porLetra = 20;

  /// Lo que tarda una palabra en verse del todo.
  static const aclarar = 280;

  static int _pausa(String palabra) => switch (palabra[palabra.length - 1]) {
    '.' || '?' || '!' || '…' => 260,
    ',' => 140,
    _ => 0,
  };

  /// Cuándo entra esa palabra, en milisegundos.
  double entra(int palabra) => _tramos[palabra].entra;

  bool yaEntro(int palabra, double ms) => ms >= _tramos[palabra].entra;

  /// De 0 a 1, cuánto se ve esa palabra.
  double seVe(int palabra, double ms) =>
      ((ms - _tramos[palabra].entra) / aclarar).clamp(0, 1);

  /// De 0 a 1, cuánta voz hay: sube en cada sílaba y cae en las pausas.
  double voz(double ms) {
    for (final (i, tramo) in _tramos.indexed) {
      final x = (ms - tramo.entra) / tramo.dura;
      if (x < 0 || x >= 1) continue;
      final silabas = (palabras[i].length / 2.5).ceil();
      final silaba = math.sin(x * silabas * math.pi).abs();
      return (0.4 + 0.6 * silaba) * (0.7 + 0.3 * math.sin(i * 2.4).abs());
    }
    return 0;
  }
}
