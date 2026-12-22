import 'package:flutter/material.dart';

import 'ajustes.dart';
import 'controles.dart';
import 'dispositivos.dart';
import 'piezas.dart';
import 'sistema_simulado.dart';

/// El panel abierto: cabecera que se arrastra, tres pestañas fijas y el
/// contenido de la elegida. Lo que no aplica al equipo queda apagado, para
/// que nada cambie de lugar.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.titulo,
    required this.resumen,
    required this.ajustes,
    required this.conMarco,
    required this.pestana,
    required this.pantallaActual,
    required this.secciones,
    required this.sistema,
    required this.alCambiar,
    required this.alCambiarPestana,
    required this.alCerrar,
    required this.alArrastrar,
  });

  final String titulo;
  final String resumen;
  final Ajustes ajustes;
  final bool conMarco;
  final PestanaDelPanel pestana;
  final String? pantallaActual;
  final List<SeccionDePanel> secciones;
  final SistemaSimulado sistema;
  final ValueChanged<Ajustes> alCambiar;
  final ValueChanged<PestanaDelPanel> alCambiarPestana;
  final VoidCallback alCerrar;
  final ValueChanged<Offset> alArrastrar;

  @override
  Widget build(BuildContext context) => Material(
    color: AspectoDelPanel.fondo,
    elevation: 12,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cabecera(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Opciones(
            opciones: [
              for (final p in PestanaDelPanel.values)
                (
                  nombre: p.nombre,
                  elegida: p == pestana,
                  elegir: () => alCambiarPestana(p),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AspectoDelPanel.borde),
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey(pestana),
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: switch (pestana) {
                PestanaDelPanel.equipo => _equipo(),
                PestanaDelPanel.cuenta => _cuenta(),
                PestanaDelPanel.pantalla => _pantalla(),
              },
            ),
          ),
        ),
      ],
    ),
  );

  Widget _cabecera() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onPanUpdate: (d) => alArrastrar(d.delta),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AspectoDelPanel.texto,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Nota(resumen),
              ],
            ),
          ),
          IconButton(
            onPressed: alCerrar,
            color: AspectoDelPanel.texto,
            icon: const Icon(Icons.close, semanticLabel: 'Cerrar panel'),
          ),
        ],
      ),
    ),
  );

  /// Las opciones de un ajuste de la mesa.
  List<Opcion> _de<T>(
    Map<T, String> nombres,
    T actual,
    Ajustes Function(T) nuevo,
  ) => [
    for (final o in nombres.entries)
      (
        nombre: o.value,
        elegida: o.key == actual,
        elegir: () => alCambiar(nuevo(o.key)),
      ),
  ];

  List<Widget> _equipo() {
    final a = ajustes;
    final equipo = a.dispositivo;
    final esAndroid = equipo.plataforma == Plataforma.android;
    return [
      SeccionVisual(
        titulo: 'Dispositivo',
        children: [
          if (!conMarco) const Nota('Sin marco se usa la pantalla real.'),
          for (final grupo in GrupoDeDispositivos.values)
            Opciones(
              etiqueta: grupo.nombre,
              columnas: 2,
              habilitado: conMarco,
              opciones: _de(
                {
                  for (final d in dispositivos.where((d) => d.grupo == grupo))
                    d: '${d.nombre}\n${_medida(d)}',
                },
                equipo,
                (d) => a.copyWith(dispositivo: d),
              ),
            ),
          if (equipo.estimado)
            const Nota('Medidas estimadas, por confirmar en un equipo real.'),
        ],
      ),
      SeccionVisual(
        titulo: 'Posición',
        children: [
          Opciones(
            habilitado: conMarco,
            opciones: _de(
              const {Giro.vertical: 'Vertical', Giro.horizontal: 'Horizontal'},
              a.giro,
              (g) => a.copyWith(giro: g),
            ),
          ),
          Opciones(
            etiqueta: 'Pliegue',
            habilitado: conMarco && equipo.posturas.length > 1,
            opciones: _de(
              const {Postura.cerrado: 'Cerrado', Postura.abierto: 'Abierto'},
              a.postura,
              (p) => a.copyWith(postura: p),
            ),
          ),
          Opciones(
            etiqueta: 'Barra de Android',
            habilitado: conMarco && esAndroid,
            opciones: _de(
              const {
                BarraAndroid.gestos: 'Gestos',
                BarraAndroid.botones: '3 botones',
              },
              a.barra,
              (b) => a.copyWith(barra: b),
            ),
          ),
        ],
      ),
      SeccionVisual(
        titulo: 'Entrada',
        children: [
          Opciones(
            opciones: _de(
              const {
                Entrada.tactil: 'Táctil',
                Entrada.mouse: 'Mouse y teclado',
              },
              a.entrada,
              (e) => a.copyWith(entrada: e),
            ),
          ),
        ],
      ),
      SeccionVisual(
        titulo: 'Vista',
        children: [
          Opciones(
            opciones: _de(
              const {true: 'Con marco', false: 'Sin marco'},
              conMarco,
              (m) => a.copyWith(marco: m),
            ),
          ),
          Opciones(
            etiqueta: 'Zoom',
            habilitado: conMarco,
            opciones: _de(
              const {Zoom.ajustar: 'Ajustar', Zoom.real: '100 %'},
              a.zoom,
              (z) => a.copyWith(zoom: z),
            ),
          ),
          Opciones(
            etiqueta: 'Áreas seguras',
            habilitado: conMarco,
            opciones: _de(
              const {false: 'Ocultas', true: 'Visibles'},
              a.areas,
              (v) => a.copyWith(areas: v),
            ),
          ),
        ],
      ),
    ];
  }

  static String _medida(Dispositivo d) {
    final p = d.pantallas.values.first.vertical;
    return '${p.ancho.round()} × ${p.alto.round()}';
  }

  List<Widget> _cuenta() => [
    ..._delProyecto(PestanaDelPanel.cuenta),
    SeccionVisual(
      titulo: 'Sistema',
      children: [
        Opciones(
          etiqueta: 'Modo',
          opciones: _de(
            const {false: 'Claro', true: 'Oscuro'},
            ajustes.oscuro,
            (o) => ajustes.copyWith(oscuro: o),
          ),
        ),
        Opciones(
          etiqueta: 'Tamaño del texto',
          opciones: _de(
            {1.0: '100 %', 1.3: '130 %', 2.0: '200 %'},
            ajustes.texto,
            (t) => ajustes.copyWith(texto: t),
          ),
        ),
      ],
    ),
    SeccionVisual(
      titulo: 'Permisos',
      children: [for (final c in sistema.controles) _control(c)],
    ),
  ];

  List<Widget> _pantalla() {
    final propias = _delProyecto(PestanaDelPanel.pantalla);
    return propias.isNotEmpty
        ? propias
        : const [
            SeccionVisual(
              titulo: 'Sin controles',
              children: [Nota('Esta pantalla no tiene estados para elegir.')],
            ),
          ];
  }

  List<Widget> _delProyecto(PestanaDelPanel donde) => [
    for (final s in secciones)
      if (s.pestana == donde && s.apareceEn(pantallaActual))
        SeccionVisual(
          titulo: s.titulo,
          children: [
            for (final c in s.controles) _control(c),
            if (s.acciones.isNotEmpty)
              Opciones(
                opciones: [
                  for (final x in s.acciones)
                    (nombre: x.nombre, elegida: false, elegir: x.alTocar),
                ],
              ),
            if (s.nota != null) Nota(s.nota!),
          ],
        ),
  ];

  Widget _control(ControlDePanel<Object> c) => ListenableBuilder(
    listenable: c.valor,
    builder: (_, _) => Opciones(etiqueta: c.nombre, opciones: c.botones),
  );
}
