# Fila de lista

Una fila que muestra un dato, abre otra pantalla o activa un ajuste. En código, `FilaDeLista`.
Código: `design_system/lib/components/fila_de_lista.dart`. Figma: [Fila de lista](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2183).

## Cuándo usarlo

En listas de datos y ajustes. Si la fila es una opción para elegir, van
`RadioTelar` o `CheckboxTelar`.

## Anatomía

- Alto mínimo de 56, relleno `Espacios.e3` y línea de abajo `bordeSutil`.
- Ícono opcional en `iconoPrincipal`, solo si ayuda a reconocer la opción.
- Título `Tipografia.cuerpo16Fuerte` y descripción opcional
  `Tipografia.cuerpo14` en `textoSecundario`.
- A la derecha, el chevron en `iconoSecundario` o la pista del switch.

## Variantes y tamaños

- `FilaDeLista`: muestra un dato. Con `alTocar`, hace algo sin cambiar de
  pantalla.
- `FilaDeLista.conChevron`: abre otra pantalla. El chevron no va en otro caso.
- `FilaDeLista.conSwitch`: cambia un ajuste al instante.

## Estados

- **Hover:** `fondoSuperficieHover` con `Radios.md`, sin la línea.
- **Presionado:** `fondoHundido`, igual.
- **Foco:** anillo `bordeFoco` de 2, separado 3.
- **Deshabilitado:** solo `conSwitch` sin `alCambiar`; se apaga la pista.
- Sin acción no responde al mouse.

## Comportamiento

- Se toca toda la fila.
- El título se corta con «…» en una línea y la descripción en dos. Con la letra
  agrandada no se cortan, para que se lean completos.

## Accesibilidad

- Se anuncia como una sola cosa: botón, o interruptor activado o no.
- Área táctil de 56 como mínimo.
