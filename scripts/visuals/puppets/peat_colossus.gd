extends UndeadPuppet

## A walking heap of peat with roots, bones and old gravestones in it. Every
## step is slow and heavy.

const SHEET: Texture2D = preload("res://assets/sprites/figures/peat_colossus.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 97, 98), Vector2(48, 83), Vector2(0, -20)],
	&"fore_arm": [Rect2(102, 2, 40, 58), Vector2(20, 12), Vector2(32, -46), Vector2(31, -12)],
	&"fore_back": [Rect2(145, 2, 40, 56), Vector2(22, 11), Vector2(-26, -46), Vector2(-28, -13)],
	&"moss": [Rect2(2, 103, 95, 51), Vector2(47, 28), Vector2(0, -86)],
	&"upper_arm": [Rect2(100, 103, 40, 50), Vector2(17, 18), Vector2(26, -70)],
	&"upper_back": [Rect2(143, 103, 34, 47), Vector2(18, 16), Vector2(-24, -70)],
	&"leg": [Rect2(180, 103, 43, 43), Vector2(22, 11), Vector2(0, -24)],
	&"stone": [Rect2(2, 157, 33, 42), Vector2(17, 35), Vector2(16, -86)],
	&"eye_right": [Rect2(38, 157, 28, 28), Vector2(14, 14), Vector2(-8, -66)],
	&"mouth": [Rect2(69, 157, 41, 27), Vector2(21, 10), Vector2(-16, -50)],
	&"eye_left": [Rect2(113, 157, 26, 26), Vector2(13, 13), Vector2(-28, -64)],
	&"sockets": [Rect2(142, 157, 41, 23), Vector2(20, 12), Vector2(-18, -65)],
	&"brow": [Rect2(186, 157, 51, 17), Vector2(25, 9), Vector2(-17, -73)],
}

const REACH: float = 30.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 48.0
	fight_distance = 16.0
	attack_time = 2.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var step: float = steps(motion, REACH)
	var strike: float = motion.attack(STRIKE)
	var lift: float = maxf(-strike, 0.0)
	var slam: float = maxf(strike, 0.0)
	var breath: float = sin(time * 1.1)
	var sway: float = sin((step - 0.1) * TAU) * motion.walk
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, sway * 0.07 + lift * 0.1 - slam * 0.13 + motion.recoil() * 0.04, Vector2(-slam * 6.0 + motion.recoil() * 2.0, cos((step - 0.05) * TAU * 2.0) * 2.4 * motion.walk + slam * 3.0), Vector2(1.0 - breath * 0.008, 1.0 + breath * 0.015))
	brush.pose(&"leg", Transform2D.IDENTITY, 0.0, Vector2(18.0, 0.0) + foot(step + 0.5, motion.walk, REACH, 8.0), Vector2.ONE, 0.28)
	var raise: Vector2 = Vector2(-14.0, -74.0) * lift + Vector2(-34.0, 2.0) * slam
	brush.reach(&"upper_back", &"fore_back", body, Vector2(-32.0 - sway * 6.0, -14.0) + raise * 0.9, ahead, 0.18)
	brush.pose(&"leg", Transform2D.IDENTITY, 0.0, Vector2(-14.0, 0.0) + foot(step, motion.walk, REACH, 8.0))
	brush.pose(&"stone", body, 0.06 + motion.recoil(0.08) * 0.1 + sway * 0.03)
	brush.show(&"body", body)
	brush.pose(&"sockets", body)
	if motion.fall < 0.0:
		for eye: StringName in [&"eye_left", &"eye_right"]:
			brush.pose(eye, body, 0.0, Vector2.ZERO, Vector2.ONE * (0.8 + 0.1 * breath + 0.25 * absf(strike)) * blink(motion))
	brush.pose(&"brow", body, 0.0, Vector2(0.0, 1.0 + motion.fight * 2.0 - lift * 3.0))
	brush.pose(&"mouth", body, 0.0, Vector2.ZERO, Vector2(1.0, 0.75 + 0.05 * breath + 0.5 * lift + 0.3 * slam))
	brush.pose(&"moss", body, -sway * 0.02, Vector2(0.0, breath * 0.5 - motion.attack(STRIKE, 0.06) * 2.0))
	brush.reach(&"upper_arm", &"fore_arm", body, Vector2(32.0 + sway * 7.0, -12.0) + raise + Vector2(8.0, -14.0) * lift + Vector2(-24.0, -8.0) * slam, ahead)
