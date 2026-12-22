/// Mesa de revisión reutilizable. No sabe nada del proyecto que revisa: la
/// app le llega por `MesaRevision.app` y sus controles, por `secciones`.
library;

export 'sistema.dart';
export 'src/ajustes.dart' show Entrada;
export 'src/controles.dart';
export 'src/dispositivos.dart';
export 'src/mesa.dart' show Entorno, MesaRevision;
export 'src/observador.dart';
export 'src/sistema_simulado.dart';
