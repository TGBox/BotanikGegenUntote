extends UndeadPuppet

## An old fisherman in oilskin. He swings his net round and round before he
## casts it over a living thing.

const SHEET: Texture2D = preload("res://assets/sprites/figures/net_fisher.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 54, 72), Vector2(27, 29), Vector2(4, -38)],
	&"hat": [Rect2(59, 2, 72, 54), Vector2(35, 24), Vector2(3, -84)],
	&"net": [Rect2(134, 2, 46, 45), Vector2(30, 4), Vector2(-22, -44)],
	&"skull": [Rect2(183, 2, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"fore_arm": [Rect2(2, 77, 30, 29), Vector2(22, 21), Vector2(-3, -33), Vector2(-20, -46)],
	&"upper_back": [Rect2(35, 77, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"beard": [Rect2(59, 77, 32, 25), Vector2(16, 6), Vector2(-8, -60)],
	&"upper_arm": [Rect2(94, 77, 24, 25), Vector2(17, 7), Vector2(7, -44)],
	&"fore_back": [Rect2(121, 77, 23, 23), Vector2(15, 15), Vector2(-13, -32), Vector2(-24, -38)],
	&"floats": [Rect2(147, 77, 42, 22), Vector2(23, 6), Vector2(6, -32)],
	&"claw": [Rect2(192, 77, 25, 22), Vector2(18, 10), Vector2(-24, -38)],
	&"hand": [Rect2(220, 77, 25, 22), Vector2(18, 10), Vector2(-20, -46)],
	&"jaw": [Rect2(2, 109, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(35, 109, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(64, 109, 25, 16), Vector2(27, 22), Vector2(3, -60)],
}

const REACH: float = 20.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.4)
	var cast: float = motion.release()
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -36.0) + Vector2(-8.0, -4.0) * maxf(cast, 0.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"floats", body, sin(time * 1.9) * 0.03 + sin(steps(motion, REACH) * TAU) * 0.06 * motion.walk)
	var head: Transform2D = _paint_skull(brush, body, motion, 0.3 * absf(cast))
	brush.pose(&"beard", head, sin(time * 1.6) * 0.06 + motion.attack(STRIKE, 0.08) * 0.15 + motion.recoil(0.1) * 0.3)
	brush.pose(&"hat", head, sin(time * 1.3 - 0.6) * 0.03 + motion.recoil(0.1) * 0.25)
	var whirl: Vector2 = Vector2(cos(time * 9.0) * 3.0, sin(time * 9.0) * 2.0) * load
	var hand: Vector2 = _clawing(motion, Vector2(-20.0, -45.0) + Vector2(4.0, -18.0) * load + Vector2(-12.0, 2.0) * maxf(cast, 0.0) + whirl)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
	# The net is out of his hands for a moment after the cast.
	var gathered: float = smoothstep(0.5, 1.4, motion.release_age())
	if gathered > 0.0:
		brush.pose(&"net", Transform2D(0.0, hand - Vector2(-20.0, -46.0)), sin(time * 2.0) * 0.08 + sin(time * 9.0) * 0.5 * load - motion.attack(STRIKE, 0.06) * 0.5 + motion.recoil(0.08) * 0.3, Vector2.ZERO, Vector2(1.0 + 0.2 * load, gathered * (1.0 - 0.15 * load)))
	brush.pose(&"hand", arm)
