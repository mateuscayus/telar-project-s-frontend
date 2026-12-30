import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../datos.dart';
import '../../estados.dart';
import '../../piezas/adjuntar.dart';
import '../../piezas/aviso_breve.dart';
import '../../piezas/elegir_fotos.dart';
import '../../piezas/entra.dart';
import '../../piezas/imagen.dart';
import '../../piezas/navegacion.dart';
import '../../piezas/pantalla.dart';
import '../../rutas.dart';

/// Elegir con qué fotos trabajar: nuevas, o de las que ya están en Telar.
class PantallaDeElegirFotos extends StatefulWidget {
  const PantallaDeElegirFotos({super.key});

  @override
  State<PantallaDeElegirFotos> createState() => _PantallaDeElegirFotosState();
}

class _PantallaDeElegirFotosState extends State<PantallaDeElegirFotos> {
  /// En el orden en que se tocaron.
  final _elegidas = [Pedido.pieza];

  Future<void> _agregar() async {
    final deLaGaleria = await mostrarBottomSheet<bool>(
      context,
      (hoja) => BottomSheetTelar(
        titulo: '¿Cómo quieres agregar fotos?',
        descripcion: 'Toma una foto ahora o elige varias de tu galería.',
        conCerrar: false,
        principal: Boton(
          texto: 'Elegir de la galería',
          alTocar: () => Navigator.pop(hoja, true),
        ),
        secundario: Boton(
          texto: 'Tomar foto',
          tipo: TipoDeBoton.secundario,
          alTocar: () => Navigator.pop(hoja, false),
        ),
      ),
    );
    if (deLaGaleria == null || !mounted) return;
    final fotos = deLaGaleria
        ? await elegirFotos(context, varias: true, elegidas: Pedido.fotos)
        : [?await tomarFoto(context)];
    if (fotos.isEmpty || !mounted) return;
    Estados.fotos.fotos = fotos;
    Navigator.pushNamed(context, Rutas.fotosTusFotos);
  }

  void _marcar(Foto foto) => setState(
    () =>
        _elegidas.contains(foto) ? _elegidas.remove(foto) : _elegidas.add(foto),
  );

  void _continuar() {
    Estados.fotos.fotos = [..._elegidas];
    Navigator.pushNamed(
      context,
      _elegidas.length > 1 ? Rutas.fotosEnConjunto : Rutas.fotosAnalizando,
    );
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    contenido: [
      const Encabezado(
        '¿Con qué fotos quieres trabajar?',
        texto: 'Elige una o varias fotos de tu pieza.',
      ),
      const _NoSePierde(),
      ZonaParaAdjuntar(texto: 'Toma o sube fotos', alTocar: _agregar),
      Text(
        'O elige de tus imágenes',
        style: Tipografia.cuerpo16Fuerte.copyWith(
          color: Colores.textoPrincipal,
        ),
      ),
      CuadriculaDeFotos(
        separacion: Espacios.e3,
        children: [
          for (final foto in Pedido.fotos)
            Miniatura(
              foto: foto,
              elegida: _elegidas.contains(foto),
              alTocar: () => _marcar(foto),
            ),
        ],
      ),
    ],
    acciones: [
      Boton(texto: 'Continuar', alTocar: _elegidas.isEmpty ? null : _continuar),
    ],
  );
}

class _NoSePierde extends StatelessWidget {
  const _NoSePierde();

  static const double _icono = 20;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Espacios.e3),
    decoration: BoxDecoration(
      color: Colores.fondoHundido,
      borderRadius: BorderRadius.circular(Radios.md),
    ),
    child: Row(
      spacing: Espacios.e2,
      children: [
        const Icono(
          Iconos.informacion,
          tamano: _icono,
          color: Colores.iconoPrincipal,
        ),
        Expanded(
          child: Text(
            'Editamos una copia. Tu foto original no cambia.',
            style: Tipografia.cuerpo14.copyWith(color: Colores.textoSecundario),
          ),
        ),
      ],
    ),
  );
}

/// Las fotos que se acaban de tomar o subir.
class PantallaDeFotosElegidas extends StatefulWidget {
  const PantallaDeFotosElegidas({super.key});

  @override
  State<PantallaDeFotosElegidas> createState() =>
      _PantallaDeFotosElegidasState();
}

class _PantallaDeFotosElegidasState extends State<PantallaDeFotosElegidas> {
  List<Foto> get _fotos => Estados.fotos.fotos;

  String get _cuantas =>
      _fotos.length == 1 ? '1 foto elegida' : '${_fotos.length} fotos elegidas';

  Future<void> _agregar() async {
    final fotos = await elegirFotos(context, varias: true, elegidas: _fotos);
    if (fotos.isEmpty || !mounted) return;
    setState(() => Estados.fotos.fotos = fotos);
  }

  @override
  Widget build(BuildContext context) => Pantalla(
    navegacion: const BarraDeNavegacion(),
    contenido: [
      Encabezado('Tus fotos', texto: '$_cuantas. Puedes agregar más.'),
      CuadriculaDeFotos(
        children: [
          for (final foto in _fotos)
            Entra(
              key: ValueKey(foto),
              child: AspectRatio(
                aspectRatio: 1,
                child: Imagen(foto, radio: Radios.md),
              ),
            ),
          CasillaParaAgregar(alTocar: _agregar),
        ],
      ),
    ],
    flotante: AvisoBreve(_cuantas, key: ObjectKey(_fotos)),
    acciones: [
      Boton(
        texto: 'Continuar',
        alTocar: () => Navigator.pushNamed(
          context,
          _fotos.length > 1 ? Rutas.fotosEnConjunto : Rutas.fotosAnalizando,
        ),
      ),
    ],
  );
}

/// Con varias fotos: editarlas juntas o una por una.
class PantallaEnConjunto extends StatelessWidget {
  const PantallaEnConjunto({super.key});

  static const _maximo = 3;
  static const double _proporcion = 1.11;

  @override
  Widget build(BuildContext context) {
    void seguir() => Navigator.pushNamed(context, Rutas.fotosAnalizando);
    return Pantalla(
      navegacion: const BarraDeNavegacion(),
      centrada: Columna.esAncha(context),
      contenido: [
        CuadriculaDeFotos(
          separacion: Espacios.e3,
          children: [
            for (final foto in Estados.fotos.fotos.take(_maximo))
              AspectRatio(
                aspectRatio: _proporcion,
                child: Imagen(foto, radio: Radios.md),
              ),
          ],
        ),
        const Encabezado(
          '¿Quieres editarlas todas en conjunto?',
          texto:
              'Elegiste varias fotos. Podemos editarlas juntas con los mismos '
              'pasos o una por una.',
        ),
      ],
      acciones: [
        Boton(texto: 'Sí, editar en conjunto', alTocar: seguir),
        Boton(
          texto: 'Una por una',
          tipo: TipoDeBoton.secundario,
          alTocar: seguir,
        ),
      ],
    );
  }
}
