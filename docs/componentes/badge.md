# Badge

Una etiqueta corta que informa y no se toca. En código, `BadgeTelar`.
Código: `design_system/lib/components/badge.dart`. Figma: [Badge](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2176).

## Cuándo usarlo

Para decir en una o dos palabras el estado o una cualidad de algo: «Publicada»,
«Pieza única». Si se toca, es un `ChipTelar`. Si explica qué hacer, un `Aviso`.

## Anatomía

- Caja con `Radios.sm`, relleno `Espacios.e2` a los lados y `Espacios.e1` arriba
  y abajo.
- Ícono de 16 y texto `Tipografia.cuerpo14Fuerte`, a `Espacios.e1`.

## Variantes y tamaños

| `tipo` | Fondo y texto | Ícono | Para qué |
| --- | --- | --- | --- |
| `neutro` | `fondoHundido`, `textoPrincipal` | el que se le dé, o ninguno | Cualidades |
| `ia` | `fondoAcento`, `textoAcento` | destellos | Solo lo que hizo la IA |
| `exito` | `fondoExito`, `textoExito` | check | Salió bien |
| `advertencia` | `fondoAdvertencia`, `textoAdvertencia` | triángulo | Falta algo |
| `error` | `fondoError`, `textoError` | alerta | Falló |
| `destacado` | `fondoDestacado`, `textoDestacado` | premio | Valor extra: «Pieza certificada» |

Los de estado siempre llevan su ícono: el color solo no alcanza.

## Estados

No tiene: no se toca.

## Comportamiento

Mide lo que su texto. Si no entra, el texto pasa a otra línea. No se anima.

## Accesibilidad

- El lector de pantalla lee el texto; el ícono se salta.
- Textos sobre 4.5:1 en los seis tipos.
