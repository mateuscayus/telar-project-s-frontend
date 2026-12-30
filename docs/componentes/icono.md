# Icono

Dibuja uno de los 91 íconos de Telar. Código: `design_system/lib/icons/`.
Figma: [Íconos](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2173).

## Cuándo usarlo

Siempre junto a un texto, salvo los obvios: cerrar, atrás y enviar.
`Iconos.destellosIa` es solo para acciones con IA.

## Anatomía

Una caja de 24 (`Tamanos.icono`) con trazo de 2 y puntas redondas.

## Variantes y tamaños

- `icono`: cuál se dibuja, de `Iconos`.
- `tamano`: 24 si no se indica. El trazo mide 2 en cualquier tamaño.
- `aEscala`: el trazo crece con el ícono, a 2 por cada 24. Solo para los que
  hacen de ilustración, como el micrófono de 40 de la conversación por voz.
- `color`: el del `IconTheme` si no se indica; en la pantalla,
  `Colores.iconoPrincipal`.

## Estados

No tiene. El color de cada estado lo pone el componente que lo contiene.

## Comportamiento

No crece con el tamaño del texto del sistema. No se anima.

## Accesibilidad

- El lector de pantalla lo salta. Si va sin texto al lado, se le pone
  `etiqueta` con lo que hace, por ejemplo «Cerrar».
- Los colores de ícono llegan a 3:1 sobre sus fondos.
- El ícono no se toca solo: la zona de toque de 48 (`Tamanos.toque`) la pone el
  botón que lo contiene.
