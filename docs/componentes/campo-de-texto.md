# Campo de texto

Donde se escribe un dato. En código, `CampoDeTexto`.
Código: `design_system/lib/components/campo_de_texto.dart`. Figma: [Campo de texto](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2181).

## Cuándo usarlo

Para datos que solo sabe quien los escribe: un nombre, un precio, una historia.
Si se puede elegir de una lista, va `Selector`, `RadioTelar` o `ChipTelar`. Los
textos largos ofrecen dictar.

## Anatomía

- Etiqueta siempre arriba, `Tipografia.cuerpo14Fuerte`. Si no es obligatorio,
  lleva «(opcional)».
- Caja de 52 de alto (`Tamanos.boton`) con `Radios.md` y relleno `Espacios.e4`.
- Texto escrito en `Tipografia.cuerpo16Fuerte`; ejemplo en
  `Tipografia.cuerpo16` y `textoTerciario`.
- Ayuda o error debajo, `Tipografia.cuerpo14`. Todo separado por `Espacios.e2`.

## Variantes y tamaños

- `lineas`: 1 por defecto. Con más, arranca de ese alto y crece con el texto.
- `teclado`: numérico para precio y medidas, de enlace para enlaces.
- `mayusculas`, `formato`, `accionDelTeclado`: como en Flutter.

## Estados

| Estado | Fondo | Borde |
| --- | --- | --- |
| Vacío | `fondoHundido` | `bordeControl` |
| Hover | el que tenía | `bordeFuerte` |
| Enfocado | `fondoSuperficie` | `bordeFuerte` y anillo `bordeFoco` |
| Con texto | `fondoSuperficie` | `bordeControl` |
| Error | `fondoSuperficie` | `bordeError` de 2 |
| Deshabilitado | `fondoDeshabilitado` | `bordeSutil` |

## Comportamiento

- El fondo y el borde cambian en 200 ms, o al instante con «reducir movimiento».
- El error reemplaza a la ayuda y dice cómo arreglarlo: «Escribe el precio con
  números, por ejemplo 120.».
- La etiqueta, la ayuda y el error pasan a otra línea si no entran.
- Con texto al 200 % la caja crece.

## Accesibilidad

- Se anuncia con su etiqueta, «(opcional)» si aplica, y la ayuda o el error.
- El error se lee solo al aparecer, y lleva ícono además del color.
- Textos sobre 4.5:1, también el ejemplo. Bordes sobre 3:1.
