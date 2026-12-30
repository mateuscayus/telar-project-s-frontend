import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'onda.dart';
import 'pantalla.dart';

/// La espera mientras la IA trabaja. Al llegar a 100 % sigue sola.
class PantallaDeCarga extends StatefulWidget {
  const PantallaDeCarga({
    super.key,
    required this.titulo,
    required this.alTerminar,
    this.etiqueta,
  });

  final String titulo;

  /// Lo que se está haciendo, sobre la barra: «Revisando textos y fotos». Sin
  /// ella, no hay barra.
  final String? etiqueta;
  final void Function(BuildContext context) alTerminar;

  @override
  State<PantallaDeCarga> createState() => _PantallaDeCargaState();
}

class _PantallaDeCargaState extends State<PantallaDeCarga>
    with SingleTickerProviderStateMixin {
  static const _tramos = 4;
  static const _espera = 300;
  static const _avance = 400;

  late final _reloj = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: (_espera + _avance) * _tramos),
    // El avance informa: no se salta con «reducir movimiento».
    animationBehavior: AnimationBehavior.preserve,
  );

  /// De a 25 %, con una pausa antes de cada tramo.
  late final _progreso = TweenSequence([
    for (var i = 0; i < _tramos; i++) ...[
      TweenSequenceItem(
        tween: ConstantTween(i / _tramos),
        weight: _espera.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween(begin: i / _tramos, end: (i + 1) / _tramos),
        weight: _avance.toDouble(),
      ),
    ],
  ]).animate(_reloj);

  @override
  void initState() {
    super.initState();
    _reloj
      ..addStatusListener((estado) {
        if (estado.isCompleted && mounted) widget.alTerminar(context);
      })
      ..forward();
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    oscura: true,
    centrada: true,
    separacion: Espacios.e6,
    contenido: [
      const Onda(FaseDeOnda.cargando),
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          widget.titulo,
          textAlign: TextAlign.center,
          style: Tipografia.titulo22.copyWith(color: Colores.textoInverso),
        ),
      ),
      if (widget.etiqueta case final etiqueta?)
        AnimatedBuilder(
          animation: _progreso,
          builder: (_, _) => _Barra(etiqueta, _progreso.value),
        ),
    ],
  );
}

class _Barra extends StatelessWidget {
  const _Barra(this.etiqueta, this.valor);

  final String etiqueta;
  final double valor;

  static const double _alto = 6;

  @override
  Widget build(BuildContext context) {
    final porcentaje = '${(valor * 100).round()} %';
    return Semantics(
      container: true,
      label: etiqueta,
      value: porcentaje,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacios.e2,
          children: [
            Row(
              spacing: Espacios.e2,
              children: [
                Expanded(
                  child: Text(
                    etiqueta,
                    style: Tipografia.cuerpo14.copyWith(
                      color: Colores.fondoIndicador,
                    ),
                  ),
                ),
                Text(
                  porcentaje,
                  style: Tipografia.cuerpo14Fuerte.copyWith(
                    color: Colores.textoInverso,
                  ),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radios.completo),
              child: SizedBox(
                height: _alto,
                child: ColoredBox(
                  color: Colores.fondoAccionHover,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: valor,
                    child: const ColoredBox(color: Colores.fondoBase),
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
