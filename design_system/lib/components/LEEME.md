Un archivo por componente. Su ficha está en `docs/componentes/`.

Se llaman como en Figma. Los que Flutter ya tiene con ese nombre llevan `Telar` al final: `BadgeTelar`, `CheckboxTelar`, `RadioTelar`, `SwitchTelar`, `ChipTelar`, `TooltipTelar` y `BottomSheetTelar`.

`base/` es lo que comparten por dentro: estados, foco, marco de campo y capas. No se exporta, salvo `Tocable` y su anillo de foco: con eso se arma lo que se toca en una sola pantalla y no llega a componente.
