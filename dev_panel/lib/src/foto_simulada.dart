import 'package:flutter/material.dart';

/// Una foto del proyecto, o un cuadro gris si no existe.
class FotoSimulada extends StatelessWidget {
  const FotoSimulada(this.ruta, {super.key});

  final String? ruta;

  static const _vacia = ColoredBox(
    color: Color(0xFFD5D7DC),
    child: Center(
      child: Icon(Icons.photo_camera_outlined, color: Colors.black54),
    ),
  );

  @override
  Widget build(BuildContext context) => switch (ruta) {
    final r? when r.contains('/') => Image.asset(
      r,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _vacia,
    ),
    _ => _vacia,
  };
}
