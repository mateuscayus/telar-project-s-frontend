import 'dart:ui';

/// Las familias de color, del 100 (claro) al 900 (oscuro).
///
/// Son la materia prima de `Colores`. Una pantalla o un componente no los usa
/// directo: por eso no se exportan desde `design_system.dart`.
abstract final class Primitivos {
  // Lino. Neutros cálidos: fondos, textos, bordes y la acción principal.
  static const lino0 = Color(0xFFFFFFFF);
  static const lino50 = Color(0xFFF7F0EA);
  static const lino100 = Color(0xFFEFE6DD);
  static const lino200 = Color(0xFFE2D9CF);
  static const lino300 = Color(0xFFC2B9B0);
  static const lino400 = Color(0xFFA39B93);
  static const lino500 = Color(0xFF857D76);
  static const lino600 = Color(0xFF6B645E);
  static const lino700 = Color(0xFF4F4A45);
  static const lino800 = Color(0xFF3A3633);
  static const lino900 = Color(0xFF1E1E1E);

  // Achiote. El naranja de Telar: acento de la IA y foco.
  static const achiote100 = Color(0xFFFCE3D2);
  static const achiote200 = Color(0xFFFBC7A9);
  static const achiote300 = Color(0xFFF8AA80);
  static const achiote400 = Color(0xFFF38D54);
  static const achiote500 = Color(0xFFEC6D13);
  static const achiote600 = Color(0xFFC2580E);
  static const achiote700 = Color(0xFF9A4409);
  static const achiote800 = Color(0xFF733305);
  static const achiote900 = Color(0xFF4F2203);
  static const achioteVivo = Color(0xFFE35D00);

  // Terracota. Error y peligro.
  static const terracota100 = Color(0xFFF4D3C6);
  static const terracota200 = Color(0xFFE5B2A1);
  static const terracota300 = Color(0xFFD4917C);
  static const terracota400 = Color(0xFFC37058);
  static const terracota500 = Color(0xFFB04E33);
  static const terracota600 = Color(0xFF903A26);
  static const terracota700 = Color(0xFF72271A);
  static const terracota800 = Color(0xFF551D13);
  static const terracota900 = Color(0xFF3A130C);
  static const terracotaVivo = Color(0xFFD92D20);

  // Oliva. Éxito.
  static const oliva100 = Color(0xFFDDE8C9);
  static const oliva200 = Color(0xFFBFD0A6);
  static const oliva300 = Color(0xFFA2B884);
  static const oliva400 = Color(0xFF86A162);
  static const oliva500 = Color(0xFF6B8A3F);
  static const oliva600 = Color(0xFF506C2F);
  static const oliva700 = Color(0xFF375020);
  static const oliva800 = Color(0xFF293D18);
  static const oliva900 = Color(0xFF1C2A10);

  // Ocre. Advertencia.
  static const ocre100 = Color(0xFFF3DFB8);
  static const ocre200 = Color(0xFFE4C895);
  static const ocre300 = Color(0xFFD6B172);
  static const ocre400 = Color(0xFFC79B4C);
  static const ocre500 = Color(0xFFB88418);
  static const ocre600 = Color(0xFF8C600E);
  static const ocre700 = Color(0xFF633F05);
  static const ocre800 = Color(0xFF4B3003);
  static const ocre900 = Color(0xFF352102);

  // Airampo. Lo destacado y de valor.
  static const airampo100 = Color(0xFFEEDCEC);
  static const airampo200 = Color(0xFFD6B4D2);
  static const airampo300 = Color(0xFFBD8CB9);
  static const airampo400 = Color(0xFFA4659F);
  static const airampo500 = Color(0xFF8A3E86);
  static const airampo600 = Color(0xFF732F6F);
  static const airampo700 = Color(0xFF5C2159);
  static const airampo800 = Color(0xFF441842);
  static const airampo900 = Color(0xFF2E0F2D);

  // Velo. Capa detrás de modales y hojas.
  static const velo60 = Color(0x991E1E1E);

  /// Cada familia con sus tonos, para mostrarlas en el catálogo.
  static const familias = <String, Map<String, Color>>{
    'Lino': {
      '0': lino0,
      '50': lino50,
      '100': lino100,
      '200': lino200,
      '300': lino300,
      '400': lino400,
      '500': lino500,
      '600': lino600,
      '700': lino700,
      '800': lino800,
      '900': lino900,
    },
    'Achiote': {
      '100': achiote100,
      '200': achiote200,
      '300': achiote300,
      '400': achiote400,
      '500': achiote500,
      '600': achiote600,
      '700': achiote700,
      '800': achiote800,
      '900': achiote900,
      'vivo': achioteVivo,
    },
    'Terracota': {
      '100': terracota100,
      '200': terracota200,
      '300': terracota300,
      '400': terracota400,
      '500': terracota500,
      '600': terracota600,
      '700': terracota700,
      '800': terracota800,
      '900': terracota900,
      'vivo': terracotaVivo,
    },
    'Oliva': {
      '100': oliva100,
      '200': oliva200,
      '300': oliva300,
      '400': oliva400,
      '500': oliva500,
      '600': oliva600,
      '700': oliva700,
      '800': oliva800,
      '900': oliva900,
    },
    'Ocre': {
      '100': ocre100,
      '200': ocre200,
      '300': ocre300,
      '400': ocre400,
      '500': ocre500,
      '600': ocre600,
      '700': ocre700,
      '800': ocre800,
      '900': ocre900,
    },
    'Airampo': {
      '100': airampo100,
      '200': airampo200,
      '300': airampo300,
      '400': airampo400,
      '500': airampo500,
      '600': airampo600,
      '700': airampo700,
      '800': airampo800,
      '900': airampo900,
    },
    'Velo': {'60': velo60},
  };
}
