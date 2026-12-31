extends Puppet

## A big and a small mushroom. They nod in turn and puff out glowing spores
## while they compost.

const SHEET: Texture2D = preload("res://assets/sprites/figures/spore_circle.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 100, 100), Vector2(50, 50), Vector2(0, -20)],
	&"stem": [Rect2(105, 2, 28, 48), Vector2(13, 41), Vector2(-3, 3)],
	&"cap": [Rect2(136, 2, 59, 43), Vector2(29, 33), Vector2(-3, -30)],
	&"small_stem": [Rect2(198, 2, 19, 32), Vector2(9, 25), Vector2(24, 3)],
	&"small_cap": [Rect2(2, 105, 36, 27), Vector2(18, 19), Vector2(24, -15)],
	&"moss": [Rect2(41, 105, 81, 18), Vector2(40, 13), Vector2(0, 4)],
	&"spore": [Rect2(125, 105, 18, 18), Vector2(9, 9), Vector2(0, 0)],
	&"gills": [Rect2(146, 105, 43, 15), Vector2(21, 7), Vector2(-3, -28)],
	&"eye_left": [Rect2(192, 105, 14, 14), Vector2(7, 7), Vector2(-7, -17)],
	&"eye_right": [Rect2(209, 105, 15, 14), Vector2(7.5, 7), Vector2(1.5, -17)],
	&"small_eye": [Rect2(227, 105, 19, 14), Vector2(9, 8), Vector2(24, -6)],
	&"mouth": [Rect2(2, 135, 13, 12), Vector2(6.5, 5), Vector2(-2.5, -11)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 34.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var busy: float = motion.busy
	var pump: float = sin(time * (2.0 + 5.0 * roundf(busy))) * (0.03 + 0.06 * busy)
	brush.pose(&"light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * (0.8 + 0.25 * busy + 0.05 * sin(time * 2.0)), 0.0, 0.35 + 0.6 * busy)
	brush.pose(&"moss", Transform2D.IDENTITY)
	var little: Transform2D = brush.pose(&"small_stem", Transform2D.IDENTITY, sin(time * 1.9 + 1.4) * 0.05 + motion.recoil(0.06) * 0.2, Vector2.ZERO, Vector2(1.0 + pump, 1.0 - pump))
	brush.pose(&"small_eye", little, 0.0, Vector2.ZERO, blink(motion, 1.7))
	brush.pose(&"small_cap", little, sin(time * 1.9 + 0.8) * 0.07 + motion.recoil(0.1) * 0.3, Vector2(0.0, pump * 14.0))

	var stem: Transform2D = brush.pose(&"stem", Transform2D.IDENTITY, sin(time * 1.4) * 0.035 - motion.recoil() * 0.16, Vector2.ZERO, Vector2(1.0 - pump, 1.0 + pump))
	brush.pose(&"mouth", stem, 0.0, Vector2.ZERO, Vector2(1.0, 0.75 + 0.6 * busy))
	brush.pose(&"eye_left", stem, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"eye_right", stem, 0.0, Vector2.ZERO, blink(motion))
	var cap: Transform2D = brush.turned(&"cap", stem, sin(time * 1.4 - 0.7) * 0.05 - motion.recoil(0.06) * 0.25, Vector2.ZERO, Vector2(1.0 + pump * 1.4, 1.0 - pump * 1.4))
	brush.show(&"gills", cap)
	brush.show(&"cap", cap)
	for mote: int in range(6):
		var rise: float = fposmod(time * (0.2 + 0.35 * busy) + mote * 0.167, 1.0)
		var place: Vector2 = Vector2(sin(time * 1.3 + mote * 2.4) * (10.0 + rise * 18.0), -26.0 - rise * 52.0)
		brush.part(&"spore", Transform2D(0.0, Vector2.ONE * (0.55 + 0.5 * busy) * sin(rise * PI), 0.0, place))
