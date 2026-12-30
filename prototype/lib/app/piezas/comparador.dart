import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../datos.dart';
import 'imagen.dart';

/// Antes y después en el mismo cuadro. Se arrastra el divisor para comparar.
class Comparador extends StatefulWidget {
  const Comparador({super.key, required this.antes, required this.despues});

  final Vista antes;
  final Vista despues;

  @override
  State<Comparador> createState() => _ComparadorState();
}

class _ComparadorState extends State<Comparador> {
  static const double _tirador = 40;
  static const double _linea = 3;
  static const double _salto = 0.1;

  /// Empieza casi todo en el después, que es lo que importa ver.
  double _corte = 0.12;

  void _mover(double corte) => setState(() => _corte = corte.clamp(0, 1));

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    slider: true,
    label: 'Comparar antes y después',
    value: '${(_corte * 100).round()} % del antes',
    increasedValue: '${((_corte + _salto).clamp(0, 1) * 100).round()} %',
    decreasedValue: '${((_corte - _salto).clamp(0, 1) * 100).round()} %',
    onIncrease: () => _mover(_corte + _salto),
    onDecrease: () => _mover(_corte - _salto),
    child: ExcludeSemantics(
      child: FotoEntera(
        child: LayoutBuilder(
          builder: (_, caja) {
            final ancho = caja.maxWidth;
            final x = (_corte * ancho).clamp(
              _tirador / 2,
              ancho - _tirador / 2,
            );
            return MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (t) => _mover(t.localPosition.dx / ancho),
                onHorizontalDragUpdate: (d) =>
                    _mover(d.localPosition.dx / ancho),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radios.md),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Imagen(
                        widget.despues.foto,
                        recorte: widget.despues.recorte,
                      ),
                      ClipRect(
                        clipper: _Hasta(x),
                        child: Imagen(
                          widget.antes.foto,
                          recorte: widget.antes.recorte,
                        ),
                      ),
                      Positioned(
                        left: x - _linea / 2,
                        top: 0,
                        bottom: 0,
                        width: _linea,
                        child: const ColoredBox(color: Colores.fondoSuperficie),
                      ),
                      Positioned(
                        left: x - _tirador / 2,
                        top: 0,
                        bottom: 0,
                        width: _tirador,
                        child: const Center(child: _Tirador(_tirador)),
                      ),
                      const Positioned(
                        left: Espacios.e3,
                        right: Espacios.e3,
                        top: Espacios.e3,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Espacios.e2,
                          children: [
                            _Nombre('Antes'),
                            // Con el texto agrandado se ajusta un poco, para
                            // no partir la palabra.
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.topRight,
                                child: _Nombre('Después'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Qué lado es cuál, encima de la foto.
class _Nombre extends StatelessWidget {
  const _Nombre(this.texto);

  final String texto;

  static const double _punto = 8;
  static const double _hastaElTexto = 6;
  static const double _alLado = 10;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: _alLado,
      vertical: Espacios.e1,
    ),
    decoration: BoxDecoration(
      color: Colores.fondoHundido,
      borderRadius: BorderRadius.circular(Radios.md),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _hastaElTexto,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: Colores.fondoIndicador,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(dimension: _punto),
        ),
        Text(
          texto,
          style: Tipografia.cuerpo14Fuerte.copyWith(
            color: Colores.textoPrincipal,
          ),
        ),
      ],
    ),
  );
}

class _Hasta extends CustomClipper<Rect> {
  const _Hasta(this.x);

  final double x;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, x, size.height);

  @override
  bool shouldReclip(_Hasta anterior) => x != anterior.x;
}

class _Tirador extends StatelessWidget {
  const _Tirador(this.lado);

  final double lado;

  static const double _icono = 16;

  /// Cuánto ocupa cada flecha: casi se tocan.
  static const double _juntos = 0.75;

  @override
  Widget build(BuildContext context) => Container(
    width: lado,
    height: lado,
    decoration: const BoxDecoration(
      color: Colores.fondoSuperficie,
      shape: BoxShape.circle,
      boxShadow: Sombras.boton,
    ),
    child: const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          widthFactor: _juntos,
          child: Icono(
            Iconos.chevronIzquierda,
            tamano: _icono,
            aEscala: true,
            color: Colores.iconoPrincipal,
          ),
        ),
        Align(
          widthFactor: _juntos,
          child: Icono(
            Iconos.chevronDerecha,
            tamano: _icono,
            aEscala: true,
            color: Colores.iconoPrincipal,
          ),
        ),
      ],
    ),
  );
}
