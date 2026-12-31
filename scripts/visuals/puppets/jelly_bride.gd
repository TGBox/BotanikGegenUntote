extends UndeadPuppet

## She married the sea. Her veil is a jellyfish, and its threads burn everybody
## who bites.

const SHEET: Texture2D = preload("res://assets/sprites/figures/jelly_bride.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 116, 116), Vector2(58, 58), Vector2(0, -60)],
	&"tentacle_1": [Rect2(121, 2, 17, 75), Vector2(9, 4), Vector2(-8, -64)],
	&"tentacle_2": [Rect2(141, 2, 17, 73), Vector2(8, 4), Vector2(12, -64)],
	&"tentacle_0": [Rect2(161, 2, 16, 69), Vector2(10, 4), Vector2(-20, -66)],
	&"tentacle_3": [Rect2(180, 2, 16, 67), Vector2(6, 4), Vector2(24, -66)],
	&"gown": [Rect2(2, 121, 64, 63), Vector2(32, 8), Vector2(2, -44)],
	&"veil": [Rect2(69, 121, 78, 57), Vector2(39, 31), Vector2(2, -84)],
	&"skull": [Rect2(150, 121, 41, 37), Vector2(26, 33), Vector2(2, -64)],
	&"torso": [Rect2(194, 121, 29, 31), Vector2(15, 23), Vector2(3, -46)],
	&"bouquet": [Rect2(2, 187, 35, 29), Vector2(18, 21), Vector2(-18, -56)],
	&"flowers": [Rect2(40, 187, 45, 22), Vector2(21, 10), Vector2(-4, -88)],
	&"hand": [Rect2(88, 187, 25, 22), Vector2(18, 10), Vector2(-17, -54)],
	&"upper_arm": [Rect2(116, 187, 19, 21), Vector2(14, 5), Vector2(9, -57)],
	&"upper_back": [Rect2(138, 187, 18, 21), Vector2(13, 5), Vector2(-5, -57)],
	&"fore_arm": [Rect2(159, 187, 27, 18), Vector2(22, 13), Vector2(0, -46), Vector2(-17, -54)],
	&"jaw": [Rect2(189, 187, 27, 16), Vector2(20, 4), Vector2(0, -66)],
	&"glow": [Rect2(219, 187, 23, 14), Vector2(25, 20), Vector2(3, -64)],
	&"fore_back": [Rect2(2, 219, 22, 14), Vector2(17, 9), Vector2(-13, -46), Vector2(-25, -50)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 26.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	# She swims through the air in slow strokes.
	var stroke: float = sin(time * 2.2)
	var hover: float = stroke * 2.5 - 6.0
	var root: Transform2D = Transform2D(-0.05 * motion.walk - strike * 0.1 + motion.recoil() * 0.13, Vector2(-strike * 5.0 + motion.recoil() * 4.0, hover))
	brush.pose(&"light", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.9 + 0.05 * stroke + 0.15 * motion.fight))
	for thread: int in range(4):
		var name: StringName = [&"tentacle_0", &"tentacle_1", &"tentacle_2", &"tentacle_3"][thread]
		brush.pose(name, root, sin(time * 2.2 - 1.0 - thread * 0.7) * 0.1 - 0.14 * motion.walk + motion.recoil(0.1) * 0.3 + motion.attack(STRIKE, 0.1) * 0.25, Vector2.ZERO, Vector2(1.0, 1.0 - stroke * 0.05), 0.0, 0.9)
	brush.pose(&"gown", root, -0.1 * motion.walk - sin(time * 2.2 - 0.8) * 0.04 - motion.attack(STRIKE, 0.12) * 0.08, Vector2.ZERO, Vector2(1.0 + stroke * 0.03, 1.0))
	var torso: Transform2D = brush.turned(&"torso", root, sin(time * 1.4) * 0.03 - strike * 0.06)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", torso, _clawing(motion, Vector2(-25.0, -47.0 + hover), 0.08), ahead, 0.2)
	brush.pose(&"hand", back, sin(time * 2.3) * 0.1, Vector2(-8.0, 4.0), Vector2.ONE, 0.2)
	brush.show(&"torso", torso)
	var head: Transform2D = brush.turned(&"skull", torso, sin(time * 1.3) * 0.05 + motion.attack(STRIKE, 0.05) * 0.12 + motion.recoil(0.05) * 0.2)
	brush.pose(&"jaw", head, -(0.05 + 0.5 * absf(strike) + absf(motion.recoil(0.04)) * 0.4))
	brush.show(&"skull", head)
	brush.pose(&"flowers", head)
	brush.pose(&"veil", head, 0.04 * sin(time * 1.4 - 0.8) + motion.recoil(0.1) * 0.12, Vector2(0.0, -stroke), Vector2(1.0 - 0.05 * stroke, 1.0 + 0.06 * stroke))
	_paint_glow(brush, head, motion)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", torso, _clawing(motion, Vector2(-17.0, -53.0 + hover)), ahead)
	brush.pose(&"bouquet", arm, _hanging(arm, sin(time * 1.8) * 0.06 - strike * 0.7))
	brush.pose(&"hand", arm, -strike * 0.3)
