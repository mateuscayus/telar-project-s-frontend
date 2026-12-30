import 'package:design_system/components/base/tocable.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Una entrada del catálogo: su contenido de arriba abajo, con desplazamiento.
class Hoja extends StatelessWidget {
  const Hoja(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacios.e6),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class Titulo extends StatelessWidget {
  const Titulo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Espacios.e4),
    child: Text(texto, style: Tipografia.titulo22),
  );
}

/// El panel blanco sobre el que Figma muestra las variantes.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children, this.ancho = 402});

  final List<Widget> children;
  final double ancho;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(maxWidth: ancho),
    padding: const EdgeInsets.all(Espacios.e4),
    decoration: BoxDecoration(
      color: Colores.fondoSuperficie,
      borderRadius: BorderRadius.circular(Radios.lg),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacios.e6,
      children: children,
    ),
  );
}

/// Los estados que se pueden dejar quietos, con el nombre que tienen en Figma.
enum Estado {
  normal('Default', {}),
  hover('Hover', {WidgetState.hovered}),
  presionado('Presionado', {WidgetState.pressed}),
  foco('Focus', {WidgetState.focused}),
  deshabilitado('Deshabilitado', {WidgetState.disabled});

  const Estado(this.nombre, this.estados);

  final String nombre;
  final Set<WidgetState> estados;
}

/// Lo mismo en cada estado, uno debajo del otro.
class PorEstado extends StatelessWidget {
  const PorEstado({
    super.key,
    required this.construir,
    this.estados = Estado.values,
    this.ancho = 402,
  });

  final List<Estado> estados;
  final double ancho;

  /// Las variantes; deshabilitadas van sin acción.
  final List<Widget> Function(bool habilitado) construir;

  @override
  Widget build(BuildContext context) => Panel(
    ancho: ancho,
    children: [
      for (final e in estados)
        Rotulo(
          e.nombre,
          EstadosDeMuestra(
            estados: e.estados,
            child: Wrap(
              spacing: Espacios.e6,
              runSpacing: Espacios.e4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: construir(e != Estado.deshabilitado),
            ),
          ),
        ),
    ],
  );
}

/// Una muestra con su nombre encima.
class Rotulo extends StatelessWidget {
  const Rotulo(this.texto, this.child, {super.key});

  final String texto;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Espacios.e2,
    children: [
      Text(
        texto,
        style: Tipografia.cuerpo14.copyWith(color: Colores.textoSecundario),
      ),
      child,
    ],
  );
}

/// Guarda un valor para que la muestra responda al tocarla.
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

void nada() {}
