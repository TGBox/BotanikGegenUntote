extends Puppet

## A friendly pine with amber resin dripping from its needles. It opens its arms
## wide when it shares its resin.

const SHEET: Texture2D = preload("res://assets/sprites/figures/resin_pine.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 112, 112), Vector2(56, 56), Vector2(0, -44)],
	&"lower": [Rect2(117, 2, 90, 56), Vector2(45, 34), Vector2(0, -30)],
	&"trunk": [Rect2(2, 117, 52, 53), Vector2(26, 46), Vector2(0, 4)],
	&"middle": [Rect2(57, 117, 74, 52), Vector2(37, 36), Vector2(0, -50)],
	&"top": [Rect2(134, 117, 58, 51), Vector2(29, 38), Vector2(0, -70)],
	&"ring": [Rect2(195, 117, 48, 48), Vector2(24, 24), Vector2(0, 0)],
	&"resin": [Rect2(2, 173, 18, 26), Vector2(9, 7), Vector2(0, -4)],
	&"arm": [Rect2(23, 173, 32, 19), Vector2(27, 7), Vector2(-9, -19)],
	&"arm_right": [Rect2(58, 173, 32, 19), Vector2(5, 7), Vector2(9, -19)],
	&"eye_left": [Rect2(93, 173, 18, 18), Vector2(9, 9), Vector2(-7, -33)],
	&"eye_right": [Rect2(114, 173, 17, 18), Vector2(8.5, 9), Vector2(7.5, -33)],
	&"mouth": [Rect2(134, 173, 37, 14), Vector2(18, 9), Vector2(0, -25)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 30.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var release: float = motion.release()
	var share: float = maxf(release, 0.0)
	var load: float = motion.load_up(0.1)
	var squash: Vector2 = Vector2(1.0 + load * 0.05 - release * 0.05, 1.0 - load * 0.06 + release * 0.07)
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, sin(time * 1.1) * 0.015 - motion.recoil() * 0.09, Vector2.ZERO, squash)
	brush.pose(&"light", trunk, 0.0, Vector2.ZERO, Vector2.ONE * (0.8 + 0.5 * share), 0.0, 0.15 + 0.3 * load + 0.8 * share)
	brush.show(&"trunk", trunk)
	var lower: Transform2D = brush.pose(&"lower", trunk, sin(time * 1.1 - 0.5) * 0.025 - motion.recoil(0.04) * 0.08)
	brush.pose(&"eye_left", lower, 0.0, Vector2.ZERO, blink(motion, 1.9))
	brush.pose(&"eye_right", lower, 0.0, Vector2.ZERO, blink(motion, 1.9))
	brush.pose(&"mouth", lower)
	brush.pose(&"arm", trunk, sin(time * 1.4) * 0.1 + 0.9 * share + motion.recoil(0.05) * 0.4)
	brush.pose(&"arm_right", trunk, -sin(time * 1.4 + 0.7) * 0.1 - 0.9 * share - motion.recoil(0.05) * 0.4)
	for drip: int in range(4):
		var x: float = -33.0 + drip * 22.0
		var grow: float = fposmod(time * 0.23 + drip * 0.37, 1.0)
		var drop: float = maxf(grow - 0.75, 0.0) * 4.0
		brush.part(&"resin", lower * Transform2D(0.0, Vector2.ONE * minf(grow * 1.4, 0.9), 0.0, Vector2(x, -17.0 - 3.0 * float(drip % 3 == 0) + drop * drop * 22.0)), 0.0, 1.0 - drop * drop)
	var middle: Transform2D = brush.pose(&"middle", lower, sin(time * 1.1 - 0.9) * 0.03 - motion.release(0.05) * 0.03 - motion.recoil(0.07) * 0.1)
	brush.pose(&"top", middle, sin(time * 1.1 - 1.3) * 0.045 + motion.release(0.1) * 0.05 - motion.recoil(0.1) * 0.14)
	var age: float = motion.release_age()
	if age < 0.8:
		brush.part(&"ring", Transform2D(0.0, Vector2(1.0, 0.55) * (1.0 + age * 4.5), 0.0, Vector2(0.0, -30.0)), 0.0, 1.0 - age / 0.8)
