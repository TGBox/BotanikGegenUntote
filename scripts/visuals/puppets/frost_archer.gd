extends UndeadPuppet

## He breaks his arrows off the eaves. The string is a frozen thread, and he
## draws it without any hurry.

const SHEET: Texture2D = preload("res://assets/sprites/figures/frost_archer.svg")

const PARTS: Dictionary = {
	&"bow": [Rect2(2, 2, 27, 98), Vector2(13, 50), Vector2(-28, -46)],
	&"robe": [Rect2(32, 2, 61, 78), Vector2(30, 28), Vector2(4, -38)],
	&"hood": [Rect2(96, 2, 51, 58), Vector2(27, 44), Vector2(2, -60)],
	&"quiver": [Rect2(150, 2, 28, 56), Vector2(10, 34), Vector2(16, -50)],
	&"hood_back": [Rect2(181, 2, 49, 53), Vector2(26, 38), Vector2(2, -60)],
	&"skull": [Rect2(2, 103, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"collar": [Rect2(50, 103, 46, 26), Vector2(25, 10), Vector2(3, -56)],
	&"upper_arm": [Rect2(99, 103, 19, 26), Vector2(12, 7), Vector2(7, -46)],
	&"fore_arm": [Rect2(121, 103, 29, 26), Vector2(21, 18), Vector2(2, -34), Vector2(-14, -44)],
	&"fore_back": [Rect2(153, 103, 26, 25), Vector2(18, 17), Vector2(-14, -38), Vector2(-28, -46)],
	&"upper_back": [Rect2(182, 103, 22, 22), Vector2(15, 7), Vector2(-6, -46)],
	&"claw": [Rect2(207, 103, 25, 22), Vector2(18, 10), Vector2(-28, -46)],
	&"hand": [Rect2(2, 148, 25, 22), Vector2(18, 10), Vector2(-14, -44)],
	&"jaw": [Rect2(30, 148, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(63, 148, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(92, 148, 25, 16), Vector2(27, 22), Vector2(3, -60)],
	&"arrow": [Rect2(120, 148, 54, 16), Vector2(36, 8), Vector2(0, 0)],
}

const REACH: float = 17.0
const TIPS: Array[Vector2] = [Vector2(6.0, -36.0), Vector2(6.0, 34.0)]


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.35)
	var shot: float = maxf(motion.release(), 0.0)
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	brush.pose(&"quiver", body, sin(time * 1.7 - 0.4) * 0.03 + motion.recoil(0.05) * 0.15)
	brush.show(&"robe", body)
	var grip: Vector2 = _clawing(motion, Vector2(-28.0, -46.0) + Vector2(-3.0, -5.0) * load + Vector2(-4.0, 0.0) * shot, 0.08, 0.6)
	var bow: Transform2D = Transform2D(0.02 * sin(time * 1.4) + motion.attack(STRIKE, 0.08) * 0.3 - 0.05 * load, Vector2(1.0 - 0.06 * load, 1.0), 0.0, grip)
	var nock: Vector2 = bow * Vector2(6.0, -1.0) + Vector2(20.0, 1.0) * load + Vector2(sin(time * 70.0) * 3.0 * shot, 0.0)
	# The string runs behind his chin, but in front of the robe.
	brush.string([bow * TIPS[0], nock, bow * TIPS[1]], 1.6, Color("e8faff"))
	if load > 0.05 and motion.fall < 0.0:
		brush.part(&"arrow", Transform2D((grip - nock).angle() + PI, nock + Vector2(-13.0, 0.0)), 0.0, minf(load * 3.0, 1.0))
	_paint_skull(brush, body, motion)
	brush.pose(&"collar", body)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, grip, ahead, 0.2)
	brush.part(&"bow", bow)
	brush.pose(&"claw", back, 0.1, Vector2.ZERO, Vector2.ONE, 0.15)
	var pull: Vector2 = _clawing(motion, Vector2(-14.0, -44.0)).lerp(nock + Vector2(3.0, 0.0), clampf(load * 2.0, 0.0, 1.0)) + Vector2(12.0, -4.0) * shot
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, pull, ahead)
	brush.pose(&"hand", arm, 0.1 * load)
