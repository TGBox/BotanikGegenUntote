extends UndeadPuppet

## She floats above the graves. Stolen soil circles her as a shield.

const SHEET: Texture2D = preload("res://assets/sprites/figures/grave_lady.svg")

const PARTS: Dictionary = {
	&"gown": [Rect2(2, 2, 86, 66), Vector2(44, 8), Vector2(0, -42)],
	&"hair": [Rect2(91, 2, 49, 66), Vector2(17, 20), Vector2(2, -80)],
	&"gown_back": [Rect2(143, 2, 54, 60), Vector2(6, 10), Vector2(2, -40)],
	&"torso": [Rect2(200, 2, 31, 40), Vector2(15, 32), Vector2(0, -42)],
	&"collar": [Rect2(2, 71, 46, 37), Vector2(20, 28), Vector2(2, -62)],
	&"head": [Rect2(51, 71, 33, 34), Vector2(19, 29), Vector2(1, -66)],
	&"fringe": [Rect2(87, 71, 36, 34), Vector2(21, 24), Vector2(1, -86)],
	&"clod": [Rect2(126, 71, 24, 24), Vector2(12, 12), Vector2(0, 0)],
	&"hand": [Rect2(153, 71, 25, 22), Vector2(18, 10), Vector2(-18, -54)],
	&"upper_arm": [Rect2(181, 71, 20, 21), Vector2(15, 5), Vector2(7, -56)],
	&"upper_back": [Rect2(204, 71, 18, 21), Vector2(13, 5), Vector2(-8, -56)],
	&"fore_arm": [Rect2(225, 71, 25, 19), Vector2(20, 14), Vector2(-3, -45), Vector2(-18, -54)],
	&"eye_right": [Rect2(2, 111, 14, 14), Vector2(7, 7), Vector2(-4, -78)],
	&"eye_left": [Rect2(19, 111, 13, 12), Vector2(6, 6), Vector2(-11, -78)],
	&"brows": [Rect2(35, 111, 22, 11), Vector2(11, 6), Vector2(-7, -82)],
	&"fore_back": [Rect2(60, 111, 22, 11), Vector2(17, 5), Vector2(-16, -45), Vector2(-28, -44)],
}

const CLODS: int = 5


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 28.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var clods: int = 0 if enemy == null else clampi(ceili(enemy.shield / LaneBattle.LADY_SHIELD_PER_SOIL), 0, CLODS)
	var strike: float = motion.attack(STRIKE)
	var hover: float = sin(time * 1.7) * 3.0 - 5.0
	var root: Transform2D = Transform2D(-0.05 * motion.walk - strike * 0.1 + motion.recoil() * 0.12, Vector2(-strike * 5.0 + motion.recoil() * 4.0, hover))
	_paint_clods(brush, time, hover, clods, -1.0)
	# The gown trails behind her like smoke.
	var drag: float = 0.1 * motion.walk + sin(time * 1.4) * 0.03 + motion.attack(STRIKE, 0.12) * 0.08
	brush.pose(&"gown_back", root, -drag * 1.4 - sin(time * 1.4 - 1.2) * 0.05)
	brush.pose(&"gown", root, -drag, Vector2.ZERO, Vector2(1.0 + sin(time * 2.1) * 0.025, 1.0))
	var torso: Transform2D = brush.turned(&"torso", root, sin(time * 1.4 + 0.6) * 0.025 - strike * 0.06)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", torso, _clawing(motion, Vector2(-28.0, -46.0 + hover), 0.07), ahead, 0.2)
	brush.pose(&"hand", back, sin(time * 2.3) * 0.1, Vector2(-10.0, 10.0), Vector2.ONE, 0.2)
	brush.pose(&"collar", torso)
	var head: Transform2D = brush.turned(&"head", torso, sin(time * 1.3) * 0.05 + motion.attack(STRIKE, 0.05) * 0.12 + motion.recoil(0.05) * 0.25)
	brush.pose(&"hair", head, -0.1 * motion.walk - sin(time * 1.5 - 0.8) * 0.06 + motion.attack(STRIKE, 0.12) * 0.15 + motion.recoil(0.12) * 0.3)
	brush.show(&"torso", torso)
	brush.show(&"head", head)
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"brows", head, 0.0, Vector2(0.0, motion.fight))
	brush.pose(&"fringe", head)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", torso, _clawing(motion, Vector2(-19.0, -52.0 + hover)), ahead)
	brush.pose(&"hand", arm, sin(time * 2.0) * 0.1 - strike * 0.3)
	_paint_clods(brush, time, hover, clods, 1.0)


## Clods with a side of -1 are behind her, those with 1 in front of her.
static func _paint_clods(brush: PuppetBrush, time: float, hover: float, count: int, side: float) -> void:
	for clod: int in range(count):
		var turn: float = time * 1.9 + clod * TAU / count
		if sin(turn) * side < 0.0:
			continue
		var size: float = 0.85 + 0.2 * sin(turn)
		brush.part(&"clod", Transform2D(time * 2.0 + clod, Vector2.ONE * size, 0.0, Vector2(cos(turn) * 44.0, -46.0 + hover + sin(turn) * 11.0)), 0.25 if side < 0.0 else 0.0)
