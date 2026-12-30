import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/adjuntar.dart';
import '../../piezas/elegir_fotos.dart';
import '../../piezas/botones.dart';
import '../../piezas/con_pie.dart';
import '../../piezas/entra.dart';
import '../../piezas/imagen.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/velo.dart';
import '../../rutas.dart';
import 'cabecera.dart';

/// El perfil como lo van a ver los compradores, antes de publicarlo.
class PantallaDeVista extends StatefulWidget {
  const PantallaDeVista({super.key});

  /// El argumento de la ruta cuando se llega desde la presentación: la foto
  /// sigue donde estaba y la hoja sube desde abajo.
  static const desdeLaPresentacion = 'desde-la-presentacion';

  /// Lo que hay debajo de los datos del taller en la presentación.
  static const double alPie = Espacios.e8;

  @override
  State<PantallaDeVista> createState() => _PantallaDeVistaState();
}

class _PantallaDeVistaState extends State<PantallaDeVista>
    with SingleTickerProviderStateMixin {
  final _desplazar = ScrollController();
  final _datos = GlobalKey();
  final _hoja = GlobalKey();
  final _historia = GlobalKey();

  /// Los primeros instantes son iguales a la presentación, mientras una
  /// pantalla reemplaza a la otra. Recién después sube la hoja.
  late final _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
    value: 1,
  );
  late final _sube = CurvedAnimation(
    parent: _entrada,
    curve: const Interval(0.35, 1, curve: Curves.easeInOutCubic),
  );
  bool _decidido = false;

  /// Cuánto más abajo empiezan la hoja y los datos del taller.
  double _hojaDesde = 0;
  double _datosDesde = 0;

  /// Si ya se corrigió y todavía no se fue a ver el cambio.
  bool _avisar = false;
  bool _barraSolida = false;

  static const double _barra = 116;

  @override
  void initState() {
    super.initState();
    _desplazar.addListener(_revisarBarra);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decidido) return;
    _decidido = true;
    if (ModalRoute.of(context)?.settings.arguments !=
            PantallaDeVista.desdeLaPresentacion ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _entrada.value = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entrar();
    });
  }

  void _entrar() {
    final pantalla = context.findRenderObject()! as RenderBox;
    RenderBox caja(GlobalKey de) =>
        de.currentContext!.findRenderObject()! as RenderBox;
    double arriba(RenderBox de) =>
        de.localToGlobal(Offset.zero, ancestor: pantalla).dy;
    final hoja = caja(_hoja);
    final datos = caja(_datos);
    setState(() {
      _hojaDesde = pantalla.size.height - arriba(hoja);
      _datosDesde =
          pantalla.size.height -
          MediaQuery.paddingOf(context).bottom -
          PantallaDeVista.alPie -
          arriba(datos) -
          datos.size.height;
    });
    _entrada.forward();
  }

  /// Lo que va en la hoja, que sube toda junta.
  Widget _enLaHoja(Widget child) => _Baja(
    avance: _sube,
    desde: _hojaDesde,
    child: ColoredBox(color: Colores.fondoBase, child: child),
  );

  @override
  void dispose() {
    _sube.dispose();
    _entrada.dispose();
    _desplazar.dispose();
    super.dispose();
  }

  /// Sin fotos no hay retrato que mostrar: la cabecera es más baja.
  double _altoDeCabecera(bool conFotos) => math.max(
    360,
    MediaQuery.sizeOf(context).height * (conFotos ? 0.66 : 0.61),
  );

  /// Cuando el nombre del taller llega a la barra, ella necesita su propio
  /// fondo para que los dos textos no se crucen.
  void _revisarBarra() {
    final datos = _datos.currentContext!.findRenderObject()! as RenderBox;
    final arriba = datos.localToGlobal(
      Offset.zero,
      ancestor: context.findRenderObject(),
    );
    final barra = MediaQuery.paddingOf(context).top + Tamanos.toque;
    final solida = arriba.dy < barra;
    if (solida != _barraSolida) setState(() => _barraSolida = solida);
  }

  Future<void> _corregir() async {
    final si = await Navigator.pushNamed(context, Rutas.perfilCorregir);
    if (si != true || !mounted) return;
    _desplazar.jumpTo(0);
    setState(() {
      Estados.perfil.corregido = true;
      _avisar = true;
    });
  }

  void _verHistoria() {
    setState(() => _avisar = false);
    Scrollable.ensureVisible(
      _historia.currentContext!,
      alignment: 0.3,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _agregarFotos() async {
    final fotos = await elegirFotos(
      context,
      varias: true,
      elegidas: Taller.fotos,
    );
    if (fotos.isEmpty || !mounted) return;
    Estados.perfil.fotos = fotos;
    Navigator.pushReplacementNamed(context, Rutas.perfilTusFotos);
  }

  @override
  Widget build(BuildContext context) {
    final perfil = Estados.perfil;
    final conFotos = perfil.fotos.isNotEmpty;
    final fijas = Pantalla.accionesFijas(
      context,
      MediaQuery.sizeOf(context).height -
          MediaQuery.paddingOf(context).vertical,
    );
    final pie = _Pie(
      creditos: perfil.creditos,
      alPublicar: () => Navigator.pushNamed(context, Rutas.perfilPublicado),
      alCorregir: _corregir,
    );
    return Barras(
      arribaClara: true,
      child: Scaffold(
        backgroundColor: Colores.fondoBase,
        body: ListenableBuilder(
          listenable: _entrada,
          builder: (_, child) =>
              IgnorePointer(ignoring: _entrada.isAnimating, child: child),
          child: ConPie(
            pie: fijas ? pie : null,
            montar: (pie) => _enLaHoja(pie),
            contenido: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _desplazar,
                    // Al entrar, la foto todavía llega hasta el pie.
                    clipBehavior: Clip.none,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Cabecera(
                          alto: _altoDeCabecera(conFotos),
                          conFotos: conFotos,
                          datos: _datos,
                          hoja: _hoja,
                          avance: _sube,
                          datosDesde: _datosDesde,
                          hojaDesde: _hojaDesde,
                        ),
                        _enLaHoja(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: Espacios.e2),
                              ..._contenido(conFotos),
                              const SizedBox(height: Espacios.e8),
                            ],
                          ),
                        ),
                        if (!fijas) _enLaHoja(pie),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: FadeTransition(
                    opacity: _sube,
                    child: _Barra(
                      solida: _barraSolida,
                      conVolver: !perfil.corregido,
                    ),
                  ),
                ),
                if (_avisar)
                  Positioned(
                    left: Espacios.e6,
                    right: Espacios.e6,
                    bottom: Espacios.e3,
                    child: Center(child: _IrALaHistoria(_verHistoria)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _contenido(bool conFotos) {
    const aire = SizedBox(height: Espacios.e6);
    return [
      if (conFotos) ...[const _Piezas(), aire],
      Columna(
        child: _Historia(
          key: _historia,
          conFoto: conFotos,
          corregida: Estados.perfil.corregido,
        ),
      ),
      aire,
      const Columna(child: _Tecnicas()),
      aire,
      if (conFotos)
        _Carrusel(
          titulo: 'El taller por dentro',
          children: [
            for (final foto in Estados.perfil.fotos)
              SizedBox(
                width: 230,
                height: 170,
                child: Imagen(foto, radio: Radios.md),
              ),
          ],
        )
      else
        Columna(
          child: ZonaParaAdjuntar(
            texto: 'Agrega fotos de tus piezas',
            ayuda: 'Así los compradores ven lo que vendes.',
            alTocar: _agregarFotos,
          ),
        ),
    ];
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({
    required this.alto,
    required this.conFotos,
    required this.datos,
    required this.hoja,
    required this.avance,
    required this.datosDesde,
    required this.hojaDesde,
  });

  final double alto;
  final bool conFotos;

  /// Para saber dónde va el nombre del taller mientras se desplaza.
  final GlobalKey datos;
  final GlobalKey hoja;

  /// De 0, la foto en toda la pantalla, a 1, la cabecera en su lugar.
  final Animation<double> avance;
  final double datosDesde;
  final double hojaDesde;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      AnimatedBuilder(
        animation: avance,
        // Un poco antes del final: no se asoma por debajo de la hoja.
        builder: (_, child) => Positioned.fill(
          bottom:
              Espacios.e1 -
              (hojaDesde - Espacios.e6 + Espacios.e1) * (1 - avance.value),
          child: child!,
        ),
        child: FondoDelPerfil(conFotos: conFotos),
      ),
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: alto),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: conFotos
                  ? _PantallaDeVistaState._barra
                  : FondoDelPerfil.finDeLaTrama(context) + Espacios.e4,
            ),
            _Baja(
              avance: avance,
              desde: datosDesde,
              child: Columna(child: DatosDelTaller(key: datos)),
            ),
            const SizedBox(height: Espacios.e6),
            // Las esquinas de la hoja, montadas sobre la foto.
            _Baja(
              avance: avance,
              desde: hojaDesde,
              child: Container(
                key: hoja,
                height: Espacios.e6,
                decoration: const BoxDecoration(
                  color: Colores.fondoBase,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(Radios.lg),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Empieza más abajo y sube a su lugar.
class _Baja extends StatelessWidget {
  const _Baja({required this.avance, required this.desde, required this.child});

  final Animation<double> avance;
  final double desde;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: avance,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, desde * (1 - avance.value)),
      child: child,
    ),
    child: child,
  );
}

class _Barra extends StatelessWidget {
  const _Barra({required this.solida, required this.conVolver});

  final bool solida;
  final bool conVolver;

  @override
  Widget build(BuildContext context) {
    final titulo = Text(
      'Vista previa',
      textAlign: TextAlign.center,
      style: Tipografia.cuerpo16Fuerte.copyWith(color: Colores.textoInverso),
    );
    return Stack(
      children: [
        const Positioned.fill(child: Velo(haciaArriba: true)),
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: solida ? 1 : 0,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Durations.short3,
            child: const ColoredBox(color: Colores.fondoInverso),
          ),
        ),
        SafeArea(
          bottom: false,
          child: conVolver
              ? BarraDeNavegacion(
                  claro: true,
                  centro: Padding(
                    padding: const EdgeInsets.only(right: Tamanos.toque),
                    child: titulo,
                  ),
                )
              : Container(
                  constraints: const BoxConstraints(minHeight: Tamanos.toque),
                  alignment: Alignment.center,
                  child: titulo,
                ),
        ),
      ],
    );
  }
}

class _Pie extends StatelessWidget {
  const _Pie({
    required this.creditos,
    required this.alPublicar,
    required this.alCorregir,
  });

  final int creditos;
  final VoidCallback alPublicar;
  final VoidCallback alCorregir;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.only(top: Espacios.e2, bottom: Espacios.e4),
      child: Columna(
        child: GrupoDeAcciones([
          Boton(texto: 'Se ve bien, publicar', alTocar: alPublicar),
          Boton(
            texto: 'Corregir con la IA · 1 crédito',
            tipo: TipoDeBoton.secundario,
            alTocar: alCorregir,
          ),
          NotaAlPie(NotaAlPie.creditos(creditos)),
        ]),
      ),
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.color = Colores.textoPrincipal});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(texto, style: Tipografia.titulo22.copyWith(color: color)),
  );
}

/// Un título y una fila que se desliza hacia el costado.
class _Carrusel extends StatelessWidget {
  const _Carrusel({required this.titulo, required this.children});

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e4,
    children: [
      Columna(child: _Titulo(titulo)),
      _FilaDeslizable(children: children),
    ],
  );
}

class _FilaDeslizable extends StatelessWidget {
  const _FilaDeslizable({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: Columna.margen(context)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espacios.e3,
      children: children,
    ),
  );
}

class _Piezas extends StatefulWidget {
  const _Piezas();

  @override
  State<_Piezas> createState() => _PiezasState();
}

class _PiezasState extends State<_Piezas> {
  /// Desde qué ancho por foto entra otra columna.
  static const double _porFoto = 170;

  /// Null: todas.
  TipoDePieza? _tipo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e4,
    children: [
      _Carrusel(
        titulo: 'Piezas del taller',
        children: [for (final p in Taller.destacadas) _Destacada(p)],
      ),
      _FilaDeslizable(
        children: [
          for (final tipo in [null, ...TipoDePieza.values])
            ChipTelar(
              texto: tipo?.nombre ?? 'Todo',
              elegido: tipo == _tipo,
              alCambiar: (_) => setState(() => _tipo = tipo),
            ),
        ],
      ),
      Columna(
        child: LayoutBuilder(
          builder: (_, caja) => CuadriculaDeFotos(
            columnas: (caja.maxWidth / _porFoto).floor().clamp(2, 4),
            separacion: Espacios.e3,
            children: [
              for (final p in Taller.piezas)
                if (_tipo == null || p.tipo == _tipo)
                  Entra(key: ValueKey((_tipo, p)), child: _EnCuadricula(p)),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Destacada extends StatelessWidget {
  const _Destacada(this.pieza);

  final Pieza pieza;

  static const double _ancho = 306;
  static const double _alto = 380;

  @override
  Widget build(BuildContext context) {
    final ancho = math.min(_ancho, MediaQuery.sizeOf(context).width * 0.8);
    return SizedBox(
      width: ancho,
      child: MergeSemantics(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Crece solo si el nombre, muy agrandado, no entra en la foto.
            const SizedBox(height: _alto),
            Positioned.fill(child: Imagen(pieza.foto, radio: Radios.lg)),
            Container(
              width: ancho,
              margin: const EdgeInsets.all(Espacios.e3),
              padding: const EdgeInsets.symmetric(
                horizontal: Espacios.e4,
                vertical: Espacios.e3,
              ),
              decoration: BoxDecoration(
                color: Colores.fondoSuperficie,
                borderRadius: BorderRadius.circular(Radios.md),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Espacios.e3,
                runSpacing: Espacios.e1,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pieza.nombre,
                        style: Tipografia.cuerpo16Fuerte.copyWith(
                          color: Colores.textoPrincipal,
                        ),
                      ),
                      Text(
                        pieza.detalle ?? '',
                        style: Tipografia.cuerpo14.copyWith(
                          color: Colores.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    pieza.precio,
                    style: Tipografia.cuerpo16Fuerte.copyWith(
                      color: Colores.textoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnCuadricula extends StatelessWidget {
  const _EnCuadricula(this.pieza);

  final Pieza pieza;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Imagen(pieza.foto, radio: Radios.md),
        ),
        const SizedBox(height: Espacios.e2),
        Text(
          pieza.nombre,
          style: Tipografia.cuerpo14Fuerte.copyWith(
            color: Colores.textoPrincipal,
          ),
        ),
        Text(
          pieza.precio,
          style: Tipografia.cuerpo16Fuerte.copyWith(
            color: Colores.textoPrincipal,
          ),
        ),
      ],
    ),
  );
}

class _Historia extends StatelessWidget {
  const _Historia({super.key, required this.conFoto, required this.corregida});

  final bool conFoto;
  final bool corregida;

  static const double _altoDeFoto = 190;

  /// Desde aquí la foto va al lado del texto.
  static const double _paraIrAlLado = 560;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colores.fondoPeligro,
      borderRadius: BorderRadius.circular(Radios.lg),
    ),
    child: LayoutBuilder(
      builder: (context, caja) {
        final alLado =
            conFoto &&
            caja.maxWidth >= _paraIrAlLado &&
            !letraAgrandada(context);
        const foto = Imagen(Foto.manos);
        final texto = _texto();
        return alLado
            // El texto manda el alto, y la foto lo llena.
            ? Stack(
                children: [
                  Positioned.fill(right: caja.maxWidth / 2, child: foto),
                  Container(
                    constraints: const BoxConstraints(minHeight: _altoDeFoto),
                    margin: EdgeInsets.only(left: caja.maxWidth / 2),
                    alignment: Alignment.centerLeft,
                    child: texto,
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (conFoto) const SizedBox(height: _altoDeFoto, child: foto),
                  texto,
                ],
              );
      },
    ),
  );

  Widget _texto() => Padding(
    padding: const EdgeInsets.all(Espacios.e5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espacios.e3,
      children: [
        if (corregida) const BadgeTelar('Actualizado', tipo: TipoDeBadge.exito),
        const _Titulo(Taller.historia, color: Colores.textoInverso),
        Text(
          corregida ? Taller.biografiaCorregida : Taller.biografia,
          style: Tipografia.cuerpo16.copyWith(color: Colores.textoInverso),
        ),
      ],
    ),
  );
}

class _Tecnicas extends StatelessWidget {
  const _Tecnicas();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e4,
    children: [
      const _Titulo('Cómo lo hacemos'),
      Wrap(
        spacing: Espacios.e2,
        runSpacing: Espacios.e2,
        children: [
          for (final tecnica in Taller.tecnicas)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Espacios.e4,
                vertical: Espacios.e2,
              ),
              decoration: BoxDecoration(
                color: Colores.fondoSuperficie,
                borderRadius: BorderRadius.circular(Radios.completo),
                border: Border.all(color: Colores.bordeControl),
              ),
              child: Text(
                tecnica,
                style: Tipografia.cuerpo14Fuerte.copyWith(
                  color: Colores.textoPrincipal,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// Flota sobre los botones y baja hasta lo que se corrigió.
class _IrALaHistoria extends StatelessWidget {
  const _IrALaHistoria(this.alTocar);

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
        radio: Radios.completo,
        child: Container(
          constraints: const BoxConstraints(minHeight: Tamanos.toque),
          padding: const EdgeInsets.symmetric(
            horizontal: Espacios.e4,
            vertical: Espacios.e2,
          ),
          decoration: BoxDecoration(
            color: estados.elegir(
              normal: Colores.fondoSuperficie,
              hover: Colores.fondoSuperficieHover,
              presionado: Colores.fondoHundido,
              deshabilitado: null,
            ),
            borderRadius: BorderRadius.circular(Radios.completo),
            boxShadow: Sombras.flotante,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Espacios.e2,
            children: [
              Flexible(
                child: Text(
                  'Ver historia actualizada',
                  style: Tipografia.cuerpo14Fuerte.copyWith(
                    color: Colores.textoPrincipal,
                  ),
                ),
              ),
              const Icono(
                Iconos.chevronAbajo,
                tamano: Espacios.e5,
                color: Colores.iconoPrincipal,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
