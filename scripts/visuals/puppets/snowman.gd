extends UndeadPuppet

## Three balls of snow with bones inside. When he falls apart, his head keeps
## rolling.

const SHEET: Texture2D = preload("res://assets/sprites/figures/snowman.svg")

const PARTS: Dictionary = {
	&"base": [Rect2(2, 2, 58, 54), Vector2(29, 27), Vector2(0, -20)],
	&"belly": [Rect2(63, 2, 44, 42), Vector2(22, 25), Vector2(1, -46)],
	&"scarf": [Rect2(110, 2, 49, 39), Vector2(25, 9), Vector2(2, -64)],
	&"head": [Rect2(162, 2, 40, 39), Vector2(20, 32), Vector2(1, -68)],
	&"hat": [Rect2(205, 2, 41, 39), Vector2(21, 34), Vector2(3, -94)],
	&"arm_back": [Rect2(2, 59, 34, 23), Vector2(30, 12), Vector2(-12, -54)],
	&"arm": [Rect2(39, 59, 38, 22), Vector2(34, 8), Vector2(14, -54)],
	&"clump": [Rect2(80, 59, 21, 20), Vector2(10, 10), Vector2(0, 0)],
	&"glow": [Rect2(104, 59, 26, 16), Vector2(13, 8), Vector2(-4, -83)],
	&"carrot": [Rect2(133, 59, 32, 15), Vector2(24, 7), Vector2(-6, -78)],
}

const HEAD_CENTER: Vector2 = Vector2(1.0, -80.0)
const HEAD_RADIUS: float = 16.0
const REACH: float = 16.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 30.0
	fall_style = Fall.SLUMP


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	if enemy != null and enemy.is_head:
		_paint_rolling_head(brush, motion)
		return
	var strike: float = motion.attack(STRIKE)
	var hop: float = fposmod(steps(motion, REACH), 1.0)
	var jump: float = sin(hop * PI) * motion.walk
	var squash: float = 0.07 * cos(hop * TAU) * motion.walk + 0.012 * sin(time * 1.6)
	var base: Transform2D = brush.pose(&"base", Transform2D(0.0, Vector2(1.0 + squash, 1.0 - squash), 0.0, Vector2(motion.recoil() * 3.0, -7.0 * jump)), 0.05 * sin(hop * TAU) * motion.walk - strike * 0.06)
	var belly: Transform2D = brush.turned(&"belly", base, -0.06 * motion.walk - strike * 0.12 + motion.recoil(0.03) * 0.14 + 0.02 * sin(time * 1.3))
	brush.pose(&"arm_back", belly, sin(time * 1.7) * 0.07 + 0.5 * maxf(-motion.attack(STRIKE, 0.08), 0.0) - 0.4 * maxf(motion.attack(STRIKE, 0.08), 0.0), Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"belly", belly)
	var head: Transform2D = brush.turned(&"head", belly, sin(time * 1.1) * 0.05 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.06) * 0.25, Vector2(0.0, -2.0 * jump))
	_paint_face(brush, head, motion)
	brush.pose(&"hat", head, sin(time * 1.1 - 0.5) * 0.03 + motion.recoil(0.1) * 0.25, Vector2(0.0, -3.0 * jump))
	brush.pose(&"scarf", belly, sin(time * 1.5) * 0.02)
	brush.pose(&"arm", belly, -sin(time * 1.7) * 0.07 + 0.7 * maxf(-strike, 0.0) - 0.45 * maxf(strike, 0.0) + motion.recoil(0.05) * 0.3)


func _paint_face(brush: PuppetBrush, head: Transform2D, motion: FigureMotion) -> void:
	brush.show(&"head", head)
	_paint_glow(brush, head, motion)
	brush.pose(&"carrot", head)


## The head turns exactly as far as it rolls.
func _paint_rolling_head(brush: PuppetBrush, motion: FigureMotion) -> void:
	var bounce: float = absf(sin(motion.time * 7.0)) * 5.0 * motion.walk
	var angle: float = -motion.stride * TILE_WIDTH / _step_scale / HEAD_RADIUS - motion.attack(STRIKE) * 0.5
	var turn: Transform2D = Transform2D(angle, Vector2(0.0, -HEAD_RADIUS - bounce))
	_paint_face(brush, turn * Transform2D(0.0, -HEAD_CENTER), motion)
	for clump: int in range(3):
		var age: float = fposmod(motion.time * 1.8 + clump / 3.0, 1.0)
		if motion.fall < 0.0:
			brush.part(&"clump", Transform2D(age * 3.0, Vector2.ONE * (0.8 - 0.5 * age), 0.0, Vector2(14.0 + 26.0 * age, -14.0 * sin(age * PI))), 0.0, (1.0 - age) * motion.walk)
