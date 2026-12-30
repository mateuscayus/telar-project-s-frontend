import 'package:flutter/material.dart';

import 'cadencia.dart';

/// Un texto que se va diciendo: cada palabra se aclara mientras entra la que
/// sigue. El lector de pantalla lo lee entero de una vez.
class Transcripcion extends StatefulWidget {
  const Transcripcion(
    this.cadencia, {
    super.key,
    required this.estilo,
    this.completa = false,
    this.crece = false,
  });

  final Cadencia cadencia;
  final TextStyle estilo;

  /// Si ya no hay que esperar: lo que falta aparece junto.
  final bool completa;

  /// Si el alto se abre línea por línea, como en un globo. Si no, el lugar ya
  /// está guardado y nada se mueve.
  final bool crece;

  @override
  State<Transcripcion> createState() => _TranscripcionState();
}

class _TranscripcionState extends State<Transcripcion>
    with SingleTickerProviderStateMixin {
  late final _reloj = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.cadencia.milisegundos),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || widget.completa) {
      _reloj.value = 1;
    } else if (!_reloj.isCompleted) {
      _reloj.forward();
    }
  }

  @override
  void didUpdateWidget(Transcripcion anterior) {
    super.didUpdateWidget(anterior);
    if (widget.completa && !_reloj.isCompleted) {
      _reloj.animateTo(1, duration: Durations.medium1);
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  Widget _texto() {
    final cadencia = widget.cadencia;
    final ms = _reloj.value * cadencia.milisegundos;
    final color = widget.estilo.color!;
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, palabra) in cadencia.palabras.indexed)
            if (!widget.crece || cadencia.yaEntro(i, ms))
              TextSpan(
                text: i == 0 ? palabra : ' $palabra',
                style: TextStyle(
                  color: color.withValues(
                    alpha:
                        color.a *
                        Curves.easeOut.transform(cadencia.seVe(i, ms)),
                  ),
                ),
              ),
        ],
      ),
      style: widget.estilo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texto = AnimatedBuilder(
      animation: _reloj,
      builder: (_, _) => _texto(),
    );
    if (!widget.crece) return texto;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // El ancho es el del texto entero desde el inicio: solo crece el alto.
        Align(
          heightFactor: 0,
          widthFactor: 1,
          child: Opacity(
            opacity: 0,
            child: Text(widget.cadencia.texto, style: widget.estilo),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : Durations.short4,
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: texto,
        ),
      ],
    );
  }
}
