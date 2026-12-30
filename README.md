# Telar · Frontend

Prototipo y design system de Telar en Flutter: tokens, tema, íconos,
componentes y los flujos navegables.

## Qué hay en cada carpeta

| Carpeta | Para qué |
| --- | --- |
| `design_system/` | Tokens, tema, íconos y componentes |
| `dev_panel/` | La mesa de revisión. No sabe nada del proyecto y se puede reutilizar |
| `catalog/` | Cada componente aislado, en Widgetbook |
| `prototype/` | La app navegable, dentro de la mesa |
| `docs/` | Decisiones y fichas de componentes, con sus plantillas |

## Cómo se corre

Requiere Flutter con Dart 3.13.5 o más nuevo. Una sola vez, en la raíz:

```bash
flutter pub get
```

El prototipo en Chrome:

```bash
cd prototype && flutter run -d chrome
```

El catálogo en Chrome:

```bash
cd catalog && flutter run -d chrome
```

Formato, análisis y pruebas de todo el repo:

```bash
./tool/verificar.sh
```

## Cómo se publica

Cada cambio que llega a `main` se verifica, se compila y se publica solo en
GitHub Pages (`.github/workflows/publicar.yml`). En un PR solo se verifica.

Una sola vez hay que activarlo en GitHub: Settings › Pages › Source › GitHub
Actions.

## El dev panel

Se abre con la burbuja de abajo a la derecha, que se puede arrastrar.

- **Equipo:** dispositivo, posición, pliegue, barra de Android, entrada, marco,
  zoom y áreas seguras.
- **Cuenta:** tamaño del texto y permisos del teléfono.
- **Pantalla:** el flujo que se recorre, volver a empezarlo y los estados de la
  pantalla que está abierta.

En un teléfono la app abre sin marco, a pantalla completa.

### Abrir una vista exacta

Todo se puede fijar en la dirección, por ejemplo
`?d=galaxy-s26&texto=200&flujo=fotos`. Para caer en una pantalla se agrega su
ruta al final: `?texto=200#/perfil-vista`. Las rutas están en
`prototype/lib/app/rutas.dart`.

| Parámetro | Valores |
| --- | --- |
| `d` | El `id` del equipo, en `dev_panel/lib/src/dispositivos.dart` |
| `postura` | `cerrado`, `abierto` |
| `giro` | `vertical`, `horizontal` (solo tablets y plegables abiertos) |
| `barra` | `gestos`, `botones` |
| `entrada` | `tactil`, `mouse` |
| `texto` | `100`, `130`, `200` |
| `marco` | `si`, `no` |
| `zoom` | `ajustar`, `100` |
| `areas` | `si`, `no` |
| `panel` | `equipo`, `cuenta`, `pantalla` (abre el panel ahí) |
| `camara`, `microfono`, `fotos`, `notificaciones` | `preguntar`, `permitido`, `denegado` |
| `flujo` | `perfil`, `fotos` |

«Revisa tu perfil» está hecho, pero oculto. Para mostrarlo se quita
`oculto: true` en `prototype/lib/app/estados.dart`.

## Cómo se suma lo que viene

- **Tokens y tema:** en `design_system/lib/tokens/` y `theme/`. Las pantallas
  usan `Colores`, nunca `Primitivos`.
- **La fuente:** no está en el repo por su licencia. Cómo verla en tu equipo:
  `design_system/lib/fonts/LEEME.md`.
- **Un componente:** en `design_system/lib/components/`, exportado desde
  `design_system.dart`, con su entrada en `catalog/lib/componentes/` y su ficha
  en `docs/componentes/`.
- **Una pantalla:** en `prototype/lib/app/pantallas/`, en la carpeta de su
  flujo, con su nombre en `rutas.dart` y su lugar en `recorridos.dart`. Lo que
  comparten varias pantallas y no es un componente va en `piezas/`.
- **Un dato o una foto de ejemplo:** en `prototype/lib/app/datos.dart`, y la
  imagen en `prototype/assets/fotos/`.
- **Los estados de una pantalla:** el valor en `prototype/lib/app/estados.dart`
  y sus botones en `prototype/lib/dev/secciones.dart`.
- **Un equipo:** en `dev_panel/lib/src/dispositivos.dart`. Aparece solo en el
  panel y en el catálogo.

## Lo que es simulado

El teclado, los permisos, la cámara, la galería, los archivos, compartir y el
navegador son dibujos con datos inventados. La app los pide a través de `Sistema`
(`dev_panel/lib/sistema.dart`), así que se pueden cambiar por los reales sin
tocar las pantallas.

En iPhone y iPad, la galería, el permiso, la barra de estado y el teclado siguen
el kit de iOS de Figma. La letra no es la de Apple, que no se puede incluir. En
Android siguen el Material 3 Design Kit de Figma, con su paleta base. Las teclas
escriben en el campo enfocado, y también se puede usar el teclado de la
computadora. El color de fondo del teclado de iOS lo elige la app con
`tinteDelTeclado`.
