import 'package:flutter/material.dart';

import 'dispositivos.dart';
import 'ventanas_de_android.dart';

/// Teclado dibujado: el de iOS o el de Material 3, según el equipo. Sirve para ver cuánto espacio le queda a la pantalla. Sus
/// teclas escriben en el campo enfocado; el de la computadora también sirve.
class TecladoSimulado extends StatefulWidget {
  const TecladoSimulado({
    super.key,
    required this.pantalla,
    required this.plataforma,
    required this.numerico,
    this.campo,
    this.tinte,
  });

  final Pantalla pantalla;
  final Plataforma plataforma;
  final bool numerico;

  /// Donde se escribe. Vacío mientras el teclado se guarda.
  final EditableTextState? campo;

  /// El color de la app que se cuela: el teclado de iOS es translúcido.
  final Color? tinte;

  static const double _arriba = 10;

  /// La fila de abajo del teclado de iOS, con el emoji y el micrófono.
  static const double _extras = 44;

  /// En Android: la fila de arriba con las herramientas, y la de abajo con las
  /// flechas para guardarlo o cambiarlo.
  static const double _herramientas = 52;
  static const double _abajoDeAndroid = 42;

  static bool _conHerramientas(Pantalla p, Plataforma plataforma) =>
      plataforma == Plataforma.android && !p.esBaja;

  static bool _conExtras(Pantalla p, Plataforma plataforma) =>
      plataforma == Plataforma.ios && !p.esBaja && p.areas.bottom > 0;

  /// Alto total, con el área segura de abajo.
  static double altoPara(Pantalla p, Plataforma plataforma) {
    final teclas = p.esBaja
        ? 164.0
        : p.ancho >= 600
        ? 260.0
        : plataforma == Plataforma.android
        ? 220.0
        : 205.0;
    if (_conHerramientas(p, plataforma)) {
      return _herramientas + teclas + _abajoDeAndroid + p.areas.bottom;
    }
    final abajo = _conExtras(p, plataforma) ? _extras : 8;
    return _arriba + teclas + abajo + p.areas.bottom;
  }

  static const _letras = ['qwertyuiop', 'asdfghjklñ', 'zxcvbnm'];
  static const _simbolos = ['1234567890', '-/:;()\$&@"', '.,¿?¡!\''];
  static const _numeros = ['123', '456', '789'];

  @override
  State<TecladoSimulado> createState() => _TecladoSimuladoState();
}

class _TecladoSimuladoState extends State<TecladoSimulado> {
  /// Lo elegido con la flecha. Vacío: lo decide el campo.
  bool? _mayusculas;
  bool _simbolos = false;

  bool _enMayusculas(EditableTextState? campo) {
    if (_mayusculas != null) return _mayusculas!;
    if (campo == null) return false;
    final antes = _antesDelCursor(campo.textEditingValue);
    return switch (campo.widget.textCapitalization) {
      TextCapitalization.none => false,
      TextCapitalization.characters => true,
      TextCapitalization.words => antes.isEmpty || antes.endsWith(' '),
      TextCapitalization.sentences =>
        antes.trim().isEmpty || RegExp(r'[.!?\n]\s+$').hasMatch(antes),
    };
  }

  static TextSelection _seleccion(TextEditingValue v) => v.selection.isValid
      ? v.selection
      : TextSelection.collapsed(offset: v.text.length);

  static String _antesDelCursor(TextEditingValue v) =>
      _seleccion(v).textBefore(v.text);

  /// Como si lo escribiera la persona: pasa por el formato del campo y avisa.
  void _poner(String texto, {bool borrando = false}) {
    final campo = widget.campo;
    if (campo == null || !campo.mounted) return;
    final valor = campo.textEditingValue;
    final s = _seleccion(valor);
    var antes = s.textBefore(valor.text);
    if (borrando && s.isCollapsed) {
      antes = antes.characters.skipLast(1).toString();
    }
    campo.userUpdateTextEditingValue(
      TextEditingValue(
        text: '$antes$texto${s.textAfter(valor.text)}',
        selection: TextSelection.collapsed(offset: antes.length + texto.length),
      ),
      SelectionChangedCause.keyboard,
    );
    if (_mayusculas != null) setState(() => _mayusculas = null);
  }

  void _borrar() => _poner('', borrando: true);

  void _intro() {
    final campo = widget.campo;
    if (campo == null || !campo.mounted) return;
    final accion =
        campo.widget.textInputAction ??
        (campo.widget.maxLines == 1
            ? TextInputAction.done
            : TextInputAction.newline);
    accion == TextInputAction.newline
        ? _poner('\n')
        : campo.performAction(accion);
  }

  @override
  Widget build(BuildContext context) {
    final TecladoSimulado(:pantalla, :plataforma, :tinte) = widget;
    final ios = plataforma == Plataforma.ios;
    final fondo = ios
        ? Color.lerp(tinte ?? const Color(0xFFBFC2C9), Colors.white, 1 / 3)!
        : _colores.surface;
    final herramientas = TecladoSimulado._conHerramientas(pantalla, plataforma);
    final conExtras = TecladoSimulado._conExtras(pantalla, plataforma);
    final a = pantalla.areas;

    // TextFieldTapRegion: tocar el teclado no le quita el foco al campo.
    return TextFieldTapRegion(
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Material(
            color: fondo,
            child: SizedBox(
              height: TecladoSimulado.altoPara(pantalla, plataforma),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  a.left + (ios ? 6.67 : 8),
                  herramientas ? 0 : TecladoSimulado._arriba,
                  a.right + (ios ? 6.67 : 8),
                  conExtras ? 0 : a.bottom + (herramientas ? 0 : 8),
                ),
                child: Column(
                  children: [
                    if (herramientas) const _Herramientas(),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: Listenable.merge([
                          widget.campo?.widget.controller,
                        ]),
                        builder: (_, _) => Column(
                          spacing: pantalla.esBaja
                              ? 8
                              : ios
                              ? 11
                              : 12,
                          children: [
                            for (final fila in _filas())
                              Expanded(
                                child: Row(
                                  spacing: 6,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: fila,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (conExtras) _filaDeExtras(a.bottom),
                    if (herramientas) const _AbajoDeAndroid(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool get _android => widget.plataforma == Plataforma.android;

  /// Las teclas que no son letras: en Android van más oscuras.
  Color? get _colorDeFuncion =>
      _android ? _colores.surfaceContainerHighest : null;

  List<List<Widget>> _filas() {
    const borrar = Icon(Icons.backspace_outlined, size: 21);
    if (widget.numerico) {
      return [
        for (final fila in TecladoSimulado._numeros)
          [for (final n in fila.split('')) _letra(n)],
        [
          const Spacer(),
          _letra('0'),
          _Tecla(alTocar: _borrar, conFondo: false, child: borrar),
        ],
      ];
    }
    final mayusculas = _enMayusculas(widget.campo);
    final filas = [
      for (final fila
          in _simbolos ? TecladoSimulado._simbolos : TecladoSimulado._letras)
        (mayusculas && !_simbolos ? fila.toUpperCase() : fila).split(''),
    ];
    return [
      for (final fila in filas.take(2)) [for (final l in fila) _letra(l)],
      [
        if (_simbolos)
          const Spacer(flex: 4)
        else
          _Tecla(
            flex: 4,
            android: _android,
            color: _colorDeFuncion,
            alTocar: () => setState(() => _mayusculas = !mayusculas),
            child: CustomPaint(
              size: const Size(23, 20),
              painter: _Mayusculas(llena: mayusculas),
            ),
          ),
        const SizedBox(width: 1),
        for (final l in filas.last) _letra(l, flex: 3),
        const SizedBox(width: 1),
        _Tecla(
          flex: 4,
          android: _android,
          color: _colorDeFuncion,
          alTocar: _borrar,
          child: borrar,
        ),
      ],
      if (_android)
        _ultimaDeAndroid()
      else
        [
          _Tecla(
            alTocar: () => setState(() => _simbolos = !_simbolos),
            child: _glifo(_simbolos ? 'ABC' : '123', 18),
          ),
          _Tecla(flex: 2, alTocar: () => _poner(' '), child: const SizedBox()),
          _Tecla(
            alTocar: _intro,
            child: const Icon(Icons.keyboard_return, size: 21),
          ),
        ],
    ];
  }

  /// «?123», coma, idioma, espacio, punto y enter, con los anchos del kit.
  List<Widget> _ultimaDeAndroid() => [
    _Tecla(
      flex: 55,
      android: true,
      redonda: true,
      color: _colores.secondaryContainer,
      alTocar: () => setState(() => _simbolos = !_simbolos),
      child: _glifo(_simbolos ? 'ABC' : '?123', 14),
    ),
    _Tecla(
      flex: 34,
      android: true,
      color: _colorDeFuncion,
      alTocar: () => _poner(','),
      child: _glifo(',', 21),
    ),
    _Tecla(
      flex: 34,
      android: true,
      alTocar: () {},
      child: const Icon(Icons.language, size: 24),
    ),
    _Tecla(
      flex: 154,
      android: true,
      alTocar: () => _poner(' '),
      child: const SizedBox(),
    ),
    _Tecla(
      flex: 34,
      android: true,
      color: _colorDeFuncion,
      alTocar: () => _poner('.'),
      child: _glifo('.', 21),
    ),
    _Tecla(
      flex: 55,
      android: true,
      redonda: true,
      color: _colores.primaryFixedDim,
      alTocar: _intro,
      child: const Icon(Icons.keyboard_return, size: 24),
    ),
  ];

  Widget _letra(String l, {int flex = 1}) => _Tecla(
    flex: flex,
    android: _android,
    alTocar: () => _poner(l),
    child: _glifo(l),
  );

  Widget _glifo(String t, [double tamano = 24]) => Text(
    t,
    maxLines: 1,
    textScaler: TextScaler.noScaling,
    style: TextStyle(color: Colors.black, fontSize: tamano, height: 1),
  );

  Widget _filaDeExtras(double abajo) => SizedBox(
    height: TecladoSimulado._extras + abajo,
    child: const Padding(
      padding: EdgeInsets.fromLTRB(24, 23, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.sentiment_satisfied_alt, size: 30, color: Colors.black),
          Icon(Icons.mic_none, size: 30, color: Colors.black),
        ],
      ),
    ),
  );
}

final _colores = temaDeAndroid.colorScheme;

/// Lo que va encima de las teclas en Android. Solo se dibuja.
class _Herramientas extends StatelessWidget {
  const _Herramientas();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: TecladoSimulado._herramientas,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: ShapeDecoration(
              color: _colores.primaryContainer,
              shape: const CircleBorder(),
            ),
            child: const Icon(Icons.chevron_left, size: 20),
          ),
          const Icon(Icons.gif, size: 32),
          const Icon(Icons.settings, size: 24),
          const Icon(Icons.g_translate, size: 24),
          const Icon(Icons.emoji_emotions_outlined, size: 24),
          SizedBox(
            height: 24,
            child: VerticalDivider(width: 1, color: _colores.outlineVariant),
          ),
          const Icon(Icons.more_horiz, size: 24),
          const Icon(Icons.mic, size: 24),
        ],
      ),
    ),
  );
}

/// Lo que va debajo, a los lados de la barra del sistema.
class _AbajoDeAndroid extends StatelessWidget {
  const _AbajoDeAndroid();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: TecladoSimulado._abajoDeAndroid,
    child: Padding(
      padding: EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.keyboard_arrow_down, size: 20),
          Icon(Icons.keyboard_outlined, size: 20),
        ],
      ),
    ),
  );
}

/// Escribe al apoyar el dedo y se oscurece mientras dura.
class _Tecla extends StatefulWidget {
  const _Tecla({
    required this.alTocar,
    required this.child,
    this.flex = 1,
    this.conFondo = true,
    this.android = false,
    this.redonda = false,
    this.color,
  });

  final VoidCallback alTocar;
  final Widget child;
  final int flex;
  final bool conFondo;
  final bool android;

  /// Con los lados en semicírculo, como «?123» y enter en Android.
  final bool redonda;

  /// Si no es el de las letras.
  final Color? color;

  @override
  State<_Tecla> createState() => _TeclaState();
}

class _TeclaState extends State<_Tecla> {
  bool _apretada = false;

  void _apretar(bool si) => setState(() => _apretada = si);

  @override
  Widget build(BuildContext context) => Expanded(
    flex: widget.flex,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        _apretar(true);
        widget.alTocar();
      },
      onTapUp: (_) => _apretar(false),
      onTapCancel: () => _apretar(false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: _apretada ? 0 : 160),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _apretada
              ? const Color(0x33000000)
              : widget.conFondo
              ? widget.color ??
                    (widget.android
                        ? _colores.surfaceContainerLow
                        : const Color(0xD9FFFFFF))
              : const Color(0x00FFFFFF),
          borderRadius: BorderRadius.circular(
            widget.redonda
                ? 100
                : widget.android
                ? 6
                : 8.5,
          ),
        ),
        child: widget.child,
      ),
    ),
  );
}

/// La flecha de las mayúsculas: hueca, o llena si están puestas.
class _Mayusculas extends CustomPainter {
  const _Mayusculas({required this.llena});

  final bool llena;

  @override
  void paint(Canvas canvas, Size size) {
    final flecha = Path()
      ..moveTo(size.width / 2, 1)
      ..lineTo(size.width - 1, size.height * 0.56)
      ..lineTo(size.width * 0.72, size.height * 0.56)
      ..lineTo(size.width * 0.72, size.height - 1)
      ..lineTo(size.width * 0.28, size.height - 1)
      ..lineTo(size.width * 0.28, size.height * 0.56)
      ..lineTo(1, size.height * 0.56)
      ..close();
    canvas.drawPath(
      flecha,
      Paint()
        ..style = llena ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Mayusculas anterior) => llena != anterior.llena;
}
