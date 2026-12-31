extends Puppet

## A lantern as home of the swarm. It dims while the fireflies are out, which are
## drawn by the field.

const SHEET: Texture2D = preload("res://assets/sprites/figures/firefly_swarm.svg")

const PARTS: Dictionary = {
	&"branch": [Rect2(2, 2, 60, 103), Vector2(27, 96), Vector2(-20, 4)],
	&"light": [Rect2(65, 2, 84, 84), Vector2(42, 42), Vector2(6, -34)],
	&"lantern": [Rect2(152, 2, 46, 71), Vector2(23, 3), Vector2(6, -74)],
	&"fly": [Rect2(201, 2, 20, 20), Vector2(10, 9), Vector2(0, 0)],
	&"eyes": [Rect2(224, 2, 24, 12), Vector2(12, 6), Vector2(6, -37)],
	&"face": [Rect2(2, 108, 16, 10), Vector2(8, 0), Vector2(6, -34)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 26.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var home: float = 1.0 - motion.busy
	var branch: Transform2D = brush.pose(&"branch", Transform2D.IDENTITY, sin(time * 1.2) * 0.015 - motion.recoil() * 0.08)
	var swing: float = sin(time * 1.7) * 0.09 + motion.recoil(0.05) * 0.5
	var lantern: Transform2D = brush.turned(&"lantern", branch, swing)
	brush.pose(&"light", lantern, 0.0, Vector2.ZERO, Vector2.ONE * (0.95 + 0.06 * sin(time * 3.7)), 0.0, 0.25 + 0.75 * home)
	brush.show(&"lantern", lantern, 0.3 * motion.busy)
	brush.pose(&"eyes", lantern, 0.0, Vector2(sin(time * 0.8) * 1.3 + 2.0 * motion.busy, 0.0), blink(motion, 0.3))
	brush.pose(&"face", lantern, 0.0, Vector2(sin(time * 0.8) * 1.3 + 2.0 * motion.busy, 0.0))
	for light: int in range(4):
		var orbit: Vector2 = Vector2(cos(time * (1.1 + light * 0.23) + light * 1.7) * 27.0, sin(time * (1.7 + light * 0.31) + light) * 21.0)
		var heading: float = -1.0 if sin(time * (1.1 + light * 0.23) + light * 1.7) > 0.0 else 1.0
		brush.part(&"fly", lantern * Transform2D(0.0, Vector2(heading, 1.0) * 0.8, 0.0, Vector2(6.0, -34.0) + orbit), 0.0, home)
