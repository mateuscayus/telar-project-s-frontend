import 'package:flutter/widgets.dart';

/// Mide un texto con el tamaño que pide el teléfono, para decidir cómo se
/// acomoda antes de dibujarlo.
double medir(
  BuildContext context,
  String texto,
  TextStyle estilo,
  double Function(TextPainter medida) leer, {
  double ancho = double.infinity,
}) {
  final medida = TextPainter(
    text: TextSpan(text: texto, style: estilo),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: ancho);
  final valor = leer(medida);
  medida.dispose();
  return valor;
}
