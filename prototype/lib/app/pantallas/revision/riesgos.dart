import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../estados.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';

/// Lo que la revisión encontró, y cómo arreglarlo.
class PantallaDeRiesgos extends StatefulWidget {
  const PantallaDeRiesgos({super.key});

  @override
  State<PantallaDeRiesgos> createState() => _PantallaDeRiesgosState();
}

class _PantallaDeRiesgosState extends State<PantallaDeRiesgos> {
  Future<void> _abrir(String ruta) async {
    await Navigator.pushNamed(context, ruta);
    // Al volver, el saldo puede ser otro.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    contenido: const [
      CirculoDeEstado(Iconos.alerta),
      Encabezado(
        'Encontramos 3 riesgos',
        texto: 'Hay datos que alguien podría usar para encontrarte.',
      ),
      Aviso(
        titulo: 'Historia: dice tu dirección exacta.',
        tipo: TipoDeAviso.error,
      ),
      Aviso(
        titulo: 'Contacto: muestra tu número personal.',
        tipo: TipoDeAviso.advertencia,
      ),
      Aviso(
        titulo: 'Foto de la pieza: se ve el número de tu casa.',
        tipo: TipoDeAviso.advertencia,
      ),
    ],
    acciones: [
      Boton(
        texto: 'Corregir con la IA · 1 crédito',
        alTocar: () => _abrir(Rutas.revisionCorrigiendo),
      ),
      NotaAlPie(NotaAlPie.creditos(Estados.revision.creditos)),
      Boton(
        texto: 'Corregir a mano',
        tipo: TipoDeBoton.secundario,
        alTocar: () => _abrir(Rutas.revisionAMano),
      ),
    ],
  );
}

/// El círculo de arriba: una alerta, o un check cuando ya está resuelto.
class CirculoDeEstado extends StatelessWidget {
  const CirculoDeEstado(this.icono, {super.key, this.resuelto = false});

  final TrazoDeIcono icono;
  final bool resuelto;

  static const double _lado = 72;
  static const double _icono = 34;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: _lado,
      height: _lado,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: resuelto ? Colores.fondoInverso : Colores.fondoHundido,
        shape: BoxShape.circle,
      ),
      child: Icono(
        icono,
        tamano: _icono,
        aEscala: true,
        color: resuelto ? Colores.iconoInverso : Colores.iconoPrincipal,
      ),
    ),
  );
}
