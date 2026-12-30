# Cambios

Formato de [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## Sin publicar

### Agregado

- Estructura del repo: design system vacío, dev panel, catálogo y prototipo.
- Dev panel con 13 dispositivos, tamaño del texto, permisos, estados por
  pantalla y vista configurable por URL.
- Logo de Apple o de Android en cada dispositivo del panel.
- Simulaciones del teléfono: teclado, permisos, cámara, archivos, compartir y
  navegador.
- Publicación automática del prototipo en GitHub Pages.
- Fundamentos del design system: colores, tipografía, espacios, radios, sombras
  y el tema `TemaTelar`.
- `Icono` y los 91 íconos del proyecto.
- Fundamentos en el catálogo.
- `Boton`: principal y secundario, con ícono, solo ícono y texto de apoyo.
- `CampoDeTexto`, de una o varias líneas, con ayuda, error y opcional.
- `Selector` y `Menu`; con muchas opciones se abre como hoja.
- `CheckboxTelar`, `RadioTelar` y `SwitchTelar`.
- `ChipTelar` y `BadgeTelar`.
- `Aviso`, con descripción y acción opcionales.
- `Toast` y `TooltipTelar`.
- `Modal` y `BottomSheetTelar`.
- `EstadoVacio`.
- `FilaDeLista`.
- `Tabs`.
- Cambio suave, de 200 ms, al elegir en radio, checkbox, chip, switch y tabs, y
  en las tarjetas y fotos del prototipo.
- `Boton` y `CampoDeTexto` también pasan de un estado a otro sin saltar.
- En tablets y plegables el contenido usa el ancho de la pantalla, con los
  botones del pie lado a lado y las fotos grandes enteras.
- En los teléfonos la app va solo en vertical. Gira en tablets y en plegables
  abiertos.
- En pantallas anchas, los globos del chat se alargan y las pantallas con poco
  contenido lo llevan al centro, con el título siempre arriba.
- El pie fijo lleva una línea y una sombra mientras tapa contenido.
- Presentación del perfil: el retrato crece sin deformarse y la hoja sube.
- Cada estilo de foto se funde en el color de su propia muestra. La foto va
  arriba y el texto abajo también en horizontal, con la pieza entera.
- En pantallas anchas, el saldo de créditos va centrado con su botón.
- En tablets y plegables, el antes y después y las fotos que van solas toman todo
  el alto libre y siguen siendo cuadradas.
- El teclado simulado sube y baja deslizándose, y la pantalla lo acompaña. Sus
  teclas escriben en el campo.
- En el chat, la respuesta la escribe la persona: el campo empieza vacío.
- `PaginadorDePuntos` y `PaginadorNumerico`.
- Todos los componentes en el catálogo, con sus variantes, estados y uso, y una
  ficha para cada uno en `docs/componentes/`.
- Los tres flujos en el prototipo, con sus datos y fotos de ejemplo: Crea tu
  perfil, Revisa tu perfil (oculto por ahora) y Mejora tus fotos.
- Selector de flujo y «Volver a empezar» en el dev panel.
- Conversación por voz: la onda se mueve distinto al hablar, escuchar y pensar,
  y sigue el ritmo de las palabras, que aparecen una por una. En el chat, la IA
  también escribe palabra por palabra.
- Simulación de la galería de fotos, la escena de la cámara, el motivo de los
  permisos y las barras claras sobre pantallas oscuras.
- En los iPhone y iPad del dev panel, la galería, los permisos, la barra de
  estado y el teclado del kit de iOS de Figma. En los Android, los de Material 3.

### Quitado

- `TemaProvisional`, reemplazado por `TemaTelar`.
- Las pantallas de relleno `prueba` y `detalle`, y sus controles del panel.
