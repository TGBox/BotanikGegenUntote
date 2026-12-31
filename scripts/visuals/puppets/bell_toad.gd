extends Puppet

## A fire-bellied toad. Her golden throat swells like a bell before her call
## rings out.

const SHEET: Texture2D = preload("res://assets/sprites/figures/bell_toad.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 85, 61), Vector2(36, 47), Vector2(-4, 3)],
	&"hind_leg": [Rect2(90, 2, 38, 35), Vector2(24, 17), Vector2(-22, -10)],
	&"throat": [Rect2(131, 2, 36, 30), Vector2(18, 11), Vector2(17, -14)],
	&"fore_leg": [Rect2(170, 2, 34, 27), Vector2(11, 9), Vector2(6, -10)],
	&"wave": [Rect2(207, 2, 14, 26), Vector2(4, 13), Vector2(0, 0)],
	&"socket": [Rect2(224, 2, 24, 24), Vector2(12, 15), Vector2(8, -34)],
	&"eye": [Rect2(2, 66, 20, 21), Vector2(10, 10.5), Vector2(9, -37.5)],
	&"mouth": [Rect2(25, 66, 28, 20), Vector2(13, 9), Vector2(17, -21)],
	&"socket_back": [Rect2(56, 66, 20, 20), Vector2(8, 12), Vector2(21, -34)],
	&"lips": [Rect2(79, 66, 42, 18), Vector2(22, 11), Vector2(17, -22)],
	&"eye_back": [Rect2(124, 66, 17, 17), Vector2(8.5, 8.5), Vector2(23.5, -36.5)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 37.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var breath: float = sin(time * 2.6) * 0.5 + 0.5
	var load: float = motion.load_up(0.12)
	var call: float = maxf(motion.release(), 0.0)
	var ring: float = motion.release()
	var squash: Vector2 = Vector2(1.0 + load * 0.05 - ring * 0.07, 1.0 - load * 0.09 + ring * 0.12)
	var leap: Vector2 = Vector2(-motion.recoil() * 3.0, 0.0)
	brush.pose(&"hind_leg", Transform2D.IDENTITY, 0.0, Vector2(12.0, -1.0), Vector2.ONE, 0.3)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, -0.06 * load - 0.08 * call - motion.recoil() * 0.1, leap, squash * Vector2(1.0, 1.0 + breath * 0.015))
	brush.pose(&"socket_back", body)
	brush.pose(&"eye_back", body, 0.0, Vector2.ZERO, blink(motion))
	brush.show(&"body", body)
	brush.pose(&"hind_leg", Transform2D.IDENTITY)
	brush.pose(&"throat", body, 0.0, Vector2(0.0, 1.0), Vector2.ONE * (0.92 + breath * 0.07 + load * 0.45 - call * 0.1) + Vector2(sin(time * 34.0) * 0.05 * call, 0.0))
	brush.pose(&"mouth", body, 0.0, Vector2(0.0, 2.5 * call), Vector2(1.0, 0.1 + 1.25 * call))
	brush.pose(&"lips", body, -0.12 * call, Vector2(0.0, -2.5 * call))
	brush.pose(&"socket", body)
	brush.pose(&"eye", body, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, 1.0 - 0.5 * load))
	brush.pose(&"fore_leg", Transform2D.IDENTITY, 0.05 * load, leap * 0.4)
	for wave: int in range(3):
		var age: float = motion.release_age() - wave * 0.13
		if age > 0.0 and age < 0.6:
			brush.part(&"wave", Transform2D(0.0, Vector2.ONE * (0.8 + age * 2.6), 0.0, Vector2(36.0 + age * 60.0, -24.0)), 0.0, 1.0 - age / 0.6)
