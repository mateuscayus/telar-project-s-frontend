import 'package:design_system/design_system.dart';
import 'package:design_system/tokens/primitivos.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'hoja.dart';

/// Los fundamentos del design system: lo que se ve sale de los tokens, no se
/// escribe aquí.
final fundamentos = WidgetbookFolder(
  name: 'Fundamentos',
  children: [
    WidgetbookComponent(
      name: 'Color',
      useCases: [
        WidgetbookUseCase(
          name: 'Por uso',
          builder: (_) => Hoja([
            for (final g in Colores.grupos.entries) ...[
              Titulo(g.key),
              _Muestras(g.value),
            ],
          ]),
        ),
        WidgetbookUseCase(
          name: 'Familias',
          builder: (_) => Hoja([
            for (final f in Primitivos.familias.entries) ...[
              Titulo(f.key),
              _Muestras(f.value),
            ],
          ]),
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'Tipografía',
      useCases: [
        WidgetbookUseCase(
          name: 'Escala',
          builder: (_) => Hoja([
            for (final e in Tipografia.todos.entries) ...[
              Text(
                '${e.key} · ${e.value.fontSize!.round()} / '
                '${(e.value.fontSize! * e.value.height!).round()}',
                style: Tipografia.cuerpo14.copyWith(
                  color: Colores.textoSecundario,
                ),
              ),
              Text('¿Cómo aprendiste tu oficio?', style: e.value),
              const SizedBox(height: Espacios.e4),
            ],
          ]),
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'Superficies y elevación',
      useCases: [
        WidgetbookUseCase(
          name: 'Sombras',
          builder: (_) => Hoja([
            for (final s in Sombras.todas.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Espacios.e4),
                child: _Caja(texto: s.key, sombra: s.value),
              ),
          ]),
        ),
        WidgetbookUseCase(
          name: 'Radios',
          builder: (_) => Hoja([
            for (final r in Radios.todos.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacios.e4),
                child: _Caja(
                  texto: '${r.key} · ${r.value.round()}',
                  radio: r.value,
                ),
              ),
          ]),
        ),
        WidgetbookUseCase(
          name: 'Espacios',
          builder: (_) => Hoja([
            for (final e in Espacios.todos.entries) ...[
              Text('${e.key} · ${e.value.round()}'),
              Container(
                width: e.value,
                height: Espacios.e4,
                color: Colores.fondoInverso,
              ),
              const SizedBox(height: Espacios.e4),
            ],
          ]),
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'Icono',
      useCases: [
        WidgetbookUseCase(
          name: 'Todos',
          builder: (_) => Hoja([
            Wrap(
              spacing: Espacios.e2,
              runSpacing: Espacios.e4,
              children: [
                for (final i in Iconos.todos)
                  SizedBox(
                    width: 120,
                    child: Column(
                      spacing: Espacios.e2,
                      children: [
                        Icono(i),
                        Text(
                          i.nombre,
                          textAlign: TextAlign.center,
                          style: Tipografia.cuerpo14,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ]),
        ),
        WidgetbookUseCase(
          name: 'Tamaño y color',
          builder: (context) => Scaffold(
            body: Center(
              child: Icono(
                context.knobs.object.dropdown(
                  label: 'Ícono',
                  options: Iconos.todos,
                  labelBuilder: (i) => i.nombre,
                ),
                aEscala: context.knobs.boolean(label: 'Trazo a escala'),
                tamano: context.knobs.double.slider(
                  label: 'Tamaño',
                  initialValue: Tamanos.icono,
                  min: 16,
                  max: 200,
                ),
                color: context.knobs.object.dropdown(
                  label: 'Color',
                  options: Colores.grupos['Íconos']!.values.toList(),
                  labelBuilder: (c) => Colores.grupos['Íconos']!.entries
                      .firstWhere((e) => e.value == c)
                      .key,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ],
);

class _Muestras extends StatelessWidget {
  const _Muestras(this.colores);

  final Map<String, Color> colores;

  static String _hex(Color c) {
    final argb = c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    final opacidad = c.a == 1 ? '' : ' al ${(c.a * 100).round()} %';
    return '#${argb.substring(2)}$opacidad';
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Espacios.e4,
    runSpacing: Espacios.e4,
    children: [
      for (final c in colores.entries)
        SizedBox(
          width: 288,
          child: Row(
            spacing: Espacios.e3,
            children: [
              Container(
                width: Tamanos.toque,
                height: Tamanos.toque,
                decoration: BoxDecoration(
                  color: c.value,
                  borderRadius: BorderRadius.circular(Radios.md),
                  border: Border.all(color: Colores.bordeSutil),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.key, style: Tipografia.cuerpo14Fuerte),
                    Text(_hex(c.value), style: Tipografia.cuerpo14),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _Caja extends StatelessWidget {
  const _Caja({required this.texto, this.sombra, this.radio = Radios.md});

  final String texto;
  final List<BoxShadow>? sombra;
  final double radio;

  @override
  Widget build(BuildContext context) => Container(
    width: 288,
    padding: const EdgeInsets.all(Espacios.e6),
    decoration: BoxDecoration(
      color: Colores.fondoSuperficie,
      borderRadius: BorderRadius.circular(radio),
      boxShadow: sombra,
      border: sombra == null ? Border.all(color: Colores.bordeControl) : null,
    ),
    child: Text(texto),
  );
}
