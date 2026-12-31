extends UndeadPuppet

## He tips his can and nothing but dust runs out. The ground dries up under it.

const SHEET: Texture2D = preload("res://assets/sprites/figures/drought_gardener.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 49, 72), Vector2(22, 28), Vector2(4, -38)],
	&"can": [Rect2(54, 2, 57, 44), Vector2(39, 6), Vector2(-22, -46)],
	&"skull": [Rect2(114, 2, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"hat": [Rect2(162, 2, 80, 40), Vector2(39, 25), Vector2(1, -84)],
	&"trowel": [Rect2(2, 77, 18, 29), Vector2(8, 4), Vector2(16, -30)],
	&"fore_arm": [Rect2(23, 77, 29, 29), Vector2(21, 21), Vector2(-4, -34), Vector2(-19, -48)],
	&"upper_back": [Rect2(55, 77, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"upper_arm": [Rect2(79, 77, 25, 24), Vector2(18, 7), Vector2(7, -44)],
	&"scarf": [Rect2(107, 77, 42, 22), Vector2(22, 7), Vector2(4, -58)],
	&"claw": [Rect2(152, 77, 25, 22), Vector2(18, 10), Vector2(-24, -36)],
	&"hand": [Rect2(180, 77, 25, 22), Vector2(18, 10), Vector2(-19, -48)],
	&"fore_back": [Rect2(208, 77, 22, 21), Vector2(14, 13), Vector2(-13, -32), Vector2(-24, -36)],
	&"dust": [Rect2(233, 77, 20, 20), Vector2(10, 10), Vector2(0, 0)],
	&"jaw": [Rect2(2, 109, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(35, 109, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(64, 109, 25, 16), Vector2(27, 22), Vector2(3, -60)],
	&"belt": [Rect2(92, 109, 41, 15), Vector2(21, 4), Vector2(4, -34)],
}

const REACH: float = 20.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var pour: float = motion.load_up(0.4)
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -35.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"belt", body)
	brush.pose(&"trowel", body, sin(time * 2.1) * 0.08 + sin(steps(motion, REACH) * TAU) * 0.15 * motion.walk + motion.recoil(0.08) * 0.3)
	brush.pose(&"scarf", body, sin(time * 1.6) * 0.03)
	var head: Transform2D = _paint_skull(brush, body, motion)
	brush.pose(&"hat", head, -0.05 + sin(time * 1.3 - 0.6) * 0.03 + motion.recoil(0.1) * 0.3, Vector2(0.0, -absf(motion.recoil(0.05)) * 5.0))
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-20.0, -43.0) + Vector2(-5.0, -11.0) * pour), ahead)
	var can: Transform2D = brush.turned(&"can", arm, _hanging(arm, -0.75 * pour + sin(time * 9.0) * 0.04 * pour + sin(steps(motion, REACH) * TAU * 2.0) * 0.06 * motion.walk + motion.attack(STRIKE, 0.04) * -0.7))
	brush.show(&"can", can)
	brush.pose(&"hand", arm, 0.0, Vector2(0.0, 1.0))
	if pour > 0.0 and motion.fall < 0.0:
		var spout: Vector2 = can * Vector2(-53.0, -42.0)
		for grain: int in range(6):
			var drop: float = fposmod(time * 1.5 + grain / 6.0, 1.0)
			brush.part(&"dust", Transform2D(grain * 1.3 + drop, Vector2.ONE * (0.6 + drop * 0.7), 0.0, spout + Vector2(-3.0 - drop * 6.0 + sin(grain * 2.0) * 2.0, (2.0 - spout.y) * drop * drop)), 0.0, pour * (1.0 - drop * 0.7))
