extends UndeadPuppet

## Winter in person. His ice cracks under blows until it bursts, and then he
## is in a hurry.

const SHEET: Texture2D = preload("res://assets/sprites/figures/frost_giant.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 160, 160), Vector2(80, 80), Vector2(0, -62)],
	&"cape": [Rect2(2, 165, 98, 107), Vector2(42, 13), Vector2(4, -84)],
	&"body": [Rect2(103, 165, 71, 84), Vector2(35, 60), Vector2(2, -34)],
	&"armour": [Rect2(177, 165, 64, 56), Vector2(32, 32), Vector2(2, -60)],
	&"beard": [Rect2(2, 275, 51, 52), Vector2(23, 10), Vector2(-4, -90)],
	&"crown": [Rect2(56, 275, 61, 50), Vector2(29, 40), Vector2(0, -114)],
	&"club": [Rect2(120, 275, 80, 50), Vector2(60, 36), Vector2(-12, -56)],
	&"face": [Rect2(2, 330, 52, 46), Vector2(27, 38), Vector2(0, -88)],
	&"leg": [Rect2(57, 330, 40, 45), Vector2(23, 11), Vector2(2, -26)],
	&"spikes": [Rect2(100, 330, 36, 42), Vector2(14, 30), Vector2(22, -86)],
	&"upper_arm": [Rect2(139, 330, 27, 40), Vector2(17, 10), Vector2(21, -76)],
	&"shoulder": [Rect2(169, 330, 45, 37), Vector2(22, 19), Vector2(22, -80)],
	&"upper_back": [Rect2(217, 330, 30, 36), Vector2(21, 9), Vector2(-19, -76)],
	&"spikes_back": [Rect2(2, 379, 34, 36), Vector2(20, 24), Vector2(-18, -86)],
	&"shoulder_back": [Rect2(39, 379, 39, 34), Vector2(21, 17), Vector2(-18, -80)],
	&"belt": [Rect2(81, 379, 71, 33), Vector2(35, 16), Vector2(2, -28)],
	&"fist_back": [Rect2(155, 379, 26, 27), Vector2(16, 14), Vector2(-43, -52)],
	&"fist": [Rect2(184, 379, 25, 27), Vector2(13, 14), Vector2(-10, -56)],
	&"fore_back": [Rect2(212, 379, 28, 22), Vector2(20, 8), Vector2(-31, -58), Vector2(-43, -52)],
	&"nose": [Rect2(2, 418, 19, 20), Vector2(10, 10), Vector2(-7, -96)],
	&"eyes": [Rect2(24, 418, 38, 19), Vector2(17, 9), Vector2(-7, -103)],
	&"fore_arm": [Rect2(65, 418, 41, 18), Vector2(32, 9), Vector2(14, -56), Vector2(-9, -56)],
	&"glow": [Rect2(109, 418, 34, 17), Vector2(16, 8), Vector2(-6, -103)],
	&"brow": [Rect2(146, 418, 48, 17), Vector2(22, 9), Vector2(-6, -110)],
}

const REACH: float = 15.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 52.0
	fight_distance = 18.0
	attack_time = 1.7


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var giant: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var has_armour: bool = giant == null or giant.has_armour
	var strike: float = motion.attack(STRIKE)
	var up: float = maxf(-strike, 0.0)
	var down: float = maxf(strike, 0.0)
	var load: float = motion.load_up(0.3)
	var call: float = maxf(motion.release(), 0.0)
	var power: float = maxf(load, call)
	var step: float = steps(motion, REACH)
	var breath: float = sin(time * 1.3)
	brush.pose(&"light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * (0.9 + 0.04 * breath + 0.25 * power), 0.0, 0.5 + 0.5 * power)
	var lean: Transform2D = Transform2D(sin((step - 0.1) * TAU) * 0.035 * motion.walk - strike * 0.07 + motion.recoil() * 0.04, Vector2(motion.recoil() * 2.0 - strike * 4.0, cos(step * TAU * 2.0) * 1.5 * motion.walk))
	brush.pose(&"cape", lean, sin(time * 1.2 - 0.7) * 0.025 - 0.05 * motion.walk, Vector2.ZERO, Vector2(1.0 + 0.02 * breath + 0.06 * power, 1.0))
	for far: int in [1, 0]:
		var place: Vector2 = foot(step + 0.5 * far, motion.walk, REACH, 7.0)
		brush.pose(&"leg", Transform2D.IDENTITY, -place.y * 0.02, place + Vector2(10.0 if far == 1 else -9.0, 0.0), Vector2.ONE, 0.28 * far)
	var body: Transform2D = brush.turned(&"body", lean, 0.0, Vector2.ZERO, Vector2(1.0 - 0.008 * breath, 1.0 + 0.014 * breath))
	# The far fist calls the cold down from the sky.
	var fist_place: Vector2 = body * Vector2(-43.0, -52.0) + Vector2(4.0, -46.0) * load + Vector2(-4.0, 8.0) * call + Vector2(0.0, sin(time * 1.5) * 1.5)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, fist_place, ahead, 0.15)
	brush.pose(&"fist_back", back, 0.0, Vector2.ZERO, Vector2.ONE, 0.12)
	if has_armour:
		brush.pose(&"spikes_back", body, motion.recoil(0.04) * 0.06)
	brush.pose(&"shoulder_back", body, 0.02 * breath + motion.recoil(0.05) * 0.1)
	brush.show(&"body", body)
	brush.pose(&"belt", body, sin(step * TAU) * 0.02 * motion.walk)
	if has_armour:
		brush.pose(&"armour", body, 0.0, Vector2(motion.recoil(0.02) * 1.5, 0.0))
	var head: Transform2D = brush.turned(&"face", body, sin(time * 0.8) * 0.035 + motion.attack(STRIKE, 0.05) * 0.08 + motion.recoil(0.05) * 0.08 - 0.08 * load, Vector2(0.0, 0.8 * breath))
	brush.show(&"face", head)
	brush.show(&"eyes", head)
	_paint_glow(brush, head, motion, 0.3 * power + (0.0 if has_armour else 0.25))
	brush.pose(&"brow", head, 0.0, Vector2(0.0, 1.8 * maxf(maxf(power, motion.fight), 0.0 if has_armour else 1.0)))
	brush.pose(&"beard", head, sin(time * 1.4 - 0.6) * 0.03 + motion.attack(STRIKE, 0.1) * 0.1 + motion.recoil(0.1) * 0.15)
	brush.pose(&"nose", head)
	brush.pose(&"crown", head, motion.recoil(0.1) * 0.06)
	var hand: Vector2 = body * Vector2(-9.0, -56.0) + Vector2(12.0, -26.0) * up + Vector2(-9.0, 10.0) * down + Vector2(0.0, sin(time * 1.5 + 1.0) * 1.2)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
	brush.pose(&"club", arm, _hanging(arm, 0.75 * up - 0.7 * down + sin(time * 1.1) * 0.03 + 0.1 * motion.walk * sin(step * TAU)))
	brush.pose(&"fist", arm)
	if has_armour:
		brush.pose(&"spikes", body, motion.recoil(0.04) * 0.06)
	brush.pose(&"shoulder", body, 0.02 * breath + motion.recoil(0.05) * 0.1)
