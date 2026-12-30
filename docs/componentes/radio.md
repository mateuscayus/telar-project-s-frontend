# Radio

Elige una sola opción de un grupo. En código, `RadioTelar`.
Código: `design_system/lib/components/radio.dart`. Figma: [Radio](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2178).

## Cuándo usarlo

Con 2 a 5 opciones que conviene ver juntas: «¿Cómo produces esta pieza?». Con 6
o más va un `Selector`; si se pueden elegir varias, `CheckboxTelar`.

## Anatomía

- Círculo de 24 (`Tamanos.icono`) con borde `bordeControl`.
- Marcado: fondo `fondoAccion` y punto de 9 en `fondoSuperficie`.
- Texto `Tipografia.cuerpo16`, a `Espacios.e3`.

## Variantes y tamaños

- `error`: falta elegir o la opción no sirve.

## Estados

| Estado | Sin marcar | Marcado |
| --- | --- | --- |
| Normal | `fondoSuperficie`, borde `bordeControl` | `fondoAccion` |
| Hover y presionado | `fondoSuperficieHover`, borde `bordeFuerte` | `fondoAccionHover` |
| Deshabilitado | `fondoDeshabilitado`, borde `bordeSutil` | `iconoDeshabilitado` |
| Error | borde `bordeError` de 2 | `fondoErrorFuerte` |

- **Foco:** anillo `bordeFoco` de 2 alrededor del círculo.
- Sin `alElegir` queda deshabilitado.

## Comportamiento

Se toca toda la fila. Tocar el que ya está marcado no lo desmarca. Quien lo usa
guarda cuál está elegido, así que nunca hay dos.

El cambio es suave, de 200 ms, y directo con «reducir movimiento».

## Accesibilidad

- Se anuncia como opción de un grupo, marcada o no, y si tiene error.
- Área táctil de 48. Bordes sobre 3:1.
