# Modal

Detiene todo para pedir una decisión. En código, `Modal`.
Código: `design_system/lib/components/modal.dart`. Figma: [Modal](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2188).

## Cuándo usarlo

Solo para decidir algo importante: dar un permiso o perder cambios. Para avisar
va un `Aviso` o un `Toast`; para elegir de una lista, un `BottomSheetTelar`.

El título es la pregunta: «¿Descartar los cambios?». Los botones dicen lo que
hacen: «Descartar» y «Seguir editando», no «Sí» y «No».

Se muestra con `mostrarModal(context, Modal(...))`, que devuelve `true` si se
aceptó, `false` si se canceló y `null` si se cerró sin decidir.

## Anatomía

- Caja en `fondoSuperficie`, `Radios.lg`, `Sombras.flotante` y relleno
  `Espacios.e6`, sobre `fondoVelo`.
- Ícono opcional de 28 en un círculo de 56 en `fondoHundido`.
- Título `Tipografia.titulo22` y texto `Tipografia.cuerpo16` en
  `textoSecundario`, centrados.
- Dos botones apilados, a `Espacios.e3`: aceptar arriba, cancelar abajo.

## Variantes y tamaños

- `peligro`: el botón de aceptar pasa a Peligro.
- Llena el ancho con `Espacios.e6` a cada lado, hasta 354
  (`Tamanos.anchoMaximo`).

## Estados

Los de sus botones.

## Comportamiento

- Tocar fuera, Esc y atrás lo cierran sin hacer nada.
- Si no entra, por ejemplo acostado o con texto al 200 %, se desplaza.
- Una sola capa: no se abre encima de otro modal ni de una hoja.
- Usa la transición de Flutter, que se quita con «reducir movimiento».

## Accesibilidad

- Se anuncia como diálogo de alerta con su título, y el foco no sale de él.
- Los botones miden 52.
