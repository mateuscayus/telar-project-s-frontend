import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Deja leer qué barras pide la app con `AnnotatedRegion`, como hace Flutter
/// en un teléfono de verdad.
class LeerBarras extends SingleChildRenderObjectWidget {
  const LeerBarras({super.key, super.child});

  @override
  LectorDeBarras createRenderObject(BuildContext context) => LectorDeBarras();
}

class LectorDeBarras extends RenderRepaintBoundary {
  /// El estilo de la pantalla que está a la vista, en su borde de arriba o de
  /// abajo.
  SystemUiOverlayStyle? estiloEn({required bool arriba}) {
    final capa = layer;
    if (capa is! OffsetLayer || !hasSize) return null;
    return capa.find<SystemUiOverlayStyle>(
      capa.offset + Offset(size.width / 2, arriba ? 1 : size.height - 1),
    );
  }
}
