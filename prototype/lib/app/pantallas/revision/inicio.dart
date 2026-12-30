import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';
import '../perfil/fotos.dart';

/// Ofrecer que la IA revise el perfil antes de publicarlo.
class PantallaDeInicioDeRevision extends StatelessWidget {
  const PantallaDeInicioDeRevision({super.key});

  static const double _altoDeLaFoto = 260;

  Future<void> _sinRevisar(BuildContext context) async {
    final volver = await mostrarModal(
      context,
      const Modal(
        icono: Iconos.alerta,
        titulo: '¿Estás seguro?',
        texto:
            'Sin revisión podrías mostrar datos que te expongan a extorsión o '
            'al robo de tu cuenta.',
        aceptar: 'Volver',
        cancelar: 'Sí, publicar sin revisar',
      ),
    );
    // Cerrarlo sin elegir no publica nada.
    if (volver != false || !context.mounted) return;
    Navigator.pushNamed(context, Rutas.revisionPublicado);
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    cabecera: const CabeceraDeFoto(Foto.cabeceraRevision, alto: _altoDeLaFoto),
    contenido: const [
      Encabezado(
        'Protege tu información antes de publicar',
        texto:
            'La IA puede revisar tus cambios para identificar datos personales '
            'que podrían poner en riesgo tu privacidad antes de mostrarlos en '
            'tu perfil.',
      ),
    ],
    acciones: [
      Boton(
        texto: 'Revisar y publicar · 1 crédito',
        alTocar: () {
          Estados.revision = RevisionEnCurso()..creditos -= 1;
          Navigator.pushNamed(context, Rutas.revisionAnalizando);
        },
      ),
      NotaAlPie(NotaAlPie.creditos(RevisionEnCurso().creditos)),
      Boton(
        texto: 'Publicar sin revisar',
        tipo: TipoDeBoton.secundario,
        alTocar: () => _sinRevisar(context),
      ),
    ],
  );
}
