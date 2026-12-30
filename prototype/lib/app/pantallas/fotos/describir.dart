import 'package:design_system/design_system.dart';
import 'package:dev_panel/sistema.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/cadencia.dart';
import '../../piezas/esperas.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../piezas/relevo.dart';
import '../../rutas.dart';

/// Contar cómo se quieren las fotos, escribiendo o hablando.
class PantallaDeDescribir extends StatefulWidget {
  const PantallaDeDescribir({super.key});

  @override
  State<PantallaDeDescribir> createState() => _PantallaDeDescribirState();
}

class _PantallaDeDescribirState extends State<PantallaDeDescribir>
    with ConEsperas {
  final _campo = TextEditingController(text: Estados.fotos.descripcion);
  final _foco = FocusNode();
  bool _escuchando = false;

  @override
  void initState() {
    super.initState();
    _campo.addListener(() => setState(() {}));
    _foco.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _campo.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _dictar() async {
    if (_escuchando) return _callar();
    final si = await SistemaDelTelefono.of(context)
        .pedirPermiso(context, Permiso.microfono);
    if (!mounted) return;
    // Sin micrófono queda escribir.
    if (!si) return _foco.requestFocus();
    _foco.unfocus();
    setState(() => _escuchando = true);
    final dicho = Cadencia(Pedido.descripcion);
    for (var i = 0; i < dicho.palabras.length; i++) {
      esperar(
        dicho.entra(i).round(),
        () => _campo.text = dicho.palabras.take(i + 1).join(' '),
      );
    }
    esperar(dicho.milisegundos + 400, _callar);
  }

  void _callar() {
    olvidarEsperas();
    setState(() => _escuchando = false);
  }

  void _enviar() {
    Estados.fotos.descripcion = _campo.text;
    if (_escuchando) _callar();
    Navigator.pushNamed(context, Rutas.fotosEntendiendo);
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    centrada: Columna.esAncha(context),
    contenido: [
      const Encabezado(
        'Cuéntanos cómo quieres tus fotos',
        texto:
            'Por ejemplo: fondo blanco y luz clara, como en una tienda en '
            'línea.',
        enLetraChica: true,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espacios.e2,
        children: [
          ExcludeSemantics(
            child: Text(
              'Tu descripción',
              style: Tipografia.cuerpo14Fuerte.copyWith(
                color: Colores.textoPrincipal,
              ),
            ),
          ),
          _caja(),
        ],
      ),
    ],
    acciones: [
      Boton(
        texto: 'Enviar descripción',
        alTocar: _campo.text.trim().isEmpty ? null : _enviar,
      ),
    ],
  );

  Widget _caja() {
    final activa = _escuchando || _foco.hasFocus;
    return AnimatedContainer(
      duration: duracionSuave(context),
      curve: curvaSuave,
      decoration: BoxDecoration(
        color: Colores.fondoSuperficie,
        borderRadius: BorderRadius.circular(Radios.md),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios.md),
        border: Border.all(
          color: activa ? Colores.bordeFuerte : Colores.bordeControl,
          width: activa ? Bordes.grosorFoco : Bordes.grosor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: 'Tu descripción',
            child: TextField(
              controller: _campo,
              focusNode: _foco,
              readOnly: _escuchando,
              minLines: 5,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: Tipografia.cuerpo16.copyWith(
                color: Colores.textoPrincipal,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.fromLTRB(
                  Espacios.e4,
                  Espacios.e4,
                  Espacios.e4,
                  0,
                ),
                hintText: _escuchando
                    ? null
                    : 'Toca para escribir cómo quieres tus fotos',
                hintMaxLines: 5,
                hintStyle: Tipografia.cuerpo16.copyWith(
                  color: Colores.textoTerciario,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacios.e4,
              0,
              Espacios.e2,
              Espacios.e2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Relevo(
                      alineacion: Alignment.centerLeft,
                      child: !_escuchando
                          ? null
                          : Text(
                              'Escuchando…',
                              style: Tipografia.cuerpo14.copyWith(
                                color: Colores.textoSecundario,
                              ),
                            ),
                    ),
                  ),
                ),
                _Microfono(escuchando: _escuchando, alTocar: _dictar),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Microfono extends StatelessWidget {
  const _Microfono({required this.escuchando, required this.alTocar});

  final bool escuchando;
  final VoidCallback alTocar;

  static const double _circulo = 40;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: escuchando ? 'Dejar de dictar' : 'Dictar',
    child: Tocable(
      alTocar: alTocar,
      dibujar: (estados) => AnilloDeFoco(
        visible: estados.enfocado,
        radio: Radios.completo,
        child: SizedBox.square(
          dimension: Tamanos.toque,
          child: Center(
            child: AnimatedContainer(
              duration: duracionSuave(context),
              curve: curvaSuave,
              width: _circulo,
              height: _circulo,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: escuchando
                    ? Colores.fondoInverso
                    : estados.elegir(
                        normal: null,
                        hover: Colores.fondoSuperficieHover,
                        presionado: Colores.fondoHundido,
                        deshabilitado: null,
                      ),
              ),
              child: Icono(
                Iconos.microfono,
                color: escuchando
                    ? Colores.iconoInverso
                    : Colores.iconoPrincipal,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Lo que la IA entendió de la descripción, antes de tocar la foto.
class PantallaDeEntendido extends StatelessWidget {
  const PantallaDeEntendido({super.key});

  static const _pasos = [
    'Fondo blanco liso',
    'Luz suave y pareja',
    'Colores fieles a la lana',
  ];
  static const double _numero = 28;

  @override
  Widget build(BuildContext context) => Pantalla(
    centrada: Columna.esAncha(context),
    contenido: [
      const Encabezado(
        'Esto entendimos',
        texto: 'La IA convirtió tu descripción en indicaciones más precisas.',
        enLetraChica: true,
      ),
      Container(
        padding: const EdgeInsets.all(Espacios.e4),
        decoration: BoxDecoration(
          color: Colores.fondoHundido,
          borderRadius: BorderRadius.circular(Radios.md),
        ),
        child: Text(
          Pedido.entendido,
          style: Tipografia.cuerpo16.copyWith(color: Colores.textoSecundario),
        ),
      ),
      Text(
        'Lo haremos en ${_pasos.length} pasos',
        style: Tipografia.cuerpo16Fuerte.copyWith(
          color: Colores.textoPrincipal,
        ),
      ),
      Column(
        spacing: Espacios.e3,
        children: [
          for (final (i, paso) in _pasos.indexed)
            MergeSemantics(
              child: Row(
                spacing: Espacios.e3,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: _numero,
                      minHeight: _numero,
                    ),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Colores.fondoHundido,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: Tipografia.cuerpo14Fuerte.copyWith(
                        color: Colores.textoPrincipal,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      paso,
                      style: Tipografia.cuerpo16.copyWith(
                        color: Colores.textoPrincipal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
    acciones: [
      Boton(
        texto: 'Empezar',
        alTocar: () {
          Estados.fotos.empezarPasos(Guia.descripcion);
          Navigator.pushNamed(context, Rutas.fotosPaso);
        },
      ),
      Boton(
        texto: 'Corregir descripción',
        tipo: TipoDeBoton.secundario,
        alTocar: () => Navigator.maybePop(context),
      ),
    ],
  );
}
