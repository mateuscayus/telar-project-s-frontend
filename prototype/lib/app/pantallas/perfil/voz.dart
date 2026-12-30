import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../piezas/cadencia.dart';
import '../../piezas/esperas.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/onda.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/relevo.dart';
import '../../piezas/transcripcion.dart';

enum _Momento { hablando, escuchando, respondiendo, pensando, cierre }

/// Una conversación hablada con la IA: pregunta, escucha, piensa y sigue.
class ConversacionPorVoz extends StatefulWidget {
  const ConversacionPorVoz({
    super.key,
    required this.guion,
    required this.alTerminar,
    this.cierre,
    this.conVolver = false,
  });

  final List<Turno> guion;

  /// Lo último que dice la IA, si dice algo antes de seguir.
  final String? cierre;
  final bool conVolver;
  final void Function(BuildContext context) alTerminar;

  @override
  State<ConversacionPorVoz> createState() => _ConversacionPorVozState();
}

class _ConversacionPorVozState extends State<ConversacionPorVoz>
    with ConEsperas {
  /// Lo que se deja leer después de la última palabra.
  static const _aire = 900;

  int _turno = 0;
  late _Momento _momento;

  /// Lo que dice la IA y, si está hablando, lo que dice la persona.
  late Cadencia _ia;
  Cadencia? _persona;

  @override
  void initState() {
    super.initState();
    _pasarA(_Momento.hablando);
  }

  void _pasarA(_Momento momento) {
    olvidarEsperas();
    _momento = momento;
    _persona = null;
    switch (momento) {
      case _Momento.hablando:
        _ia = Cadencia(widget.guion[_turno].ia);
        _luego(_ia.milisegundos + _aire, _Momento.escuchando);
      case _Momento.escuchando:
        _luego(1800, _Momento.respondiendo);
      case _Momento.respondiendo:
        final persona = _persona = Cadencia(widget.guion[_turno].respuesta);
        _luego(persona.milisegundos + _aire, _Momento.pensando);
      case _Momento.pensando:
        esperar(2500, _responder);
      case _Momento.cierre:
        _ia = Cadencia(widget.cierre!);
        esperar(_ia.milisegundos + _aire * 2, () => widget.alTerminar(context));
    }
  }

  void _luego(int espera, _Momento momento) =>
      esperar(espera, () => setState(() => _pasarA(momento)));

  /// La IA ya pensó: hace la pregunta que sigue o termina.
  void _responder() {
    if (_turno < widget.guion.length - 1) {
      setState(() {
        _turno++;
        _pasarA(_Momento.hablando);
      });
    } else if (widget.cierre != null) {
      setState(() => _pasarA(_Momento.cierre));
    } else {
      widget.alTerminar(context);
    }
  }

  void _tocarMicrofono() => setState(
    () => _pasarA(switch (_momento) {
      _Momento.hablando || _Momento.pensando => _Momento.escuchando,
      _ => _Momento.pensando,
    }),
  );

  bool get _enPausa => _momento == _Momento.pensando;

  @override
  Widget build(BuildContext context) {
    final cierra = _momento == _Momento.cierre;
    final persona = _persona;
    final (fase, estado) = switch (_momento) {
      _Momento.hablando ||
      _Momento.cierre => (FaseDeOnda.hablando, 'Hablando…'),
      _Momento.pensando => (FaseDeOnda.pensando, 'Pensando…'),
      _ => (FaseDeOnda.escuchando, 'Escuchando…'),
    };
    final alto = MediaQuery.sizeOf(context).height;
    return Pantalla(
      oscura: true,
      navegacion: widget.conVolver
          ? const BarraDeNavegacion(claro: true)
          : null,
      contenido: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: (alto * 0.2).clamp(0, 176)),
          child: Relevo(
            alineacion: Alignment.topLeft,
            child: _enPausa
                ? null
                : _Pregunta(
                    key: ObjectKey(_ia),
                    quien: _turno == 0 && !cierra
                        ? 'La IA te preguntó'
                        : 'La IA te respondió',
                    cadencia: _ia,
                    completa: _momento != _Momento.hablando && !cierra,
                  ),
          ),
        ),
        Onda(
          fase,
          voz: fase == FaseDeOnda.hablando ? _ia : persona,
          alto: (alto * 0.23).clamp(80, 200),
        ),
        Semantics(
          liveRegion: true,
          child: Relevo(
            child: Text(
              estado,
              key: ValueKey(estado),
              textAlign: TextAlign.center,
              style: Tipografia.cuerpo14Fuerte.copyWith(
                color: Colores.textoInverso,
              ),
            ),
          ),
        ),
      ],
      acciones: [
        Column(
          spacing: persona == null ? 0 : Espacios.e2,
          children: [
            Relevo(
              crece: true,
              alineacion: Alignment.bottomCenter,
              child: persona == null
                  ? null
                  : _Globo(persona, key: ObjectKey(persona)),
            ),
            _Microfono(
              enPausa: _enPausa,
              alTocar: cierra ? null : _tocarMicrofono,
            ),
          ],
        ),
      ],
    );
  }
}

/// Lo que dice la IA. Mientras habla, aparece palabra por palabra.
class _Pregunta extends StatelessWidget {
  const _Pregunta({
    super.key,
    required this.quien,
    required this.cadencia,
    required this.completa,
  });

  final String quien;
  final Cadencia cadencia;
  final bool completa;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e2,
    children: [
      Text(
        quien,
        style: Tipografia.cuerpo16.copyWith(color: Colores.fondoIndicador),
      ),
      Semantics(
        header: true,
        liveRegion: true,
        label: cadencia.texto,
        child: ExcludeSemantics(
          child: Transcripcion(
            cadencia,
            completa: completa,
            estilo: Tipografia.titulo22.copyWith(color: Colores.textoInverso),
          ),
        ),
      ),
    ],
  );
}

/// Lo que se va entendiendo, en un globo que sale del micrófono.
class _Globo extends StatelessWidget {
  const _Globo(this.cadencia, {super.key});

  final Cadencia cadencia;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: cadencia.texto,
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: const _FondoDeGlobo(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Espacios.e4,
            Espacios.e3,
            Espacios.e4,
            Espacios.e3 + _FondoDeGlobo.altoDelPico,
          ),
          child: Transcripcion(
            cadencia,
            crece: true,
            estilo: Tipografia.cuerpo16.copyWith(color: Colores.textoPrincipal),
          ),
        ),
      ),
    ),
  );
}

/// El globo y su pico en un solo trazo, para que no se note dónde se unen.
class _FondoDeGlobo extends CustomPainter {
  const _FondoDeGlobo();

  static const double altoDelPico = 10;
  static const double _medioPico = 10;

  @override
  void paint(Canvas canvas, Size size) {
    const r = Radius.circular(Radios.lg);
    final abajo = size.height - altoDelPico;
    final medio = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(Radios.lg, 0)
        ..lineTo(size.width - Radios.lg, 0)
        ..arcToPoint(Offset(size.width, Radios.lg), radius: r)
        ..lineTo(size.width, abajo - Radios.lg)
        ..arcToPoint(Offset(size.width - Radios.lg, abajo), radius: r)
        ..lineTo(medio + _medioPico, abajo)
        ..lineTo(medio, size.height)
        ..lineTo(medio - _medioPico, abajo)
        ..lineTo(Radios.lg, abajo)
        ..arcToPoint(Offset(0, abajo - Radios.lg), radius: r)
        ..lineTo(0, Radios.lg)
        ..arcToPoint(const Offset(Radios.lg, 0), radius: r)
        ..close(),
      Paint()..color = Colores.fondoSuperficie,
    );
  }

  @override
  bool shouldRepaint(_FondoDeGlobo anterior) => false;
}

class _Microfono extends StatelessWidget {
  const _Microfono({required this.enPausa, required this.alTocar});

  final bool enPausa;
  final VoidCallback? alTocar;

  static const double _lado = 104;
  static const double _icono = 40;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: alTocar != null,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Espacios.e3,
        children: [
          AnilloDeFoco(
            visible: estados.enfocado,
            radio: Radios.completo,
            child: AnimatedContainer(
              duration: duracionSuave(context),
              curve: curvaSuave,
              width: _lado,
              height: _lado,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: enPausa
                    ? Colores.fondoAccionHover
                    : estados.elegir(
                        normal: Colores.fondoBase,
                        hover: Colores.fondoSuperficie,
                        presionado: Colores.fondoHundido,
                        deshabilitado: Colores.fondoBase,
                      ),
                shape: BoxShape.circle,
                border: enPausa
                    ? Border.all(color: Colores.bordeControl)
                    : null,
              ),
              child: Icono(
                Iconos.microfono,
                tamano: _icono,
                aEscala: true,
                color: enPausa ? Colores.iconoInverso : Colores.iconoPrincipal,
              ),
            ),
          ),
          Relevo(
            child: Text(
              enPausa ? 'Toca para seguir hablando' : 'Toca para silenciar',
              key: ValueKey(enPausa),
              textAlign: TextAlign.center,
              style: Tipografia.cuerpo14Fuerte.copyWith(
                color: Colores.textoInverso,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
