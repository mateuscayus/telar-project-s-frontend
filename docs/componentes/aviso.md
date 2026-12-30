# Aviso

Un mensaje que se queda en la pantalla, cerca de lo que explica. En código, `Aviso`.
Código: `design_system/lib/components/aviso.dart`. Figma: [Aviso](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2184).

## Cuándo usarlo

Cuando hay algo que saber o resolver antes de seguir. Uno por pantalla. Para
confirmar algo que ya pasó va un `Toast`; para decidir, un `Modal`; para el
error de un campo, el `error` del propio campo.

El título dice qué pasa y la descripción qué hacer: «Falta el precio» y
«Agrégalo para poder publicar la pieza.». Si el título ya lo dice todo, la
descripción no va.

## Anatomía

- Caja con `Radios.md` y relleno `Espacios.e4`.
- Ícono a la izquierda, a `Espacios.e3`.
- Título `Tipografia.cuerpo16Fuerte` con el color del tipo; descripción
  `Tipografia.cuerpo14` en `textoPrincipal`.
- Acción opcional abajo a la derecha: 42 de alto, borde y texto del color del
  tipo.

## Variantes y tamaños

| `tipo` | Fondo | Ícono, título y acción |
| --- | --- | --- |
| `informacion` | `fondoHundido` | `textoPrincipal` |
| `exito` | `fondoExito` | `textoExito` |
| `advertencia` | `fondoAdvertencia` | `textoAdvertencia` |
| `error` | `fondoError` | `textoError` |

`accion` y `alTocarAccion` van juntas.

## Estados

El aviso no tiene. Los de su acción no están en Figma: usa los del botón
Secundario, con anillo de foco.

## Comportamiento

- Llena el ancho que le den. Los textos pasan a otra línea, no se cortan.
- No se cierra solo: se va cuando se resuelve.

## Accesibilidad

- El lector de pantalla dice el tipo, el título y la descripción juntos.
- La acción se ve de 42 y se toca en 48.
- Textos sobre 4.5:1 en los cuatro tipos.
