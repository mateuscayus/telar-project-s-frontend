import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../piezas/cadencia.dart';
import '../../piezas/entra.dart';
import '../../piezas/esperas.dart';
import '../../piezas/logo.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/relevo.dart';
import '../../piezas/transcripcion.dart';

/// Una conversación escrita con la IA. Las respuestas las escribe la persona;
/// lo que dice la IA sale del guion.
class ConversacionPorChat extends StatefulWidget {
  const ConversacionPorChat({
    super.key,
    required this.guion,
    required this.cierre,
    required this.alTerminar,
    this.conSaludo = false,
    this.conVolver = false,
  });

  final List<Turno> guion;

  /// Lo último que dice la IA.
  final String cierre;
  final bool conSaludo;
  final bool conVolver;
  final void Function(BuildContext context) alTerminar;

  @override
  State<ConversacionPorChat> createState() => _ConversacionPorChatState();
}

class _ConversacionPorChatState extends State<ConversacionPorChat>
    with ConEsperas {
  static const _pensar = 1300;
  static const _leer = 1800;

  late final _mensajes = [(deLaIa: true, texto: widget.guion.first.ia)];
  late final _campo = TextEditingController();
  int _turno = 0;
  bool _escribiendo = false;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _enviar() {
    final texto = _campo.text.trim();
    if (texto.isEmpty || _escribiendo) return;
    setState(() {
      _mensajes.add((deLaIa: false, texto: texto));
      _campo.clear();
      _escribiendo = true;
    });
    esperar(_pensar, _responder);
  }

  void _responder() {
    _turno++;
    final sigue = _turno < widget.guion.length;
    setState(() {
      _escribiendo = false;
      _mensajes.add((
        deLaIa: true,
        texto: sigue ? widget.guion[_turno].ia : widget.cierre,
      ));
    });
    if (!sigue) {
      esperar(
        _cadencia(widget.cierre).milisegundos + _leer,
        () => widget.alTerminar(context),
      );
    }
  }

  bool get _terminado => _turno >= widget.guion.length;

  /// Antes de la primera respuesta. Después ya no hay saludo ni volver.
  bool get _alInicio => _mensajes.length == 1;

  @override
  Widget build(BuildContext context) => Barras(
    arribaClara: true,
    child: Scaffold(
      backgroundColor: Colores.fondoInverso,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _conversacion()),
                const Positioned(left: 0, right: 0, top: 0, child: _Velo()),
                if (widget.conVolver)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Relevo(
                      child: _alInicio
                          ? const SafeArea(
                              bottom: false,
                              child: BarraDeNavegacion(claro: true),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          _BarraParaEscribir(
            campo: _campo,
            alEnviar: _escribiendo || _terminado ? null : _enviar,
          ),
        ],
      ),
    ),
  );

  Widget _conversacion() => SafeArea(
    top: false,
    bottom: false,
    child: LayoutBuilder(
      builder: (context, caja) {
        final lado = Columna.margen(context, caja.maxWidth);
        return SingleChildScrollView(
          // Al revés: lo último queda siempre a la vista.
          reverse: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: caja.maxHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                lado,
                MediaQuery.paddingOf(context).top +
                    (widget.conVolver ? Tamanos.toque : Espacios.e2),
                lado,
                Espacios.e4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: widget.conSaludo
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  // Con aire a los lados iguales, queda al medio de lo libre.
                  if (widget.conSaludo) ...[
                    const SizedBox(),
                    Relevo(child: _alInicio ? const _Saludo() : null),
                  ],
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Espacios.e3,
                    children: [
                      for (final m in _mensajes)
                        m.deLaIa
                            ? _GloboDeLaIa(m.texto)
                            : _GloboPropio(m.texto),
                      if (_escribiendo) const _GloboDeLaIa(null),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Lo que sube se desvanece antes de llegar a la hora del teléfono.
class _Velo extends StatelessWidget {
  const _Velo();

  static const double _degradado = Espacios.e8 + Espacios.e2;

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top;
    return IgnorePointer(
      child: SizedBox(
        height: arriba + _degradado,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [arriba / (arriba + _degradado), 1],
              colors: [
                Colores.fondoInverso,
                Colores.fondoInverso.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Saludo extends StatelessWidget {
  const _Saludo();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Espacios.e8,
      vertical: Espacios.e4,
    ),
    child: Column(
      spacing: Espacios.e2,
      children: [
        const Logo.simbolo(),
        const SizedBox(height: Espacios.e1),
        Semantics(
          header: true,
          child: Text(
            'Habla con Telar IA',
            textAlign: TextAlign.center,
            style: Tipografia.titulo22.copyWith(color: Colores.textoInverso),
          ),
        ),
        Text(
          'Te haré unas preguntas para armar tu perfil.',
          textAlign: TextAlign.center,
          style: Tipografia.cuerpo16.copyWith(color: Colores.textoInverso),
        ),
      ],
    ),
  );
}

/// Lo más ancho que llega a ser un globo: en el teléfono, su medida fija; en
/// una pantalla ancha, tres cuartos de la columna.
double _anchoDeGlobo(BuildContext context) {
  if (!Columna.esAncha(context)) return 288;
  final ancho = MediaQuery.sizeOf(context).width;
  return (ancho - Columna.margen(context) * 2) * 0.75;
}

const _rellenoDeGlobo = EdgeInsets.symmetric(
  horizontal: Espacios.e4,
  vertical: Espacios.e3,
);

/// Escrito va más rápido que hablado.
Cadencia _cadencia(String texto) => Cadencia(texto, ritmo: 0.45);

/// Lo que dice la IA. Sin texto: está escribiendo. Cuando ya sabe qué decir,
/// el mismo globo se abre y lo escribe palabra por palabra.
class _GloboDeLaIa extends StatefulWidget {
  const _GloboDeLaIa(this.texto);

  final String? texto;

  @override
  State<_GloboDeLaIa> createState() => _GloboDeLaIaState();
}

class _GloboDeLaIaState extends State<_GloboDeLaIa> {
  late Cadencia? _dice = _leer();

  Cadencia? _leer() => switch (widget.texto) {
    null => null,
    final texto => _cadencia(texto),
  };

  @override
  void didUpdateWidget(_GloboDeLaIa anterior) {
    super.didUpdateWidget(anterior);
    if (widget.texto != anterior.texto) _dice = _leer();
  }

  static const double _avatar = 28;
  static const double _icono = 16;

  @override
  Widget build(BuildContext context) => Entra(
    child: Semantics(
      container: true,
      liveRegion: true,
      label: _dice == null ? 'La IA está escribiendo' : 'IA: ${widget.texto}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: Espacios.e2,
          children: [
            const SizedBox.square(
              dimension: _avatar,
              child: Center(
                child: Icono(
                  Iconos.destellosIa,
                  tamano: _icono,
                  color: Colores.iconoInverso,
                ),
              ),
            ),
            Flexible(
              child: AnimatedContainer(
                duration: duracionSuave(context),
                curve: curvaSuave,
                constraints: BoxConstraints(maxWidth: _anchoDeGlobo(context)),
                padding: _dice == null
                    ? const EdgeInsets.symmetric(
                        horizontal: Espacios.e4,
                        vertical: Espacios.e2,
                      )
                    : _rellenoDeGlobo,
                decoration: const BoxDecoration(
                  color: Colores.fondoAccionHover,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Radios.md),
                    topRight: Radius.circular(Radios.md),
                    bottomRight: Radius.circular(Radios.md),
                    bottomLeft: Radius.circular(Radios.sm),
                  ),
                ),
                child: AnimatedSize(
                  duration: duracionSuave(context),
                  curve: curvaSuave,
                  alignment: Alignment.topLeft,
                  child: switch (_dice) {
                    null => const _Puntos(),
                    final dice => Transcripcion(
                      dice,
                      crece: true,
                      estilo: Tipografia.cuerpo16.copyWith(
                        color: Colores.textoInverso,
                      ),
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _GloboPropio extends StatelessWidget {
  const _GloboPropio(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Entra(
    child: Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        container: true,
        label: 'Tú: $texto',
        child: ExcludeSemantics(
          child: Container(
            constraints: BoxConstraints(maxWidth: _anchoDeGlobo(context)),
            padding: _rellenoDeGlobo,
            decoration: const BoxDecoration(
              color: Colores.fondoSuperficie,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Radios.md),
                topRight: Radius.circular(Radios.md),
                bottomRight: Radius.circular(Radios.sm),
                bottomLeft: Radius.circular(Radios.md),
              ),
            ),
            child: Text(
              texto,
              style: Tipografia.cuerpo16.copyWith(
                color: Colores.textoPrincipal,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tres puntos que suben por turnos mientras la IA escribe.
class _Puntos extends StatefulWidget {
  const _Puntos();

  @override
  State<_Puntos> createState() => _PuntosState();
}

class _PuntosState extends State<_Puntos> with SingleTickerProviderStateMixin {
  static const _cuantos = 3;
  static const double _punto = 6;
  static const double _sube = 5;

  late final _reloj = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220 * (_cuantos + 1)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _reloj.stop() : _reloj.repeat();
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _punto + _sube * 2,
    child: AnimatedBuilder(
      animation: _reloj,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Espacios.e1,
        children: [for (var i = 0; i < _cuantos; i++) _dibujar(i)],
      ),
    ),
  );

  Widget _dibujar(int i) {
    final turno = _reloj.value * (_cuantos + 1) - i;
    final alto = Curves.easeInOut.transform(
      (1 - (turno - 0.5).abs() * 2).clamp(0, 1),
    );
    return Transform.translate(
      offset: Offset(0, -_sube * alto),
      child: Opacity(
        opacity: 0.35 + 0.65 * alto,
        child: const SizedBox.square(
          dimension: _punto,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colores.iconoInverso,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarraParaEscribir extends StatelessWidget {
  const _BarraParaEscribir({required this.campo, required this.alEnviar});

  final TextEditingController campo;

  /// Vacío mientras la IA escribe.
  final VoidCallback? alEnviar;

  /// Lo que miden el campo y el botón.
  static const double alto = 44;

  /// Lo que le falta al botón para llegar a la zona de toque.
  static const double _holgura = (Tamanos.toque - alto) / 2;

  static const double _anchoMaximo = Columna.anchoMaximo + Espacios.e6 * 2;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colores.fondoSuperficie,
      border: Border(top: BorderSide(color: Colores.bordeSutil)),
    ),
    // Tocar enviar no guarda el teclado.
    child: TextFieldTapRegion(
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _anchoMaximo),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Espacios.e4,
                Espacios.e2 - _holgura,
                Espacios.e4 - _holgura,
                Espacios.e2 - _holgura,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: Espacios.e2 - _holgura,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: _holgura),
                      child: AnimatedSize(
                        duration: duracionSuave(context),
                        curve: curvaSuave,
                        alignment: Alignment.topCenter,
                        child: _Campo(campo: campo, alEnviar: alEnviar),
                      ),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: campo,
                    builder: (_, _) => _Enviar(
                      alTocar: campo.text.trim().isEmpty ? null : alEnviar,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Empieza en una línea y crece con lo que se escribe.
class _Campo extends StatelessWidget {
  const _Campo({required this.campo, required this.alEnviar});

  final TextEditingController campo;
  final VoidCallback? alEnviar;

  static const _lineas = 4;

  /// Con menos alto libre, el campo se queda en una línea.
  static const double _altoParaCrecer = 360;

  static const _relleno = EdgeInsets.symmetric(
    horizontal: Espacios.e4,
    vertical: (_BarraParaEscribir.alto - Espacios.e6) / 2,
  );

  @override
  Widget build(BuildContext context) {
    final libre =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final estilo = Tipografia.cuerpo16.copyWith(color: Colores.textoPrincipal);
    return TextField(
      controller: campo,
      minLines: 1,
      maxLines: libre < _altoParaCrecer ? 1 : _lineas,
      keyboardType: TextInputType.text,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.send,
      // Enviar con la tecla tampoco guarda el teclado.
      onEditingComplete: () {},
      onSubmitted: (_) => alEnviar?.call(),
      style: estilo,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colores.fondoHundido,
        hintText: 'Escribe tu respuesta…',
        hintMaxLines: 1,
        hintStyle: estilo.copyWith(color: Colores.textoSecundario),
        contentPadding: _relleno,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_BarraParaEscribir.alto / 2),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _Enviar extends StatelessWidget {
  const _Enviar({required this.alTocar});

  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: alTocar != null,
    label: 'Enviar',
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => SizedBox.square(
        dimension: Tamanos.toque,
        child: Center(
          child: AnilloDeFoco(
            visible: estados.enfocado,
            radio: Radios.completo,
            child: AnimatedContainer(
              duration: duracionSuave(context),
              curve: curvaSuave,
              width: _BarraParaEscribir.alto,
              height: _BarraParaEscribir.alto,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: estados.elegir(
                  normal: Colores.fondoAccion,
                  hover: Colores.fondoAccionHover,
                  presionado: Colores.fondoAccionPresionado,
                  deshabilitado: Colores.fondoIndicador,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icono(Iconos.enviar, color: Colores.iconoInverso),
            ),
          ),
        ),
      ),
    ),
  );
}
