extends UndeadPuppet

## Nobody has ever seen a face under this hood. The censer hides the dead in fog.

const SHEET: Texture2D = preload("res://assets/sprites/figures/fog_bearer.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 81, 89), Vector2(40, 30), Vector2(4, -40)],
	&"hood": [Rect2(86, 2, 53, 61), Vector2(28, 46), Vector2(2, -60)],
	&"hood_back": [Rect2(142, 2, 50, 54), Vector2(26, 39), Vector2(2, -60)],
	&"censer": [Rect2(195, 2, 38, 53), Vector2(19, 4), Vector2(-22, -52)],
	&"void": [Rect2(2, 94, 37, 40), Vector2(20, 21), Vector2(-4, -72)],
	&"fore_arm": [Rect2(42, 94, 30, 32), Vector2(22, 24), Vector2(-4, -36), Vector2(-19, -54)],
	&"fog": [Rect2(75, 94, 47, 31), Vector2(23, 16), Vector2(0, 0)],
	&"upper_back": [Rect2(125, 94, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"puff": [Rect2(149, 94, 26, 25), Vector2(13, 13), Vector2(0, 0)],
	&"upper_arm": [Rect2(178, 94, 25, 23), Vector2(18, 7), Vector2(7, -45)],
	&"claw": [Rect2(206, 94, 25, 22), Vector2(18, 10), Vector2(-24, -36)],
	&"hand": [Rect2(2, 137, 25, 22), Vector2(18, 10), Vector2(-19, -54)],
	&"fore_back": [Rect2(30, 137, 22, 21), Vector2(14, 13), Vector2(-13, -32), Vector2(-24, -36)],
	&"boot": [Rect2(55, 137, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"clasp": [Rect2(84, 137, 16, 16), Vector2(8, 8), Vector2(3, -54)],
	&"glow": [Rect2(103, 137, 25, 14), Vector2(12, 7), Vector2(-6, -73)],
}

const REACH: float = 20.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 29.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -35.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	var head: Transform2D = brush.turned(&"void", body, sin(time * 1.1) * 0.05 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.05) * 0.25)
	brush.pose(&"hood_back", head)
	brush.show(&"void", head)
	_paint_glow(brush, head, motion)
	brush.pose(&"hood", head, 0.03 * sin(time * 1.7))
	brush.pose(&"clasp", body)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-21.0, -48.0), 0.0, 0.9), ahead)
	var swing: float = sin(time * 2.4) * 0.42 + motion.attack(STRIKE, 0.06) * 0.9 + motion.recoil(0.06) * 0.4
	var censer: Transform2D = brush.turned(&"censer", arm, _hanging(arm, swing))
	brush.show(&"censer", censer)
	brush.pose(&"hand", arm)
	if motion.fall < 0.0:
		var vent: Vector2 = censer * Vector2(-22.0, -30.0)
		for puff: int in range(4):
			var rise: float = fposmod(time * 0.45 + puff * 0.25, 1.0)
			brush.part(&"puff", Transform2D(rise + puff, Vector2.ONE * (0.4 + rise * 1.3), 0.0, vent + Vector2(sin(time + puff * 2.0) * 5.0 + rise * 10.0, -rise * 34.0)), 0.0, sin(rise * PI) * 0.8)
	for bank: int in range(3):
		brush.part(&"fog", Transform2D(0.0, Vector2(1.2 + 0.1 * sin(time + bank), 1.0), 0.0, Vector2(-20.0 + bank * 20.0 + sin(time * 0.8 + bank * 2.0) * 5.0, 1.0)), 0.0, 0.7)
