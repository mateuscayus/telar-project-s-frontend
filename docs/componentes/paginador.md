# Paginador

Dice en qué parte estás y deja moverse. En código, `PaginadorDePuntos` y
`PaginadorNumerico`.
Código: `design_system/lib/components/paginador.dart`. Figma: [Paginador](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2191).

## Cuándo usarlo

- **Puntos:** hasta 5 fotos o pasos. En pasos, con el texto «Paso 2 de 4».
- **Números:** listas largas, de varias páginas.

Para cambiar entre vistas distintas van `Tabs`.

## Anatomía

- **Puntos:** de 8 en `fondoIndicador`, a `Espacios.e2`. El actual es una barra
  de 24 × 8 en `fondoAccion`. El texto va al lado, en `Tipografia.cuerpo14`.
- **Números:** cajas de 48 con `Radios.md`, borde `bordeControl` y
  `Tipografia.cuerpo16Fuerte`, a `Espacios.e1`. La actual, en `fondoAccion`.

## Variantes y tamaños

- `actual` cuenta desde 1 en los dos.
- `PaginadorDePuntos`: `total` hasta 5. `pasos` muestra el texto.
- `PaginadorNumerico`: 7 lugares como máximo con las flechas. Lo que no entra se
  resume con «…».

## Estados

Los puntos no se tocan. Los números:

- **Hover y presionado:** `fondoSuperficieHover`, borde `bordeFuerte`.
- **Foco:** anillo `bordeFoco` de 2, separado 3.
- **Deshabilitado:** la flecha en la primera y en la última página, en
  `fondoDeshabilitado`.

## Comportamiento

- En pantallas angostas, los números pierden la separación y, si hace falta,
  muestran uno menos.
- La barra de los puntos se mueve; con «reducir movimiento», cambia de golpe.

## Accesibilidad

- Los puntos se anuncian como «Paso 2 de 4» o «Página 2 de 4».
- Los números, como «Página 3», seleccionada o no; las flechas, «Página
  anterior» y «Página siguiente».
- El actual se distingue por su forma. Los demás puntos quedan por debajo de 3:1
  a propósito: no llevan información que no esté en el anuncio.
- Área táctil de 48.
