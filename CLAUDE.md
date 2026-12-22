# Reglas del repo

Frontend de Telar en Flutter. Cómo está armado y cómo se corre: `README.md`.

## Forma de trabajo

- Responder en español, corto y con lo importante primero.
- Un paso a la vez. Lo que cambia el diseño o el alcance se pregunta antes.
- No asumir decisiones: si falta una, mostrar opciones con su efecto.
- Solo se construye lo aprobado. Al elegir una opción, las otras se borran.
- Nunca se trabaja ni se sube directo a `main`: rama, commit y PR. El merge lo
  hace quien administra el repo.

## Código

- Los valores de diseño salen de los tokens. Si falta uno, se pregunta; no se
  inventa ni se escribe suelto.
- El dev panel no usa el design system, y la app no importa el panel. La única
  excepción es `package:dev_panel/sistema.dart`. Una prueba lo controla.
- `dev_panel/` no lleva nada propio de Telar. Lo del proyecto va en
  `prototype/lib/dev/secciones.dart`.
- Hay un solo modo visual, el claro. No se construye modo oscuro.
- Los datos de ejemplo viven en un solo lugar y no se repiten por pantalla.
- Una dependencia nueva se consulta antes de agregarla.
- Un componente se entrega completo: código, prueba, catálogo, ficha y línea en
  `CHANGELOG.md`, en el mismo commit.

## Antes de dar algo por terminado

1. `./tool/verificar.sh` pasa.
2. Se vio en el prototipo en el equipo más chico y en el más grande, en
   vertical y horizontal, y con texto al 200 %.
3. Tiene sus estados: cargando, vacío, error y sin conexión, si aplican.
4. Contraste de 4.5:1 en textos y 3:1 en íconos y bordes, y áreas táctiles de
   48 como mínimo.

## Todavía sin definir

Tokens, tipografía, componentes y pantallas del proyecto. `TemaProvisional` y
las pantallas `prueba` y `detalle` son de relleno: no se toman como referencia
de diseño y se borran cuando exista lo real.
