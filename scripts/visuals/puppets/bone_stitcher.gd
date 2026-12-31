extends UndeadPuppet

## A seamstress with a needle as long as her arm. She mends broken bones while
## she walks.

const SHEET: Texture2D = preload("res://assets/sprites/figures/bone_stitcher.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 64, 73), Vector2(32, 26), Vector2(4, -40)],
	&"hair": [Rect2(69, 2, 50, 49), Vector2(29, 13), Vector2(4, -92)],
	&"skull": [Rect2(122, 2, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"needle": [Rect2(170, 2, 40, 42), Vector2(22, 24), Vector2(-20, -46)],
	&"bun": [Rect2(213, 2, 34, 33), Vector2(16, 21), Vector2(14, -90)],
	&"collar": [Rect2(2, 78, 40, 28), Vector2(21, 13), Vector2(3, -56)],
	&"fore_arm": [Rect2(45, 78, 28, 28), Vector2(20, 20), Vector2(-3, -33), Vector2(-17, -45)],
	&"upper_back": [Rect2(76, 78, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"upper_arm": [Rect2(100, 78, 24, 25), Vector2(17, 7), Vector2(7, -44)],
	&"glasses": [Rect2(127, 78, 46, 24), Vector2(23, 12), Vector2(-6, -74)],
	&"claw": [Rect2(176, 78, 25, 22), Vector2(18, 10), Vector2(-24, -36)],
	&"fore_back": [Rect2(204, 78, 22, 21), Vector2(14, 13), Vector2(-13, -32), Vector2(-24, -36)],
	&"jaw": [Rect2(2, 109, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(35, 109, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"hand": [Rect2(64, 109, 17, 18), Vector2(10, 9), Vector2(-17, -45)],
	&"glow": [Rect2(84, 109, 25, 16), Vector2(27, 22), Vector2(3, -60)],
}

const REACH: float = 18.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var stitch: float = sin(time * 4.0) * (1.0 - motion.fight)
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -34.0), 0.1, 0.6), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 4.0 + 1.0) * 0.12, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"collar", body)
	var head: Transform2D = brush.turned(&"skull", body, 0.0)
	brush.pose(&"bun", head, motion.recoil(0.1) * 0.2)
	head = _paint_skull(brush, body, motion)
	brush.pose(&"hair", head)
	brush.pose(&"glasses", head, 0.04, Vector2(0.0, 1.0 + absf(motion.recoil(0.08)) * 3.0))
	# She pulls every stitch tight. In a fight the needle becomes a lance.
	var strike: float = motion.attack(STRIKE)
	var hand: Vector2 = Vector2(-18.0, -43.0) + Vector2(3.0, 7.0) * stitch + Vector2(9.0, -4.0) * maxf(-strike, 0.0) + Vector2(-12.0, 6.0) * maxf(strike, 0.0)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
	var needle: Transform2D = brush.turned(&"needle", arm, _hanging(arm, -0.1 + stitch * 0.22 - 0.55 * motion.fight + motion.recoil(0.05) * 0.3))
	var eye: Vector2 = needle * Vector2(-8.0, -34.0)
	brush.string([eye, eye + Vector2(9.0, 9.0 + stitch * 3.0), eye + Vector2(2.0, 20.0 - stitch * 3.0), eye + Vector2(12.0 + sin(time * 2.0) * 2.0, 27.0)], 1.8, Color("e0465a"))
	brush.show(&"needle", needle)
	brush.pose(&"hand", arm)
