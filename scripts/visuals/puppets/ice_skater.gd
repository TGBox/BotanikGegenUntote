extends UndeadPuppet

## She glides in long strokes and never looks where she is going. One pirouette
## takes her past the first defender.

const SHEET: Texture2D = preload("res://assets/sprites/figures/ice_skater.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 70, 69), Vector2(34, 29), Vector2(3, -38)],
	&"bonnet": [Rect2(75, 2, 53, 55), Vector2(28, 24), Vector2(4, -84)],
	&"skirt_back": [Rect2(131, 2, 51, 43), Vector2(7, 9), Vector2(4, -36)],
	&"skull": [Rect2(185, 2, 44, 41), Vector2(28, 36), Vector2(2, -60)],
	&"scarf_end": [Rect2(2, 74, 44, 27), Vector2(8, 9), Vector2(14, -56)],
	&"upper_arm": [Rect2(49, 74, 22, 25), Vector2(15, 7), Vector2(8, -52)],
	&"skate": [Rect2(74, 74, 38, 24), Vector2(27, 16), Vector2(4, 0)],
	&"upper_back": [Rect2(115, 74, 23, 24), Vector2(16, 7), Vector2(-5, -52)],
	&"fore_arm": [Rect2(141, 74, 27, 24), Vector2(19, 16), Vector2(0, -41), Vector2(-15, -48)],
	&"claw": [Rect2(171, 74, 25, 22), Vector2(18, 10), Vector2(-27, -46)],
	&"hand": [Rect2(199, 74, 25, 22), Vector2(18, 10), Vector2(-15, -48)],
	&"fore_back": [Rect2(227, 74, 24, 21), Vector2(16, 13), Vector2(-14, -42), Vector2(-27, -46)],
	&"scarf": [Rect2(2, 104, 37, 20), Vector2(23, 8), Vector2(8, -58)],
	&"sparkle": [Rect2(42, 104, 20, 20), Vector2(10, 10), Vector2(0, 0)],
	&"jaw": [Rect2(65, 104, 28, 18), Vector2(21, 5), Vector2(0, -62)],
	&"glow": [Rect2(96, 104, 25, 15), Vector2(27, 21), Vector2(3, -60)],
}

const REACH: float = 26.0
const SPINS: float = 2.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 28.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var glide: float = 0.0 if enemy == null else clampf(enemy.glide_left / LaneBattle.GLIDE_WAY, 0.0, 1.0)
	var step: float = steps(motion, REACH)
	var stroke: float = sin(step * TAU) * motion.walk
	var turn: float = cos(glide * TAU * SPINS)
	var spin: Transform2D = Transform2D(0.0, Vector2(signf(turn) * maxf(absf(turn), 0.25), 1.0 + 0.05 * sin(glide * PI)), 0.0, Vector2.ZERO)
	# One foot carries her while the other one pushes off to the side.
	for far: int in [1, 0]:
		var push: float = maxf(stroke if far == 1 else -stroke, 0.0)
		brush.pose(&"skate", spin, 0.35 * push, Vector2((7.0 if far == 1 else -5.0) + 13.0 * push, -7.0 * push - 9.0 * sin(glide * PI) * far), Vector2.ONE, 0.28 * far)
	var body: Transform2D = spin * Transform2D(-0.09 * motion.walk + stroke * 0.06 - motion.attack(STRIKE) * 0.12 + motion.recoil() * 0.13, Vector2(motion.recoil() * 4.0 - motion.attack(STRIKE) * 4.0, sin(time * 2.0) * 0.4))
	var flutter: float = sin(time * 4.0) * 0.05 + 0.2 * motion.walk + 0.7 * sin(glide * PI)
	brush.pose(&"skirt_back", body, -flutter * 0.4, Vector2.ZERO, Vector2(1.0 + 0.3 * sin(glide * PI), 1.0))
	brush.pose(&"scarf_end", body, -flutter * 0.6 + sin(time * 5.0) * 0.08)
	var open: Vector2 = Vector2(-6.0, -6.0) * absf(stroke) + Vector2(-8.0, -5.0) * sin(glide * PI)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, spin * _clawing(motion, Vector2(-27.0, -46.0) + open, 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.pose(&"robe", body, 0.0, Vector2.ZERO, Vector2(1.0 + 0.12 * sin(glide * PI), 1.0))
	brush.pose(&"scarf", body)
	var head: Transform2D = _paint_skull(brush, body, motion)
	brush.pose(&"bonnet", head, motion.recoil(0.08) * 0.1)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, spin * _clawing(motion, Vector2(-15.0, -48.0) + open * Vector2(-0.6, 1.0)), ahead)
	brush.pose(&"hand", arm, sin(time * 2.2) * 0.08)
	if motion.fall < 0.0 and motion.walk > 0.2:
		for spark: int in range(3):
			var age: float = fposmod(time * 1.6 + spark / 3.0, 1.0)
			brush.part(&"sparkle", Transform2D(age * 2.0, Vector2.ONE * (0.8 - 0.5 * age), 0.0, Vector2(12.0 + 30.0 * age, 1.0 - 12.0 * sin(age * PI))), 0.0, (1.0 - age) * motion.walk)
