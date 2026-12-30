import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// En qué paso va, con una barrita por paso. La última llena se llena al
/// entrar.
class Avance extends StatelessWidget {
  const Avance({
    super.key,
    required this.paso,
    required this.total,
    this.soloHechos = false,
  });

  /// Desde 1.
  final int paso;
  final int total;

  /// Si el paso actual todavía no cuenta: se llena recién al hacerlo.
  final bool soloHechos;

  static const double _alto = 4;

  int get _llenas => soloHechos ? paso - 1 : paso;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Paso $paso de $total',
    child: ExcludeSemantics(
      child: Row(
        spacing: Espacios.e1,
        children: [
          for (var i = 1; i <= total; i++)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radios.completo),
                child: SizedBox(
                  height: _alto,
                  child: ColoredBox(
                    color: soloHechos
                        ? Colores.fondoHundido
                        : Colores.fondoIndicador,
                    child: i > _llenas
                        ? null
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(i == _llenas),
                            tween: Tween(begin: i == _llenas ? 0 : 1, end: 1),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 700),
                            curve: Curves.easeOut,
                            builder: (_, lleno, _) => FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: lleno,
                              child: const ColoredBox(
                                color: Colores.fondoInverso,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
