extends UndeadPuppet

## A drowned servant between two scallops. The front shell breaks off under
## blows and grows back as soon as he is left in peace.

const SHEET: Texture2D = preload("res://assets/sprites/figures/shell_servant.svg")

const PARTS: Dictionary = {
	&"shell_back": [Rect2(2, 2, 82, 73), Vector2(41, 66), Vector2(18, -14)],
	&"shell": [Rect2(87, 2, 82, 73), Vector2(41, 66), Vector2(-14, 2)],
	&"robe": [Rect2(172, 2, 47, 70), Vector2(22, 28), Vector2(4, -36)],
	&"weed": [Rect2(2, 78, 55, 61), Vector2(30, 25), Vector2(4, -86)],
	&"skull": [Rect2(60, 78, 45, 42), Vector2(29, 37), Vector2(2, -58)],
	&"fore_arm": [Rect2(108, 78, 29, 28), Vector2(21, 20), Vector2(-3, -32), Vector2(-18, -44)],
	&"upper_back": [Rect2(140, 78, 21, 26), Vector2(14, 7), Vector2(-5, -43)],
	&"upper_arm": [Rect2(164, 78, 24, 25), Vector2(17, 7), Vector2(7, -43)],
	&"fore_back": [Rect2(191, 78, 22, 22), Vector2(14, 13), Vector2(-12, -31), Vector2(-23, -34)],
	&"claw": [Rect2(216, 78, 25, 22), Vector2(18, 10), Vector2(-23, -34)],
	&"hand": [Rect2(2, 142, 25, 22), Vector2(18, 10), Vector2(-18, -44)],
	&"jaw": [Rect2(30, 142, 30, 19), Vector2(22, 5), Vector2(0, -60)],
	&"boot": [Rect2(63, 142, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(92, 142, 25, 16), Vector2(27, 22), Vector2(3, -58)],
}

const REACH: float = 18.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 30.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var shell: float = 1.0 if enemy == null else clampf(enemy.shield / LaneBattle.SHELL_STRENGTH, 0.0, 1.0)
	var strike: float = motion.attack(STRIKE)
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	brush.pose(&"shell_back", body, 0.12 + sin(time * 1.6) * 0.02 + motion.recoil(0.08) * 0.12)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-23.0, -35.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	var head: Transform2D = _paint_skull(brush, body, motion)
	brush.pose(&"weed", head, 0.03 * sin(time * 1.5 - 0.6) + motion.recoil(0.1) * 0.15)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-18.0, -46.0)), ahead)
	brush.pose(&"hand", arm, sin(time * 2.2) * 0.08 - strike * 0.3)
	if shell > 0.0:
		var chip: float = 0.72 + 0.12 * shell
		var step: float = steps(motion, REACH)
		brush.pose(&"shell", Transform2D.IDENTITY, sin(step * TAU) * 0.05 * motion.walk - strike * 0.22 + motion.recoil() * 0.18, Vector2(-strike * 4.0 + motion.recoil() * 3.0, -absf(sin(step * TAU)) * 2.0 * motion.walk), Vector2(chip, chip), 0.25 * (1.0 - shell))
