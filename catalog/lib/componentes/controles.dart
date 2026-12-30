import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../hoja.dart';

const _sinPresionado = [
  Estado.normal,
  Estado.hover,
  Estado.foco,
  Estado.deshabilitado,
];

final controles = [
  WidgetbookComponent(
    name: 'Botón',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            ancho: 760,
            construir: (habilitado) => [
              for (final tipo in TipoDeBoton.values)
                SizedBox(
                  width: 210,
                  child: Boton(
                    texto: 'Continuar',
                    tipo: tipo,
                    alTocar: habilitado ? nada : null,
                  ),
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => const Hoja([
          Titulo('Pie de pantalla'),
          _Pie(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Espacios.e3,
              children: [
                Boton(texto: 'Guardar y continuar', alTocar: nada),
                Boton(
                  texto: 'Corregir con la IA',
                  tipo: TipoDeBoton.secundario,
                  alTocar: nada,
                ),
              ],
            ),
          ),
          Titulo('Lado a lado'),
          _Pie(_LadoALado()),
          Titulo('Lado a lado, ajustado'),
          _Pie(_LadoALado(ajustado: true)),
          Titulo('Acción con IA'),
          _Pie(
            Boton(
              texto: 'Mejorar foto · 1 crédito',
              icono: Iconos.destellosIa,
              tipo: TipoDeBoton.secundario,
              textoDeApoyo: 'Tienes 5 créditos de IA',
              alTocar: nada,
            ),
          ),
          Titulo('Solo ícono'),
          Row(
            spacing: Espacios.e4,
            children: [
              Boton.soloIcono(
                icono: Iconos.microfono,
                etiqueta: 'Dictar por voz',
                alTocar: nada,
              ),
              Boton.soloIcono(
                icono: Iconos.cerrar,
                etiqueta: 'Cerrar',
                tipo: TipoDeBoton.secundario,
                alTocar: nada,
              ),
            ],
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Badge',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => const Hoja([
          Panel(
            children: [
              Rotulo('Neutro', BadgeTelar('Pieza única', icono: Iconos.pieza)),
              Rotulo('IA', BadgeTelar('Sugerido', tipo: TipoDeBadge.ia)),
              Rotulo('Éxito', BadgeTelar('Publicada', tipo: TipoDeBadge.exito)),
              Rotulo(
                'Advertencia',
                BadgeTelar('Falta el precio', tipo: TipoDeBadge.advertencia),
              ),
              Rotulo(
                'Error',
                BadgeTelar('No se subió', tipo: TipoDeBadge.error),
              ),
              Rotulo(
                'Destacado',
                BadgeTelar('Pieza certificada', tipo: TipoDeBadge.destacado),
              ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          Panel(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espacios.e2,
                children: [
                  const Text('Manta Qocha', style: Tipografia.titulo22),
                  Wrap(
                    spacing: Espacios.e2,
                    runSpacing: Espacios.e2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const BadgeTelar('Pieza única', icono: Iconos.pieza),
                      Text(
                        'por Julián Quispe',
                        style: Tipografia.cuerpo14.copyWith(
                          color: Colores.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Checkbox',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            estados: _sinPresionado,
            construir: (habilitado) => [
              for (final marcado in [false, true])
                CheckboxTelar(
                  texto: 'Lana de alpaca',
                  marcado: marcado,
                  alCambiar: habilitado ? (_) {} : null,
                ),
            ],
          ),
          const Titulo('Error'),
          Panel(
            children: [
              for (final marcado in [false, true])
                CheckboxTelar(
                  texto: 'Lana de alpaca',
                  marcado: marcado,
                  error: true,
                  alCambiar: (_) {},
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          const Titulo('¿Con qué materiales está hecha?'),
          const Text('Puedes elegir varios.'),
          for (final m in [
            'Lana de alpaca',
            'Lana de oveja',
            'Algodón',
            'Tintes naturales',
          ])
            ConValor(
              false,
              (v, cambiar) =>
                  CheckboxTelar(texto: m, marcado: v, alCambiar: cambiar),
            ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Radio',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            estados: _sinPresionado,
            construir: (habilitado) => [
              for (final marcado in [false, true])
                RadioTelar(
                  texto: 'Pieza única',
                  marcado: marcado,
                  alElegir: habilitado ? nada : null,
                ),
            ],
          ),
          const Titulo('Error'),
          Panel(
            children: [
              for (final marcado in [false, true])
                RadioTelar(
                  texto: 'Pieza única',
                  marcado: marcado,
                  error: true,
                  alElegir: nada,
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          const Titulo('¿Cómo produces esta pieza?'),
          const Text('Elige una opción.'),
          ConValor<String?>(
            null,
            (elegida, elegir) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final o in ['Pieza única', 'En serie', 'Por encargo'])
                  RadioTelar(
                    texto: o,
                    marcado: o == elegida,
                    alElegir: () => elegir(o),
                  ),
              ],
            ),
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Switch',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            estados: _sinPresionado,
            ancho: 560,
            construir: (habilitado) => [
              for (final activo in [false, true])
                SwitchTelar(
                  texto: 'Mostrar el precio',
                  activo: activo,
                  alCambiar: habilitado ? (_) {} : null,
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          Panel(
            children: [
              Column(
                children: [
                  for (final (titulo, descripcion) in [
                    (
                      'Mostrar el precio',
                      'Los compradores verán cuánto cuesta.',
                    ),
                    (
                      'Aceptar pedidos por encargo',
                      'Te avisaremos cuando alguien pida.',
                    ),
                  ])
                    ConValor(
                      true,
                      (v, cambiar) => FilaDeLista.conSwitch(
                        titulo: titulo,
                        descripcion: descripcion,
                        activo: v,
                        alCambiar: cambiar,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Chip',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            ancho: 480,
            construir: (habilitado) => [
              for (final elegido in [false, true])
                ChipTelar(
                  texto: 'Telar de cintura',
                  elegido: elegido,
                  alCambiar: habilitado ? (_) {} : null,
                ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          const Titulo('¿Qué técnicas usas?'),
          Wrap(
            spacing: Espacios.e2,
            runSpacing: Espacios.e1,
            children: [
              for (final t in [
                'Telar de cintura',
                'Telar de pedal',
                'Bordado',
                'Teñido natural',
              ])
                ConValor(
                  t == 'Telar de cintura',
                  (v, cambiar) =>
                      ChipTelar(texto: t, elegido: v, alCambiar: cambiar),
                ),
            ],
          ),
        ]),
      ),
    ],
  ),
];

/// El ancho de un teléfono, para los botones que lo llenan.
class _Pie extends StatelessWidget {
  const _Pie(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
    child: SizedBox(width: double.infinity, child: child),
  );
}

/// Lado a lado solo con la letra normal: agrandada, las palabras se partirían.
class _LadoALado extends StatelessWidget {
  const _LadoALado({this.ajustado = false});

  final bool ajustado;

  @override
  Widget build(BuildContext context) {
    final atras = Boton(
      texto: ajustado ? 'Anterior' : 'Atrás',
      tipo: TipoDeBoton.secundario,
      ajustado: ajustado,
      alTocar: nada,
    );
    final seguir = Boton(
      texto: ajustado ? 'Continuar sin revisar' : 'Seguir',
      ajustado: ajustado,
      alTocar: nada,
    );
    return MediaQuery.textScalerOf(context).scale(1) > 1.3
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e3,
            children: [seguir, atras],
          )
        : Row(
            spacing: Espacios.e3,
            children: [
              if (ajustado) atras else Expanded(child: atras),
              Expanded(child: seguir),
            ],
          );
  }
}
