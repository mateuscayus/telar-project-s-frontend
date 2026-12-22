import 'package:flutter/material.dart';

import 'dispositivos.dart';

/// Aspecto del panel. Es una herramienta de revisión: a propósito no usa el
/// design system del proyecto, para que nunca se confunda con la app.
abstract final class AspectoDelPanel {
  static const fondo = Color(0xFF1B1B1D);
  static const relleno = Color(0xFF2C2C2F);
  static const borde = Color(0xFF48484C);
  static const texto = Color(0xFFF5F5F5);
  static const suave = Color(0xFFB4B4BA);
  static const elegido = Color(0xFF2F6FED);
}

/// Una opción de una lista: su nombre, si está elegida y qué hace.
typedef Opcion = ({String nombre, bool elegida, VoidCallback elegir});

class SeccionVisual extends StatelessWidget {
  const SeccionVisual({
    super.key,
    required this.titulo,
    required this.children,
  });

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            titulo,
            style: const TextStyle(
              color: AspectoDelPanel.texto,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...children,
      ],
    ),
  );
}

class Nota extends StatelessWidget {
  const Nota(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(color: AspectoDelPanel.suave, fontSize: 12),
  );
}

/// Opciones con su etiqueta arriba: hasta tres en una fila; más, de a dos.
class Opciones extends StatelessWidget {
  const Opciones({
    super.key,
    this.etiqueta,
    required this.opciones,
    this.habilitado = true,
  });

  final String? etiqueta;
  final List<Opcion> opciones;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (etiqueta != null) Nota(etiqueta!),
        Cuadricula(
          columnas: opciones.length <= 3 ? opciones.length : 2,
          children: [
            for (final o in opciones)
              BotonDelPanel(
                elegido: o.elegida,
                alTocar: habilitado ? o.elegir : null,
                child: Center(
                  child: Text(o.nombre, textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Filas de [columnas] piezas del mismo ancho, y del mismo alto en cada fila.
class Cuadricula extends StatelessWidget {
  const Cuadricula({super.key, required this.columnas, required this.children});

  final int columnas;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      for (var i = 0; i < children.length; i += columnas)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              for (var j = i; j < i + columnas; j++)
                Expanded(
                  child: j < children.length
                      ? children[j]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

/// Un equipo de la lista: el logo de su sistema, el nombre y la medida.
class BotonDeDispositivo extends StatelessWidget {
  const BotonDeDispositivo(
    this.dispositivo, {
    super.key,
    required this.elegido,
    required this.alTocar,
  });

  final Dispositivo dispositivo;
  final bool elegido;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = dispositivo.pantallas.values.first.vertical;
    return BotonDelPanel(
      elegido: elegido,
      alTocar: alTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (dispositivo.plataforma) {
              Plataforma.ios => Icons.apple,
              Plataforma.android => Icons.android,
            },
            size: 20,
            color: AspectoDelPanel.texto,
            semanticLabel: dispositivo.plataforma.nombre,
          ),
          const SizedBox(height: 8),
          Text(dispositivo.nombre),
          Text(
            '${p.ancho.round()} × ${p.alto.round()}',
            style: TextStyle(
              fontSize: 12,
              color: elegido ? null : AspectoDelPanel.suave,
            ),
          ),
        ],
      ),
    );
  }
}

class BotonDelPanel extends StatelessWidget {
  const BotonDelPanel({
    super.key,
    this.elegido = false,
    required this.alTocar,
    required this.child,
  });

  final Widget child;
  final bool elegido;

  /// Null: apagado.
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: elegido,
    enabled: alTocar != null,
    child: Opacity(
      opacity: alTocar == null ? 0.4 : 1,
      child: Material(
        color: elegido ? AspectoDelPanel.elegido : AspectoDelPanel.relleno,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                  color: AspectoDelPanel.texto,
                  fontSize: 13,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
