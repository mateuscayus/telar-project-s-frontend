import 'package:design_system/components/base/tocable.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../hoja.dart';

const _categorias = [
  OpcionDeMenu(valor: 'textiles', texto: 'Textiles'),
  OpcionDeMenu(valor: 'ceramica', texto: 'Cerámica'),
  OpcionDeMenu(valor: 'joyeria', texto: 'Joyería'),
  OpcionDeMenu(valor: 'madera', texto: 'Madera'),
  OpcionDeMenu(valor: 'cuero', texto: 'Cuero'),
  OpcionDeMenu(valor: 'otra', texto: 'Otra'),
];

final campos = [
  WidgetbookComponent(
    name: 'Campo de texto',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => const Hoja([
          Panel(
            children: [
              _Taller('Vacío'),
              _Taller('Hover', estados: {WidgetState.hovered}),
              _Taller(
                'Enfocado',
                valor: 'Taller Vargas',
                estados: {WidgetState.focused},
              ),
              _Taller('Con texto', valor: 'Taller Vargas'),
              _Taller(
                'Error',
                valor: 'Taller',
                error:
                    'Escribe el nombre completo, por ejemplo "Taller Vargas".',
              ),
              _Taller(
                'Deshabilitado',
                valor: 'Taller Vargas',
                habilitado: false,
              ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
            child: const Column(
              spacing: Espacios.e6,
              children: [
                CampoDeTexto(
                  etiqueta: 'Nombre de la pieza',
                  ejemplo: 'Ej. Manta Qocha',
                  ayuda: 'Un nombre corto que la describa.',
                  mayusculas: TextCapitalization.sentences,
                ),
                CampoDeTexto(
                  etiqueta: 'Precio (S/)',
                  ejemplo: 'Ej. 120',
                  ayuda: 'Escríbelo con números.',
                  teclado: TextInputType.numberWithOptions(decimal: true),
                ),
                CampoDeTexto(
                  etiqueta: 'Enlace de tu video',
                  opcional: true,
                  ejemplo: 'Ej. youtube.com/tu-taller',
                  ayuda: 'Puedes agregarlo después.',
                  teclado: TextInputType.url,
                ),
                CampoDeTexto(
                  etiqueta: 'Cuenta su historia',
                  opcional: true,
                  lineas: 4,
                  mayusculas: TextCapitalization.sentences,
                ),
              ],
            ),
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Menú y selector',
    useCases: [
      WidgetbookUseCase(
        name: 'Selector',
        builder: (_) => Hoja([
          Panel(
            children: [
              for (final (nombre, estados, elegida, error, habilitado) in [
                ('Vacío', <WidgetState>{}, null, null, true),
                ('Hover', {WidgetState.hovered}, null, null, true),
                ('Con valor', <WidgetState>{}, 'textiles', null, true),
                ('Focus', {WidgetState.focused}, 'textiles', null, true),
                (
                  'Error',
                  <WidgetState>{},
                  null,
                  'Elige una categoría para poder publicar.',
                  true,
                ),
                ('Deshabilitado', <WidgetState>{}, 'textiles', null, false),
              ])
                Rotulo(
                  nombre,
                  EstadosDeMuestra(
                    estados: estados,
                    child: Selector(
                      etiqueta: 'Categoría',
                      ejemplo: 'Elige una categoría',
                      opciones: _categorias,
                      elegida: elegida,
                      error: error,
                      alElegir: habilitado ? (_) {} : null,
                    ),
                  ),
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'Opciones',
        builder: (_) => Hoja([
          for (final e in Estado.values)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacios.e6),
              child: Rotulo(
                e.nombre,
                EstadosDeMuestra(
                  estados: e.estados,
                  child: SizedBox(
                    width: Tamanos.anchoMaximo,
                    child: Menu(
                      elegida: 'textiles',
                      alElegir: (_) {},
                      opciones: [
                        for (final o in _categorias.take(2))
                          OpcionDeMenu(
                            valor: o.valor,
                            texto: o.texto,
                            habilitada: e != Estado.deshabilitado,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          for (final (titulo, cuantas) in [
            ('Hasta 5 opciones, un menú', 5),
            ('Con 6 o más, una hoja', 6),
          ]) ...[
            Titulo(titulo),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
              child: ConValor<String?>(
                null,
                (elegida, elegir) => Selector(
                  etiqueta: 'Categoría',
                  ejemplo: 'Elige una categoría',
                  opciones: _categorias.take(cuantas).toList(),
                  elegida: elegida,
                  alElegir: elegir,
                ),
              ),
            ),
          ],
          const Titulo('Menú de acciones'),
          Builder(
            builder: (context) => Boton.soloIcono(
              icono: Iconos.masOpciones,
              etiqueta: 'Más opciones',
              tipo: TipoDeBoton.secundario,
              alTocar: () => mostrarMenu(
                context,
                opciones: const [
                  OpcionDeMenu(
                    valor: 'editar',
                    texto: 'Editar',
                    icono: Iconos.editar,
                  ),
                  OpcionDeMenu(
                    valor: 'compartir',
                    texto: 'Compartir',
                    icono: Iconos.compartir,
                  ),
                  OpcionDeMenu(
                    valor: 'archivar',
                    texto: 'Archivar',
                    icono: Iconos.archivar,
                  ),
                  OpcionDeMenu(
                    valor: 'eliminar',
                    texto: 'Eliminar',
                    icono: Iconos.eliminar,
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    ],
  ),
];

class _Taller extends StatefulWidget {
  const _Taller(
    this.nombre, {
    this.valor = '',
    this.estados = const {},
    this.error,
    this.habilitado = true,
  });

  final String nombre;
  final String valor;
  final Set<WidgetState> estados;
  final String? error;
  final bool habilitado;

  @override
  State<_Taller> createState() => _TallerState();
}

class _TallerState extends State<_Taller> {
  late final _controlador = TextEditingController(text: widget.valor);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Rotulo(
    widget.nombre,
    EstadosDeMuestra(
      estados: widget.estados,
      child: CampoDeTexto(
        etiqueta: 'Nombre del taller',
        ejemplo: 'Ej. Taller Vargas',
        ayuda: 'Así te verán los compradores.',
        controlador: _controlador,
        error: widget.error,
        habilitado: widget.habilitado,
      ),
    ),
  );
}
