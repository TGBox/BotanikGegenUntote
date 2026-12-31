class_name HeartTreeFigure
extends RefCounted

## The heart tree at the end of the lanes. Its face shows how the forest is
## doing, and its rings glow like embers.

const SHEET: Texture2D = preload("res://assets/sprites/figures/heart_tree.svg")
const RING_CENTER: Vector2 = Vector2(0.0, -196.0)

const PARTS: Dictionary = {
	&"trunk": [Rect2(2, 2, 204, 359), Vector2(102, 343), Vector2(0, 0)],
	&"light": [Rect2(2, 364, 200, 200), Vector2(100, 100), Vector2(0, -196)],
	&"crown_back": [Rect2(2, 567, 148, 115), Vector2(74, 104.1), Vector2(0, -312.9)],
	&"crown_top": [Rect2(2, 685, 136, 106), Vector2(68, 95.7), Vector2(0, -362.3)],
	&"crown_left": [Rect2(2, 794, 121, 95), Vector2(61, 85.28), Vector2(-45, -302.72)],
	&"crown_right": [Rect2(126, 794, 121, 95), Vector2(61, 85.28), Vector2(46, -306.72)],
	&"hollow": [Rect2(2, 892, 76, 76), Vector2(38, 38), Vector2(0, -196)],
	&"moss": [Rect2(81, 892, 139, 55), Vector2(66, 27), Vector2(0, -20)],
	&"eye_left": [Rect2(223, 892, 24, 24), Vector2(12, 12), Vector2(-15, -138)],
	&"eye_right": [Rect2(2, 971, 24, 24), Vector2(12, 12), Vector2(15, -138)],
	&"nose": [Rect2(29, 971, 20, 23), Vector2(10, 12), Vector2(0, -126)],
	&"brow_left": [Rect2(52, 971, 29, 14), Vector2(15, 7), Vector2(-16, -149)],
	&"brow_right": [Rect2(84, 971, 29, 14), Vector2(14, 7), Vector2(16, -149)],
	&"smile": [Rect2(116, 971, 34, 13), Vector2(17, 7), Vector2(0, -108)],
	&"frown": [Rect2(153, 971, 30, 13), Vector2(15, 5), Vector2(0, -108)],
}


## hit_age tells how many seconds ago something broke through.
static func draw(canvas: CanvasItem, base: Vector2, time: float, life_rings: int, hit_age: float = 99.0, figure_scale: float = 1.0) -> void:
	var pain: float = maxf(1.0 - hit_age * 1.2, 0.0)
	var shake: float = sin(time * 50.0) * 7.0 * maxf(1.0 - hit_age * 2.0, 0.0)
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base + Vector2(shake, 0.0), Vector2.ONE * figure_scale)
	var trunk: Transform2D = Transform2D(sin(time * 0.6) * 0.004 + shake * 0.002, Vector2.ZERO)
	_draw_crown(brush, &"crown_back", trunk, time, 3.0, pain)
	brush.part(&"trunk", trunk)
	brush.pose(&"moss", trunk)
	brush.pose(&"hollow", trunk)
	var vigour: float = float(life_rings) / LaneBattle.MAX_LIFE_RINGS
	brush.pose(&"light", trunk, 0.0, Vector2.ZERO, Vector2.ONE * (0.95 + 0.05 * sin(time * 2.0)), 0.0, vigour)
	for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
		var glow: float = 0.75 + 0.25 * sin(time * 2.0 - ring * 0.8)
		var tint: Color = Color(Palette.AMBER, glow) if ring < life_rings else Color(Palette.GROUND, 0.6)
		brush.ring(trunk * RING_CENTER, 9.0 + ring * 9.0, 5.0, tint)
	var is_shut: bool = pain > 0.3 or fposmod(time, 4.7) < 0.15
	var lid: Vector2 = Vector2(1.0, 0.12 if is_shut else 1.0)
	brush.pose(&"eye_left", trunk, 0.0, Vector2.ZERO, lid)
	brush.pose(&"eye_right", trunk, 0.0, Vector2.ZERO, lid)
	var worry: float = maxf(1.0 - vigour, pain)
	brush.pose(&"brow_left", trunk, -0.45 * worry, Vector2(0.0, sin(time * 0.7) - worry * 2.0))
	brush.pose(&"brow_right", trunk, 0.45 * worry, Vector2(0.0, sin(time * 0.7) - worry * 2.0))
	brush.pose(&"nose", trunk)
	brush.pose(&"frown" if worry > 0.5 else &"smile", trunk)
	_draw_crown(brush, &"crown_left", trunk, time, 0.0, pain)
	_draw_crown(brush, &"crown_right", trunk, time, 1.0, pain)
	_draw_crown(brush, &"crown_top", trunk, time, 2.0, pain)
	brush.finish()


static func _draw_crown(brush: PuppetBrush, name: StringName, trunk: Transform2D, time: float, phase: float, pain: float) -> void:
	var sway: float = sin(time * 0.8 + phase)
	brush.pose(name, trunk, sway * 0.03 + sin(time * 40.0 + phase) * 0.04 * pain, Vector2(sway * 2.0, 0.0), Vector2(1.0, 1.0 + 0.012 * sin(time * 1.3 + phase)))
