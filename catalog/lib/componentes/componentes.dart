import 'package:widgetbook/widgetbook.dart';

import 'campos.dart';
import 'controles.dart';
import 'mensajes.dart';
import 'navegacion.dart';

/// Los componentes, en el orden de Figma. Cada uno muestra sus variantes con
/// los estados quietos y un ejemplo que responde.
final componentes = WidgetbookFolder(
  name: 'Componentes',
  children: [...controles, ...campos, ...navegacion, ...mensajes],
);
