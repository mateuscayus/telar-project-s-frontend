import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../sistema.dart';
import 'controles.dart';
import 'dispositivos.dart';
import 'foto_simulada.dart';
import 'ventanas_de_android.dart';

/// Qué respondió la persona al permiso. [preguntar]: todavía nada.
enum RespuestaDePermiso { preguntar, permitido, denegado }

/// Imita lo que haría el teléfono, con datos inventados. No usa la cámara, los
/// archivos ni la red de verdad.
///
/// En iPhone y iPad, la galería y el permiso son los del kit de iOS de Figma.
/// En Android, todas las ventanas son de Material 3.
class SistemaSimulado implements Sistema {
  SistemaSimulado({
    required this.nombreDeLaApp,
    this.galeria = const [],
    this.escena,
  });

  final String nombreDeLaApp;

  /// Las fotos del teléfono y lo que ve la cámara: rutas de imágenes del
  /// proyecto. Sin ellas se dibujan cuadros grises.
  final List<String> galeria;
  final String? escena;

  /// La mesa la actualiza con cada cambio de equipo.
  Plataforma plataforma = Plataforma.ios;

  final Map<Permiso, ValueNotifier<RespuestaDePermiso>> permisos = {
    for (final p in Permiso.values)
      p: ValueNotifier(RespuestaDePermiso.preguntar),
  };

  /// Los permisos como controles del panel (`?camara=denegado`).
  late final List<ControlDePanel<RespuestaDePermiso>> controles = [
    for (final p in Permiso.values)
      ControlDePanel(
        id: p.name,
        nombre: p.nombre,
        valor: permisos[p]!,
        opciones: const {
          RespuestaDePermiso.preguntar: 'Preguntar',
          RespuestaDePermiso.permitido: 'Permitido',
          RespuestaDePermiso.denegado: 'Denegado',
        },
      ),
  ];

  bool get _android => plataforma == Plataforma.android;

  /// Colores propios: las ventanas del sistema no usan el tema de la app.
  Widget _conTema(Widget child) => Theme(
    data: _android
        ? temaDeAndroid
        : ThemeData(
            colorSchemeSeed: Colors.blueGrey,
            platform: plataforma.target,
          ),
    child: child,
  );

  @override
  Future<bool> pedirPermiso(
    BuildContext context,
    Permiso permiso, {
    String? motivo,
  }) async {
    final respuesta = permisos[permiso]!;
    if (respuesta.value != RespuestaDePermiso.preguntar) {
      return respuesta.value == RespuestaDePermiso.permitido;
    }
    final si = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: _android ? veloDeAndroid : const Color(0x80000000),
      builder: (_) => _conTema(
        _android
            ? PermisoDeAndroid(
                permiso: permiso,
                nombreDeLaApp: nombreDeLaApp,
                motivo: motivo,
              )
            : _AlertaDeIos(
                titulo: '“$nombreDeLaApp” quiere ${permiso.pedido}',
                texto: motivo,
              ),
      ),
    );
    // Cerrar sin responder no cuenta como respuesta.
    if (si != null) {
      respuesta.value = si
          ? RespuestaDePermiso.permitido
          : RespuestaDePermiso.denegado;
    }
    return si ?? false;
  }

  @override
  Future<List<String>> elegirArchivos(
    BuildContext context, {
    bool varios = false,
  }) async =>
      await _pantallaCompleta<List<String>>(
        context,
        _SelectorDeArchivos(varios: varios),
      ) ??
      const [];

  @override
  Future<List<String>> elegirFotos(
    BuildContext context, {
    bool varias = false,
    List<String> elegidas = const [],
  }) async =>
      await showModalBottomSheet<List<String>>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: _android ? veloDeAndroid : null,
        builder: (_) => _conTema(
          _Galeria(
            fotos: {
              ...elegidas,
              if (galeria.isEmpty)
                for (var i = 1; i <= 9; i++) 'foto-0$i.jpg'
              else
                ...galeria,
            }.toList(),
            varias: varias,
            elegidas: elegidas,
          ),
        ),
      ) ??
      const [];

  @override
  Future<String?> tomarFoto(BuildContext context) async {
    if (!await pedirPermiso(context, Permiso.camara)) return null;
    if (!context.mounted) return null;
    return _pantallaCompleta<String>(context, _Camara(escena));
  }

  @override
  Future<void> compartir(BuildContext context, String contenido) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: _android ? veloDeAndroid : null,
        builder: (_) => _conTema(_HojaDeCompartir(contenido)),
      );

  @override
  Future<void> abrirEnlace(BuildContext context, Uri enlace) =>
      _pantallaCompleta<void>(context, _Navegador(enlace));

  // Como ventana emergente y no como página: para la mesa, la pantalla
  // abierta sigue siendo la de la app.
  Future<T?> _pantallaCompleta<T>(BuildContext context, Widget contenido) =>
      showGeneralDialog<T>(
        context: context,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => _conTema(contenido),
        transitionBuilder: (_, animacion, _, child) => SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animacion, curve: Curves.easeOut)),
          child: child,
        ),
      );
}

/// El azul de los botones de iOS.
const _azulDeIos = Color(0xFF0088FF);

/// La pregunta de iOS: vidrio, texto a la izquierda y dos botones en píldora.
class _AlertaDeIos extends StatelessWidget {
  const _AlertaDeIos({required this.titulo, this.texto});

  final String titulo;
  final String? texto;

  static const _letra = TextStyle(
    color: Colors.black,
    fontSize: 17,
    height: 22 / 17,
    letterSpacing: 0,
  );
  static final _fuerte = _letra.copyWith(fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) {
    final botones = [
      _boton(context, 'No permitir', false, const Color(0x29787880)),
      _boton(context, 'Permitir', true, _azulDeIos),
    ];
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: 300),
      insetPadding: const EdgeInsets.all(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 40),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: ColoredBox(
              color: const Color(0xD9E4E4E4),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Text(titulo, style: _fuerte),
                          if (texto != null) Text(texto!, style: _letra),
                        ],
                      ),
                    ),
                    // Con la letra grande no entran lado a lado.
                    if (MediaQuery.textScalerOf(context).scale(1) > 1.2)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: botones,
                      )
                    else
                      Row(
                        spacing: 8,
                        children: [for (final b in botones) Expanded(child: b)],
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

  Widget _boton(BuildContext context, String texto, bool si, Color fondo) =>
      TextButton(
        style: TextButton.styleFrom(
          backgroundColor: fondo,
          foregroundColor: si ? Colors.white : Colors.black,
          textStyle: _fuerte,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: const StadiumBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => Navigator.pop(context, si),
        child: Text(texto, textAlign: TextAlign.center),
      );
}

class _SelectorDeArchivos extends StatefulWidget {
  const _SelectorDeArchivos({required this.varios});

  final bool varios;

  @override
  State<_SelectorDeArchivos> createState() => _SelectorDeArchivosState();
}

class _SelectorDeArchivosState extends State<_SelectorDeArchivos> {
  static const _ejemplos = [
    'foto-01.jpg',
    'foto-02.jpg',
    'foto-03.jpg',
    'documento.pdf',
    'audio.m4a',
  ];
  final _elegidos = <String>{};

  void _tocar(String nombre) {
    if (!widget.varios) return Navigator.pop(context, [nombre]);
    setState(() {
      if (!_elegidos.remove(nombre)) _elegidos.add(nombre);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const CloseButton(),
      title: const Text('Archivos'),
      actions: [
        if (widget.varios)
          TextButton(
            onPressed: _elegidos.isEmpty
                ? null
                : () => Navigator.pop(context, _elegidos.toList()),
            child: const Text('Abrir'),
          ),
      ],
    ),
    body: ListView(
      children: [
        for (final nombre in _ejemplos)
          ListTile(
            leading: const Icon(Icons.insert_drive_file_outlined),
            title: Text(nombre),
            trailing: _elegidos.contains(nombre)
                ? const Icon(Icons.check)
                : null,
            onTap: () => _tocar(nombre),
          ),
      ],
    ),
  );
}

class _Galeria extends StatefulWidget {
  const _Galeria({
    required this.fotos,
    required this.varias,
    required this.elegidas,
  });

  final List<String> fotos;
  final bool varias;
  final List<String> elegidas;

  @override
  State<_Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<_Galeria> {
  late final _elegidas = [...widget.elegidas];

  void _tocar(String foto) => setState(() {
    if (_elegidas.remove(foto)) return;
    if (!widget.varias) _elegidas.clear();
    _elegidas.add(foto);
  });

  Widget _redondo({
    required IconData icono,
    required String nombre,
    required Color fondo,
    required Color color,
    required VoidCallback? alTocar,
  }) => IconButton(
    tooltip: nombre,
    style: IconButton.styleFrom(
      backgroundColor: fondo,
      foregroundColor: color,
      disabledBackgroundColor: _gris,
      fixedSize: const Size.square(44),
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
    onPressed: alTocar,
    icon: Icon(icono),
  );

  static const _gris = Color(0xFFF2F2F7);

  @override
  Widget build(BuildContext context) {
    final n = _elegidas.length;
    if (Theme.of(context).platform == TargetPlatform.android) {
      return GaleriaDeAndroid(
        fotos: widget.fotos,
        elegidas: _elegidas,
        alTocar: _tocar,
        alAgregar: () => Navigator.pop(context, _elegidas),
      );
    }
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.783,
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(38)),
        clipBehavior: Clip.antiAlias,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 5,
                    margin: const EdgeInsets.only(top: 6, bottom: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC4C4C7),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        _redondo(
                          icono: Icons.close,
                          nombre: 'Cerrar',
                          fondo: _gris,
                          color: Colors.black,
                          alTocar: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            n == 0
                                ? 'Fotos'
                                : n == 1
                                ? '1 seleccionada'
                                : '$n seleccionadas',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _redondo(
                          icono: Icons.check,
                          nombre: 'Agregar',
                          fondo: _azulDeIos,
                          color: Colors.white,
                          alTocar: n == 0
                              ? null
                              : () => Navigator.pop(context, _elegidas),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: _Pestanas(),
                  ),
                ],
              ),
            ),
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                // De a tres en cualquier teléfono, como en Figma.
                maxCrossAxisExtent: 146,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: widget.fotos.length,
              itemBuilder: (_, i) {
                final foto = widget.fotos[i];
                final elegida = _elegidas.contains(foto);
                return Semantics(
                  button: true,
                  selected: elegida,
                  label: 'Foto ${i + 1}',
                  child: GestureDetector(
                    onTap: () => _tocar(foto),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FotoSimulada(foto),
                        if (elegida)
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: _azulDeIos,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// «Fotos» y «Colecciones». Solo se dibuja: no hay colecciones que ver.
class _Pestanas extends StatelessWidget {
  const _Pestanas();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      padding: const EdgeInsets.all(2),
      decoration: const ShapeDecoration(
        color: Color(0x0F767680),
        shape: StadiumBorder(),
      ),
      child: Row(
        children: [
          for (final (nombre, elegida) in const [
            ('Fotos', true),
            ('Colecciones', false),
          ])
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 28),
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: elegida ? Colors.white : null,
                  shape: const StadiumBorder(),
                  shadows: [
                    if (elegida)
                      const BoxShadow(color: Color(0x0F000000), blurRadius: 10),
                  ],
                ),
                child: Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF6E6E73),
                    fontSize: 13.33,
                    fontWeight: elegida ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Camara extends StatelessWidget {
  const _Camara(this.escena);

  final String? escena;

  static const double _altoDeControles = 112;

  @override
  Widget build(BuildContext context) {
    // Acostado, los controles van al costado, como en el teléfono.
    final acostada = MediaQuery.orientationOf(context) == Orientation.landscape;
    final controles = [
      Expanded(
        child: Align(
          alignment: acostada ? Alignment.center : Alignment.centerLeft,
          child: Theme.of(context).platform == TargetPlatform.android
              ? IconButton(
                  tooltip: 'Cancelar',
                  color: Colors.white,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                )
              : TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size.square(48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancelar',
                    maxLines: 1,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                ),
        ),
      ),
      _disparador(context),
      Expanded(
        child: Align(
          alignment: acostada ? Alignment.center : Alignment.centerRight,
          child: SizedBox.square(
            dimension: 44,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: FotoSimulada(escena),
            ),
          ),
        ),
      ),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Material(
        color: const Color(0xFF1E1E1E),
        child: SafeArea(
          child: Flex(
            direction: acostada ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FotoSimulada(escena),
                ),
              ),
              SizedBox(
                height: acostada ? null : _altoDeControles,
                width: acostada ? _altoDeControles : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: acostada ? 0 : 28),
                  child: Flex(
                    direction: acostada ? Axis.vertical : Axis.horizontal,
                    verticalDirection: VerticalDirection.up,
                    children: controles,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _disparador(BuildContext context) => Semantics(
    button: true,
    label: 'Tomar foto',
    child: InkResponse(
      onTap: () => Navigator.pop(context, escena ?? 'foto-de-la-camara.jpg'),
      child: Container(
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    ),
  );
}

class _HojaDeCompartir extends StatelessWidget {
  const _HojaDeCompartir(this.contenido);

  final String contenido;

  @override
  Widget build(BuildContext context) {
    final opciones = SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(contenido, maxLines: 2),
              trailing: const CloseButton(),
            ),
            const Divider(height: 1),
            for (final (icono, nombre) in const [
              (Icons.chat_bubble_outline, 'Mensajes'),
              (Icons.mail_outline, 'Correo'),
              (Icons.copy, 'Copiar'),
            ])
              ListTile(
                leading: Icon(icono),
                title: Text(nombre),
                onTap: () => Navigator.pop(context),
              ),
          ],
        ),
      ),
    );
    return Theme.of(context).platform == TargetPlatform.android
        ? HojaDeAndroid(child: opciones)
        : Material(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: opciones,
          );
  }
}

class _Navegador extends StatelessWidget {
  const _Navegador(this.enlace);

  final Uri enlace;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const CloseButton(),
      title: Text(enlace.host, overflow: TextOverflow.ellipsis),
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Navegador simulado\n$enlace', textAlign: TextAlign.center),
      ),
    ),
  );
}
