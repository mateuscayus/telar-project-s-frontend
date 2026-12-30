# Estado vacío

Lo que se ve cuando no hay nada que mostrar. En código, `EstadoVacio`.
Código: `design_system/lib/components/estado_vacio.dart`. Figma: [Estado vacío](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2190).

## Cuándo usarlo

Cuando una pantalla o una sección no tiene contenido, no encontró resultados o
se quedó sin conexión. Dice qué pasa y qué hacer, con tono cercano: «Aún no
tienes piezas».

## Anatomía

- Ícono de 32 en un círculo de 72 en `fondoHundido`.
- Título `Tipografia.titulo22` y texto `Tipografia.cuerpo16` en
  `textoSecundario`, centrados, a `Espacios.e2`.
- Un solo botón, opcional. Todo separado por `Espacios.e4`.

## Variantes y tamaños

| Caso | Ícono | Botón |
| --- | --- | --- |
| Sin contenido | pieza | «Subir mi primera pieza» |
| Sin resultados | lupa | no lleva |
| Sin conexión | sin señal | «Reintentar» |

Hasta 354 de ancho (`Tamanos.anchoMaximo`), centrado.

## Estados

No tiene. Es uno de los estados que toda pantalla prevé: cargando, vacío, error
y sin conexión.

## Comportamiento

Los textos pasan a otra línea, no se cortan. No se desplaza solo: lo hace la
pantalla que lo contiene. No se anima.

## Accesibilidad

- El título se anuncia como encabezado; el ícono se salta.
- Textos sobre 4.5:1.
