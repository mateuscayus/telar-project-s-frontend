# Chip

Una opción que se prende y se apaga, a la vista. En código, `ChipTelar`.
Código: `design_system/lib/components/chip.dart`. Figma: [Chip](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2180).

## Cuándo usarlo

Con pocas opciones cortas que conviene ver a la vez: «¿Qué técnicas usas?». La
IA puede dejar algunas elegidas como sugerencia. Con textos largos va
`CheckboxTelar`; si solo informa, `BadgeTelar`.

## Anatomía

- Caja de 44 de alto con `Radios.completo`, relleno `Espacios.e4` a los lados.
- Texto `Tipografia.cuerpo14Fuerte`.
- Elegido: check de 20 antes del texto, a `Espacios.e1`.

## Variantes y tamaños

Un solo tamaño. Mide lo que su texto. En grupo van en un `Wrap` con
`Espacios.e2` entre ellos.

## Estados

| Estado | Sin elegir | Elegido |
| --- | --- | --- |
| Normal | `fondoSuperficie`, borde `bordeControl` | `fondoAccion` |
| Hover | `fondoSuperficieHover`, borde `bordeFuerte` | `fondoAccionHover` |
| Presionado | `fondoHundido`, borde `bordeControl` | `fondoAccionPresionado` |
| Deshabilitado | `fondoDeshabilitado`, borde `bordeSutil` | `iconoDeshabilitado` |

- **Foco:** anillo `bordeFoco` de 2, separado 3.
- Sin `alCambiar` queda deshabilitado.

## Comportamiento

El texto nunca se corta: pasa a otra línea y el chip crece. Al elegirlo se
ensancha por el check.

El cambio es suave, de 200 ms, y directo con «reducir movimiento».

## Accesibilidad

- Se anuncia como botón, seleccionado o no.
- Se ve de 44 y se toca en 48.
- Se distingue por el check, no solo por el color.
