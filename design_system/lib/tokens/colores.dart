import 'dart:ui';

import 'primitivos.dart';

/// Los colores por su uso. Es lo único de color que usan las pantallas y los
/// componentes.
///
/// Los estados nunca van solo con color: siempre con ícono y texto.
abstract final class Colores {
  // Fondos.

  /// Fondo crema de toda pantalla.
  static const fondoBase = Primitivos.lino50;

  /// Lo que se toca: campos, opciones y tarjetas.
  static const fondoSuperficie = Primitivos.lino0;
  static const fondoHundido = Primitivos.lino100;
  static const fondoInverso = Primitivos.lino900;

  /// El botón principal.
  static const fondoAccion = Primitivos.lino900;
  static const fondoAccionPresionado = Primitivos.lino700;

  /// Igual al fondo de la pantalla, a propósito.
  static const fondoDeshabilitado = Primitivos.lino50;

  /// Detrás de modales y hojas inferiores.
  static const fondoVelo = Primitivos.velo60;
  static const fondoError = Primitivos.terracota100;
  static const fondoExito = Primitivos.oliva100;
  static const fondoAdvertencia = Primitivos.ocre100;

  /// Lo que hace la IA. Siempre con texto oscuro encima.
  static const fondoAcento = Primitivos.achiote200;
  static const fondoAcentoSuave = Primitivos.achiote100;
  static const fondoAccionHover = Primitivos.lino800;
  static const fondoSuperficieHover = Primitivos.lino50;
  static const fondoPeligro = Primitivos.terracota700;
  static const fondoPeligroHover = Primitivos.terracota800;
  static const fondoPeligroPresionado = Primitivos.terracota900;

  /// Lo destacado y de valor, como una pieza certificada.
  static const fondoDestacado = Primitivos.airampo100;
  static const fondoErrorFuerte = Primitivos.terracotaVivo;
  static const fondoExitoFuerte = Primitivos.oliva700;
  static const fondoHundidoHover = Primitivos.lino200;
  static const fondoIndicador = Primitivos.lino300;
  static const fondoHundidoPresionado = Primitivos.lino300;

  // Textos.
  static const textoPrincipal = Primitivos.lino900;
  static const textoSecundario = Primitivos.lino700;

  /// El más claro permitido.
  static const textoTerciario = Primitivos.lino600;
  static const textoInverso = Primitivos.lino50;
  static const textoDeshabilitado = Primitivos.lino600;
  static const textoError = Primitivos.terracota700;
  static const textoExito = Primitivos.oliva700;
  static const textoAdvertencia = Primitivos.ocre700;
  static const textoAcento = Primitivos.achiote900;
  static const textoDestacado = Primitivos.airampo700;

  // Bordes.

  /// Contorno de campos y controles.
  static const bordeControl = Primitivos.lino500;

  /// Solo divisores y adorno: no llega a 3:1.
  static const bordeSutil = Primitivos.lino200;
  static const bordeFuerte = Primitivos.lino900;
  static const bordeError = Primitivos.terracotaVivo;

  /// De 2 de grosor, en todos los controles.
  static const bordeFoco = Primitivos.achioteVivo;

  // Íconos.
  static const iconoPrincipal = Primitivos.lino900;
  static const iconoSecundario = Primitivos.lino700;
  static const iconoInverso = Primitivos.lino50;
  static const iconoDeshabilitado = Primitivos.lino600;
  static const iconoError = Primitivos.terracota700;
  static const iconoExito = Primitivos.oliva700;
  static const iconoAdvertencia = Primitivos.ocre700;
  static const iconoAcento = Primitivos.achiote900;
  static const iconoDestacado = Primitivos.airampo700;
  static const iconoExitoMedio = Primitivos.oliva500;
  static const iconoErrorMedio = Primitivos.terracota500;

  /// Todos por grupo, con el nombre que tienen en Figma.
  static const grupos = <String, Map<String, Color>>{
    'Fondos': {
      'fondo/base': fondoBase,
      'fondo/superficie': fondoSuperficie,
      'fondo/hundido': fondoHundido,
      'fondo/inverso': fondoInverso,
      'fondo/accion': fondoAccion,
      'fondo/accion-presionado': fondoAccionPresionado,
      'fondo/deshabilitado': fondoDeshabilitado,
      'fondo/velo': fondoVelo,
      'fondo/error': fondoError,
      'fondo/exito': fondoExito,
      'fondo/advertencia': fondoAdvertencia,
      'fondo/acento': fondoAcento,
      'fondo/acento-suave': fondoAcentoSuave,
      'fondo/accion-hover': fondoAccionHover,
      'fondo/superficie-hover': fondoSuperficieHover,
      'fondo/peligro': fondoPeligro,
      'fondo/peligro-hover': fondoPeligroHover,
      'fondo/peligro-presionado': fondoPeligroPresionado,
      'fondo/destacado': fondoDestacado,
      'fondo/error-fuerte': fondoErrorFuerte,
      'fondo/exito-fuerte': fondoExitoFuerte,
      'fondo/hundido-hover': fondoHundidoHover,
      'fondo/indicador': fondoIndicador,
      'fondo/hundido-presionado': fondoHundidoPresionado,
    },
    'Textos': {
      'texto/principal': textoPrincipal,
      'texto/secundario': textoSecundario,
      'texto/terciario': textoTerciario,
      'texto/inverso': textoInverso,
      'texto/deshabilitado': textoDeshabilitado,
      'texto/error': textoError,
      'texto/exito': textoExito,
      'texto/advertencia': textoAdvertencia,
      'texto/acento': textoAcento,
      'texto/destacado': textoDestacado,
    },
    'Bordes': {
      'borde/control': bordeControl,
      'borde/sutil': bordeSutil,
      'borde/fuerte': bordeFuerte,
      'borde/error': bordeError,
      'borde/foco': bordeFoco,
    },
    'Íconos': {
      'icono/principal': iconoPrincipal,
      'icono/secundario': iconoSecundario,
      'icono/inverso': iconoInverso,
      'icono/deshabilitado': iconoDeshabilitado,
      'icono/error': iconoError,
      'icono/exito': iconoExito,
      'icono/advertencia': iconoAdvertencia,
      'icono/acento': iconoAcento,
      'icono/destacado': iconoDestacado,
      'icono/exito-medio': iconoExitoMedio,
      'icono/error-medio': iconoErrorMedio,
    },
  };
}
