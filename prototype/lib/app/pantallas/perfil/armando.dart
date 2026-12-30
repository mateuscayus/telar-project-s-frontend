import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/esperas.dart';
import '../../piezas/imagen.dart';
import '../../piezas/onda.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/relevo.dart';
import '../../rutas.dart';
import 'cabecera.dart';
import 'vista.dart';

/// La IA arma el perfil y lo presenta: el retrato aparece en un círculo que
/// crece hasta llenar la pantalla.
class PantallaArmando extends StatefulWidget {
  const PantallaArmando({super.key});

  @override
  State<PantallaArmando> createState() => _PantallaArmandoState();
}

class _PantallaArmandoState extends State<PantallaArmando>
    with ConEsperas, SingleTickerProviderStateMixin {
  static const _creciendo = 1100;

  final _conFotos = Estados.perfil.fotos.isNotEmpty;

  late final _pasos = [
    ('Ordenando tu biografía…', 1200),
    ('Destacando tus técnicas…', 1200),
    if (_conFotos) ('Colocando tus fotos…', 1200),
    ('Dando los últimos toques…', 1000),
  ];
  late final _crecer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _creciendo),
  );

  /// Al pasar el último, el perfil está listo.
  int _paso = 0;

  bool get _listo => _paso == _pasos.length;

  @override
  void initState() {
    super.initState();
    _seguir();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lista desde antes: no aparece a mitad del círculo.
    if (_conFotos) precacheImage(AssetImage(Foto.artesana.ruta), context);
  }

  void _seguir() {
    if (!_listo) {
      return esperar(_pasos[_paso].$2, () {
        setState(() => _paso++);
        _seguir();
      });
    }
    esperar(1300, () {
      MediaQuery.disableAnimationsOf(context)
          ? _crecer.value = 1
          : _crecer.forward();
      esperar(
        _creciendo + 900,
        () => Navigator.pushReplacementNamed(
          context,
          Rutas.perfilVista,
          arguments: PantallaDeVista.desdeLaPresentacion,
        ),
      );
    });
  }

  @override
  void dispose() {
    _crecer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colores.fondoInverso,
    child: Relevo(
      child: _listo
          ? Barras(
              key: const ValueKey('listo'),
              arribaClara: true,
              abajoClara: true,
              child: Scaffold(
                backgroundColor: Colores.fondoInverso,
                body: AnimatedBuilder(
                  animation: _crecer,
                  builder: (_, _) => _Presentacion(
                    conFotos: _conFotos,
                    avance: Curves.easeInOutCubic.transform(_crecer.value),
                  ),
                ),
              ),
            )
          : Pantalla(
              key: const ValueKey('armando'),
              oscura: true,
              centrada: true,
              separacion: Espacios.e6,
              contenido: [
                const Onda(FaseDeOnda.cargando),
                Semantics(
                  liveRegion: true,
                  child: Relevo(
                    child: Text(
                      _pasos[_paso].$1,
                      key: ValueKey(_paso),
                      textAlign: TextAlign.center,
                      style: Tipografia.titulo22.copyWith(
                        color: Colores.textoInverso,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    ),
  );
}

class _Presentacion extends StatelessWidget {
  const _Presentacion({required this.conFotos, required this.avance});

  final bool conFotos;

  /// De 0, el círculo, a 1, la pantalla entera.
  final double avance;

  static const double _conRetrato = 160;
  static const double _sinRetrato = 60;

  /// El texto se va antes de que el círculo lo alcance, y los datos entran
  /// cuando la foto ya casi llena la pantalla.
  static const _seVa = Interval(0, 0.1);
  static const _entra = Interval(0.6, 1);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, caja) {
      final pantalla = caja.biggest;
      final centro = Offset(pantalla.width / 2, pantalla.height * 0.44);
      final inicial = (conFotos ? _conRetrato : _sinRetrato) / 2;
      // Hasta la esquina más lejana: ahí ya no queda borde a la vista.
      final radio = lerpDouble(
        inicial,
        Offset(centro.dx, pantalla.height - centro.dy).distance,
        avance,
      )!;
      return Stack(
        children: [
          Positioned(
            left: Espacios.e6,
            right: Espacios.e6,
            top: centro.dy + _conRetrato / 2 + Espacios.e6,
            child: Opacity(
              opacity: 1 - _seVa.transform(avance),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  '¡Tu perfil está listo!',
                  textAlign: TextAlign.center,
                  style: Tipografia.titulo22.copyWith(
                    color: Colores.textoInverso,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipPath(
              clipper: _Circulo(centro, radio),
              child: conFotos
                  ? _Retrato(
                      centro: centro,
                      inicial: inicial,
                      radio: radio,
                      pantalla: pantalla,
                      velo: avance,
                    )
                  : const FondoDelPerfil(conFotos: false),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: _entra.transform(avance),
              child: const SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(bottom: PantallaDeVista.alPie),
                  child: Columna(child: DatosDelTaller()),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// El retrato dentro del círculo. Crece con él, siempre con su proporción, y
/// termina justo donde lo pone `FondoDelPerfil`.
class _Retrato extends StatelessWidget {
  const _Retrato({
    required this.centro,
    required this.inicial,
    required this.radio,
    required this.pantalla,
    required this.velo,
  });

  final Offset centro;
  final double inicial;
  final double radio;
  final Size pantalla;
  final double velo;

  @override
  Widget build(BuildContext context) {
    final hasta = FondoDelPerfil.retrato(pantalla);
    // La foto llega a su lugar cuando el círculo toca su borde más cercano:
    // así nunca se le ve un costado.
    final cerca = math.min(hasta.width / 2, centro.dy);
    final avance = ((radio - inicial) / (cerca - inicial)).clamp(0.0, 1.0);
    return Stack(
      children: [
        Positioned.fromRect(
          rect: Rect.lerp(
            Rect.fromLTWH(
              centro.dx - inicial,
              centro.dy - inicial,
              inicial * 2,
              inicial * 2 / Foto.artesana.proporcion,
            ),
            hasta,
            Curves.easeOutQuad.transform(avance),
          )!,
          child: const Imagen(Foto.artesana),
        ),
        Positioned.fill(
          child: Opacity(opacity: velo, child: const VeloDelPerfil()),
        ),
      ],
    );
  }
}

class _Circulo extends CustomClipper<Path> {
  const _Circulo(this.centro, this.radio);

  final Offset centro;
  final double radio;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: centro, radius: radio));

  @override
  bool shouldReclip(_Circulo anterior) =>
      centro != anterior.centro || radio != anterior.radio;
}
