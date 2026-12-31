extends Puppet

## Hovers above a flower. Her wings beat with a snap and glide back softly,
## and her tails follow late.

const SHEET: Texture2D = preload("res://assets/sprites/figures/moon_moth.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 104, 104), Vector2(52, 52), Vector2(0, -54)],
	&"tail_wing": [Rect2(109, 2, 47, 49), Vector2(42, 6), Vector2(-3, -51)],
	&"wing": [Rect2(159, 2, 66, 47), Vector2(61, 37), Vector2(-3, -56)],
	&"stem": [Rect2(2, 109, 41, 37), Vector2(20, 31), Vector2(0, 4)],
	&"body": [Rect2(46, 109, 22, 37), Vector2(11, 10), Vector2(0, -56)],
	&"flower": [Rect2(71, 109, 40, 25), Vector2(20, 19), Vector2(0, -20)],
	&"antenna": [Rect2(114, 109, 22, 25), Vector2(18, 20), Vector2(-2, -70)],
	&"head": [Rect2(139, 109, 24, 23), Vector2(12, 15), Vector2(0, -62)],
	&"eye_left": [Rect2(166, 109, 13, 14), Vector2(6.4, 7), Vector2(-3.6, -66)],
	&"eye_right": [Rect2(182, 109, 13, 14), Vector2(6.6, 7), Vector2(3.6, -66)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 20.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var speed: float = 4.2 + 3.4 * roundf(motion.busy)
	var beat: float = sin(time * speed + 0.5 * sin(time * speed))
	var late: float = sin(time * speed - 0.9)
	brush.pose(&"stem", Transform2D.IDENTITY, sin(time * 1.2) * 0.04)
	brush.pose(&"flower", Transform2D.IDENTITY, sin(time * 1.2) * 0.08, Vector2(sin(time * 1.2) * 0.9, 0.0))
	var hover: Vector2 = Vector2(sin(time * 0.9) * 3.0 - motion.recoil() * 5.0, -5.0 - beat * 2.4 + sin(time * 1.4) * 2.0)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, sin(time * 0.9 + 0.6) * 0.07 + motion.recoil(0.03) * 0.25, hover)
	brush.pose(&"light", body, 0.0, Vector2.ZERO, Vector2.ONE * (0.95 + 0.3 * motion.busy + 0.05 * sin(time * 2.0)), 0.0, 0.7 + 0.3 * motion.busy)
	for side: float in [-1.0, 1.0]:
		var mirrored: Transform2D = body * Transform2D(0.0, Vector2(-side, 1.0), 0.0, Vector2.ZERO)
		brush.pose(&"tail_wing", mirrored, late * 0.14, Vector2.ZERO, Vector2(0.8 + 0.2 * late, 1.0))
		brush.pose(&"wing", mirrored, beat * 0.16, Vector2.ZERO, Vector2(0.74 + 0.26 * beat, 1.0))
	brush.show(&"body", body)
	var head: Transform2D = brush.turned(&"head", body, sin(time * 0.9) * 0.08)
	for side: float in [-1.0, 1.0]:
		brush.pose(&"antenna", head * Transform2D(0.0, Vector2(-side, 1.0), 0.0, Vector2.ZERO), sin(time * 2.7 - 0.8 + side * 0.4) * 0.1 + motion.recoil(0.08) * 0.4)
	brush.show(&"head", head)
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion, 2.2))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion, 2.2))
