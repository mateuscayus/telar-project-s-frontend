import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/adjuntar.dart';
import '../../piezas/aviso_breve.dart';
import '../../piezas/elegir_fotos.dart';
import '../../piezas/entra.dart';
import '../../piezas/imagen.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/velo.dart';
import '../../rutas.dart';

/// Preguntar si se quieren subir fotos del taller.
class PantallaDeSubirFotos extends StatelessWidget {
  const PantallaDeSubirFotos({super.key});

  static const double _altoDeLaFoto = 232;

  Future<void> _subir(BuildContext context) async {
    final fotos = await elegirFotos(
      context,
      varias: true,
      elegidas: Taller.fotos,
    );
    if (fotos.isEmpty || !context.mounted) return;
    Estados.perfil.fotos = fotos.take(PantallaDeTusFotos.maximo).toList();
    Navigator.pushNamed(context, Rutas.perfilTusFotos);
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    cabecera: const CabeceraDeFoto(Foto.cabeceraFotos, alto: _altoDeLaFoto),
    centrada: Columna.esAncha(context),
    contenido: [
      const Encabezado(
        '¿Quieres subir fotos de tu taller?',
        texto:
            'Las fotos ayudan a que los compradores conozcan tu trabajo y tu '
            'proceso.',
      ),
      ZonaParaAdjuntar(
        texto: 'Fotos de tu taller y tus piezas',
        alTocar: () => _subir(context),
      ),
    ],
    acciones: [
      Boton(texto: 'Sí, subir fotos', alTocar: () => _subir(context)),
      Boton(
        texto: 'Ahora no',
        tipo: TipoDeBoton.secundario,
        alTocar: () {
          Estados.perfil.fotos = [];
          Navigator.pushNamed(context, Rutas.perfilArmando);
        },
      ),
    ],
  );
}

/// Una foto a sangre arriba de la pantalla, oscura donde va la hora.
class CabeceraDeFoto extends StatelessWidget {
  const CabeceraDeFoto(this.foto, {super.key, required this.alto});

  final Foto foto;
  final double alto;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: alto,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Imagen(foto, decorativa: true),
        const Velo(haciaArriba: true, desde: 0.3),
      ],
    ),
  );
}

/// Las fotos que ya se subieron.
class PantallaDeTusFotos extends StatefulWidget {
  const PantallaDeTusFotos({super.key});

  static const maximo = 10;

  @override
  State<PantallaDeTusFotos> createState() => _PantallaDeTusFotosState();
}

class _PantallaDeTusFotosState extends State<PantallaDeTusFotos> {
  List<Foto> get _fotos => Estados.perfil.fotos;

  String get _subidas =>
      _fotos.length == 1 ? '1 foto subida' : '${_fotos.length} fotos subidas';

  Future<void> _agregar() async {
    final fotos = await elegirFotos(context, varias: true, elegidas: _fotos);
    if (fotos.isEmpty || !mounted) return;
    setState(
      () =>
          Estados.perfil.fotos = fotos.take(PantallaDeTusFotos.maximo).toList(),
    );
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    contenido: [
      Encabezado(
        'Tus fotos',
        texto: '$_subidas. Puedes agregar hasta ${PantallaDeTusFotos.maximo}.',
      ),
      CuadriculaDeFotos(
        children: [
          for (final foto in _fotos)
            Entra(
              key: ValueKey(foto),
              child: AspectRatio(
                aspectRatio: 1,
                child: Imagen(foto, radio: Radios.md),
              ),
            ),
          if (_fotos.length < PantallaDeTusFotos.maximo)
            CasillaParaAgregar(alTocar: _agregar),
        ],
      ),
    ],
    flotante: AvisoBreve(_subidas, key: ObjectKey(_fotos)),
    acciones: [
      Boton(
        texto: 'Continuar',
        alTocar: () => Navigator.pushNamed(context, Rutas.perfilArmando),
      ),
    ],
  );
}
