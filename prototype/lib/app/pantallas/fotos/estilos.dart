import 'dart:math' as math;
import 'dart:ui' show ImageFilter, TileMode;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/botones.dart';
import '../../piezas/esperas.dart';
import '../../piezas/imagen.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/velo.dart';
import '../../rutas.dart';

/// Elegir un estilo: se pasa de uno a otro deslizando o tocando los lados.
class PantallaDeEstilos extends StatefulWidget {
  const PantallaDeEstilos({super.key});

  @override
  State<PantallaDeEstilos> createState() => _PantallaDeEstilosState();
}

class _PantallaDeEstilosState extends State<PantallaDeEstilos>
    with TickerProviderStateMixin, ConEsperas {
  static const _estilos = Estilo.values;

  /// Cuánto de cada lado pasa al estilo vecino.
  static const double _borde = 110;

  /// Lo que mide de alto la foto por cada punto de ancho.
  static const double _altoDeFoto = 651 / 402;

  /// Hasta dónde baja la foto, según el alto de la pantalla. Con la letra
  /// agrandada, en una pantalla ancha, el texto necesita más.
  static const double _hastaDonde = 0.75;
  static const double _hastaDondeConLetra = 0.5;
  static const double _tironParaPasar = 0.2;
  static const double _velocidadParaPasar = 300;

  /// En qué estilo está. Con decimales, a medio camino entre dos.
  late final _lugar = AnimationController.unbounded(
    vsync: this,
    value: Estados.fotos.estilo.index.toDouble(),
  )..addListener(() => setState(() {}));
  late final _mano = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  /// Dónde se quedó antes de empezar a deslizar.
  late int _actual = _lugar.value.round();

  Estilo get _estilo => _estilos[_actual];
  bool get _oscuro => _estilo != Estilo.catalogo;

  @override
  void initState() {
    super.initState();
    // Si en 5 segundos no pasó nada, una mano muestra que se puede deslizar.
    esperar(5000, () => _mano.repeat(count: 2));
  }

  @override
  void dispose() {
    _lugar.dispose();
    _mano.dispose();
    super.dispose();
  }

  void _guardarMano() {
    olvidarEsperas();
    _mano.reset();
  }

  void _irA(int cual) {
    _guardarMano();
    final llega = cual.clamp(0, _estilos.length - 1);
    final quieto = MediaQuery.disableAnimationsOf(context);
    setState(() => _actual = llega);
    if (quieto) {
      _lugar.value = llega.toDouble();
    } else if (llega == cual) {
      _lugar.animateTo(
        llega.toDouble(),
        duration: Durations.medium2,
        curve: Curves.easeOut,
      );
    } else {
      // No hay más: se asoma un poco y vuelve.
      _lugar
          .animateTo(
            llega + (cual - llega) * 0.06,
            duration: Durations.short3,
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (mounted) {
              _lugar.animateTo(
                llega.toDouble(),
                duration: Durations.short4,
                curve: Curves.easeOut,
              );
            }
          });
    }
  }

  void _arrastrar(double cuanto) {
    _guardarMano();
    final fuera = _lugar.value < 0 || _lugar.value > _estilos.length - 1;
    _lugar.value -= fuera ? cuanto * 0.3 : cuanto;
  }

  void _soltar(double velocidad) {
    final tiron = _lugar.value - _actual;
    final pasa =
        tiron.abs() > _tironParaPasar || velocidad.abs() > _velocidadParaPasar;
    _irA(
      (pasa ? _actual + tiron.sign.toInt() : _actual).clamp(
        0,
        _estilos.length - 1,
      ),
    );
  }

  Future<void> _otraIdea() async {
    _guardarMano();
    final ruta = await mostrarBottomSheet<String>(
      context,
      (hoja) => BottomSheetTelar(
        titulo: '¿Cómo quieres mostrarnos tu idea?',
        conCerrar: false,
        contenido: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacios.e3,
          children: [
            _Opcion(
              icono: Iconos.editar,
              texto: 'Describir lo que quiero',
              alTocar: () => Navigator.pop(hoja, Rutas.fotosDescribir),
            ),
            _Opcion(
              icono: Iconos.camara,
              texto: 'Subir una referencia',
              alTocar: () => Navigator.pop(hoja, Rutas.fotosReferencias),
            ),
            Boton(
              texto: 'Volver a los estilos',
              tipo: TipoDeBoton.secundario,
              alTocar: () => Navigator.pop(hoja),
            ),
          ],
        ),
      ),
    );
    if (ruta != null && mounted) Navigator.pushNamed(context, ruta);
  }

  void _usar() {
    _guardarMano();
    Estados.fotos
      ..estilo = _estilo
      ..empezarPasos(Guia.estilo);
    Navigator.pushNamed(context, Rutas.fotosPaso);
  }

  @override
  Widget build(BuildContext context) => Barras(
    arribaClara: _oscuro,
    abajoClara: _oscuro,
    child: Scaffold(
      backgroundColor: _fondo,
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _irA(_actual - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _irA(_actual + 1),
        },
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(builder: (_, caja) => _cuerpo(caja.biggest)),
        ),
      ),
    ),
  );

  /// Lo que se mezcla con el estilo vecino al deslizar.
  T _entre<T>(T Function(Estilo) de, T? Function(T?, T?, double) mezclar) {
    final lugar = _lugar.value.clamp(0.0, _estilos.length - 1.0);
    return mezclar(
      de(_estilos[lugar.floor()]),
      de(_estilos[lugar.ceil()]),
      lugar - lugar.floor(),
    )!;
  }

  Color get _fondo => _entre((e) => e.fondo, Color.lerp);

  Widget _cuerpo(Size caja) {
    final ancho = caja.width;
    final conLetra = letraAgrandada(context);
    final hasta = conLetra && ancho > caja.height
        ? _hastaDondeConLetra
        : _hastaDonde;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (t) {
        final x = t.localPosition.dx;
        if (x < _borde) _irA(_actual - 1);
        if (x > ancho - _borde) _irA(_actual + 1);
      },
      onHorizontalDragUpdate: (d) => _arrastrar(d.delta.dx / ancho),
      onHorizontalDragEnd: (d) => _soltar(d.velocity.pixelsPerSecond.dx),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            // Con la letra agrandada la pregunta ocupa más: la foto baja para
            // que no le quede debajo.
            top: conLetra ? Espacios.e6 * 2 : 0,
            height: math.min(ancho * _altoDeFoto, caja.height * hasta),
            child: _fotos(),
          ),
          _panel(),
        ],
      ),
    );
  }

  Widget _fotos() => ClipRect(
    child: Stack(
      fit: StackFit.expand,
      children: [
        for (final e in _estilos)
          if ((e.index - _lugar.value).abs() < 1)
            FractionalTranslation(
              translation: Offset(e.index - _lugar.value, 0),
              child: _Muestra(e, decorativa: e != _estilo),
            ),
        // La foto termina ya hecha fondo, esté donde esté el texto.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: _fundido,
          child: Velo(color: _fondo, suave: true),
        ),
      ],
    ),
  );

  /// La pregunta arriba y, abajo, el estilo con sus botones.
  Widget _panel() {
    final color = _entre(
      (e) =>
          e == Estilo.catalogo ? Colores.textoPrincipal : Colores.textoInverso,
      Color.lerp,
    );
    final pregunta = Semantics(
      header: true,
      child: Text(
        '¿Cómo quieres que se vean tus fotos?',
        textAlign: TextAlign.center,
        style: Tipografia.cuerpo16Fuerte.copyWith(color: color),
      ),
    );
    final estilo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacios.e2,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          value: '${_actual + 1} de ${_estilos.length}',
          increasedValue: '${math.min(_actual + 2, _estilos.length)}',
          decreasedValue: '${math.max(_actual, 1)}',
          onIncrease: () => _irA(_actual + 1),
          onDecrease: () => _irA(_actual - 1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e1,
            children: [
              Text(
                _estilo.nombre,
                textAlign: TextAlign.center,
                style: Tipografia.titulo26.copyWith(color: color),
              ),
              Text(
                _estilo.descripcion,
                textAlign: TextAlign.center,
                style: Tipografia.cuerpo16.copyWith(color: color),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espacios.e1),
        GrupoDeAcciones([
          Boton(
            texto: 'Usar este estilo',
            tipo: _oscuro ? TipoDeBoton.secundario : TipoDeBoton.principal,
            alTocar: _usar,
          ),
          _oscuro
              ? BotonContorno(
                  texto: 'Tengo otra idea',
                  velado: true,
                  alTocar: _otraIdea,
                )
              : Boton(
                  texto: 'Tengo otra idea',
                  tipo: TipoDeBoton.secundario,
                  alTocar: _otraIdea,
                ),
        ]),
      ],
    );
    return LayoutBuilder(
      builder: (_, caja) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: caja.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (_oscuro)
                    // Baja un poco más que la pregunta, para irse de a poco.
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: -Espacios.e8,
                      child: Velo(
                        haciaArriba: true,
                        suave: true,
                        hasta: 0.6,
                        color: Colores.fondoVelo,
                      ),
                    ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: Espacios.e2,
                        bottom: Espacios.e8 + Espacios.e6,
                      ),
                      child: Columna(child: pregunta),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Mano(_mano),
                  SizedBox(
                    height: _fundido,
                    child: Velo(color: _fondo, suave: true),
                  ),
                  ColoredBox(
                    color: _fondo,
                    child: SafeArea(
                      top: false,
                      minimum: const EdgeInsets.only(bottom: Espacios.e4),
                      child: Columna(child: estilo),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lo que tarda la foto en perderse en el fondo, antes del nombre.
  static const double _fundido = 180;
}

/// La foto de un estilo. Donde sobra ancho se ve la pieza entera, al medio, y
/// los bordes de la foto siguen hacia los lados.
class _Muestra extends StatelessWidget {
  const _Muestra(this.estilo, {required this.decorativa});

  final Estilo estilo;
  final bool decorativa;

  /// Qué parte de la foto se estira hacia cada lado.
  static const double _tira = 0.04;
  static const double _desenfoque = 48;

  /// Cuánto de la foto, en cada lado, se mezcla con su continuación. Sobre
  /// blanco casi no hace falta, y así no se pierden los flecos.
  double get _mezcla => estilo == Estilo.catalogo ? 0.04 : 0.15;

  /// Lo que la máscara sobresale de la foto, para que no quede una línea.
  static const double _sobra = 2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, caja) {
      final lado = caja.maxHeight;
      if (caja.maxWidth <= lado) {
        return Imagen(estilo.muestra, decorativa: decorativa);
      }
      final libre = (caja.maxWidth - lado) / 2;
      final hastaLaMezcla = libre + lado * _mezcla;
      return Stack(
        children: [
          for (final izquierda in [true, false])
            Positioned(
              left: izquierda ? 0 : null,
              right: izquierda ? null : 0,
              top: 0,
              bottom: 0,
              width: hastaLaMezcla,
              child: _continuacion(izquierda, hastaLaMezcla, lado),
            ),
          Positioned(
            left: libre - _sobra,
            width: lado + _sobra * 2,
            top: 0,
            bottom: 0,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (area) => LinearGradient(
                colors: const [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [0, _mezcla, 1 - _mezcla, 1],
              ).createShader(area),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _sobra),
                child: Imagen(
                  estilo.muestra,
                  recorte: estilo.cuadro,
                  decorativa: decorativa,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  /// Una tira del borde, estirada y desenfocada.
  Widget _continuacion(bool izquierda, double ancho, double alto) {
    final cuadro = estilo.cuadro;
    final anchoEntero = ancho / _tira;
    final altoEntero = alto / cuadro.height;
    return ClipRect(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: _desenfoque,
          sigmaY: _desenfoque,
          tileMode: TileMode.clamp,
        ),
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: izquierda ? 0 : null,
                right: izquierda ? null : 0,
                top: -cuadro.top * altoEntero,
                width: anchoEntero,
                height: altoEntero,
                child: Image.asset(
                  estilo.muestra.ruta,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Una mano que se desliza, para mostrar el gesto.
class _Mano extends StatelessWidget {
  const _Mano(this.reloj);

  final AnimationController reloj;

  static const double _lado = 72;
  static const double _recorrido = 120;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: SizedBox(
        height: _lado,
        child: AnimatedBuilder(
          animation: reloj,
          builder: (_, child) {
            final t = reloj.value;
            // Aparece, se desliza y se va.
            final visible = (math.min(t, 1 - t) * 6).clamp(0.0, 1.0);
            final x = Curves.easeInOut.transform(t);
            return Opacity(
              opacity: visible,
              child: Transform.translate(
                offset: Offset((0.5 - x) * _recorrido, 0),
                child: child,
              ),
            );
          },
          child: const Center(
            child: CustomPaint(
              size: Size.square(_lado),
              painter: _DibujoDeMano(),
            ),
          ),
        ),
      ),
    ),
  );
}

class _DibujoDeMano extends CustomPainter {
  const _DibujoDeMano();

  static const _contorno = TrazoDeIcono(
    'mano',
    'M6 14V4C6 2.9 6.9 2 8 2C9.1 2 10 2.9 10 4V9C10 7.9 10.9 7 12 7'
        'C13.1 7 14 7.9 14 9V10C14 8.9 14.9 8 16 8C17.1 8 18 8.9 18 10V11'
        'C18 9.9 18.9 9 20 9C21.1 9 22 9.9 22 11V14C22 18.4 18.4 22 14 22H12'
        'C9.2 22 7.5 21.1 6 19.7L2.4 16.1C1.6 15.3 1.6 14 2.4 13.2'
        'C3.2 12.5 4.4 12.5 5.2 13.2L6 14Z',
  );
  static const _dedos = TrazoDeIcono('dedos', 'M10 9V11M14 10V11M18 11V12');
  static const double _grosor = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / TrazoDeIcono.caja);
    final linea = Paint()
      ..color = Colores.iconoPrincipal
      ..style = PaintingStyle.stroke
      ..strokeWidth = _grosor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_contorno.path, Paint()..color = Colores.fondoSuperficie)
      ..drawPath(_contorno.path, linea)
      ..drawPath(_dedos.path, linea);
  }

  @override
  bool shouldRepaint(_DibujoDeMano anterior) => false;
}

/// Una forma de contar la idea, dentro de la hoja.
class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.icono,
    required this.texto,
    required this.alTocar,
  });

  final TrazoDeIcono icono;
  final String texto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.md,
        child: Container(
          padding: const EdgeInsets.all(Espacios.e4),
          decoration: BoxDecoration(
            color: estados.elegir(
              normal: null,
              hover: Colores.fondoSuperficieHover,
              presionado: Colores.fondoHundido,
              deshabilitado: null,
            ),
            borderRadius: BorderRadius.circular(Radios.md),
            border: Border.all(color: Colores.bordeControl),
          ),
          child: Row(
            spacing: Espacios.e3,
            children: [
              Icono(icono, color: Colores.iconoPrincipal),
              Expanded(
                child: Text(
                  texto,
                  style: Tipografia.cuerpo16Fuerte.copyWith(
                    color: Colores.textoPrincipal,
                  ),
                ),
              ),
              const Icono(Iconos.chevronDerecha, color: Colores.iconoPrincipal),
            ],
          ),
        ),
      ),
    ),
  );
}
