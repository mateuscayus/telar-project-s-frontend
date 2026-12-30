import 'package:flutter/material.dart';

import 'datos.dart';
import 'estados.dart';
import 'pantallas/fotos/describir.dart';
import 'pantallas/fotos/elegir.dart';
import 'pantallas/fotos/estilos.dart';
import 'pantallas/fotos/paso.dart';
import 'pantallas/fotos/referencia.dart';
import 'pantallas/perfil/armando.dart';
import 'pantallas/perfil/chat.dart';
import 'pantallas/perfil/fotos.dart';
import 'pantallas/perfil/modo.dart';
import 'pantallas/perfil/vista.dart';
import 'pantallas/perfil/voz.dart';
import 'pantallas/revision/a_mano.dart';
import 'pantallas/revision/inicio.dart';
import 'pantallas/revision/protegido.dart';
import 'pantallas/revision/recortar.dart';
import 'pantallas/revision/riesgos.dart';
import 'piezas/cargando.dart';
import 'piezas/final.dart';
import 'piezas/portada.dart';
import 'rutas.dart';
import 'transiciones.dart';

/// Qué pantalla abre cada ruta, flujo por flujo.
abstract final class Recorridos {
  static final Map<String, WidgetBuilder> pantallas = {
    ..._perfil,
    ..._revision,
    ..._fotos,
  };

  /// Las que no entran desde el costado, porque no son un paso más.
  static const _transiciones = {
    Rutas.perfil: Transicion.disolver,
    Rutas.perfilGuardando: Transicion.disolver,
    Rutas.perfilFotos: Transicion.disolver,
    Rutas.perfilArmando: Transicion.revelar,
    Rutas.perfilVista: Transicion.disolver,
    Rutas.perfilPublicado: Transicion.disolver,
    Rutas.revision: Transicion.disolver,
    Rutas.revisionAnalizando: Transicion.disolver,
    Rutas.revisionRiesgos: Transicion.disolver,
    Rutas.revisionCorrigiendo: Transicion.disolver,
    Rutas.revisionProtegido: Transicion.disolver,
    Rutas.revisionDeNuevo: Transicion.disolver,
    Rutas.revisionPublicado: Transicion.disolver,
    Rutas.fotos: Transicion.disolver,
    Rutas.fotosAnalizando: Transicion.disolver,
    Rutas.fotosEstilos: Transicion.disolver,
    Rutas.fotosEntendiendo: Transicion.disolver,
    Rutas.fotosEntendido: Transicion.disolver,
    Rutas.fotosAplicando: Transicion.disolver,
    Rutas.fotosResultado: Transicion.disolver,
    Rutas.fotosGuardada: Transicion.disolver,
  };

  static Route<Object?>? ruta(RouteSettings ajustes) {
    final construir = pantallas[ajustes.name];
    if (construir == null) return null;
    final transicion = _transiciones[ajustes.name];
    return transicion == null
        ? MaterialPageRoute(settings: ajustes, builder: construir)
        : RutaConTransicion(
            settings: ajustes,
            construir: construir,
            transicion: transicion,
          );
  }

  /// Abrir una pantalla directo la encuentra como si se hubiera llegado a
  /// ella paso a paso.
  static void preparar(String ruta) {
    switch (ruta) {
      case Rutas.perfilTusFotos || Rutas.perfilArmando || Rutas.perfilVista:
        Estados.perfil.fotos = Taller.fotos;
      case Rutas.revisionRiesgos:
        Estados.revision.creditos -= 1;
      case Rutas.revisionProtegido || Rutas.revisionAjustar:
        Estados.revision.corregirConIa();
      case Rutas.fotosTusFotos || Rutas.fotosEnConjunto:
        Estados.fotos.fotos = Pedido.fotos;
      case Rutas.fotosResultado:
        Estados.fotos.aplicar((foto: Foto.mantaClara, recorte: null));
    }
  }

  static void _ir(BuildContext context, String ruta) =>
      Navigator.pushNamed(context, ruta);

  /// Sigue sin dejar la pantalla actual detrás.
  static void _pasar(BuildContext context, String ruta) =>
      Navigator.pushReplacementNamed(context, ruta);

  /// Todavía no hay a dónde ir después de un flujo: vuelve a su portada.
  static void _alComienzo(BuildContext context, String portada) =>
      Navigator.pushNamedAndRemoveUntil(context, portada, (_) => false);

  static final _perfil = <String, WidgetBuilder>{
    Rutas.perfil: (context) => Portada(
      titulo: 'Crea tu\nperfil',
      texto:
          'La IA te hace preguntas sobre tu oficio y arma tu perfil en unos 10 '
          'minutos.',
      foto: Foto.portadaPerfil,
      recorte: const Rect.fromLTWH(0.003, 0.275, 0.667, 0.593),
      alEmpezar: () {
        Estados.perfil = PerfilEnCurso();
        _ir(context, Rutas.perfilModo);
      },
    ),
    Rutas.perfilModo: (_) => const PantallaDeModo(),
    Rutas.perfilVoz: (_) => ConversacionPorVoz(
      guion: Guiones.perfilPorVoz,
      alTerminar: (context) => _pasar(context, Rutas.perfilGuardando),
    ),
    Rutas.perfilChat: (_) => ConversacionPorChat(
      guion: Guiones.perfilPorChat,
      cierre: Guiones.cierreDelPerfil,
      conSaludo: true,
      alTerminar: (context) => _pasar(context, Rutas.perfilGuardando),
    ),
    Rutas.perfilGuardando: (_) => PantallaDeCarga(
      titulo: 'Guardando tus respuestas…',
      alTerminar: (context) => _pasar(context, Rutas.perfilFotos),
    ),
    Rutas.perfilFotos: (_) => const PantallaDeSubirFotos(),
    Rutas.perfilTusFotos: (_) => const PantallaDeTusFotos(),
    Rutas.perfilArmando: (_) => const PantallaArmando(),
    Rutas.perfilVista: (_) => const PantallaDeVista(),
    Rutas.perfilCorregir: (_) {
      void terminar(BuildContext context) => Navigator.pop(context, true);
      return Estados.perfil.modo == Modo.voz
          ? ConversacionPorVoz(
              guion: Guiones.correccion,
              cierre: Guiones.cierreDeLaCorreccion,
              conVolver: true,
              alTerminar: terminar,
            )
          : ConversacionPorChat(
              guion: Guiones.correccion,
              cierre: Guiones.cierreDeLaCorreccion,
              conVolver: true,
              alTerminar: terminar,
            );
    },
    Rutas.perfilPublicado: (context) => PantallaFinal(
      titulo: 'Perfil publicado',
      boton: 'Ver mi perfil',
      alTocar: () => _alComienzo(context, Rutas.perfil),
    ),
  };

  static final _revision = <String, WidgetBuilder>{
    Rutas.revision: (context) => Portada(
      titulo: 'Revisa tu\nperfil',
      texto:
          'Antes de publicar, la IA busca datos que te pongan en riesgo y te '
          'ayuda a corregirlos.',
      foto: Foto.portadaRevision,
      alEmpezar: () {
        Estados.revision = RevisionEnCurso();
        _ir(context, Rutas.revisionInicio);
      },
    ),
    Rutas.revisionInicio: (_) => const PantallaDeInicioDeRevision(),
    Rutas.revisionAnalizando: (_) => PantallaDeCarga(
      titulo: 'Analizando lo que vas a publicar…',
      etiqueta: 'Revisando textos y fotos',
      alTerminar: (context) => _pasar(context, Rutas.revisionRiesgos),
    ),
    Rutas.revisionRiesgos: (_) => const PantallaDeRiesgos(),
    Rutas.revisionCorrigiendo: (_) => PantallaDeCarga(
      titulo: 'Corrigiendo…',
      etiqueta: 'Corrigiendo tus datos',
      alTerminar: (context) {
        Estados.revision
          ..corregirConIa()
          ..creditos -= 1;
        _pasar(context, Rutas.revisionProtegido);
      },
    ),
    Rutas.revisionProtegido: (_) => const PantallaProtegido(),
    Rutas.revisionAMano: (_) => const PantallaAMano(ajustar: false),
    Rutas.revisionAjustar: (_) => const PantallaAMano(ajustar: true),
    Rutas.revisionRecortar: (_) => const PantallaDeRecorte(),
    Rutas.revisionDeNuevo: (_) => PantallaDeCarga(
      titulo: 'Revisando tus cambios…',
      etiqueta: 'Revisando de nuevo',
      alTerminar: (context) => _pasar(context, Rutas.revisionProtegido),
    ),
    Rutas.revisionPublicado: (context) {
      final cierre = Estados.revision.cierre;
      return PantallaFinal(
        titulo: cierre.titulo,
        texto: cierre.texto,
        boton: 'Ver mi perfil',
        alTocar: () => _alComienzo(context, Rutas.revision),
      );
    },
  };

  static final _fotos = <String, WidgetBuilder>{
    Rutas.fotos: (context) => Portada(
      titulo: 'Mejora\ntus fotos',
      texto:
          'Elige un estilo y la IA mejora la luz y el encuadre. Tu foto '
          'original no cambia.',
      foto: Foto.portadaFotos,
      alEmpezar: () {
        Estados.fotos = FotosEnCurso();
        _ir(context, Rutas.fotosElegir);
      },
    ),
    Rutas.fotosElegir: (_) => const PantallaDeElegirFotos(),
    Rutas.fotosTusFotos: (_) => const PantallaDeFotosElegidas(),
    Rutas.fotosEnConjunto: (_) => const PantallaEnConjunto(),
    Rutas.fotosAnalizando: (_) => PantallaDeCarga(
      titulo: 'Revisando tus fotos…',
      etiqueta: 'Revisando la luz y el encuadre',
      alTerminar: (context) => _pasar(context, Rutas.fotosEstilos),
    ),
    Rutas.fotosEstilos: (_) => const PantallaDeEstilos(),
    Rutas.fotosReferencias: (_) => const PantallaDeReferencias(),
    Rutas.fotosTuReferencia: (_) => const PantallaDeTuReferencia(),
    Rutas.fotosDescribir: (_) => const PantallaDeDescribir(),
    Rutas.fotosEntendiendo: (_) => PantallaDeCarga(
      titulo: 'Entendiendo lo que quieres…',
      etiqueta: 'Leyendo tu descripción',
      alTerminar: (context) => _pasar(context, Rutas.fotosEntendido),
    ),
    Rutas.fotosEntendido: (_) => const PantallaDeEntendido(),
    Rutas.fotosPaso: (_) => const PantallaDePaso(),
    Rutas.fotosAplicando: (_) => const PantallaAplicando(),
    Rutas.fotosResultado: (_) => const PantallaDeResultado(),
    Rutas.fotosGuardada: (context) => PantallaFinal(
      titulo: 'Tu foto quedó guardada',
      boton: 'Listo',
      alTocar: () => _alComienzo(context, Rutas.fotos),
    ),
    Rutas.fotosSinCambios: (_) => const PantallaSinCambios(),
  };
}
