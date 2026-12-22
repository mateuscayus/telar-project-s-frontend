import 'package:flutter/material.dart';

/// Segunda pantalla provisional, para comprobar la navegación.
class PantallaDeDetalle extends StatelessWidget {
  const PantallaDeDetalle({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Otra pantalla')),
    body: const SafeArea(child: Center(child: Text('La navegación funciona.'))),
  );
}
