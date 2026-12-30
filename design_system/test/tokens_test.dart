import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contraste(Color a, Color b) {
  final l = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (l[1] + 0.05) / (l[0] + 0.05);
}

void main() {
  void llega(double minimo, Map<String, (Color, List<Color>)> pares) {
    for (final p in pares.entries) {
      for (final fondo in p.value.$2) {
        expect(
          contraste(p.value.$1, fondo),
          greaterThanOrEqualTo(minimo),
          reason: '${p.key} sobre $fondo',
        );
      }
    }
  }

  const pantalla = [
    Colores.fondoBase,
    Colores.fondoSuperficie,
    Colores.fondoHundido,
    Colores.fondoSuperficieHover,
  ];
  const claros = [Colores.fondoBase, Colores.fondoSuperficie];

  test('los textos llegan a 4.5:1 sobre sus fondos', () {
    llega(4.5, {
      'principal': (
        Colores.textoPrincipal,
        [...pantalla, Colores.fondoHundidoPresionado],
      ),
      'secundario': (Colores.textoSecundario, pantalla),
      'terciario': (Colores.textoTerciario, pantalla),
      'deshabilitado': (
        Colores.textoDeshabilitado,
        [Colores.fondoDeshabilitado],
      ),
      'inverso': (
        Colores.textoInverso,
        [
          Colores.fondoInverso,
          Colores.fondoAccion,
          Colores.fondoAccionHover,
          Colores.fondoAccionPresionado,
          Colores.fondoPeligro,
          Colores.fondoPeligroHover,
          Colores.fondoPeligroPresionado,
          Colores.fondoExitoFuerte,
          Colores.iconoDeshabilitado,
        ],
      ),
      'error': (Colores.textoError, [Colores.fondoError]),
      'éxito': (Colores.textoExito, [Colores.fondoExito]),
      'advertencia': (Colores.textoAdvertencia, [Colores.fondoAdvertencia]),
      'acento': (
        Colores.textoAcento,
        [Colores.fondoAcento, Colores.fondoAcentoSuave],
      ),
      'destacado': (Colores.textoDestacado, [Colores.fondoDestacado]),
    });
  });

  test('los bordes y los íconos llegan a 3:1', () {
    llega(3, {
      'borde control': (Colores.bordeControl, pantalla),
      'borde fuerte': (Colores.bordeFuerte, pantalla),
      'borde error': (Colores.bordeError, pantalla),
      'borde foco': (Colores.bordeFoco, claros),
      'ícono principal': (Colores.iconoPrincipal, pantalla),
      'ícono secundario': (Colores.iconoSecundario, pantalla),
      'ícono inverso': (
        Colores.iconoInverso,
        [Colores.fondoAccion, Colores.fondoErrorFuerte],
      ),
      'ícono deshabilitado': (
        Colores.iconoDeshabilitado,
        [Colores.fondoDeshabilitado],
      ),
      'ícono éxito medio': (Colores.iconoExitoMedio, claros),
      'ícono error medio': (Colores.iconoErrorMedio, pantalla),
    });
  });

  test('cada estilo de texto usa Informe e interlineado múltiplo de 4', () {
    for (final e in Tipografia.todos.entries) {
      final s = e.value;
      expect(s.fontFamily, 'packages/design_system/Informe', reason: e.key);
      expect(s.fontSize, greaterThanOrEqualTo(14), reason: e.key);
      final alto = s.fontSize! * s.height!;
      expect(alto, closeTo(alto.round(), 0.001), reason: e.key);
      expect(alto.round() % 4, 0, reason: e.key);
    }
  });

  test('los controles miden lo mismo en teléfono y en computadora', () {
    final tema = TemaTelar.crear();
    expect(tema.visualDensity, VisualDensity.standard);
    expect(tema.materialTapTargetSize, MaterialTapTargetSize.padded);
  });

  test('el tema es claro y sus textos salen de los tokens', () {
    final tema = TemaTelar.crear();
    expect(tema.brightness, Brightness.light);
    expect(tema.scaffoldBackgroundColor, Colores.fondoBase);
    final t = tema.textTheme;
    expect(t.bodyMedium!.fontFamily, Tipografia.cuerpo16.fontFamily);
    expect(t.bodyMedium!.fontSize, 16);
    expect(t.headlineLarge!.fontSize, 32);
    expect(t.headlineLarge!.color, Colores.textoPrincipal);
  });
}
