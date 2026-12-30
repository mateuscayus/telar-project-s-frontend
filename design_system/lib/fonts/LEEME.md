La fuente es **Informe**, de Arterfak Project, en Regular (400) y Bold (700).

Los archivos no están en el repo: la fuente tiene todos los derechos reservados y el repo es público. Sin ellos la app corre igual, con la fuente del sistema.

Para verla en tu equipo:

1. Copia aquí `Informe-Regular.ttf` e `Informe-Bold.ttf`. Git los ignora.
2. Agrega esto al final de `design_system/pubspec.yaml`, sin subirlo:

```yaml
  fonts:
    - family: Informe
      fonts:
        - asset: lib/fonts/Informe-Regular.ttf
          weight: 400
        - asset: lib/fonts/Informe-Bold.ttf
          weight: 700
```

A la fuente le faltan `…`, `«` y `»`: esos salen con la fuente del sistema.
