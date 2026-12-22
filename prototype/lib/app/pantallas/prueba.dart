import 'package:dev_panel/sistema.dart';
import 'package:flutter/material.dart';

import '../estados.dart';
import '../rutas.dart';

/// Pantalla provisional para comprobar que la base funciona. No es diseño del
/// proyecto: se borra cuando exista la primera pantalla real.
class PantallaDePrueba extends StatelessWidget {
  const PantallaDePrueba({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Base del prototipo')),
    body: SafeArea(
      child: ValueListenableBuilder(
        valueListenable: Estados.carga,
        builder: (_, carga, _) => switch (carga) {
          Carga.listo => const _Contenido(),
          Carga.cargando => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
          ),
          Carga.vacio => const _Mensaje('Todavía no hay nada aquí'),
          Carga.error => const _Mensaje('No se pudo cargar', reintentar: true),
          Carga.sinConexion => const _Mensaje(
            'Sin conexión a internet',
            reintentar: true,
          ),
        },
      ),
    ),
  );
}

class _Mensaje extends StatelessWidget {
  const _Mensaje(this.texto, {this.reintentar = false});

  final String texto;
  final bool reintentar;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        children: [
          Text(texto, textAlign: TextAlign.center),
          if (reintentar)
            OutlinedButton(
              onPressed: () => Estados.carga.value = Carga.listo,
              child: const Text('Reintentar'),
            ),
        ],
      ),
    ),
  );
}

class _Contenido extends StatefulWidget {
  const _Contenido();

  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  String _resultado = 'Todavía no se probó nada.';

  void _mostrar(String texto) {
    if (mounted) setState(() => _resultado = texto);
  }

  @override
  Widget build(BuildContext context) {
    final medio = MediaQuery.of(context);
    final sistema = SistemaDelTelefono.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ValueListenableBuilder(
          valueListenable: Estados.textos,
          builder: (_, textos, _) => Text(
            textos == Textos.largos
                ? 'Este es un texto de ejemplo mucho más largo de lo normal, '
                      'para comprobar que ocupa varias líneas sin cortarse ni '
                      'empujar a los demás elementos fuera de la pantalla.'
                : 'Texto de ejemplo.',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${medio.size.width.round()} × ${medio.size.height.round()}, '
          '${Theme.of(context).platform.name}, '
          'texto al ${(medio.textScaler.scale(100)).round()} %',
        ),
        const SizedBox(height: 16),
        const TextField(
          decoration: InputDecoration(labelText: 'Campo de texto'),
        ),
        const SizedBox(height: 16),
        const TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Campo de números'),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in Permiso.values)
              OutlinedButton(
                onPressed: () async {
                  final si = await sistema.pedirPermiso(context, p);
                  _mostrar('${p.nombre}: ${si ? 'permitido' : 'denegado'}');
                },
                child: Text('Permiso: ${p.nombre}'),
              ),
            OutlinedButton(
              onPressed: () async {
                final foto = await sistema.tomarFoto(context);
                _mostrar(foto ?? 'Sin foto');
              },
              child: const Text('Tomar foto'),
            ),
            OutlinedButton(
              onPressed: () async {
                final lista = await sistema.elegirArchivos(
                  context,
                  varios: true,
                );
                _mostrar(lista.isEmpty ? 'Sin archivos' : lista.join(', '));
              },
              child: const Text('Elegir archivos'),
            ),
            OutlinedButton(
              onPressed: () => sistema.compartir(context, 'Texto de ejemplo'),
              child: const Text('Compartir'),
            ),
            OutlinedButton(
              onPressed: () => sistema.abrirEnlace(
                context,
                Uri.parse('https://example.com'),
              ),
              child: const Text('Abrir enlace'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(liveRegion: true, child: Text(_resultado)),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.pushNamed(context, Rutas.detalle),
          child: const Text('Abrir otra pantalla'),
        ),
      ],
    );
  }
}
