import 'package:dev_panel/sistema.dart';
import 'package:flutter/widgets.dart';

import '../datos.dart';

/// Abre las fotos del teléfono. Vacío si se cancela.
Future<List<Foto>> elegirFotos(
  BuildContext context, {
  bool varias = false,
  List<Foto> elegidas = const [],
}) async {
  final rutas = await SistemaDelTelefono.of(context).elegirFotos(
    context,
    varias: varias,
    elegidas: [for (final f in elegidas) f.ruta],
  );
  return [for (final r in rutas) Foto.deRuta(r)];
}

/// Toma una foto. Null si se cancela o no hay permiso.
Future<Foto?> tomarFoto(BuildContext context) async {
  final ruta = await SistemaDelTelefono.of(context).tomarFoto(context);
  return ruta == null ? null : Foto.deRuta(ruta);
}
