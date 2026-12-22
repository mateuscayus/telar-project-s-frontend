import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../sistema.dart';
import 'controles.dart';
import 'dispositivos.dart';

/// Qué respondió la persona al permiso. [preguntar]: todavía nada.
enum RespuestaDePermiso { preguntar, permitido, denegado }

/// Imita lo que haría el teléfono, con datos inventados. No usa la cámara, los
/// archivos ni la red de verdad.
class SistemaSimulado implements Sistema {
  SistemaSimulado({required this.nombreDeLaApp});

  final String nombreDeLaApp;

  /// La mesa los actualiza con cada cambio de equipo o de modo.
  Plataforma plataforma = Plataforma.ios;
  bool oscuro = false;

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

  bool get _ios => plataforma == Plataforma.ios;

  /// Colores propios: las ventanas del sistema no usan el tema de la app.
  Widget _conTema(Widget child) => Theme(
    data: ThemeData(
      brightness: oscuro ? Brightness.dark : Brightness.light,
      colorSchemeSeed: Colors.blueGrey,
      platform: plataforma.target,
    ),
    child: child,
  );

  @override
  Future<bool> pedirPermiso(BuildContext context, Permiso permiso) async {
    final respuesta = permisos[permiso]!;
    if (respuesta.value != RespuestaDePermiso.preguntar) {
      return respuesta.value == RespuestaDePermiso.permitido;
    }
    final titulo = permiso == Permiso.notificaciones
        ? '«$nombreDeLaApp» quiere enviarte notificaciones'
        : '«$nombreDeLaApp» quiere acceder a: ${permiso.nombre}';
    void responder(BuildContext c, bool si) => Navigator.pop(c, si);

    final si = _ios
        ? await showCupertinoDialog<bool>(
            context: context,
            builder: (c) => _conTema(
              CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: oscuro ? Brightness.dark : Brightness.light,
                ),
                child: CupertinoAlertDialog(
                  title: Text(titulo),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => responder(c, false),
                      child: const Text('No permitir'),
                    ),
                    CupertinoDialogAction(
                      isDefaultAction: true,
                      onPressed: () => responder(c, true),
                      child: const Text('Permitir'),
                    ),
                  ],
                ),
              ),
            ),
          )
        : await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (c) => _conTema(
              AlertDialog(
                scrollable: true,
                title: Text(titulo),
                actions: [
                  TextButton(
                    onPressed: () => responder(c, false),
                    child: const Text('No permitir'),
                  ),
                  TextButton(
                    onPressed: () => responder(c, true),
                    child: const Text('Permitir'),
                  ),
                ],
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
  Future<String?> tomarFoto(BuildContext context) async {
    if (!await pedirPermiso(context, Permiso.camara)) return null;
    if (!context.mounted) return null;
    return _pantallaCompleta<String>(context, const _Camara());
  }

  @override
  Future<void> compartir(BuildContext context, String contenido) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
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

class _Camara extends StatelessWidget {
  const _Camara();

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black,
    child: SafeArea(
      child: Stack(
        children: [
          const Center(
            child: Icon(
              Icons.photo_camera_outlined,
              size: 64,
              color: Colors.white38,
            ),
          ),
          const Align(
            alignment: Alignment.topLeft,
            child: CloseButton(color: Colors.white),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Semantics(
                button: true,
                label: 'Tomar foto',
                child: InkResponse(
                  onTap: () => Navigator.pop(context, 'foto-de-la-camara.jpg'),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey, width: 4),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HojaDeCompartir extends StatelessWidget {
  const _HojaDeCompartir(this.contenido);

  final String contenido;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
    clipBehavior: Clip.antiAlias,
    child: SafeArea(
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
    ),
  );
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
