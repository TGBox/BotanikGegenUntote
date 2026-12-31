extends UndeadPuppet

## He went down with his fleet and took command of the sea. His saber calls the
## waves, his claw does the rest.

const SHEET: Texture2D = preload("res://assets/sprites/figures/deep_admiral.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 152, 152), Vector2(76, 76), Vector2(0, -62)],
	&"cape": [Rect2(157, 2, 96, 107), Vector2(40, 15), Vector2(4, -82)],
	&"coat": [Rect2(2, 157, 66, 89), Vector2(32, 59), Vector2(2, -34)],
	&"saber": [Rect2(71, 157, 38, 73), Vector2(24, 60), Vector2(-18, -60)],
	&"hat": [Rect2(112, 157, 83, 48), Vector2(41, 36), Vector2(1, -116)],
	&"face": [Rect2(198, 157, 51, 47), Vector2(26, 38), Vector2(0, -88)],
	&"beard_1": [Rect2(2, 249, 16, 46), Vector2(8, 5), Vector2(-6, -90)],
	&"leg": [Rect2(21, 249, 36, 45), Vector2(21, 11), Vector2(2, -26)],
	&"beard_2": [Rect2(60, 249, 16, 45), Vector2(8, 5), Vector2(1, -89)],
	&"beard_0": [Rect2(79, 249, 17, 39), Vector2(12, 5), Vector2(-13, -91)],
	&"beard_3": [Rect2(99, 249, 17, 38), Vector2(6, 5), Vector2(8, -90)],
	&"upper_arm": [Rect2(119, 249, 26, 34), Vector2(18, 8), Vector2(16, -75)],
	&"pincer": [Rect2(148, 249, 49, 33), Vector2(39, 22), Vector2(-40, -57)],
	&"foam": [Rect2(2, 298, 102, 33), Vector2(51, 19), Vector2(0, 4)],
	&"upper_back": [Rect2(107, 298, 28, 32), Vector2(20, 8), Vector2(-15, -75)],
	&"epaulette": [Rect2(138, 298, 33, 27), Vector2(16, 12), Vector2(18, -80)],
	&"pincer_low": [Rect2(174, 298, 40, 27), Vector2(32, 9), Vector2(-42, -55)],
	&"epaulette_back": [Rect2(217, 298, 30, 26), Vector2(17, 11), Vector2(-16, -80)],
	&"fore_arm": [Rect2(2, 334, 32, 26), Vector2(24, 16), Vector2(6, -57), Vector2(-16, -60)],
	&"fore_back": [Rect2(37, 334, 23, 25), Vector2(15, 11), Vector2(-27, -59), Vector2(-39, -57)],
	&"glove": [Rect2(63, 334, 24, 24), Vector2(13, 12), Vector2(-16, -60)],
	&"eyes": [Rect2(90, 334, 38, 21), Vector2(17, 11), Vector2(-7, -103)],
	&"sash": [Rect2(131, 334, 59, 20), Vector2(29, 5), Vector2(2, -44)],
	&"nose": [Rect2(193, 334, 18, 19), Vector2(9, 10), Vector2(-7, -96)],
	&"glow": [Rect2(214, 334, 34, 17), Vector2(16, 9), Vector2(-6, -103)],
	&"brow": [Rect2(2, 363, 41, 13), Vector2(19, 6), Vector2(-6, -111)],
}

const REACH: float = 24.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 50.0
	fight_distance = 18.0
	attack_time = 1.6


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var load: float = motion.load_up(0.3)
	var call: float = maxf(motion.release(), 0.0)
	var power: float = maxf(load, call)
	var step: float = steps(motion, REACH)
	var swell: float = sin(time * 1.5)
	brush.pose(&"light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * (0.9 + 0.05 * swell + 0.25 * power), 0.0, 0.6 + 0.4 * power)
	# He rides on a wave of his own.
	var rise: Vector2 = Vector2(-strike * 5.0 + motion.recoil() * 2.0, swell * 1.5 - 4.0 - load * 6.0)
	var lean: Transform2D = Transform2D(-0.02 * motion.walk + sin((step - 0.1) * TAU) * 0.02 * motion.walk - strike * 0.08 + motion.recoil() * 0.04, rise)
	brush.pose(&"cape", lean, sin(time * 1.3 - 0.7) * 0.03 - 0.06 * motion.walk - 0.08 * call, Vector2.ZERO, Vector2(1.0 + 0.03 * swell + 0.08 * power, 1.0))
	for far: int in [1, 0]:
		brush.pose(&"leg", lean, 0.0, Vector2(8.0 if far == 1 else -7.0, 0.0), Vector2.ONE, 0.28 * far)
	var coat: Transform2D = brush.turned(&"coat", lean, sin(time * 1.1) * 0.012)
	# The claw snaps slowly and strikes first.
	var claw_hand: Vector2 = coat * Vector2(-40.0, -57.0) + Vector2(12.0, -16.0) * maxf(-strike, 0.0) + Vector2(-9.0, 5.0) * maxf(strike, 0.0) + Vector2(0.0, sin(time * 1.7) * 1.5)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", coat, claw_hand, ahead, 0.12)
	var snap: float = maxf(sin(time * 1.9), 0.0) * 0.2 + 0.5 * maxf(-strike, 0.0) - 0.05
	brush.pose(&"pincer_low", back, _hanging(back, -snap * 0.8))
	brush.pose(&"pincer", back, _hanging(back, snap))
	brush.pose(&"epaulette_back", coat, motion.recoil(0.05) * 0.1)
	brush.show(&"coat", coat)
	brush.pose(&"sash", coat)
	var head: Transform2D = brush.turned(&"face", coat, sin(time * 0.9) * 0.04 + motion.attack(STRIKE, 0.05) * 0.08 + motion.recoil(0.05) * 0.08 - 0.06 * load, Vector2(0.0, sin(time * 1.5 - 0.6)))
	brush.show(&"face", head)
	for strand: int in range(4):
		var name: StringName = [&"beard_0", &"beard_3", &"beard_1", &"beard_2"][strand]
		brush.pose(name, head, sin(time * 2.1 - strand * 1.1) * 0.13 + motion.attack(STRIKE, 0.1) * 0.2 + motion.recoil(0.1) * 0.25 + sin(time * 11.0 + strand) * 0.06 * power, Vector2.ZERO, Vector2(1.0, 1.0 + 0.08 * sin(time * 1.7 + strand)))
	brush.show(&"eyes", head)
	_paint_glow(brush, head, motion, 0.3 * power)
	brush.pose(&"brow", head, 0.0, Vector2(0.0, 1.5 * maxf(power, motion.fight)))
	brush.pose(&"nose", head)
	brush.pose(&"hat", head, sin(time * 0.9 - 0.7) * 0.03 + motion.recoil(0.1) * 0.12, Vector2(0.0, -power * 2.0))
	# The saber points at the sky before the water rises.
	var hand: Vector2 = coat * Vector2(-16.0, -60.0) + Vector2(5.0, -22.0) * load + Vector2(-10.0, 2.0) * call + Vector2(8.0, -14.0) * maxf(-strike, 0.0) + Vector2(-8.0, 6.0) * maxf(strike, 0.0)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", coat, hand, ahead)
	brush.pose(&"saber", arm, _hanging(arm, 0.45 * load - 0.9 * call + 0.5 * maxf(-strike, 0.0) - 0.8 * maxf(strike, 0.0) + sin(time * 1.3) * 0.03))
	brush.pose(&"glove", arm)
	brush.pose(&"epaulette", coat, motion.recoil(0.05) * 0.1)
	if motion.fall < 0.0:
		brush.pose(&"foam", Transform2D.IDENTITY, 0.0, Vector2(sin(time * 1.9) * 3.0, sin(time * 3.1) * 0.8), Vector2(1.0 + 0.04 * swell + 0.12 * power, 1.0 + 0.4 * power))
