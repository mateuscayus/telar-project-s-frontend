import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/avance.dart';
import '../../piezas/botones.dart';
import '../../piezas/elegir_fotos.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/relevo.dart';
import '../../rutas.dart';
import 'cambio.dart';

/// Corregir los tres datos uno por uno: a mano desde cero, o ajustando lo que
/// ya cambió la IA.
class PantallaAMano extends StatefulWidget {
  const PantallaAMano({super.key, required this.ajustar});

  /// Si parte de lo que hizo la IA. Los cambios se guardan recién al final.
  final bool ajustar;

  @override
  State<PantallaAMano> createState() => _PantallaAManoState();
}

class _PantallaAManoState extends State<PantallaAMano> {
  final _revision = Estados.revision;
  late final _campos = {
    for (final MapEntry(:key, :value) in _revision.textos.entries)
      key: TextEditingController(text: value),
  };
  late Vista? _foto = _revision.foto;
  final _desplazar = ScrollController();
  int _paso = 0;

  Dato get _dato => Dato.values[_paso];
  bool get _ultimo => _paso == Dato.values.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.ajustar) return;
    for (final MapEntry(:key, :value) in _campos.entries) {
      value.addListener(() => _revision.textos[key] = value.text);
    }
  }

  @override
  void dispose() {
    for (final campo in _campos.values) {
      campo.dispose();
    }
    _desplazar.dispose();
    super.dispose();
  }

  void _irA(int paso) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _paso = paso);
    if (!_desplazar.hasClients || _desplazar.offset == 0) return;
    final cuanto = duracionSuave(context);
    cuanto == Duration.zero
        ? _desplazar.jumpTo(0)
        : _desplazar.animateTo(0, duration: cuanto, curve: curvaSuave);
  }

  void _volver() => _paso == 0 ? Navigator.pop(context) : _irA(_paso - 1);

  void _ponerFoto(Vista? foto) => setState(() {
    _foto = foto;
    if (!widget.ajustar) _revision.foto = foto;
  });

  Future<void> _recortar() async {
    final recorte = await Navigator.pushNamed(context, Rutas.revisionRecortar);
    if (recorte is Rect && mounted) {
      _ponerFoto((foto: Riesgos.foto, recorte: recorte));
    }
  }

  Future<void> _cambiarFoto() async {
    final fotos = await elegirFotos(
      context,
      elegidas: const [Foto.sillaVentana],
    );
    if (fotos.isNotEmpty && mounted) {
      _ponerFoto((foto: fotos.first, recorte: null));
    }
  }

  void _guardar() {
    for (final MapEntry(:key, :value) in _campos.entries) {
      if (value.text.trim().isNotEmpty) _revision.textos[key] = value.text;
    }
    _revision.foto = _foto;
    Navigator.pop(context);
  }

  void _revisarDeNuevo() {
    _revision
      ..conIa = false
      ..revisado = true
      ..creditos -= 1;
    Navigator.pushReplacementNamed(context, Rutas.revisionDeNuevo);
  }

  void _sinRevisar() {
    _revision
      ..conIa = false
      ..revisado = false;
    Navigator.pushNamed(context, Rutas.revisionPublicado);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _paso == 0,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) _irA(_paso - 1);
    },
    child: Pantalla(
      desplazar: _desplazar,
      navegacion: BarraDeNavegacion(
        alVolver: _volver,
        centro: Padding(
          padding: const EdgeInsets.only(right: Espacios.e3),
          child: Row(
            spacing: Espacios.e3,
            children: [
              Expanded(
                child: Avance(paso: _paso + 1, total: Dato.values.length),
              ),
              ExcludeSemantics(
                child: Text(
                  '${_paso + 1} de ${Dato.values.length}',
                  style: Tipografia.cuerpo14Fuerte.copyWith(
                    color: Colores.textoPrincipal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      contenido: [
        Relevo(
          alineacion: Alignment.topCenter,
          child: Column(
            key: ValueKey(_paso),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e4,
            children: [
              Encabezado(
                widget.ajustar
                    ? 'Ajusta lo que cambió la IA'
                    : _dato == Dato.foto
                    ? 'Elige la nueva versión'
                    : 'Escribe la nueva versión',
              ),
              _Estado(_dato, corregido: widget.ajustar),
              _seccion(
                widget.ajustar ? 'Antes' : 'Actual',
                TipoDeBadge.advertencia,
                _actual(),
              ),
              _dato == Dato.foto ? _fotoNueva() : _textoNuevo(),
            ],
          ),
        ),
      ],
      acciones: [
        AnimatedSize(
          duration: duracionSuave(context),
          curve: curvaSuave,
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          child: Relevo(
            alineacion: Alignment.bottomCenter,
            child: GrupoDeAcciones(_acciones(), key: ValueKey(_ultimo)),
          ),
        ),
      ],
    ),
  );

  Widget _seccion(
    String nombre,
    TipoDeBadge tipo,
    Widget child, {
    String? ayuda,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Espacios.e2,
    children: [
      BadgeTelar(nombre, tipo: tipo),
      if (ayuda != null)
        Text(
          ayuda,
          style: Tipografia.cuerpo14.copyWith(color: Colores.textoSecundario),
        ),
      SizedBox(width: double.infinity, child: child),
    ],
  );

  Widget _actual() => _dato == Dato.foto
      ? const CajaDeAntes(
          relleno: EdgeInsets.zero,
          child: FotoDeLaPieza(recorte: Riesgos.encuadre, conMarca: true),
        )
      : CajaDeAntes(
          child: Text(
            _dato == Dato.historia ? Riesgos.historia : Riesgos.contacto,
            style: Tipografia.cuerpo16.copyWith(
              color: widget.ajustar
                  ? Colores.textoSecundario
                  : Colores.textoPrincipal,
            ),
          ),
        );

  Widget _textoNuevo() => _seccion(
    widget.ajustar ? 'Ahora' : 'Nueva versión',
    widget.ajustar ? TipoDeBadge.exito : TipoDeBadge.neutro,
    _CampoNuevo(
      key: ValueKey(_dato),
      controlador: _campos[_dato]!,
      nombre: _dato == Dato.historia ? 'Tu historia' : 'Tu contacto',
      listo: widget.ajustar,
    ),
    ayuda: widget.ajustar
        ? null
        : _dato == Dato.historia
        ? 'Pon solo tu ciudad.'
        : 'Usa los mensajes de Telar.',
  );

  Widget _fotoNueva() => AnimatedSize(
    duration: duracionSuave(context),
    curve: curvaSuave,
    alignment: Alignment.topCenter,
    clipBehavior: Clip.none,
    child: Relevo(
      alineacion: Alignment.topCenter,
      child: KeyedSubtree(key: ValueKey(_foto), child: _versionDeLaFoto()),
    ),
  );

  Widget _versionDeLaFoto() {
    final foto = _foto;
    if (foto == null) {
      return _seccion(
        'Nueva versión',
        TipoDeBadge.neutro,
        ParDeBotones(
          Boton(
            texto: 'Recortar foto',
            tipo: TipoDeBoton.secundario,
            alTocar: _recortar,
          ),
          Boton(
            texto: 'Cambiar foto',
            tipo: TipoDeBoton.secundario,
            alTocar: _cambiarFoto,
          ),
        ),
        ayuda: 'Recorta el número o cambia la foto.',
      );
    }
    final deLaIa = foto == RevisionEnCurso.fotoDeLaIa;
    return _seccion(
      widget.ajustar ? 'Ahora' : 'Nueva versión',
      TipoDeBadge.exito,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CajaDeAhora(
            relleno: EdgeInsets.zero,
            child: FotoDeLaPieza(foto: foto.foto, recorte: foto.recorte),
          ),
          const SizedBox(height: Espacios.e2),
          if (widget.ajustar && deLaIa)
            Boton(
              texto: 'Cambiar foto',
              tipo: TipoDeBoton.secundario,
              alTocar: _cambiarFoto,
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: BotonDeTexto(
                texto: widget.ajustar
                    ? 'Volver a la foto de la IA'
                    : 'Deshacer cambio',
                alTocar: () => _ponerFoto(
                  widget.ajustar ? RevisionEnCurso.fotoDeLaIa : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _acciones() {
    final anterior = Boton(
      texto: 'Anterior',
      ajustado: true,
      tipo: TipoDeBoton.secundario,
      alTocar: _paso == 0 ? null : () => _irA(_paso - 1),
    );
    if (!_ultimo) {
      return [
        ParDeBotones(
          anterior,
          Boton(
            texto: 'Siguiente',
            ajustado: true,
            alTocar: () => _irA(_paso + 1),
          ),
        ),
      ];
    }
    if (widget.ajustar) {
      return [
        Boton(texto: 'Guardar cambios', alTocar: _guardar),
        ParDeBotones(
          anterior,
          Boton(
            texto: 'Cancelar',
            ajustado: true,
            tipo: TipoDeBoton.secundario,
            alTocar: () => Navigator.pop(context),
          ),
        ),
      ];
    }
    final faltan = _revision.pendientes;
    return [
      Boton(
        texto: 'Revisar de nuevo · 1 crédito',
        alTocar: faltan == 0 ? _revisarDeNuevo : null,
      ),
      NotaAlPie(switch (faltan) {
        0 => NotaAlPie.creditos(_revision.creditos),
        1 => 'Te falta 1 corrección para revisar.',
        _ => 'Te faltan $faltan correcciones para revisar.',
      }),
      ParDeBotones(
        anterior,
        Boton(
          texto: 'Continuar sin revisar',
          ajustado: true,
          tipo: TipoDeBoton.secundario,
          alTocar: _sinRevisar,
        ),
      ),
    ];
  }
}

/// Qué dato es y qué le pasa.
class _Estado extends StatelessWidget {
  const _Estado(this.dato, {required this.corregido});

  final Dato dato;
  final bool corregido;

  static const double _icono = 20;

  @override
  Widget build(BuildContext context) {
    final (nombre, riesgo, cambio) = switch (dato) {
      Dato.historia => (
        'Historia',
        'Actualmente muestra tu dirección.',
        'La IA quitó tu dirección exacta.',
      ),
      Dato.contacto => (
        'Contacto',
        'Actualmente muestra tu número.',
        'La IA ocultó tu número personal.',
      ),
      Dato.foto => (
        'Foto de la pieza',
        'Actualmente muestra tu número de casa.',
        'La IA recortó tu número de casa.',
      ),
    };
    final color = corregido ? Colores.textoExito : Colores.textoError;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Espacios.e1,
        children: [
          Text(
            nombre,
            style: Tipografia.cuerpo16Fuerte.copyWith(
              color: Colores.textoPrincipal,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Espacios.e2,
            children: [
              Icono(
                corregido ? Iconos.check : Iconos.alerta,
                tamano: _icono,
                color: color,
              ),
              Expanded(
                child: Text(
                  corregido ? cambio : riesgo,
                  style: Tipografia.cuerpo14.copyWith(color: color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Donde se escribe el dato nuevo. Su nombre es la etiqueta de arriba.
class _CampoNuevo extends StatelessWidget {
  const _CampoNuevo({
    super.key,
    required this.controlador,
    required this.nombre,
    required this.listo,
  });

  final TextEditingController controlador;
  final String nombre;

  /// Si ya trae lo que corrigió la IA.
  final bool listo;

  static const _lineas = 2;

  OutlineInputBorder _borde(Color color, [double grosor = Bordes.grosor]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radios.md),
        borderSide: BorderSide(color: color, width: grosor),
      );

  @override
  Widget build(BuildContext context) => Semantics(
    label: nombre,
    child: TextField(
      controller: controlador,
      minLines: _lineas,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      style: Tipografia.cuerpo16.copyWith(color: Colores.textoPrincipal),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colores.fondoSuperficie,
        contentPadding: const EdgeInsets.all(Espacios.e3),
        hintText: 'Toca para escribir',
        hintStyle: Tipografia.cuerpo16.copyWith(color: Colores.textoTerciario),
        enabledBorder: _borde(
          listo ? Colores.fondoExitoFuerte : Colores.bordeControl,
        ),
        focusedBorder: _borde(Colores.bordeFuerte, Bordes.grosorFoco),
      ),
    ),
  );
}
