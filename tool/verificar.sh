#!/bin/sh
# Formato, análisis y pruebas de todo el repo. Se corre antes de cada commit.
# Los paquetes se prueban a la vez; si uno falla, se muestra su salida.
set -e
cd "$(dirname "$0")/.."

flutter pub get >/dev/null
dart format --output=none --set-exit-if-changed \
  design_system dev_panel catalog/lib catalog/test prototype/lib prototype/test
flutter analyze --no-pub

salidas=$(mktemp -d)
for paquete in design_system dev_panel catalog prototype; do
  (
    cd "$paquete"
    if flutter test --no-pub -r expanded >"$salidas/$paquete" 2>&1; then
      echo "$paquete: $(tail -1 "$salidas/$paquete")"
    else
      touch "$salidas/fallo"
      cat "$salidas/$paquete"
      echo "$paquete: FALLÓ"
    fi
  ) &
done
wait
[ ! -e "$salidas/fallo" ]
