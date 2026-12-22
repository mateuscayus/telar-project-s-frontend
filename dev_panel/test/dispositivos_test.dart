import 'package:dev_panel/dev_panel.dart';
import 'package:dev_panel/src/ajustes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la mesa abre en iPhone 17, 402 × 874', () {
    expect(dispositivoInicial.id, 'iphone-17');
    final p = dispositivoInicial.pantalla(Postura.fija, Giro.vertical);
    expect(p.tamano, const Size(402, 874));
  });

  test('cada equipo tiene un id propio', () {
    final ids = dispositivos.map((d) => d.id).toSet();
    expect(ids.length, dispositivos.length);
  });

  test('girar un equipo intercambia el ancho y el alto', () {
    for (final d in dispositivos) {
      for (final par in d.pantallas.values) {
        expect(
          par.vertical.tamano,
          par.horizontal.tamano.flipped,
          reason: d.id,
        );
      }
    }
  });

  test('la barra de botones cambia las áreas solo en Android', () {
    final android = dispositivos.firstWhere((d) => d.id == 'android');
    EdgeInsets areas(Dispositivo d, Giro g) =>
        d.pantalla(Postura.fija, g, barra: BarraAndroid.botones).areas;
    expect(areas(android, Giro.vertical).bottom, 48);
    expect(areas(android, Giro.horizontal).right, 48);
    expect(areas(android, Giro.horizontal).bottom, 0);
    expect(areas(dispositivoInicial, Giro.vertical).bottom, 34);
  });

  group('la URL', () {
    test('fija la vista', () {
      final a = Ajustes.desdeUrl(const {
        'd': 'galaxy-z-fold-8-ultra',
        'postura': 'abierto',
        'giro': 'horizontal',
        'modo': 'oscuro',
        'texto': '200',
        'marco': 'no',
        'entrada': 'mouse',
      });
      expect(a.pantalla.tamano, const Size(835, 752));
      expect(a.oscuro, isTrue);
      expect(a.texto, 2);
      expect(a.marco, isFalse);
      expect(a.entrada, Entrada.mouse);
    });

    test('con valores desconocidos usa los iniciales', () {
      final a = Ajustes.desdeUrl(const {'d': 'x', 'texto': 'x', 'giro': 'x'});
      expect(a.dispositivo, dispositivoInicial);
      expect(a.texto, 1);
      expect(a.giro, Giro.vertical);
    });
  });

  test('al cambiar de equipo, la postura vuelve a una que exista', () {
    final fold = Ajustes.desdeUrl(const {
      'd': 'iphone-duo',
      'postura': 'abierto',
    });
    final otro = fold.copyWith(dispositivo: dispositivoInicial);
    expect(otro.postura, Postura.fija);
  });
}
