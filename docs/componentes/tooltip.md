# Tooltip

Explica un término sin salir de la pantalla. En código, `TooltipTelar`.
Código: `design_system/lib/components/tooltip.dart`. Figma: [Tooltip](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2186).

## Cuándo usarlo

Para una palabra que no todos conocen, como «Pasaporte cultural». Nunca para
algo necesario para seguir: eso va escrito en la pantalla o en un `Aviso`.

## Anatomía

- Término `Tipografia.cuerpo14Fuerte` y, a `Espacios.e1`, el ícono de ayuda de
  20.
- Globo de 260 de ancho en `fondoInverso`, `Radios.sm` y `Sombras.flotante`, con
  texto `Tipografia.cuerpo14` en `textoInverso`.
- Flecha de 16 × 8 que apunta al ícono.

## Variantes y tamaños

- `conTermino`: en `false` se ve solo el ícono. El término se sigue anunciando.
- El globo va arriba del ícono; si no entra, abajo. La flecha se acomoda al
  centro, al inicio o al final.
- `GloboDeTooltip` es solo el globo, para dibujarlo quieto.

## Estados

- Cerrado y abierto. En hover no cambia.
- **Foco:** anillo `bordeFoco` de 2 alrededor del ícono.

## Comportamiento

- Se abre al tocar, no al pasar el mouse.
- Se cierra tocando fuera, con Esc o con atrás.
- Nunca se sale de la pantalla y sigue al ícono si el teléfono gira.
- Aparece con un fundido; con «reducir movimiento», de golpe.
- El texto va en dos líneas como máximo. Con la letra agrandada, el globo crece.

## Accesibilidad

- Se anuncia como botón: «Ayuda: Pasaporte cultural».
- Al abrirse, el lector de pantalla pasa al globo.
- Área táctil de 48 aunque el ícono mida 20.
