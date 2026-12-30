import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';

/// Una foto y la parte que se ve de ella. Sin recorte, se ve entera.
typedef Vista = ({Foto foto, Rect? recorte});

/// Las fotos de ejemplo, con lo que dice de ellas el lector de pantalla.
enum Foto {
  artesana('Una artesana con sombrero teje en su telar', 226 / 337),
  manos('Unas manos tejen hilos de colores en el telar', 343 / 185),
  telar('Un telar con una manta a medio tejer'),
  taller2('Canastas con ovillos de lana en el taller', 1, 'taller-2'),
  taller3('Un telar de cintura armado', 1, 'taller-3'),
  mantaOscura('Una manta doblada, con poca luz', 1, 'manta-oscura'),
  mantaClara('Una manta doblada, con buena luz', 1, 'manta-clara'),
  faja('Una faja de colores enrollada'),
  poncho('Un poncho blanco con franjas marrones'),
  catalogoManta('Una manta doblada sobre fondo blanco', 1, 'catalogo-manta'),
  muroValle('Una manta sobre un muro de piedra, en el valle', 1, 'muro-valle'),
  sillaCalida(
    'Una manta doblada sobre una silla, con luz de tarde',
    1,
    'silla-calida',
  ),
  sillaVentana(
    'Una manta colgada en una silla, junto a la ventana',
    1,
    'silla-ventana',
  ),
  linoFlores('Un camino de mesa sobre lino, con flores', 1, 'lino-flores'),
  fondoBlanco('La manta sobre un fondo liso', 1, 'fondo-blanco'),
  fondoBlancoLuz(
    'La manta sobre un fondo liso, con luz pareja',
    1,
    'fondo-blanco-luz',
  ),
  puertaNumero(
    'Una manta colgada en la puerta de una casa',
    1000 / 667,
    'puerta-numero',
  ),
  portadaPerfil('Un tejido color cobre', 572 / 1400, 'portada-perfil'),
  portadaRevision('Madejas de lana azul', 788 / 1400, 'portada-revision'),
  portadaFotos('Un tejido rojo', 788 / 1400, 'portada-fotos'),
  cabeceraFotos('Un telar con una pieza', 1000 / 671, 'cabecera-fotos'),
  cabeceraRevision(
    'La mesa de un taller de tejido',
    1000 / 671,
    'cabecera-revision',
  ),
  estiloCatalogo('Una manta sobre fondo blanco', 2 / 3, 'estilo-catalogo'),
  estiloTaller('Una manta colgada en el taller', 2 / 3, 'estilo-taller'),
  estiloNatural(
    'Una manta sobre un muro, al aire libre',
    2 / 3,
    'estilo-natural',
  ),
  estiloCalido('Una manta sobre una silla, en casa', 2 / 3, 'estilo-calido');

  const Foto(this.descripcion, [this.proporcion = 1, this._archivo]);

  final String descripcion;

  /// Ancho entre alto.
  final double proporcion;
  final String? _archivo;

  String get ruta => 'assets/fotos/${_archivo ?? name}.jpg';

  /// Las que están en las fotos del teléfono simulado.
  static const galeria = [
    telar,
    taller2,
    taller3,
    faja,
    poncho,
    mantaOscura,
    catalogoManta,
    muroValle,
    sillaCalida,
    sillaVentana,
    linoFlores,
    mantaClara,
  ];

  /// La foto de una ruta que devolvió el teléfono.
  static Foto deRuta(String ruta) =>
      values.firstWhere((f) => f.ruta == ruta, orElse: () => mantaOscura);
}

enum TipoDePieza {
  mantas('Mantas'),
  ponchos('Ponchos'),
  fajas('Fajas');

  const TipoDePieza(this.nombre);
  final String nombre;
}

class Pieza {
  const Pieza(this.nombre, this.precio, this.foto, [this.tipo, this.detalle]);

  final String nombre;
  final String precio;
  final Foto foto;
  final TipoDePieza? tipo;
  final String? detalle;
}

/// Lo que dice la IA y lo que contesta la persona.
class Turno {
  const Turno(this.ia, [this.respuesta = '']);

  final String ia;

  /// Lo que se dice por voz. Por chat la escribe la persona.
  final String respuesta;
}

/// El taller de ejemplo. Aquí está todo lo que cuentan los tres flujos de él.
abstract final class Taller {
  static const nombre = 'Taller\nQuispe';
  static const oficio = 'Taller textil';
  static const lugar = 'Ayacucho';
  static const resumen = 'Mantas, ponchos y fajas de alpaca, tejidos a mano.';

  static const historia = 'Hecho en telar de cintura';
  static const biografia =
      'Aprendí a tejer de mis padres en Ayacucho. Hoy tiño la lana con '
      'cochinilla y nogal, como lo hacía mi familia.';
  static const biografiaCorregida =
      'Aprendí a tejer de mis padres en Ayacucho. Tiño la lana con plantas de '
      'mi chacra y cochinilla, como lo hacía mi familia.';
  static const tecnicas = [
    'Telar de cintura',
    'Tintes naturales',
    'Lana de alpaca',
  ];

  static const fotos = [Foto.telar, Foto.taller2, Foto.taller3];

  static const destacadas = [
    Pieza(
      'Manta Rombos',
      'S/ 480',
      Foto.sillaCalida,
      TipoDePieza.mantas,
      'Pieza única · 3 semanas',
    ),
    Pieza(
      'Manta Valle',
      'S/ 460',
      Foto.muroValle,
      TipoDePieza.mantas,
      'Pieza única · 3 semanas',
    ),
    Pieza(
      'Poncho Natural',
      'S/ 360',
      Foto.poncho,
      TipoDePieza.ponchos,
      'Pieza única · 2 semanas',
    ),
  ];

  static const piezas = [
    Pieza('Manta Rombos', 'S/ 480', Foto.catalogoManta, TipoDePieza.mantas),
    Pieza('Faja Arcoíris', 'S/ 90', Foto.faja, TipoDePieza.fajas),
    Pieza('Poncho Natural', 'S/ 360', Foto.poncho, TipoDePieza.ponchos),
    Pieza('Camino de mesa', 'S/ 190', Foto.linoFlores),
    Pieza('Manta Achiote', 'S/ 520', Foto.sillaVentana, TipoDePieza.mantas),
    Pieza('Manta Valle', 'S/ 460', Foto.mantaClara, TipoDePieza.mantas),
  ];
}

/// Las conversaciones con la IA.
abstract final class Guiones {
  static const perfilPorVoz = [
    Turno(
      '¿Cómo aprendiste tu oficio?',
      'Aprendí con mi mamá, desde que era niño.',
    ),
    Turno(
      '¡Qué bonito que aprendiste con tu familia! ¿Cómo aprendiste a teñir la '
          'lana?',
      'Tiño con cochinilla y plantas de mi zona.',
    ),
    Turno(
      'Teñir con cochinilla y plantas le da mucho valor a tus piezas. ¿Cuánto '
          'tiempo te toma tejer una manta?',
      'Unas tres semanas, porque yo mismo tiño la lana.',
    ),
  ];

  static const perfilPorChat = [
    Turno('¿Qué técnicas usas en tu taller?'),
    Turno(
      '¡Qué bonito! El telar de cintura es una técnica muy valorada. ¿Quién te '
      'enseñó a tejer así?',
    ),
    Turno(
      'Qué lindo que sea una tradición de familia. ¿Cuánto tiempo te toma '
      'tejer una manta?',
    ),
  ];
  static const cierreDelPerfil =
      '¡Gracias, Julián! Ya tengo todo para armar tu perfil.';

  static const correccion = [
    Turno(
      '¿Qué te gustaría cambiar de tu perfil?',
      'Que mi historia diga que tiño con plantas de mi chacra.',
    ),
  ];
  static const cierreDeLaCorreccion =
      '¡Listo! Actualicé tu historia. Mírala de nuevo.';
}

/// Los datos del perfil que ponen en riesgo a la persona.
abstract final class Riesgos {
  static const historia =
      'Aprendí de mis padres en nuestra casa de Jr. Lima 245, Huamanga, donde '
      'hasta hoy tengo mi taller.';
  static const historiaDeLaIa =
      'Aprendí de mis padres en Huamanga, donde hasta hoy tengo mi taller.';
  static const contacto = '987 654 321';
  static const contactoDeLaIa = 'Solo mensajes dentro de Telar';

  static const foto = Foto.puertaNumero;

  /// Lo que se ve de la foto antes y después de recortarla.
  static const encuadre = Rect.fromLTWH(0, 0, 1, 0.61);
  static const encuadreDeLaIa = Rect.fromLTWH(0.01, 0.16, 0.8, 0.488);

  /// Dónde está el número de la casa en la foto.
  static const numero = Rect.fromLTWH(0.81, 0.012, 0.136, 0.144);
}

/// Los estilos que propone la IA para las fotos.
enum Estilo {
  catalogo(
    'Catálogo',
    'Fondo blanco y luz pareja. Para vender en línea.',
    Foto.estiloCatalogo,
    Foto.catalogoManta,
    0.153,
    Colores.fondoSuperficie,
  ),
  taller(
    'En tu taller',
    'Tu pieza en el lugar donde nace. Para contar tu oficio.',
    Foto.estiloTaller,
    Foto.telar,
    0.06,
    Color(0xFF2A1E17),
  ),
  natural(
    'Natural',
    'Aire libre y luz de día. Para mostrar de dónde viene.',
    Foto.estiloNatural,
    Foto.muroValle,
    0.245,
    Color(0xFF262C1C),
  ),
  calido(
    'Cálido',
    'En una casa, con luz de tarde. Para imaginarla en el hogar.',
    Foto.estiloCalido,
    Foto.sillaCalida,
    0.147,
    Color(0xFF3D1D0C),
  );

  const Estilo(
    this.nombre,
    this.descripcion,
    this.muestra,
    this.resultado,
    this._desde,
    this.fondo,
  );

  final String nombre;
  final String descripcion;

  /// La foto que lo presenta.
  final Foto muestra;

  /// Cómo queda la pieza con este estilo.
  final Foto resultado;
  final double _desde;

  /// En qué color se pierde la muestra hacia abajo. Sale de la propia foto,
  /// así parece que continúa.
  final Color fondo;

  /// La parte cuadrada de la muestra, para verla de referencia.
  Rect get cuadro => Rect.fromLTWH(0, _desde, 1, 2 / 3);
}

/// Lo que se le pide a la IA al mejorar las fotos.
abstract final class Pedido {
  static const pieza = Foto.mantaOscura;
  static const fotos = [Foto.mantaOscura, Foto.faja, Foto.poncho];

  /// La pieza derecha y centrada, si solo se corrige el encuadre.
  static const encuadre = Rect.fromLTWH(0.14, 0.16, 0.72, 0.72);

  static const referencias = [Foto.linoFlores, Foto.sillaVentana];

  static const descripcion =
      'Quiero un fondo blanco y luz clara, que se noten bien los colores de la '
      'lana.';

  static const entendido =
      'Fondo blanco liso, luz suave y pareja, y colores fieles a la lana.';
}
