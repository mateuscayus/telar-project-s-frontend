import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../hoja.dart';

const _registro =
    'Registro de quién hizo la pieza, dónde y con qué materiales.';

const _descartar = Modal(
  icono: Iconos.advertencia,
  titulo: '¿Descartar los cambios?',
  texto:
      'Perderás lo que escribiste de esta pieza desde la última vez que '
      'guardaste.',
  aceptar: 'Descartar',
  cancelar: 'Seguir editando',
  peligro: true,
);

const _microfono = Modal(
  icono: Iconos.microfono,
  titulo: 'Necesitamos tu micrófono',
  texto:
      'Así puedes contarle a la IA sobre tu oficio con tu voz. Solo se usa '
      'mientras grabas.',
  aceptar: 'Permitir',
  cancelar: 'Ahora no',
);

BottomSheetTelar _agregarFotos(BuildContext context) => BottomSheetTelar(
  titulo: 'Agregar fotos',
  descripcion: 'Elige de dónde quieres subirlas.',
  contenido: Column(
    children: [
      FilaDeLista.conChevron(
        titulo: 'Tomar foto',
        descripcion: 'Usa la cámara ahora',
        icono: Iconos.camara,
        alTocar: () => Navigator.maybePop(context),
      ),
      FilaDeLista.conChevron(
        titulo: 'Elegir de la galería',
        descripcion: 'Fotos que ya tienes',
        icono: Iconos.imagen,
        alTocar: () => Navigator.maybePop(context),
      ),
    ],
  ),
);

final mensajes = [
  WidgetbookComponent(
    name: 'Aviso',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => const Hoja([
          Panel(
            children: [
              Aviso(
                titulo: 'Tu foto original se guarda',
                descripcion: 'Las mejoras se hacen sobre una copia.',
              ),
              Aviso(
                tipo: TipoDeAviso.exito,
                titulo: 'Tu perfil está listo',
                descripcion: 'Ya puedes subir tu primera pieza.',
              ),
              Aviso(
                tipo: TipoDeAviso.advertencia,
                titulo: 'Falta el precio',
                descripcion: 'Agrégalo para poder publicar la pieza.',
              ),
              Aviso(
                tipo: TipoDeAviso.error,
                titulo: 'No se pudo guardar',
                descripcion: 'Revisa tu conexión e inténtalo de nuevo.',
              ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'Sin descripción',
        builder: (_) => const Hoja([
          Panel(
            children: [
              Aviso(titulo: 'Tu foto original se guarda'),
              Aviso(tipo: TipoDeAviso.exito, titulo: 'Tu perfil está listo'),
              Aviso(tipo: TipoDeAviso.advertencia, titulo: 'Falta el precio'),
              Aviso(tipo: TipoDeAviso.error, titulo: 'No se pudo guardar'),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'Con acción',
        builder: (_) => const Hoja([
          Panel(
            children: [
              Aviso(
                titulo: 'Tu foto original se guarda',
                descripcion: 'Las mejoras se hacen sobre una copia.',
                accion: 'Ver original',
                alTocarAccion: nada,
              ),
              Aviso(
                tipo: TipoDeAviso.exito,
                titulo: 'Tu perfil está listo',
                descripcion: 'Ya puedes subir tu primera pieza.',
                accion: 'Subir pieza',
                alTocarAccion: nada,
              ),
              Aviso(
                tipo: TipoDeAviso.advertencia,
                titulo: 'Falta el precio',
                descripcion: 'Agrégalo para poder publicar la pieza.',
                accion: 'Agregar precio',
                alTocarAccion: nada,
              ),
              Aviso(
                tipo: TipoDeAviso.error,
                titulo: 'No se pudo guardar',
                descripcion: 'Revisa tu conexión e inténtalo de nuevo.',
                accion: 'Reintentar',
                alTocarAccion: nada,
              ),
            ],
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Toast',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => const Hoja([Panel(children: _toasts)]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espacios.e4,
              children: [
                for (final toast in _toasts)
                  Boton(
                    texto: toast.mensaje,
                    tipo: TipoDeBoton.secundario,
                    alTocar: () => mostrarToast(context, toast),
                  ),
              ],
            ),
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Tooltip',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          Panel(
            ancho: 940,
            children: [
              for (final abajo in [true, false])
                Wrap(
                  spacing: Espacios.e8,
                  runSpacing: Espacios.e6,
                  children: [
                    for (final flecha in [24.0, 130.0, 236.0])
                      SizedBox(
                        width: GloboDeTooltip.ancho,
                        child: GloboDeTooltip(
                          texto: _registro,
                          flechaAbajo: abajo,
                          flecha: flecha,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => const Hoja([
          SizedBox(height: 120),
          TooltipTelar(termino: 'Pasaporte cultural', texto: _registro),
          Align(
            alignment: Alignment.centerRight,
            child: TooltipTelar(
              termino: 'Pasaporte cultural',
              texto: _registro,
              conTermino: false,
            ),
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Modal',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          for (final modal in [_microfono, _descartar])
            Container(
              padding: const EdgeInsets.only(bottom: Espacios.e8),
              constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
              child: modal,
            ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          for (final (texto, modal) in [
            ('Salir sin guardar', _descartar),
            ('Contar con mi voz', _microfono),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: Espacios.e4),
              child: Builder(
                builder: (context) => Boton(
                  texto: texto,
                  tipo: TipoDeBoton.secundario,
                  alTocar: () => mostrarModal(context, modal),
                ),
              ),
            ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Bottom sheet',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          for (final hoja in <WidgetBuilder>[
            _agregarFotos,
            (_) => const BottomSheetTelar(
              titulo: '¿Qué técnicas usas?',
              contenido: CampoDeTexto(etiqueta: 'Otra técnica'),
              principal: Boton(texto: 'Agregar', alTocar: nada),
              secundario: Boton(
                texto: 'Ahora no',
                tipo: TipoDeBoton.secundario,
                alTocar: nada,
              ),
            ),
            (_) => const BottomSheetTelar(
              titulo: '¿Cómo quieres agregar fotos?',
              descripcion: 'Toma una foto ahora o elige varias de tu galería.',
              conCerrar: false,
              principal: Boton(texto: 'Elegir de la galería', alTocar: nada),
              secundario: Boton(
                texto: 'Tomar foto',
                tipo: TipoDeBoton.secundario,
                alTocar: nada,
              ),
            ),
          ])
            Container(
              padding: const EdgeInsets.only(bottom: Espacios.e8),
              constraints: const BoxConstraints(maxWidth: 402),
              child: Builder(builder: hoja),
            ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          Builder(
            builder: (context) => Boton(
              texto: 'Agregar fotos',
              alTocar: () => mostrarBottomSheet<void>(context, _agregarFotos),
            ),
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Estado vacío',
    useCases: [
      WidgetbookUseCase(
        name: 'Sin contenido',
        builder: (_) => const Hoja([
          EstadoVacio(
            icono: Iconos.pieza,
            titulo: 'Aún no tienes piezas',
            texto: 'Sube la primera y la IA te ayudará a describirla.',
            boton: Boton(texto: 'Subir mi primera pieza', alTocar: nada),
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'Sin resultados',
        builder: (_) => const Hoja([
          EstadoVacio(
            icono: Iconos.buscar,
            titulo: 'No encontramos piezas',
            texto: 'Prueba con otro nombre o revisa cómo está escrito.',
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'Sin conexión',
        builder: (_) => const Hoja([
          EstadoVacio(
            icono: Iconos.sinConexion,
            titulo: 'Sin conexión',
            texto: 'Tu avance está guardado. Cuando vuelva la señal, seguimos.',
            boton: Boton(texto: 'Reintentar', alTocar: nada),
          ),
        ]),
      ),
    ],
  ),
];

const _toasts = [
  Toast(mensaje: 'Borrador guardado', accion: 'Deshacer', alTocarAccion: nada),
  Toast(mensaje: 'Pieza publicada', tipo: TipoDeToast.exito),
  Toast(
    mensaje: 'No se pudo subir la foto',
    tipo: TipoDeToast.error,
    accion: 'Reintentar',
    alTocarAccion: nada,
  ),
];
