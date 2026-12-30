import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// El anillo de foco, cuando se ve.
final anillo = find.byWidgetPredicate((w) => w is AnilloDeFoco && w.visible);

/// Pone un widget en una pantalla con el tema de Telar. El tamaño del texto
/// también llega a lo que se abre encima, como en el teléfono.
Widget en(Widget hijo, {double texto = 1}) => MaterialApp(
  theme: TemaTelar.crear(),
  builder: (_, app) =>
      MediaQuery.withClampedTextScaling(minScaleFactor: texto, child: app!),
  home: Scaffold(body: Center(child: hijo)),
);

/// Una pantalla que se dibuja de nuevo con cada cambio de su valor.
class ConValor<T> extends StatefulWidget {
  const ConValor(this.inicial, this.construir, {super.key});

  final T inicial;
  final Widget Function(T valor, ValueChanged<T> cambiar) construir;

  @override
  State<ConValor<T>> createState() => _ConValorState<T>();
}

class _ConValorState<T> extends State<ConValor<T>> {
  late T _valor = widget.inicial;

  @override
  Widget build(BuildContext context) =>
      widget.construir(_valor, (v) => setState(() => _valor = v));
}

/// La primera caja decorada dentro de un widget.
BoxDecoration decoracionDe(WidgetTester t, Type tipo) =>
    t
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(tipo),
                matching: find.byType(DecoratedBox),
              ),
            )
            .first
            .decoration
        as BoxDecoration;

Color? colorDelTexto(WidgetTester t, String texto) =>
    t.widget<Text>(find.text(texto)).style?.color ??
    DefaultTextStyle.of(t.element(find.text(texto))).style.color;

void pantalla(WidgetTester t, double ancho, double alto) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(ancho, alto);
  addTearDown(t.view.reset);
}
