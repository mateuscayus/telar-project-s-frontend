# Botón

Lo que se toca para avanzar o confirmar. En código, `Boton`.
Código: `design_system/lib/components/boton.dart`. Figma: [Botón](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2175).

## Cuándo usarlo

- **Principal:** el paso que sigue. Uno solo por pantalla.
- **Secundario:** la otra opción.
- **Peligro:** solo para borrar, y después de confirmar en un `Modal`.
- **Solo ícono** (`Boton.soloIcono`): acciones obvias, como dictar o cerrar.

Para elegir entre opciones visibles va `ChipTelar`; para ir a otra pantalla
desde una lista, `FilaDeLista`.

El texto es un verbo claro: «Guardar y continuar», no «Aceptar».

## Anatomía

- Caja de 52 de alto (`Tamanos.boton`), relleno `Espacios.e6` a los lados y
  `Espacios.e3` arriba y abajo, `Radios.completo` y `Sombras.boton`.
- Texto `Tipografia.cuerpo16Fuerte`; el ícono, a `Espacios.e2`, toma su color.
- Texto de apoyo, opcional: `Tipografia.cuerpo14` en `textoSecundario`, a
  `Espacios.e2` del botón.

## Variantes y tamaños

- `tipo`: `principal`, `secundario` o `peligro`.
- `icono`: opcional, antes del texto.
- `textoDeApoyo`: solo con `secundario`. Es donde va el saldo de créditos.
- `ajustado`: `Espacios.e3` a los lados en vez de `Espacios.e6`. Solo para dos
  botones lado a lado con textos que no entran de otra forma.
- Un solo alto. Mide lo que su texto, o llena el ancho que le den.

En una acción con IA, el costo va en el botón y el saldo debajo: «Mejorar foto ·
1 crédito» y «Tienes 5 créditos de IA».

## Estados

| Estado | Principal | Secundario | Peligro |
| --- | --- | --- | --- |
| Normal | `fondoAccion` | `fondoSuperficie`, borde `bordeFuerte` | `fondoPeligro` |
| Hover | `fondoAccionHover` | `fondoSuperficieHover` | `fondoPeligroHover` |
| Presionado | `fondoAccionPresionado` | `fondoHundido` | `fondoPeligroPresionado` |
| Deshabilitado | `fondoDeshabilitado`, borde `bordeSutil` | sin fondo, borde `bordeSutil` | igual que Principal |

- **Foco:** anillo `bordeFoco` de 2, separado 3.
- Presionado y deshabilitado no llevan sombra.
- Sin `alTocar` queda deshabilitado.
- Los colores cambian en 200 ms, o al instante con «reducir movimiento».
- **Cargando:** Figma no lo define y no existe todavía.

## Comportamiento

- En el teléfono, los del pie llenan el ancho. Apilados, el Principal va arriba;
  lado a lado, a la derecha. En tablets y plegables van lado a lado, en partes
  iguales.
- El texto nunca se corta: pasa a otra línea y el botón crece.
- Con el texto agrandado, dos botones lado a lado pasan a apilados. Lo hace la
  pantalla, no el botón.

## Accesibilidad

- Se anuncia como botón con su texto. `Boton.soloIcono` pide `etiqueta`.
- Responde a Enter y Espacio.
- Área táctil de 52. Textos sobre 4.5:1 en todos los estados.
