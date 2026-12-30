import 'package:flutter/material.dart';

import '../sistema.dart';
import 'foto_simulada.dart';

/// Sin semilla, Flutter usa la paleta base de Material 3: la misma del kit de
/// Figma (Material 3 Design Kit).
final temaDeAndroid = ThemeData(platform: TargetPlatform.android);

/// Lo que oscurece la app detrás de una ventana: el 32 % de Material 3.
const veloDeAndroid = Color(0x52000000);

/// La pregunta del permiso: «Basic dialog» con ícono.
class PermisoDeAndroid extends StatelessWidget {
  const PermisoDeAndroid({
    super.key,
    required this.permiso,
    required this.nombreDeLaApp,
    this.motivo,
  });

  final Permiso permiso;
  final String nombreDeLaApp;
  final String? motivo;

  static const double _ancho = 312;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    constraints: const BoxConstraints(minWidth: 280, maxWidth: _ancho),
    icon: Icon(switch (permiso) {
      Permiso.camara => Icons.photo_camera_outlined,
      Permiso.microfono => Icons.mic_none,
      Permiso.fotos => Icons.photo_library_outlined,
      Permiso.notificaciones => Icons.notifications_none,
    }),
    title: Text(
      '¿Permitir que $nombreDeLaApp ${permiso.permitirQue}?',
      textAlign: TextAlign.center,
    ),
    content: motivo == null ? null : Text(motivo!),
    actions: [
      for (final (texto, si) in const [
        ('No permitir', false),
        ('Permitir', true),
      ])
        TextButton(
          onPressed: () => Navigator.pop(context, si),
          child: Text(texto),
        ),
    ],
  );
}

/// «Bottom sheet»: fondo, esquinas y asa.
class HojaDeAndroid extends StatelessWidget {
  const HojaDeAndroid({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Material(
      color: colores.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 16),
            decoration: ShapeDecoration(
              color: colores.outline,
              shape: const StadiumBorder(),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// El selector de fotos de Android: la nota de privacidad, las pestañas, la
/// cuadrícula y, abajo, el botón para agregar.
class GaleriaDeAndroid extends StatelessWidget {
  const GaleriaDeAndroid({
    super.key,
    required this.fotos,
    required this.elegidas,
    required this.alTocar,
    required this.alAgregar,
  });

  final List<String> fotos;
  final List<String> elegidas;
  final ValueChanged<String> alTocar;
  final VoidCallback alAgregar;

  static const double _delAlto = 0.783;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final n = elegidas.length;
    // Con la letra muy grande no entra al lado, y el botón ya dice cuántas.
    final conCuenta = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * _delAlto,
      child: HojaDeAndroid(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Cerrar',
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close),
                              ),
                              Expanded(
                                child: Text(
                                  'Esta app solo puede ver las fotos que '
                                  'elijas',
                                  textAlign: TextAlign.center,
                                  style: tema.textTheme.bodyMedium?.copyWith(
                                    color: colores.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              // Lo mismo que el botón, para centrar el texto.
                              const SizedBox(width: 48),
                            ],
                          ),
                        ),
                        // Solo se dibujan: no hay álbumes que ver.
                        const ExcludeSemantics(
                          child: IgnorePointer(
                            child: DefaultTabController(
                              length: 2,
                              child: TabBar(
                                tabs: [
                                  Tab(text: 'Fotos'),
                                  Tab(text: 'Álbumes'),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 160,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                    itemCount: fotos.length,
                    itemBuilder: (_, i) => _Miniatura(
                      foto: fotos[i],
                      nombre: 'Foto ${i + 1}',
                      elegida: elegidas.contains(fotos[i]),
                      alTocar: () => alTocar(fotos[i]),
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: colores.surfaceContainer,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 16,
                    children: [
                      Expanded(
                        child: Text(
                          !conCuenta
                              ? ''
                              : n == 0
                              ? 'Elige tus fotos'
                              : n == 1
                              ? '1 seleccionada'
                              : '$n seleccionadas',
                          style: tema.textTheme.bodyLarge?.copyWith(
                            color: colores.onSurface,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: n == 0 ? null : alAgregar,
                        child: Text(n == 0 ? 'Agregar' : 'Agregar ($n)'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Al elegirla, la foto se achica sobre un fondo y lleva la marca arriba.
class _Miniatura extends StatelessWidget {
  const _Miniatura({
    required this.foto,
    required this.nombre,
    required this.elegida,
    required this.alTocar,
  });

  final String foto;
  final String nombre;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: elegida,
      label: nombre,
      child: GestureDetector(
        onTap: alTocar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : Durations.short3,
              curve: Easing.standard,
              color: elegida ? colores.surfaceContainerHighest : null,
              padding: EdgeInsets.all(elegida ? 12 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(elegida ? 12 : 0),
                child: FotoSimulada(foto),
              ),
            ),
            if (elegida)
              Align(
                alignment: Alignment.topLeft,
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.all(4),
                  decoration: ShapeDecoration(
                    color: colores.primary,
                    shape: CircleBorder(
                      side: BorderSide(color: colores.surface, width: 2),
                    ),
                  ),
                  child: Icon(Icons.check, size: 16, color: colores.onPrimary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
