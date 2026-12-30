# Switch

Enciende o apaga un ajuste, y se aplica al tocarlo. En código, `SwitchTelar`.
Código: `design_system/lib/components/switch.dart`. Figma: [Switch](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2179).

## Cuándo usarlo

Para ajustes que cambian al instante, sin botón de guardar. En una lista de
ajustes va dentro de `FilaDeLista.conSwitch`. Si hay que guardar después,
`CheckboxTelar`.

El texto va en positivo: «Mostrar el precio», no «Ocultar el precio».

## Anatomía

- Pista de 52 × 32 con `Radios.completo` y borde de 1.
- Perilla de 24 en `fondoSuperficie` con `Sombras.boton`, a `Espacios.e1` del
  borde.
- Texto `Tipografia.cuerpo16` a la izquierda, a `Espacios.e4`.

## Variantes y tamaños

- `conTexto`: en `false` se ve solo la pista. `texto` se sigue anunciando.

## Estados

| Estado | Apagado | Encendido |
| --- | --- | --- |
| Normal | `fondoHundido`, borde `bordeControl` | `fondoAccion` |
| Hover y presionado | `fondoHundido`, borde `bordeFuerte` | `fondoAccionHover` |
| Deshabilitado | `fondoDeshabilitado`, borde `bordeSutil` | `iconoDeshabilitado` |

- **Foco:** anillo `bordeFoco` de 2 alrededor de la pista.
- Sin `alCambiar` queda deshabilitado.

## Comportamiento

- Cambia tocando el texto o la pista.
- La perilla se desliza y el color cambia de a poco, en 200 ms; con «reducir
  movimiento», cambia de golpe.
- Si el texto es largo, pasa a otra línea.

## Accesibilidad

- Se anuncia como interruptor, activado o no.
- Área táctil de 48. Se distingue por la posición, no solo por el color.
