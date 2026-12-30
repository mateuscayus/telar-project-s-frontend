import 'package:flutter/widgets.dart';

import 'datos.dart';
import 'rutas.dart';

/// Los recorridos del prototipo.
enum Flujo {
  perfil('Crea tu perfil', Rutas.perfil),
  revision('Revisa tu perfil', Rutas.revision, oculto: true),
  fotos('Mejora tus fotos', Rutas.fotos);

  const Flujo(this.nombre, this.portada, {this.oculto = false});

  final String nombre;

  /// Está hecho, pero no se ofrece ni se abre desde la dirección.
  final bool oculto;

  /// La ruta donde empieza. Las demás suyas llevan el mismo comienzo.
  final String portada;

  static Flujo? deRuta(String ruta) {
    for (final f in values) {
      if (ruta == f.portada || ruta.startsWith('${f.portada}-')) return f;
    }
    return null;
  }
}

/// Cómo se habla con la IA.
enum Modo { voz, chat }

/// Lo que se elige al crear el perfil.
class PerfilEnCurso {
  Modo modo = Modo.voz;
  List<Foto> fotos = [];
  bool corregido = false;

  int get creditos => corregido ? 9 : 10;
}

/// Los tres datos que la revisión encuentra en el perfil.
enum Dato { historia, contacto, foto }

/// Lo que se cambia al revisar el perfil.
class RevisionEnCurso {
  /// Si los cambios los hizo la IA o la persona.
  bool conIa = false;

  /// Si la IA miró lo último que se cambió.
  bool revisado = false;
  int creditos = 10;

  /// Lo que escribió la persona. Vacío: todavía no lo cambió.
  final textos = {Dato.historia: '', Dato.contacto: ''};

  /// La foto nueva y su encuadre. Null: sigue la original.
  Vista? foto;

  bool get fotoCambiada => foto != null && foto!.foto != Riesgos.foto;

  bool corregido(Dato dato) =>
      dato == Dato.foto ? foto != null : textos[dato]!.trim().isNotEmpty;

  int get pendientes => Dato.values.where((d) => !corregido(d)).length;

  /// Lo que se le dice a la persona al publicar.
  ({String titulo, String texto}) get cierre => revisado
      ? (
          titulo: 'Tu perfil ya es más seguro',
          texto:
              'Lo publicamos sin datos que te pongan en riesgo. Puedes '
              'revisarlo cuando quieras desde Ajustes.',
        )
      : (
          titulo: 'Tu perfil está publicado',
          texto: pendientes == Dato.values.length
              ? 'Lo publicaste sin revisión. Puedes revisarlo por seguridad '
                    'cuando quieras desde Ajustes.'
              : 'Lo publicaste con tus correcciones. Puedes revisarlo con la '
                    'IA cuando quieras desde Ajustes.',
        );

  /// Deja los tres cambios como los hace la IA.
  void corregirConIa() {
    conIa = revisado = true;
    textos[Dato.historia] = Riesgos.historiaDeLaIa;
    textos[Dato.contacto] = Riesgos.contactoDeLaIa;
    foto = fotoDeLaIa;
  }

  static const fotoDeLaIa = (
    foto: Riesgos.foto,
    recorte: Riesgos.encuadreDeLaIa,
  );
}

/// Qué guía a la IA para mejorar las fotos.
enum Guia { estilo, referencia, descripcion }

/// Lo que se elige al mejorar las fotos, y cómo va quedando la pieza.
class FotosEnCurso {
  List<Foto> fotos = [Pedido.pieza];
  int creditos = 10;

  Guia guia = Guia.estilo;
  Estilo estilo = Estilo.catalogo;
  Foto referencia = Pedido.referencias.first;
  String descripcion = '';

  /// Desde 0.
  int paso = 0;

  /// Los pasos que sí se hicieron. El resto se saltó.
  final hechos = <int>{};

  Vista antes = original;
  Vista ahora = original;

  static const original = (foto: Pedido.pieza, recorte: null);

  /// Vuelve al primer paso con la foto original. Los créditos no se devuelven.
  void empezarPasos(Guia con) {
    guia = con;
    paso = 0;
    hechos.clear();
    antes = ahora = original;
  }

  void aplicar(Vista resultado) {
    antes = ahora;
    ahora = resultado;
    hechos.add(paso);
    creditos--;
  }
}

/// Los recorridos y lo que lleva elegido cada uno.
abstract final class Estados {
  static final flujo = ValueNotifier(Flujo.perfil);

  static var perfil = PerfilEnCurso();
  static var revision = RevisionEnCurso();
  static var fotos = FotosEnCurso();

  /// Sube cada vez que se pide empezar de nuevo.
  static final reinicios = ValueNotifier(0);

  static void reiniciar() => reinicios.value++;

  /// Olvida lo que se había elegido en los tres.
  static void limpiar() {
    perfil = PerfilEnCurso();
    revision = RevisionEnCurso();
    fotos = FotosEnCurso();
  }
}
