extends Puppet

## A grumpy root up to its hips in the soil. It covers its ears, trembles when
## hit and screams once it is torn out.

const SHEET: Texture2D = preload("res://assets/sprites/figures/mandrake.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 46, 65), Vector2(22, 56), Vector2(0, 0)],
	&"leaf_2": [Rect2(51, 2, 30, 60), Vector2(16, 54), Vector2(1, -52)],
	&"leaf_back_0": [Rect2(84, 2, 34, 56), Vector2(27, 50), Vector2(-4, -52)],
	&"leaf_back_1": [Rect2(121, 2, 34, 56), Vector2(6, 50), Vector2(5, -52)],
	&"leaf_1": [Rect2(158, 2, 49, 38), Vector2(7, 26), Vector2(8, -50)],
	&"leaf_0": [Rect2(2, 70, 50, 34), Vector2(44, 22), Vector2(-6, -50)],
	&"wave": [Rect2(55, 70, 16, 32), Vector2(4, 16), Vector2(0, 0)],
	&"root_left": [Rect2(74, 70, 36, 27), Vector2(25, 9), Vector2(-9, -10)],
	&"root_right": [Rect2(113, 70, 38, 27), Vector2(11, 9), Vector2(9, -10)],
	&"mouth": [Rect2(154, 70, 23, 22), Vector2(11.5, 8), Vector2(0.5, -24)],
	&"berries": [Rect2(180, 70, 32, 20), Vector2(16, 11), Vector2(1, -52)],
	&"arm_right": [Rect2(215, 70, 28, 20), Vector2(5, 9), Vector2(16, -27)],
	&"arm": [Rect2(2, 107, 28, 18), Vector2(23, 8), Vector2(-15, -27)],
	&"eye_left": [Rect2(33, 107, 18, 18), Vector2(9, 9), Vector2(-6, -35)],
	&"eye_right": [Rect2(54, 107, 18, 18), Vector2(9, 9), Vector2(7, -35)],
	&"mound": [Rect2(75, 107, 78, 18), Vector2(38, 12), Vector2(0, 4)],
	&"brow_left": [Rect2(156, 107, 18, 10), Vector2(9, 5), Vector2(-7, -41)],
	&"brow_right": [Rect2(177, 107, 18, 10), Vector2(9, 5), Vector2(8, -41)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 34.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var scream: float = 0.0 if motion.fall < 0.0 else 1.0 - smoothstep(0.5, 0.9, motion.fall)
	var tremble: float = sin(time * 47.0) * (absf(motion.recoil()) * 1.6 + scream * 1.4)
	var sway: float = sin(time * 1.4)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, sway * 0.03 - motion.recoil() * 0.12, Vector2(tremble, 0.0), Vector2(1.0 - 0.02 * sway - 0.06 * scream, 1.0 + 0.02 * sway + 0.14 * scream))
	for leaf: int in range(2):
		brush.pose([&"leaf_back_0", &"leaf_back_1"][leaf], body, sin(time * 1.4 - 0.9 - leaf) * 0.06 - motion.recoil(0.08) * 0.25)
	brush.pose(&"root_left", body, sin(time * 1.1) * 0.03)
	brush.pose(&"root_right", body, -sin(time * 1.1) * 0.03)
	brush.show(&"body", body)
	for leaf: int in range(3):
		brush.pose([&"leaf_0", &"leaf_1", &"leaf_2"][leaf], body, sin(time * 1.4 - 0.5 - leaf * 0.7) * 0.07 - motion.recoil(0.05 + 0.02 * leaf) * 0.3)
	brush.pose(&"berries", body, sin(time * 1.4 - 0.4) * 0.05)
	brush.pose(&"arm", body, sin(time * 1.7) * 0.08 + 0.7 * scream + motion.recoil(0.04) * 0.4)
	brush.pose(&"arm_right", body, -sin(time * 1.7 + 0.6) * 0.08 - 0.7 * scream - motion.recoil(0.04) * 0.4)
	brush.pose(&"mouth", body, 0.0, Vector2.ZERO, Vector2(0.8 + 0.5 * scream, 0.4 + 1.3 * scream + 0.6 * absf(motion.recoil()) + 0.06 * sway))
	var lids: Vector2 = Vector2.ONE if scream > 0.0 else blink(motion)
	brush.pose(&"eye_left", body, 0.0, Vector2.ZERO, lids)
	brush.pose(&"eye_right", body, 0.0, Vector2.ZERO, lids)
	brush.pose(&"brow_left", body, 0.1 - 0.4 * scream, Vector2(0.0, 1.0 + sin(time * 0.8) * 0.8))
	brush.pose(&"brow_right", body, -0.1 + 0.4 * scream, Vector2(0.0, 1.0 + sin(time * 0.8) * 0.8))
	brush.pose(&"mound", Transform2D.IDENTITY)
	for ring: int in range(3):
		var age: float = motion.fall / 0.7 - ring * 0.16
		if motion.fall >= 0.0 and age > 0.0 and age < 1.0:
			for side: float in [0.0, PI]:
				brush.part(&"wave", Transform2D(side, Vector2.ONE * (0.9 + age * 2.4), 0.0, Vector2(0.0, -26.0) + Vector2.RIGHT.rotated(side) * (18.0 + age * 66.0)), 0.0, 1.0 - age)
