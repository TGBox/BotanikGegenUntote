extends UndeadPuppet

## A monk who shuffles behind his bell. It swings wilder and wilder until its
## toll wakes the dead.

const SHEET: Texture2D = preload("res://assets/sprites/figures/bell_ringer.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 59, 74), Vector2(28, 28), Vector2(4, -40)],
	&"hood": [Rect2(64, 2, 51, 58), Vector2(27, 44), Vector2(2, -60)],
	&"hood_back": [Rect2(118, 2, 49, 53), Vector2(26, 38), Vector2(2, -60)],
	&"skull": [Rect2(170, 2, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"bell": [Rect2(2, 79, 40, 38), Vector2(20, 8), Vector2(-22, -50)],
	&"clapper": [Rect2(45, 79, 16, 35), Vector2(8, 0), Vector2(-22, -50)],
	&"fore_arm": [Rect2(64, 79, 30, 32), Vector2(22, 24), Vector2(-4, -34), Vector2(-19, -52)],
	&"wave": [Rect2(97, 79, 16, 30), Vector2(12, 15), Vector2(0, 0)],
	&"rope": [Rect2(116, 79, 43, 26), Vector2(22, 4), Vector2(4, -34)],
	&"upper_back": [Rect2(162, 79, 21, 26), Vector2(14, 7), Vector2(-6, -44)],
	&"upper_arm": [Rect2(186, 79, 25, 24), Vector2(18, 7), Vector2(7, -44)],
	&"hand": [Rect2(214, 79, 25, 22), Vector2(18, 10), Vector2(-19, -52)],
	&"claw": [Rect2(2, 120, 25, 22), Vector2(18, 10), Vector2(-24, -34)],
	&"fore_back": [Rect2(30, 120, 21, 21), Vector2(13, 12), Vector2(-13, -32), Vector2(-24, -34)],
	&"jaw": [Rect2(54, 120, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(87, 120, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(116, 120, 25, 16), Vector2(27, 22), Vector2(3, -60)],
}

const REACH: float = 20.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var load: float = motion.load_up(0.35)
	var ring: float = motion.release()
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -34.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(motion.time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"rope", body, sin(motion.time * 1.9) * 0.05)
	_paint_skull(brush, body, motion, 0.5 * absf(ring))
	# He raises the bell for the toll and uses it as a club in a fight.
	var hand: Vector2 = _clawing(motion, Vector2(-20.0, -44.0) + Vector2(-2.0, -14.0) * load + Vector2(ring * 7.0, 0.0), 0.0, 1.2)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
	var swing: float = sin(motion.time * 7.0) * (0.06 + 0.4 * motion.charge * motion.charge) + ring * 0.8 + motion.attack(STRIKE, 0.05) * 0.6 + motion.recoil(0.06) * 0.4
	var bell: Transform2D = brush.turned(&"bell", arm, _hanging(arm, swing))
	brush.pose(&"clapper", bell, -swing * 0.9)
	brush.show(&"bell", bell)
	brush.pose(&"hand", arm)
	_paint_waves(brush, motion, bell * Vector2(-22.0, -34.0))
