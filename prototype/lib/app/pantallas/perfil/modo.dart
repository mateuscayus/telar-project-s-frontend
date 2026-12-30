import 'package:design_system/design_system.dart';
import 'package:dev_panel/sistema.dart';
import 'package:flutter/material.dart';

import '../../estados.dart';
import '../../piezas/imagen.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';

/// Elegir si se responde hablando o escribiendo.
class PantallaDeModo extends StatefulWidget {
  const PantallaDeModo({super.key});

  @override
  State<PantallaDeModo> createState() => _PantallaDeModoState();
}

class _PantallaDeModoState extends State<PantallaDeModo> {
  void _elegir(Modo modo) => setState(() => Estados.perfil.modo = modo);

  Future<void> _empezar() async {
    if (Estados.perfil.modo == Modo.chat) {
      return _abrir(Rutas.perfilChat);
    }
    final si = await SistemaDelTelefono.of(context).pedirPermiso(
      context,
      Permiso.microfono,
      motivo: 'Necesitamos escucharte para armar tu perfil por voz.',
    );
    if (!mounted) return;
    // Sin micrófono queda el chat, ya elegido.
    si ? _abrir(Rutas.perfilVoz) : _elegir(Modo.chat);
  }

  void _abrir(String ruta) => Navigator.pushNamed(context, ruta);

  @override
  Widget build(BuildContext context) => Pantalla(
    centrada: Columna.esAncha(context),
    separacion: Espacios.e5,
    contenido: [
      const Encabezado(
        '¿Cómo prefieres crear tu perfil?',
        texto:
            'La IA de Telar te hará unas preguntas sobre ti y tu oficio. Toma '
            'unos 10 minutos.',
        separacion: Espacios.e5,
      ),
      _LasDos(
        children: [
          for (final (modo, icono, titulo, texto) in const [
            (
              Modo.voz,
              Iconos.microfono,
              'Por voz',
              'Responde hablando, como en una llamada',
            ),
            (
              Modo.chat,
              Iconos.mensaje,
              'Por chat',
              'Responde escribiendo, como en un mensaje',
            ),
          ])
            _Tarjeta(
              icono: icono,
              titulo: titulo,
              texto: texto,
              elegida: Estados.perfil.modo == modo,
              alTocar: () => _elegir(modo),
            ),
        ],
      ),
    ],
    acciones: [Boton(texto: 'Empezar', alTocar: _empezar)],
  );
}

/// Una sobre otra en el teléfono y lado a lado en una pantalla ancha.
class _LasDos extends StatelessWidget {
  const _LasDos({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Columna.esAncha(context) && !letraAgrandada(context)
      ? IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espacios.e3,
            children: [for (final c in children) Expanded(child: c)],
          ),
        )
      : Column(spacing: Espacios.e3, children: children);
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.icono,
    required this.titulo,
    required this.texto,
    required this.elegida,
    required this.alTocar,
  });

  final TrazoDeIcono icono;
  final String titulo;
  final String texto;
  final bool elegida;
  final VoidCallback alTocar;

  static const double _icono = 44;
  static const double _lugarDelIcono = 56;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    inMutuallyExclusiveGroup: true,
    checked: elegida,
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.md,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            AnimatedContainer(
              duration: duracionSuave(context),
              curve: curvaSuave,
              padding: const EdgeInsets.fromLTRB(
                Espacios.e6,
                Espacios.e5,
                Espacios.e8 + Espacios.e4,
                Espacios.e5,
              ),
              decoration: BoxDecoration(
                color: estados.elegir(
                  normal: null,
                  hover: Colores.fondoSuperficie,
                  presionado: Colores.fondoHundido,
                  deshabilitado: null,
                ),
                borderRadius: BorderRadius.circular(Radios.md),
              ),
              // El borde va encima: así el grueso no mueve nada.
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radios.md),
                border: elegida
                    ? Border.all(
                        color: Colores.bordeFuerte,
                        width: Bordes.grosorFoco,
                      )
                    : Border.all(color: Colores.bordeControl),
              ),
              child: Row(
                spacing: Espacios.e5,
                children: [
                  SizedBox.square(
                    dimension: _lugarDelIcono,
                    child: Center(
                      child: Icono(
                        icono,
                        tamano: _icono,
                        aEscala: true,
                        color: Colores.iconoPrincipal,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Espacios.e1,
                      children: [
                        Text(
                          titulo,
                          style: Tipografia.cuerpo16Fuerte.copyWith(
                            color: Colores.textoPrincipal,
                          ),
                        ),
                        Text(
                          texto,
                          style: Tipografia.cuerpo14.copyWith(
                            color: Colores.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: Espacios.e3,
              top: Espacios.e3,
              child: MarcaDeElegido(elegido: elegida),
            ),
          ],
        ),
      ),
    ),
  );
}
