import 'package:flutter/widgets.dart';

/// Un texto que se corta con «…» al pasar de sus líneas. Con la letra
/// agrandada no se corta: quien la necesita grande tiene que poder leerlo todo.
class TextoCorto extends StatelessWidget {
  const TextoCorto(
    this.texto, {
    super.key,
    required this.lineas,
    required this.estilo,
  });

  final String texto;
  final int lineas;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    final tamano = estilo.fontSize!;
    final agrandado = MediaQuery.textScalerOf(context).scale(tamano) > tamano;
    return Text(
      texto,
      maxLines: agrandado ? null : lineas,
      overflow: agrandado ? null : TextOverflow.ellipsis,
      style: estilo,
    );
  }
}
