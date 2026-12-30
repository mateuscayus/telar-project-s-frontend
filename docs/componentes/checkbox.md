# Checkbox

Marca una o varias opciones de una lista. En código, `CheckboxTelar`.
Código: `design_system/lib/components/checkbox.dart`. Figma: [Checkbox](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2177).

## Cuándo usarlo

Cuando se puede elegir más de una: «¿Con qué materiales está hecha?». Arriba se
aclara: «Puedes elegir varios.». Si solo va una, `RadioTelar`. Si el cambio se
aplica al tocar, `SwitchTelar`.

Nada viene marcado por defecto.

## Anatomía

- Caja de 24 (`Tamanos.icono`) con `Radios.sm` y borde `bordeControl`.
- Marcada: fondo `fondoAccion` y check de 18 en `iconoInverso`.
- Texto `Tipografia.cuerpo16`, a `Espacios.e3`.

## Variantes y tamaños

- `conTexto`: en `false` se ve solo la caja. `texto` se sigue anunciando.
- `error`: la opción tiene un problema.

## Estados

| Estado | Sin marcar | Marcada |
| --- | --- | --- |
| Normal | `fondoSuperficie`, borde `bordeControl` | `fondoAccion` |
| Hover y presionado | `fondoSuperficieHover`, borde `bordeFuerte` | `fondoAccionHover` |
| Deshabilitado | `fondoDeshabilitado`, borde `bordeSutil` | `iconoDeshabilitado` |
| Error | borde `bordeError` de 2 | `fondoErrorFuerte` |

- **Foco:** anillo `bordeFoco` de 2 alrededor de la caja.
- Sin `alCambiar` queda deshabilitada.

## Comportamiento

Se toca toda la fila, también el texto. Si el texto es largo, pasa a otra línea.

El cambio es suave, de 200 ms, y directo con «reducir movimiento».

## Accesibilidad

- Se anuncia como casilla, marcada o no, y si tiene error.
- Área táctil de 48 (`Tamanos.toque`) aunque la caja mida 24.
- Bordes sobre 3:1.
