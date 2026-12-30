import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../icons/icono.dart';
import '../icons/trazo_de_icono.dart';
import '../tokens/colores.dart';
import '../tokens/dimensiones.dart';
import '../tokens/sombras.dart';
import '../tokens/tipografia.dart';
import 'base/capas.dart';
import 'boton.dart';

/// Ventana que interrumpe para pedir una decisión importante. Se abre con
/// `mostrarModal`. No es para informar.
class Modal extends StatelessWidget {
  const Modal({
    super.key,
    required this.titulo,
    required this.texto,
    required this.aceptar,
    required this.cancelar,
    this.icono,
    this.peligro = false,
  });

  /// La pregunta: «¿Descartar los cambios?».
  final String titulo;
  final String texto;

  /// El botón Principal, que dice lo que va a pasar: «Descartar».
  final String aceptar;

  /// El botón Secundario: «Seguir editando».
  final String cancelar;
  final TrazoDeIcono? icono;

  /// Si aceptar borra algo que no se puede deshacer.
  final bool peligro;

  static const double _circulo = 56;
  static const double _icono = 28;

  @override
  Widget build(BuildContext context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    role: SemanticsRole.alertDialog,
    label: titulo,
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colores.fondoSuperficie,
          borderRadius: BorderRadius.circular(Radios.lg),
          boxShadow: Sombras.flotante,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacios.e6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Espacios.e4,
            children: [
              if (icono != null)
                Container(
                  width: _circulo,
                  height: _circulo,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colores.fondoHundido,
                    shape: BoxShape.circle,
                  ),
                  child: Icono(
                    icono!,
                    tamano: _icono,
                    color: Colores.iconoPrincipal,
                  ),
                ),
              Semantics(
                header: true,
                child: Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Tipografia.titulo22.copyWith(
                    color: Colores.textoPrincipal,
                  ),
                ),
              ),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: Tipografia.cuerpo16.copyWith(
                  color: Colores.textoSecundario,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espacios.e3,
                children: [
                  Boton(
                    texto: aceptar,
                    tipo: peligro ? TipoDeBoton.peligro : TipoDeBoton.principal,
                    alTocar: () => Navigator.maybePop(context, true),
                  ),
                  Boton(
                    texto: cancelar,
                    tipo: TipoDeBoton.secundario,
                    alTocar: () => Navigator.maybePop(context, false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Abre el modal. Devuelve verdadero si se acepta y falso si se cancela. Con
/// tocar fuera, Esc o atrás no se decidió nada: devuelve null.
Future<bool?> mostrarModal(BuildContext context, Modal modal) {
  unaSolaCapa(context);
  return showDialog<bool>(
    context: context,
    useRootNavigator: false,
    barrierColor: Colores.fondoVelo,
    barrierLabel: 'Cerrar',
    animationStyle: animacion(context),
    builder: (_) => Center(
      child: Padding(
        padding: const EdgeInsets.all(Espacios.e6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Tamanos.anchoMaximo),
          child: modal,
        ),
      ),
    ),
  );
}
