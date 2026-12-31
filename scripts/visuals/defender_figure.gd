class_name DefenderFigure
extends RefCounted

## Draws the forest spirits. How they look and move is up to their puppets.


## busy runs from 0 to 1 while a defender works. Without a motion the figure
## rests, as it does in menus.
static func draw(
	canvas: CanvasItem, kind: LaneBattle.DefenderKind, base: Vector2, figure_scale: Vector2,
	time: float = 0.0, busy: float = 0.0, alpha: float = 1.0, flash: float = 0.0, motion: FigureMotion = null,
	unit: LaneBattle.Defender = null
) -> void:
	if motion == null:
		motion = FigureMotion.resting(time)
		motion.busy = busy
	PuppetCatalog.defender(kind).draw(canvas, base, figure_scale, motion, unit, alpha, flash)
