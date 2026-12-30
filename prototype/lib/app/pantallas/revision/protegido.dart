import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';
import 'cambio.dart';
import 'riesgos.dart';

/// Los tres cambios, uno por acordeón, antes de publicar.
class PantallaProtegido extends StatefulWidget {
  const PantallaProtegido({super.key});

  @override
  State<PantallaProtegido> createState() => _PantallaProtegidoState();
}

class _PantallaProtegidoState extends State<PantallaProtegido> {
  /// Uno a la vez. Null: todos cerrados.
  Dato? _abierto = Dato.historia;

  RevisionEnCurso get _revision => Estados.revision;

  String _razon(Dato dato) => switch (dato) {
    Dato.historia =>
      _revision.conIa
          ? 'Quitamos tu dirección exacta.'
          : 'Cambiaste tu dirección por la ciudad.',
    Dato.contacto =>
      _revision.conIa
          ? 'Ocultamos tu número personal.'
          : 'Ocultaste tu número personal.',
    Dato.foto =>
      _revision.fotoCambiada
          ? 'Cambiaste la foto por otra.'
          : _revision.conIa
          ? 'Recortamos la foto.'
          : 'Recortaste el número de tu casa.',
  };

  Future<void> _corregir() async {
    await Navigator.pushNamed(
      context,
      _revision.conIa ? Rutas.revisionAjustar : Rutas.revisionAMano,
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    contenido: [
      const CirculoDeEstado(Iconos.check, resuelto: true),
      Encabezado(
        'Ya está protegido',
        texto: _revision.conIa
            ? 'Cambiamos 3 cosas. Tócalas para verlas.'
            : 'Revisamos tus cambios: ya no hay riesgos.',
      ),
      Column(
        children: [
          for (final (dato, titulo) in const [
            (Dato.historia, 'Historia'),
            (Dato.contacto, 'Contacto'),
            (Dato.foto, 'Foto de la pieza'),
          ])
            _Acordeon(
              titulo: titulo,
              razon: _razon(dato),
              abierto: _abierto == dato,
              conLinea: dato != Dato.foto,
              alTocar: () =>
                  setState(() => _abierto = _abierto == dato ? null : dato),
              child: _Cambio(dato),
            ),
        ],
      ),
    ],
    acciones: [
      Boton(
        texto: 'Publicar',
        alTocar: () => Navigator.pushNamed(context, Rutas.revisionPublicado),
      ),
      Boton(
        texto: 'Corregir a mano',
        tipo: TipoDeBoton.secundario,
        alTocar: _corregir,
      ),
    ],
  );
}

class _Acordeon extends StatelessWidget {
  const _Acordeon({
    required this.titulo,
    required this.razon,
    required this.abierto,
    required this.conLinea,
    required this.alTocar,
    required this.child,
  });

  final String titulo;
  final String razon;
  final bool abierto;
  final bool conLinea;
  final VoidCallback alTocar;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: conLinea
          ? const Border(bottom: BorderSide(color: Colores.bordeSutil))
          : null,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          button: true,
          enabled: true,
          expanded: abierto,
          child: Tocable(
            alTocar: alTocar,
            dibujar: (estados) => AnilloDeFoco(
              visible: estados.enfocado,
              radio: Radios.sm,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Espacios.e4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espacios.e3,
                  children: [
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
                            razon,
                            style: Tipografia.cuerpo14.copyWith(
                              color: Colores.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icono(
                      abierto ? Iconos.chevronArriba : Iconos.chevronAbajo,
                      color: Colores.iconoPrincipal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : Durations.medium2,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: abierto
              ? Padding(
                  padding: const EdgeInsets.only(bottom: Espacios.e5),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    ),
  );
}

class _Cambio extends StatelessWidget {
  const _Cambio(this.dato);

  final Dato dato;

  static const _relleno = EdgeInsets.symmetric(
    horizontal: Espacios.e4,
    vertical: Espacios.e3,
  );

  @override
  Widget build(BuildContext context) {
    final r = Estados.revision;
    final foto = r.foto ?? RevisionEnCurso.fotoDeLaIa;
    final antes = switch (dato) {
      Dato.historia => _texto(Riesgos.historia),
      Dato.contacto => _texto(Riesgos.contacto),
      Dato.foto => const FotoDeLaPieza(recorte: Riesgos.encuadre),
    };
    final ahora = dato == Dato.foto
        ? FotoDeLaPieza(foto: foto.foto, recorte: foto.recorte)
        : _texto(r.textos[dato]!, nuevo: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espacios.e3,
      children: [
        CajaDeAntes(
          relleno: _relleno,
          child: _conNombre('Antes', TipoDeBadge.advertencia, antes),
        ),
        CajaDeAhora(
          relleno: _relleno,
          child: _conNombre('Ahora', TipoDeBadge.exito, ahora),
        ),
      ],
    );
  }

  Widget _conNombre(String nombre, TipoDeBadge tipo, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Espacios.e2,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: BadgeTelar(nombre, tipo: tipo),
      ),
      child,
    ],
  );

  Widget _texto(String texto, {bool nuevo = false}) => Text(
    texto,
    style: (nuevo ? Tipografia.cuerpo16Fuerte : Tipografia.cuerpo16).copyWith(
      color: nuevo ? Colores.textoPrincipal : Colores.textoSecundario,
    ),
  );
}
