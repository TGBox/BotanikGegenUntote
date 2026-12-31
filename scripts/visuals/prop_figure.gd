class_name PropFigure
extends RefCounted

## Small things on the field in the style of the puppets: shots and grave soil.

const SHEET: Texture2D = preload("res://assets/sprites/figures/props.svg")

const PARTS: Dictionary = {
	&"mound_light": [Rect2(2, 2, 96, 96), Vector2(48, 48), Vector2(0, -6)],
	&"owl_light": [Rect2(101, 2, 60, 60), Vector2(30, 30), Vector2(0, 0)],
	&"mound": [Rect2(2, 101, 96, 45), Vector2(47, 36), Vector2(0, 6)],
	&"clod": [Rect2(101, 101, 38, 36), Vector2(21, 17), Vector2(0, 0)],
	&"owl_body": [Rect2(142, 101, 46, 33), Vector2(26, 19), Vector2(0, 0)],
	&"chestnut": [Rect2(191, 101, 32, 32), Vector2(16, 16), Vector2(0, 0)],
	&"mound_cracks": [Rect2(2, 149, 47, 30), Vector2(22, 25), Vector2(0, 6)],
	&"owl_wing": [Rect2(52, 149, 45, 28), Vector2(37, 13), Vector2(1, -4)],
}


static func draw_owl(canvas: CanvasItem, center: Vector2, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, center, Vector2.ONE)
	var flap: float = sin(time * 18.0)
	var body: Transform2D = Transform2D(-flap * 0.05, Vector2(0.0, -flap * 2.0))
	brush.part(&"owl_light", body)
	brush.pose(&"owl_wing", body, 0.35 + flap * 0.7, Vector2(3.0, 0.0), Vector2.ONE, 0.2, 0.8)
	brush.pose(&"owl_body", body, 0.0, Vector2.ZERO, Vector2.ONE, 0.0, 0.92)
	brush.pose(&"owl_wing", body, 0.25 + flap * 0.8, Vector2.ZERO, Vector2.ONE, 0.0, 0.92)
	brush.finish()


static func draw_clod(canvas: CanvasItem, center: Vector2, time: float) -> void:
	_draw_spinning(canvas, &"clod", center, time * 9.0)


static func draw_chestnut(canvas: CanvasItem, center: Vector2, time: float) -> void:
	_draw_spinning(canvas, &"chestnut", center, time * 10.0)


## The mound cracks open and glows shortly before the dead rise.
static func draw_mound(canvas: CanvasItem, base: Vector2, growth: float, danger: float, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base, Vector2.ONE * growth)
	var unrest: float = maxf(danger - 0.75, 0.0) * 4.0
	var pulse: float = 0.85 + 0.15 * sin(time * (3.0 + 6.0 * unrest))
	brush.shadow(0.0, 42.0, 8.0)
	brush.pose(&"mound_light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * pulse, 0.0, danger * 0.8)
	brush.tint = Color.WHITE.lerp(Color("c39bff"), danger * 0.6)
	var mound: Transform2D = Transform2D(sin(time * 40.0) * 0.03 * unrest, Vector2(sin(time * 37.0) * 2.0 * unrest, 0.0))
	mound = brush.pose(&"mound", mound, 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + 0.08 * unrest * absf(sin(time * 9.0))))
	brush.tint = Color.WHITE
	brush.pose(&"mound_cracks", mound, 0.0, Vector2.ZERO, Vector2.ONE, 0.0, danger * pulse)
	brush.finish()


static func _draw_spinning(canvas: CanvasItem, name: StringName, center: Vector2, turn: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, center, Vector2.ONE)
	brush.part(name, Transform2D(turn, Vector2.ZERO))
	brush.finish()
