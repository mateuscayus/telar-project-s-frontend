import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../hoja.dart';

const _sinPresionado = [Estado.normal, Estado.hover, Estado.foco];
const _sinDeshabilitado = [
  Estado.normal,
  Estado.hover,
  Estado.presionado,
  Estado.foco,
];

final navegacion = [
  WidgetbookComponent(
    name: 'Tabs',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            estados: _sinPresionado,
            construir: (_) => [
              Tabs(
                textos: const ['Piezas', 'Borradores'],
                activa: 0,
                alCambiar: (_) {},
              ),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          for (final textos in [
            ['Piezas', 'Borradores'],
            ['Piezas', 'Borradores', 'Vendidas'],
          ])
            Container(
              padding: const EdgeInsets.only(bottom: Espacios.e6),
              constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
              child: ConValor(
                0,
                (activa, cambiar) =>
                    Tabs(textos: textos, activa: activa, alCambiar: cambiar),
              ),
            ),
        ]),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Fila de lista',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          PorEstado(
            estados: _sinDeshabilitado,
            ancho: 1000,
            construir: (_) => [
              for (final fila in [
                const FilaDeLista.conChevron(
                  titulo: 'Taller',
                  descripcion: 'Taller Vargas',
                  icono: Iconos.taller,
                  alTocar: nada,
                ),
                FilaDeLista.conSwitch(
                  titulo: 'Taller',
                  descripcion: 'Taller Vargas',
                  icono: Iconos.taller,
                  activo: true,
                  alCambiar: (_) {},
                ),
                const FilaDeLista(
                  titulo: 'Taller',
                  descripcion: 'Taller Vargas',
                  icono: Iconos.taller,
                  alTocar: nada,
                ),
              ])
                SizedBox(width: 290, child: fila),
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
                  const FilaDeLista.conChevron(
                    titulo: 'Taller',
                    descripcion: 'Taller Vargas',
                    icono: Iconos.taller,
                    alTocar: nada,
                  ),
                  const FilaDeLista.conChevron(
                    titulo: 'Ubicación',
                    descripcion: 'Ayacucho, Perú',
                    icono: Iconos.ubicacion,
                    alTocar: nada,
                  ),
                  const FilaDeLista.conChevron(
                    titulo: 'Mis piezas',
                    descripcion: '12 publicadas',
                    icono: Iconos.pieza,
                    alTocar: nada,
                  ),
                  ConValor(
                    true,
                    (v, cambiar) => FilaDeLista.conSwitch(
                      titulo: 'Mostrar el precio',
                      descripcion: 'Visible para compradores',
                      icono: Iconos.ver,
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
    name: 'Paginador',
    useCases: [
      WidgetbookUseCase(
        name: 'Variantes',
        builder: (_) => Hoja([
          const Titulo('Puntos'),
          Panel(
            children: [
              for (var i = 1; i <= 4; i++)
                PaginadorDePuntos(actual: i, total: 4, pasos: i == 4),
            ],
          ),
          const Titulo('Números'),
          PorEstado(
            estados: _sinPresionado,
            construir: (_) => [
              PaginadorNumerico(actual: 1, total: 10, alCambiar: (_) {}),
            ],
          ),
        ]),
      ),
      WidgetbookUseCase(
        name: 'En uso',
        builder: (_) => Hoja([
          for (final total in [4, 10]) ...[
            Titulo('$total páginas'),
            ConValor(
              1,
              (actual, cambiar) => PaginadorNumerico(
                actual: actual,
                total: total,
                alCambiar: cambiar,
              ),
            ),
          ],
          const Titulo('Pasos'),
          ConValor(
            1,
            (paso, cambiar) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espacios.e6,
              children: [
                PaginadorDePuntos(actual: paso, total: 4, pasos: true),
                Boton(
                  texto: paso == 4 ? 'Volver al inicio' : 'Siguiente',
                  alTocar: () => cambiar(paso % 4 + 1),
                ),
              ],
            ),
          ),
        ]),
      ),
    ],
  ),
];
