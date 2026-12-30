# Tabs

Cambia entre dos o tres vistas de lo mismo. En código, `Tabs`.
Código: `design_system/lib/components/tabs.dart`. Figma: [Tabs](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2182).

## Cuándo usarlo

Para separar contenido parecido: «Piezas», «Borradores», «Vendidas». Máximo 3.
No sirve para los pasos de un proceso: ahí van `PaginadorDePuntos` y botones.

## Anatomía

- Bloques del mismo ancho, de 48 de alto como mínimo, con `Radios.md` y
  `Espacios.e2` entre ellos. Sin sombra.
- Activa: `fondoAccion` y `Tipografia.cuerpo16Fuerte` en `textoInverso`.
- Las demás: `fondoSuperficie`, borde `bordeControl` y `Tipografia.cuerpo16` en
  `textoSecundario`.

## Variantes y tamaños

`textos` lleva 2 o 3. `activa` cuenta desde 0.

## Estados

| Estado | Activa | Las demás |
| --- | --- | --- |
| Hover y presionado | `fondoAccionHover` | `fondoSuperficieHover`, borde `bordeFuerte` |

- **Foco:** anillo `bordeFoco` de 2, separado 3.
- No tiene deshabilitado: una vista sin contenido muestra un `EstadoVacio`.

## Comportamiento

- El cambio es suave, de 200 ms, y directo con «reducir movimiento».
- Llena el ancho que le den.
- El texto nunca se corta. Si una palabra no entra en su bloque, por ejemplo con
  texto al 200 %, los bloques se apilan.

## Accesibilidad

- Se anuncia como pestaña, seleccionada o no, dentro de un grupo de pestañas.
- Área táctil de 48. Textos sobre 4.5:1.
