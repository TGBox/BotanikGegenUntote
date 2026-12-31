extends UndeadPuppet

## Crowned with dead branches, her gown is cracked like dry clay. Embers glow in
## the cracks before she drinks the water out of the ground.

const SHEET: Texture2D = preload("res://assets/sprites/figures/drought_queen.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 156, 156), Vector2(78, 78), Vector2(0, -60)],
	&"gown": [Rect2(2, 161, 104, 74), Vector2(50, 11), Vector2(0, -50)],
	&"train": [Rect2(109, 161, 65, 70), Vector2(9, 18), Vector2(10, -40)],
	&"hair": [Rect2(177, 161, 50, 65), Vector2(22, 11), Vector2(4, -112)],
	&"torso": [Rect2(2, 238, 41, 56), Vector2(20, 45), Vector2(0, -50)],
	&"cracks": [Rect2(46, 238, 70, 48), Vector2(34, -8), Vector2(0, -50)],
	&"embers": [Rect2(119, 238, 70, 48), Vector2(34, -8), Vector2(0, -50)],
	&"branch_2": [Rect2(192, 238, 22, 44), Vector2(5, 39), Vector2(5, -114)],
	&"branch_1": [Rect2(217, 238, 19, 42), Vector2(14, 37), Vector2(-2, -114)],
	&"head": [Rect2(2, 297, 34, 37), Vector2(20, 31), Vector2(1, -88)],
	&"branch_0": [Rect2(39, 297, 27, 36), Vector2(22, 31), Vector2(-6, -112)],
	&"branch_3": [Rect2(69, 297, 29, 36), Vector2(5, 31), Vector2(10, -110)],
	&"collar": [Rect2(101, 297, 64, 32), Vector2(32, 20), Vector2(2, -84)],
	&"upper_arm": [Rect2(168, 297, 22, 26), Vector2(16, 6), Vector2(11, -76)],
	&"upper_back": [Rect2(193, 297, 22, 25), Vector2(16, 6), Vector2(-11, -76)],
	&"fore_back": [Rect2(218, 297, 29, 23), Vector2(23, 17), Vector2(-21, -63), Vector2(-38, -74)],
	&"hand": [Rect2(2, 337, 25, 22), Vector2(18, 10), Vector2(-18, -68)],
	&"hand_back": [Rect2(30, 337, 25, 22), Vector2(18, 10), Vector2(-38, -74)],
	&"dust": [Rect2(58, 337, 20, 20), Vector2(10, 10), Vector2(0, 0)],
	&"fore_arm": [Rect2(81, 337, 31, 18), Vector2(25, 12), Vector2(1, -62), Vector2(-18, -68)],
	&"eye_left": [Rect2(115, 337, 14, 14), Vector2(7, 7), Vector2(-11, -101)],
	&"eye_right": [Rect2(132, 337, 14, 14), Vector2(7, 7), Vector2(-3, -101)],
	&"circlet": [Rect2(149, 337, 33, 14), Vector2(19, 8), Vector2(1, -110)],
	&"brows": [Rect2(185, 337, 26, 11), Vector2(13, 6), Vector2(-7, -105)],
}


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 50.0
	fight_distance = 18.0
	attack_time = 1.7


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var load: float = motion.load_up(0.35)
	var burst: float = exp(-motion.release_age() * 1.8)
	var power: float = maxf(load, burst)
	var sway: float = sin(time * 1.2)
	var root: Transform2D = Transform2D(sway * 0.012 - 0.03 * motion.walk - strike * 0.06 + motion.recoil() * 0.04, Vector2(-strike * 5.0 + motion.recoil() * 2.0, sin(time * 1.6) * 1.2 - 2.0))
	brush.pose(&"light", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.85 + sway * 0.03 + power * 0.25), 0.0, 0.35 + 0.65 * power)
	var drag: float = 0.05 * motion.walk + sway * 0.015
	brush.pose(&"train", root, -drag * 1.8)
	var gown: Transform2D = brush.pose(&"gown", root, -drag * 0.6, Vector2.ZERO, Vector2(1.0 + sin(time * 1.6) * 0.012, 1.0))
	brush.show(&"cracks", gown)
	if motion.fall < 0.0:
		brush.show(&"embers", gown, 0.0, clampf(0.12 + 0.08 * sin(time * 3.0) + 0.5 * motion.charge * motion.charge + power, 0.0, 1.0))
	var torso: Transform2D = brush.turned(&"torso", root, sway * 0.02 - strike * 0.05 + load * 0.05 - burst * 0.06)
	# Both arms rise with the heat and sink with the release.
	var raise: Vector2 = Vector2(4.0, -34.0) * load + Vector2(-8.0, 12.0) * burst
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", torso, _clawing(motion, Vector2(-39.0, -74.0) + raise, 0.07, 1.3), ahead, 0.18)
	brush.pose(&"hand_back", back, sin(time * 2.1) * 0.1 + load * 0.7, Vector2.ZERO, Vector2.ONE, 0.18)
	var head: Transform2D = brush.turned(&"head", torso, sin(time * 1.2 - 0.6) * 0.035 + load * 0.12 - burst * 0.12 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.05) * 0.1)
	for branch: int in range(4):
		brush.pose(StringName("branch_%d" % branch), head, sin(time * 1.5 + branch * 1.3) * 0.03 + (branch - 1.5) * 0.06 * power + motion.recoil(0.08) * 0.12)
	brush.pose(&"hair", head, -0.07 * motion.walk - sin(time * 1.4 - 0.8) * 0.05 - power * 0.1 + motion.recoil(0.12) * 0.2)
	brush.pose(&"collar", torso)
	brush.show(&"torso", torso)
	brush.show(&"head", head)
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion) * (1.0 + power * 0.2))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion) * (1.0 + power * 0.2))
	brush.pose(&"brows", head, 0.0, Vector2(0.0, maxf(motion.fight, power)))
	brush.pose(&"circlet", head)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", torso, _clawing(motion, Vector2(-19.0, -68.0) + raise, 0.0, 1.3), ahead)
	brush.pose(&"hand", arm, sin(time * 1.9) * 0.1 + load * 0.7 - strike * 0.25)
	for grain: int in range(5):
		var rise: float = fposmod(time * 0.5 + grain * 0.2, 1.0)
		brush.part(&"dust", Transform2D(grain + rise * 2.0, Vector2.ONE * (0.6 + rise * 0.5), 0.0, Vector2(-40.0 + grain * 20.0 + sin(time + grain) * 5.0, -rise * 90.0)), 0.0, sin(rise * PI) * (0.25 + 0.75 * power))
