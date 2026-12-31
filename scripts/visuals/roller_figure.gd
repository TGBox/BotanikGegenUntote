class_name RollerFigure
extends RefCounted

## Hedgehog, boulder and ember cone, rolled up and ready to go.

const SHEET: Texture2D = preload("res://assets/sprites/figures/rollers.svg")

const PARTS: Dictionary = {
	&"ember_light": [Rect2(2, 2, 80, 80), Vector2(40, 40), Vector2(0, 0)],
	&"boulder": [Rect2(85, 2, 66, 68), Vector2(33, 36), Vector2(0, 0)],
	&"hedgehog": [Rect2(154, 2, 61, 61), Vector2(30, 31), Vector2(0, 0)],
	&"cone": [Rect2(2, 85, 46, 61), Vector2(23, 32), Vector2(0, 0)],
	&"sparks": [Rect2(51, 85, 38, 40), Vector2(19, 19), Vector2(0, 0)],
	&"face": [Rect2(92, 85, 38, 37), Vector2(9, 15), Vector2(0, 0)],
	&"eye": [Rect2(133, 85, 16, 16), Vector2(8, 8), Vector2(10, -1)],
}


## The part turns, but light and shade on the ground stay in place.
static func draw(canvas: CanvasItem, kind: HedgehogAlley.RollerKind, center: Vector2, figure_scale: float, turn: float, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, center, Vector2.ONE * figure_scale)
	brush.shadow(0.0, 22.0, 26.0)
	var rolled: Transform2D = Transform2D(turn, Vector2.ZERO)
	match kind:
		HedgehogAlley.RollerKind.HEDGEHOG:
			# The spines bristle a little while it breathes.
			brush.part(&"hedgehog", Transform2D(turn, Vector2.ONE * (1.0 + 0.025 * sin(time * 3.0)), 0.0, Vector2.ZERO))
			brush.pose(&"face", rolled)
			brush.pose(&"eye", rolled, 0.0, Vector2.ZERO, Vector2(1.0, 0.12 if fposmod(time, 3.7) < 0.13 else 1.0))
		HedgehogAlley.RollerKind.BOULDER:
			brush.part(&"boulder", rolled)
		HedgehogAlley.RollerKind.EMBER_CONE:
			var glow: float = 0.7 + 0.2 * sin(time * 9.0) + 0.1 * sin(time * 23.0)
			brush.part(&"ember_light", Transform2D(0.0, Vector2.ONE * (0.85 + 0.2 * glow), 0.0, Vector2.ZERO), 0.0, glow)
			brush.part(&"cone", rolled)
			brush.part(&"sparks", rolled, 0.0, glow)
	brush.finish()
