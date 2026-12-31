extends UndeadPuppet

## A half transparent shadow. While it calls its lost twin, its heart beats loud.

const SHEET: Texture2D = preload("res://assets/sprites/figures/twin_shade.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 60, 108), Vector2(30, 56), Vector2(2, -40)],
	&"light": [Rect2(65, 2, 100, 100), Vector2(50, 50), Vector2(0, -40)],
	&"back": [Rect2(168, 2, 41, 79), Vector2(7, 39), Vector2(6, -30)],
	&"heart": [Rect2(212, 2, 36, 36), Vector2(18, 18), Vector2(2, -38)],
	&"hand": [Rect2(2, 113, 30, 25), Vector2(21, 13), Vector2(-16, -50)],
	&"fore_arm": [Rect2(35, 113, 24, 24), Vector2(19, 19), Vector2(-2, -36), Vector2(-16, -50)],
	&"upper_arm": [Rect2(62, 113, 20, 19), Vector2(15, 5), Vector2(8, -45)],
	&"eye_right": [Rect2(85, 113, 16, 17), Vector2(8, 8), Vector2(2, -63)],
	&"eye_left": [Rect2(104, 113, 15, 15), Vector2(9, 7), Vector2(-7, -63)],
	&"mouth": [Rect2(122, 113, 19, 12), Vector2(9, 5), Vector2(-3, -55)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 20.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var beat: float = pow(absf(sin(time * 5.0)), 4.0) * motion.charge
	var wave: float = sin(time * 3.2)
	var root: Transform2D = Transform2D(wave * 0.04 - 0.08 * motion.walk - strike * 0.18 + motion.recoil() * 0.2, Vector2(wave * 2.0 - strike * 7.0 + motion.recoil() * 5.0, sin(time * 2.1) * 2.5 - 5.0))
	brush.pose(&"light", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.85 + 0.06 * wave + 0.3 * beat))
	brush.pose(&"back", root, sin(time * 2.4 - 1.0) * 0.08 - 0.15 * motion.walk)
	var back: Transform2D = brush.reach(&"upper_arm", &"fore_arm", root * Transform2D(0.0, Vector2(-12.0, 3.0)), _clawing(motion, Vector2(-29.0, -40.0), 0.08), ahead, 0.3)
	brush.pose(&"hand", back, sin(time * 4.0) * 0.12, Vector2.ZERO, Vector2.ONE, 0.3)
	brush.pose(&"body", root, 0.0, Vector2.ZERO, Vector2(1.0 + wave * 0.025, 1.0 - wave * 0.025))
	var glance: Vector2 = Vector2(sin(time * 0.8) * 1.2, 0.0)
	brush.pose(&"eye_left", root, 0.0, glance, blink(motion))
	brush.pose(&"eye_right", root, 0.0, glance, blink(motion))
	brush.pose(&"mouth", root, 0.0, glance, Vector2(1.0, 0.8 + 1.1 * absf(strike) + 0.5 * motion.charge))
	if motion.charge > 0.0:
		brush.pose(&"heart", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.6 + 0.4 * motion.charge + 0.3 * beat), 0.0, minf(motion.charge * 3.0, 1.0))
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", root, _clawing(motion, Vector2(-19.0, -46.0)), ahead)
	brush.pose(&"hand", arm, sin(time * 4.0 + 1.0) * 0.12 - strike * 0.3)
