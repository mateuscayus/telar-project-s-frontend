import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/imagen.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';

/// Elegir una foto que muestre cómo se quiere la propia.
class PantallaDeReferencias extends StatelessWidget {
  const PantallaDeReferencias({super.key});

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    centrada: Columna.esAncha(context),
    contenido: [
      const Encabezado(
        'Elige tu referencia',
        texto: 'Elige una foto que se vea como quieres que quede tu pieza.',
        enLetraChica: true,
      ),
      CuadriculaDeFotos(
        columnas: 2,
        separacion: Espacios.e2,
        children: [
          for (final foto in Pedido.referencias)
            Miniatura(
              foto: foto,
              elegida: false,
              alTocar: () {
                Estados.fotos.referencia = foto;
                Navigator.pushNamed(context, Rutas.fotosTuReferencia);
              },
            ),
        ],
      ),
    ],
    acciones: [
      Boton(
        texto: 'Cancelar',
        tipo: TipoDeBoton.secundario,
        alTocar: () => Navigator.maybePop(context),
      ),
    ],
  );
}

/// La referencia elegida, en grande, para confirmarla.
class PantallaDeTuReferencia extends StatelessWidget {
  const PantallaDeTuReferencia({super.key});

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    contenido: [
      const Encabezado(
        'Tu referencia',
        texto: 'La IA usará esta foto como guía para mejorar la tuya.',
        enLetraChica: true,
      ),
      Protagonista(
        child: FotoEntera(
          child: Imagen(Estados.fotos.referencia, radio: Radios.md),
        ),
      ),
    ],
    acciones: [
      Boton(
        texto: 'Usar esta referencia',
        alTocar: () {
          Estados.fotos.empezarPasos(Guia.referencia);
          Navigator.pushNamed(context, Rutas.fotosPaso);
        },
      ),
      Boton(
        texto: 'Elegir otra',
        tipo: TipoDeBoton.secundario,
        alTocar: () => Navigator.maybePop(context),
      ),
    ],
  );
}
