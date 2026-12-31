extends UndeadPuppet

## She combs the beach for other people's treasures. The sap she stole glows in
## her basket.

const SHEET: Texture2D = preload("res://assets/sprites/figures/beachcomber.svg")

const PARTS: Dictionary = {
	&"rake": [Rect2(2, 2, 36, 84), Vector2(24, 30), Vector2(-18, -44)],
	&"robe": [Rect2(41, 2, 65, 72), Vector2(34, 27), Vector2(4, -38)],
	&"scarf": [Rect2(109, 2, 64, 59), Vector2(29, 19), Vector2(4, -84)],
	&"basket": [Rect2(176, 2, 42, 56), Vector2(20, 32), Vector2(20, -34)],
	&"skull": [Rect2(2, 89, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"loot": [Rect2(50, 89, 32, 35), Vector2(18, 28), Vector2(21, -58)],
	&"shawl": [Rect2(85, 89, 44, 33), Vector2(23, 7), Vector2(3, -56)],
	&"sap": [Rect2(132, 89, 32, 32), Vector2(16, 16), Vector2(20, -66)],
	&"fore_arm": [Rect2(167, 89, 28, 27), Vector2(20, 19), Vector2(-3, -33), Vector2(-18, -44)],
	&"upper_back": [Rect2(198, 89, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"upper_arm": [Rect2(222, 89, 24, 25), Vector2(17, 7), Vector2(7, -44)],
	&"claw": [Rect2(2, 134, 25, 22), Vector2(18, 10), Vector2(-24, -36)],
	&"hand": [Rect2(30, 134, 25, 22), Vector2(18, 10), Vector2(-18, -44)],
	&"fore_back": [Rect2(58, 134, 22, 21), Vector2(14, 13), Vector2(-13, -32), Vector2(-24, -36)],
	&"jaw": [Rect2(83, 134, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(116, 134, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(145, 134, 25, 16), Vector2(27, 22), Vector2(3, -60)],
}

const REACH: float = 18.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 29.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var loot: int = 1 if enemy == null else clampi(ceili(enemy.loot / LaneBattle.LOOT), 0, 3)
	var grab: float = maxf(motion.release(), 0.0)
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var basket: Transform2D = brush.turned(&"basket", body, 0.06 + sin(time * 1.6 - 0.5) * 0.03 + motion.recoil(0.08) * 0.12)
	brush.pose(&"loot", basket, sin(time * 1.6 - 1.0) * 0.03)
	for drop: int in range(loot):
		brush.pose(&"sap", basket, 0.0, Vector2(-8.0 + drop * 9.0, 2.0 - 4.0 * (drop % 2) + sin(time * 3.0 + drop) - grab * 8.0), Vector2.ONE * 0.8)
	brush.show(&"basket", basket)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -35.0) + Vector2(4.0, -16.0) * grab, 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"shawl", body, sin(time * 1.5) * 0.02)
	var head: Transform2D = _paint_skull(brush, body, motion, 0.5 * grab)
	brush.pose(&"scarf", head, 0.02 * sin(time * 1.6) + motion.recoil(0.1) * 0.12)
	# The rake scratches over the ground and comes down on whoever is in the way.
	var scratch: float = sin(time * 2.2) * (1.0 - motion.fight)
	var strike: float = motion.attack(STRIKE)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-20.0 - scratch * 2.5, -43.0)), ahead)
	brush.pose(&"rake", arm, _hanging(arm, -0.55 + scratch * 0.08 + maxf(-strike, 0.0) * 0.5 + maxf(strike, 0.0) * 0.6))
	brush.pose(&"hand", arm)
