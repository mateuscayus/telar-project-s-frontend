# Bottom sheet

Una hoja que sube desde abajo con una tarea corta. En código, `BottomSheetTelar`.
Código: `design_system/lib/components/bottom_sheet.dart`. Figma: [Bottom sheet](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2189).

## Cuándo usarlo

Para elegir entre 6 opciones o más, o para algo breve sin salir de la pantalla:
«Agregar fotos». Con 3 a 5 opciones va un `Menu`; para decidir, un `Modal`; si
tiene varios pasos, una pantalla nueva.

Se muestra con `mostrarBottomSheet(context, (context) =>
BottomSheetTelar(...))`, que devuelve lo que se eligió.

## Anatomía

- Caja en `fondoSuperficie` con `Radios.lg` arriba y `Sombras.hojaInferior`,
  sobre `fondoVelo`.
- Asa de 40 × 5 en `bordeControl`.
- Título `Tipografia.titulo22` y botón de cerrar a la derecha.
- Descripción opcional `Tipografia.cuerpo14` en `textoSecundario`.
- Contenido, dos botones apilados o los dos.

## Variantes y tamaños

- `principal` y `secundario` van en pareja o no van.
- `conCerrar`: en `false` no lleva la X. Solo si la hoja ya trae un botón para
  salir o sus opciones se ven completas.
- `contenido`: opcional, si basta con los dos botones.
- Mide lo que su contenido. En tablet toma el ancho máximo de Flutter, 640.

## Estados

Los del botón de cerrar no están en Figma: usa los del botón Secundario, con
anillo de foco.

## Comportamiento

- Se cierra con la X si la lleva, tocando fuera, deslizando, con Esc o con atrás.
- Si el contenido no entra, se desplaza y el título queda fijo.
- Con el teclado abierto, sube para no quedar tapada.
- Una sola capa: no se abre encima de otra hoja ni de un modal.
- Usa la transición de Flutter, que se quita con «reducir movimiento».

## Accesibilidad

- El título se anuncia como encabezado y la X como «Cerrar».
- El foco no sale de la hoja mientras está abierta.
- El botón de cerrar se toca en 48.
