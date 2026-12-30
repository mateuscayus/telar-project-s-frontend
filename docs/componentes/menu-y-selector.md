# Menú y selector

Una lista corta que se abre para elegir. En código, `Menu` y `Selector`.
Código: `design_system/lib/components/menu.dart` y `selector.dart`. Figma:
[Menú y selector](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2187).

## Cuándo usarlo

- **Selector:** elegir un valor en un formulario, como la categoría.
- **Menú:** acciones de algo, como «Editar» o «Compartir».

| Cuántas opciones | Qué va |
| --- | --- |
| 1 o 2 | Botones |
| 3 a 5 | `Menu` |
| 6 o más | `BottomSheetTelar` |

El `Selector` elige solo entre menú y hoja. «Eliminar» va al final.

## Anatomía

- **Selector:** la misma etiqueta, caja y error que el campo de texto, con un
  chevron a la derecha.
- **Menú:** caja en `fondoSuperficie`, `Radios.md`, `Sombras.flotante` y relleno
  `Espacios.e2`.
- **Opción:** 52 de alto (`Tamanos.boton`), `Radios.md`, `Tipografia.cuerpo16` e
  ícono opcional. Elegida: `fondoHundido`, texto fuerte y check.

## Variantes y tamaños

- `mostrarMenu(context, opciones: ...)` abre el menú junto a lo que se tocó y
  devuelve lo elegido.
- El menú del selector mide lo mismo que su caja; el de acciones, lo que su
  contenido.

## Estados

| Opción | Normal | Elegida |
| --- | --- | --- |
| Normal | sin fondo | `fondoHundido` |
| Hover | `fondoSuperficieHover` | `fondoHundidoHover` |
| Presionado | `fondoHundido` | `fondoHundidoPresionado` |
| Deshabilitado | `textoDeshabilitado` | `textoDeshabilitado` |

- **Foco:** anillo `bordeFoco` de 2.
- El selector tiene los mismos estados que el campo de texto: beige vacío y
  blanco con valor. Abierto, el chevron apunta arriba.
- Figma solo pinta el borde del selector con error. Aquí también lleva el
  mensaje, como el campo de texto.

## Comportamiento

- El menú se abre debajo, o arriba si ahí hay más lugar, y se desplaza si no
  entra. Sigue a su ancla si el teléfono gira.
- Se cierra al elegir, tocando fuera, con Esc o con atrás.
- Los textos pasan a otra línea, no se cortan.
- Aparece con un fundido; con «reducir movimiento», de golpe.

## Accesibilidad

- El selector se anuncia con su etiqueta, su valor, si está abierto y su error.
- Cada opción se anuncia como botón, seleccionada o no.
- Se recorre con Tab y las flechas, y se elige con Enter o Espacio.
