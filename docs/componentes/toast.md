# Toast

Confirma algo que acaba de pasar y se va solo. En código, `Toast`.
Código: `design_system/lib/components/toast.dart`. Figma: [Toast](https://www.figma.com/design/TKyL7p48bNdIeYTE5vHSYt/Telar-design?node-id=810-2185).

## Cuándo usarlo

Solo para confirmar: «Borrador guardado», «Pieza publicada». Es mejor ofrecer
«Deshacer» aquí que pedir confirmación antes. Si hay que leerlo para seguir, va
un `Aviso`.

Se muestra con `mostrarToast(context, Toast(...))`.

## Anatomía

- Caja de 60 de alto, `fondoSuperficie`, borde `bordeSutil`, `Radios.md` y
  `Sombras.flotante`.
- Ícono a la izquierda y mensaje `Tipografia.cuerpo16`, a `Espacios.e3`.
- Acción opcional a la derecha: 42 de alto, borde `bordeControl` y
  `Tipografia.cuerpo16Fuerte`.

## Variantes y tamaños

| `tipo` | Ícono |
| --- | --- |
| `neutro` | información, `iconoPrincipal` |
| `exito` | check, `iconoExitoMedio` |
| `error` | alerta, `iconoErrorMedio` |

Llena el ancho con `Espacios.e6` a cada lado, hasta 354 (`Tamanos.anchoMaximo`).

## Estados

Los de su acción no están en Figma: usa los del botón Secundario, con anillo de
foco.

## Comportamiento

- Dura 6 segundos. Uno nuevo reemplaza al anterior, y tocar la acción lo cierra.
- El mensaje va mejor en una línea y se corta en dos. Con la letra agrandada no
  se corta.
- Si con la letra agrandada el mensaje se queda sin lugar, la acción baja a su
  propia línea.

## Accesibilidad

- Se lee solo al aparecer.
- Con lector de pantalla y acción dura un minuto, para llegar a tocarla.
- La acción se ve de 42 y se toca en 48.
