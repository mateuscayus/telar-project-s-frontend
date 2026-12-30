import '../../datos.dart';
import '../../estados.dart';

/// Un cambio que la IA propone hacerle a la foto. Se acepta o se salta.
class Paso {
  const Paso({
    required this.nombre,
    required this.titulo,
    required this.texto,
    required this.boton,
    required this.cargando,
    required this.resultado,
    this.pedido,
    this.seguir,
  });

  final String nombre;
  final String titulo;
  final String texto;
  final String boton;

  /// Lo que se lee mientras se aplica.
  final String cargando;

  /// La parte de la descripción que atiende.
  final String? pedido;

  /// El botón para pasar al siguiente. Null: es el último.
  final String? seguir;

  /// Cómo queda la foto, según lo que ya se hizo.
  final Vista Function(FotosEnCurso fotos) resultado;

  static List<Paso> de(FotosEnCurso fotos) =>
      fotos.guia == Guia.descripcion ? _porDescripcion : _porReferencia;

  static final _porReferencia = [
    Paso(
      nombre: 'Iluminación',
      titulo: 'Mejoremos la iluminación',
      texto:
          'Ajustaremos la luz para que los colores y detalles de tu pieza se '
          'aprecien mejor.',
      boton: 'Mejorar iluminación',
      cargando: 'Mejorando la iluminación…',
      seguir: 'Seguir con el encuadre',
      resultado: (_) => _entera(Foto.mantaClara),
    ),
    Paso(
      nombre: 'Encuadre',
      titulo: 'Mejoremos el encuadre',
      texto:
          'Ajustaremos la posición de tu pieza para que se vea derecha, '
          'centrada y con mayor claridad.',
      boton: 'Mejorar encuadre',
      cargando: 'Mejorando el encuadre…',
      resultado: (fotos) => fotos.hechos.isEmpty
          ? (foto: Pedido.pieza, recorte: Pedido.encuadre)
          : _entera(
              fotos.guia == Guia.estilo
                  ? fotos.estilo.resultado
                  : fotos.referencia,
            ),
    ),
  ];

  static final _porDescripcion = [
    Paso(
      nombre: 'Fondo blanco',
      titulo: 'Fondo blanco',
      texto: 'Mencionaste que quieres un fondo blanco liso. Empecemos por ahí.',
      boton: 'Cambiar el fondo',
      cargando: 'Cambiando el fondo…',
      pedido: 'fondo blanco liso',
      seguir: 'Seguir con la luz',
      resultado: (_) => _entera(Foto.fondoBlanco),
    ),
    Paso(
      nombre: 'Luz suave',
      titulo: 'Luz suave',
      texto: 'También pediste una luz suave y pareja. Vamos con eso.',
      boton: 'Suavizar la luz',
      cargando: 'Mejorando la iluminación…',
      pedido: 'luz suave y pareja',
      seguir: 'Seguir con los colores',
      resultado: (fotos) =>
          _entera(fotos.hechos.isEmpty ? Foto.mantaClara : Foto.fondoBlancoLuz),
    ),
    Paso(
      nombre: 'Colores fieles',
      titulo: 'Colores fieles',
      texto: 'Por último, quieres que los colores se vean fieles a la lana.',
      boton: 'Ajustar los colores',
      cargando: 'Ajustando los colores…',
      pedido: 'colores fieles a la lana',
      resultado: (_) => _entera(Foto.catalogoManta),
    ),
  ];

  static Vista _entera(Foto foto) => (foto: foto, recorte: null);
}
