extends UndeadPuppet

## He never came down from his tower, so now the tower walks. The lamp in his
## head blinds whoever it finds.

const SHEET: Texture2D = preload("res://assets/sprites/figures/lighthouse_keeper.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 104, 104), Vector2(52, 52), Vector2(-2, -80)],
	&"robe": [Rect2(109, 2, 60, 79), Vector2(31, 32), Vector2(4, -40)],
	&"lantern": [Rect2(172, 2, 42, 44), Vector2(21, 4), Vector2(-22, -50)],
	&"glass": [Rect2(2, 109, 42, 42), Vector2(21, 36), Vector2(2, -66)],
	&"bars": [Rect2(47, 109, 42, 41), Vector2(21, 35), Vector2(2, -66)],
	&"dome": [Rect2(92, 109, 52, 41), Vector2(26, 32), Vector2(2, -96)],
	&"skull": [Rect2(147, 109, 35, 32), Vector2(22, 29), Vector2(3, -68)],
	&"fore_arm": [Rect2(185, 109, 30, 29), Vector2(22, 21), Vector2(-2, -36), Vector2(-18, -50)],
	&"upper_back": [Rect2(218, 109, 21, 26), Vector2(14, 7), Vector2(-9, -47)],
	&"upper_arm": [Rect2(2, 154, 25, 25), Vector2(18, 7), Vector2(9, -47)],
	&"fore_back": [Rect2(30, 154, 21, 22), Vector2(13, 13), Vector2(-16, -35), Vector2(-26, -39)],
	&"claw": [Rect2(54, 154, 25, 22), Vector2(18, 10), Vector2(-26, -39)],
	&"hand": [Rect2(82, 154, 25, 22), Vector2(18, 10), Vector2(-18, -50)],
	&"gallery": [Rect2(110, 154, 54, 19), Vector2(27, 11), Vector2(2, -66)],
	&"boot": [Rect2(167, 154, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(196, 154, 23, 15), Vector2(23, 8), Vector2(4, -79)],
	&"jaw": [Rect2(222, 154, 23, 14), Vector2(17, 4), Vector2(1, -70)],
}

const REACH: float = 17.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 31.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var flare: float = maxf(motion.release(), 0.0)
	_paint_boots(brush, motion, REACH, 7.0)
	var body: Transform2D = _body(brush, &"robe", motion, REACH, 1.4)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-26.0, -39.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	var tower: Transform2D = brush.turned(&"gallery", body, sin(time * 1.2) * 0.02 + motion.attack(STRIKE, 0.05) * 0.06 + motion.recoil(0.05) * 0.12)
	brush.show(&"glass", tower)
	var head: Transform2D = brush.turned(&"skull", tower, sin(time * 0.7) * 0.06 + motion.attack(STRIKE, 0.05) * 0.1)
	brush.pose(&"jaw", head, -(0.05 + 0.45 * absf(motion.attack(STRIKE)) + 0.3 * flare))
	brush.show(&"skull", head)
	_paint_glow(brush, head, motion, 0.4 * flare)
	if motion.fall < 0.0:
		brush.pose(&"light", tower, 0.0, Vector2.ZERO, Vector2.ONE * (0.9 + 0.05 * sin(time * 3.0) + 0.3 * flare), 0.0, 0.75 + 0.25 * flare)
	brush.show(&"bars", tower)
	brush.show(&"gallery", tower)
	brush.pose(&"dome", tower, motion.recoil(0.1) * 0.12, Vector2(0.0, -absf(motion.recoil(0.06)) * 3.0))
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-19.0, -50.0), 0.0, 0.9), ahead)
	brush.pose(&"lantern", arm, _hanging(arm, sin(time * 2.0) * 0.16 + motion.attack(STRIKE, 0.06) * 0.8 + motion.recoil(0.06) * 0.4))
	brush.pose(&"hand", arm)
