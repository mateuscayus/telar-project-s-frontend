import 'package:flutter/material.dart';

/// Sin movimiento cuando el teléfono pide reducirlo; si no, el de Flutter.
AnimationStyle? animacion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null;

/// Un modal o una hoja nunca se abre encima de otro.
void unaSolaCapa(BuildContext context) {
  assert(
    ModalRoute.of(context) is! PopupRoute,
    'Una sola capa a la vez: cierra el modal o la hoja antes de abrir otra.',
  );
}
