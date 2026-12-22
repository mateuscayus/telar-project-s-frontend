# Telar · Frontend

Base en Flutter para el prototipo y el design system. Por ahora no tiene
diseño del proyecto: solo la estructura, el dev panel y una pantalla de prueba.

## Qué hay en cada carpeta

| Carpeta | Para qué |
| --- | --- |
| `design_system/` | Tokens, tema, íconos y componentes. Vacío: tiene un tema gris provisional |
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
- **Cuenta:** datos de ejemplo, tamaño del texto y
  permisos del teléfono.
- **Pantalla:** los estados de la pantalla que está abierta.

En un teléfono la app abre sin marco, a pantalla completa.

### Abrir una vista exacta

Todo se puede fijar en la dirección, por ejemplo
`?d=galaxy-s26&texto=200&carga=error`.

| Parámetro | Valores |
| --- | --- |
| `d` | El `id` del equipo, en `dev_panel/lib/src/dispositivos.dart` |
| `postura` | `cerrado`, `abierto` |
| `giro` | `vertical`, `horizontal` |
| `barra` | `gestos`, `botones` |
| `entrada` | `tactil`, `mouse` |
| `texto` | `100`, `130`, `200` |
| `marco` | `si`, `no` |
| `zoom` | `ajustar`, `100` |
| `areas` | `si`, `no` |
| `panel` | `equipo`, `cuenta`, `pantalla` (abre el panel ahí) |
| `camara`, `microfono`, `fotos`, `notificaciones` | `preguntar`, `permitido`, `denegado` |
| `carga` | `listo`, `cargando`, `vacio`, `error`, `sinConexion` |
| `textos` | `normales`, `largos` |

## Cómo se suma lo que viene

- **Tokens y tema:** en `design_system/lib/tokens/` y `theme/`. Reemplazan a
  `TemaProvisional`, que se borra.
- **Un componente:** en `design_system/lib/components/`, exportado desde
  `design_system.dart`, con su entrada en `catalog/lib/main.dart` y su ficha en
  `docs/componentes/`.
- **Una pantalla:** en `prototype/lib/app/pantallas/`, con su nombre en
  `rutas.dart` y su lugar en `app.dart`.
- **Los estados de una pantalla:** el valor en `prototype/lib/app/estados.dart`
  y sus botones en `prototype/lib/dev/secciones.dart`.
- **Un equipo:** en `dev_panel/lib/src/dispositivos.dart`. Aparece solo en el
  panel y en el catálogo.

## Lo que es simulado

El teclado, los permisos, la cámara, los archivos, compartir y el navegador
son dibujos con datos inventados. La app los pide a través de `Sistema`
(`dev_panel/lib/sistema.dart`), así que se pueden cambiar por los reales sin
tocar las pantallas.
