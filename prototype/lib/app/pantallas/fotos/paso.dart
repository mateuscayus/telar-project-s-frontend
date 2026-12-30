import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../estados.dart';
import '../../piezas/avance.dart';
import '../../piezas/cargando.dart';
import '../../piezas/comparador.dart';
import '../../piezas/imagen.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';
import 'pasos.dart';

/// Proponer un cambio: hacerlo o saltarlo.
class PantallaDePaso extends StatelessWidget {
  const PantallaDePaso({super.key});

  static const double _lado = 300;

  void _saltar(BuildContext context, bool ultimo) {
    final fotos = Estados.fotos;
    if (!ultimo) {
      fotos.paso++;
      Navigator.pushReplacementNamed(context, Rutas.fotosPaso);
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      fotos.hechos.isEmpty ? Rutas.fotosSinCambios : Rutas.fotosGuardada,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fotos = Estados.fotos;
    final pasos = Paso.de(fotos);
    final paso = pasos[fotos.paso];
    final ultimo = paso.seguir == null;
    // Con descripción, terminar sin haber hecho nada no es «terminar».
    final omitir =
        ultimo && (fotos.guia != Guia.descripcion || fotos.hechos.isNotEmpty);
    return Pantalla(
      navegacion: fotos.paso == 0 ? const BarraDeNavegacion() : null,
      centrada: Columna.esAncha(context),
      avance: Avance(
        paso: fotos.paso + 1,
        total: pasos.length,
        soloHechos: true,
      ),
      contenido: [
        Encabezado(paso.titulo, texto: paso.texto),
        if (fotos.guia == Guia.descripcion)
          FotoEntera(
            child: ImagenConNombre(
              fotos.ahora.foto,
              'Original',
              recorte: fotos.ahora.recorte,
            ),
          )
        else
          // Se desliza hasta el borde de la pantalla, no del texto.
          LayoutBuilder(
            builder: (context, caja) {
              // En una pantalla ancha entran las dos, repartidas.
              final lado = Columna.esAncha(context)
                  ? math.min(
                      (caja.maxWidth - Espacios.e3) / 2,
                      FotoEntera.altoMaximo(context),
                    )
                  : _lado;
              return Center(
                heightFactor: 1,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    spacing: Espacios.e3,
                    children: [
                      SizedBox.square(
                        dimension: lado,
                        child: ImagenConNombre(
                          fotos.ahora.foto,
                          'Original',
                          recorte: fotos.ahora.recorte,
                        ),
                      ),
                      SizedBox.square(
                        dimension: lado,
                        child: fotos.guia == Guia.estilo
                            ? ImagenConNombre(
                                fotos.estilo.muestra,
                                'Referencia',
                                recorte: fotos.estilo.cuadro,
                              )
                            : ImagenConNombre(fotos.referencia, 'Referencia'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
      acciones: [
        Boton(
          texto: '${paso.boton} · 1 crédito',
          alTocar: () =>
              Navigator.pushReplacementNamed(context, Rutas.fotosAplicando),
        ),
        NotaAlPie(NotaAlPie.creditos(fotos.creditos)),
        Boton(
          texto: omitir ? 'Omitir y terminar' : 'Saltar este paso',
          tipo: TipoDeBoton.secundario,
          alTocar: () => _saltar(context, ultimo),
        ),
      ],
    );
  }
}

/// La espera mientras se hace el cambio.
class PantallaAplicando extends StatelessWidget {
  const PantallaAplicando({super.key});

  @override
  Widget build(BuildContext context) {
    final fotos = Estados.fotos;
    final pasos = Paso.de(fotos);
    final paso = pasos[fotos.paso];
    return PantallaDeCarga(
      titulo: paso.cargando,
      etiqueta: 'Paso ${fotos.paso + 1} de ${pasos.length}',
      alTerminar: (context) {
        fotos.aplicar(paso.resultado(fotos));
        Navigator.pushReplacementNamed(context, Rutas.fotosResultado);
      },
    );
  }
}

/// Cómo quedó, para compararlo con lo de antes.
class PantallaDeResultado extends StatelessWidget {
  const PantallaDeResultado({super.key});

  @override
  Widget build(BuildContext context) {
    final fotos = Estados.fotos;
    final paso = Paso.de(fotos)[fotos.paso];
    void terminar() =>
        Navigator.pushReplacementNamed(context, Rutas.fotosGuardada);
    return Pantalla(
      contenido: [
        _Resumen(fotos: fotos, paso: paso),
        Protagonista(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacios.e3),
            child: Comparador(antes: fotos.antes, despues: fotos.ahora),
          ),
        ),
      ],
      acciones: [
        if (paso.seguir case final seguir?) ...[
          Boton(
            texto: seguir,
            alTocar: () {
              fotos.paso++;
              Navigator.pushReplacementNamed(context, Rutas.fotosPaso);
            },
          ),
          Boton(
            texto: 'Guardar así y terminar',
            tipo: TipoDeBoton.secundario,
            alTocar: terminar,
          ),
        ] else
          Boton(texto: 'Guardar y terminar', alTocar: terminar),
      ],
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.fotos, required this.paso});

  final FotosEnCurso fotos;
  final Paso paso;

  static const double _miniatura = 56;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Espacios.e3,
    children: [
      if (fotos.guia != Guia.descripcion)
        SizedBox.square(
          dimension: _miniatura,
          child: Imagen(
            fotos.guia == Guia.estilo ? fotos.estilo.muestra : fotos.referencia,
            recorte: fotos.guia == Guia.estilo ? fotos.estilo.cuadro : null,
            radio: Radios.md,
            decorativa: true,
          ),
        ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Espacios.e1,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Paso ${fotos.paso + 1} · ${paso.nombre}',
                style: Tipografia.cuerpo16Fuerte.copyWith(
                  color: Colores.textoPrincipal,
                ),
              ),
            ),
            Text(
              switch (fotos.guia) {
                Guia.estilo => 'Referencia: ${fotos.estilo.nombre}',
                Guia.referencia => 'Referencia: Tu referencia',
                Guia.descripcion => 'Tu pedido: ${paso.pedido}',
              },
              style: Tipografia.cuerpo14.copyWith(
                color: Colores.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Cuando se saltaron todos los pasos: la foto quedó igual.
class PantallaSinCambios extends StatelessWidget {
  const PantallaSinCambios({super.key});

  @override
  Widget build(BuildContext context) {
    final conDescripcion = Estados.fotos.guia == Guia.descripcion;
    return Pantalla(
      contenido: [
        Encabezado(
          'No se aplicó ningún cambio',
          texto:
              'Saltaste los ${conDescripcion ? 'tres' : 'dos'} pasos, así que '
              'tu foto quedó igual que la original.',
        ),
        Protagonista(
          child: FotoEntera(
            child: ImagenConNombre(FotosEnCurso.original.foto, 'Original'),
          ),
        ),
        Text(
          conDescripcion
              ? '¿Quieres describirla de otra forma? Lo intentamos de nuevo '
                    'con tu nueva descripción.'
              : '¿Hay algo de la referencia que no te convence? Cuéntanos cómo '
                    'quieres tu foto y lo intentamos de otra forma.',
          style: Tipografia.cuerpo16.copyWith(color: Colores.textoSecundario),
        ),
      ],
      acciones: [
        Boton(
          texto: conDescripcion
              ? 'Escribir otra descripción'
              : 'Describir cómo la quiero',
          alTocar: () {
            Estados.fotos.descripcion = '';
            Navigator.pushReplacementNamed(context, Rutas.fotosDescribir);
          },
        ),
        Boton(
          texto: 'Terminar sin cambios',
          tipo: TipoDeBoton.secundario,
          alTocar: () => Navigator.pushNamedAndRemoveUntil(
            context,
            Rutas.fotos,
            (_) => false,
          ),
        ),
      ],
    );
  }
}
