extends Puppet

## Evergreen and always a little offended. The leaves bristle at whoever comes
## too close.

const SHEET: Texture2D = preload("res://assets/sprites/figures/holly.svg")

const PARTS: Dictionary = {
	&"crown_back": [Rect2(2, 2, 108, 80), Vector2(54, 72), Vector2(0, -46)],
	&"trunk": [Rect2(113, 2, 38, 69), Vector2(19, 62), Vector2(0, 0)],
	&"arm": [Rect2(154, 2, 50, 54), Vector2(4, 34), Vector2(12, -34)],
	&"arm_left": [Rect2(2, 85, 50, 54), Vector2(46, 32), Vector2(-12, -34)],
	&"crown": [Rect2(55, 85, 92, 54), Vector2(46, 44), Vector2(0, -56)],
	&"root": [Rect2(150, 85, 57, 27), Vector2(28, 19), Vector2(0, 2)],
	&"eye_left": [Rect2(210, 85, 18, 18), Vector2(9, 9), Vector2(-5, -38)],
	&"eye_right": [Rect2(231, 85, 18, 18), Vector2(9, 9), Vector2(7, -38)],
	&"brow_left": [Rect2(2, 142, 23, 17), Vector2(13, 10), Vector2(-6, -44)],
	&"brow_right": [Rect2(28, 142, 23, 17), Vector2(11, 10), Vector2(8, -44)],
	&"mouth": [Rect2(54, 142, 20, 9), Vector2(10, 5), Vector2(1, -27)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 38.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var sway: float = sin(time * 1.2)
	var bristle: float = absf(motion.recoil()) * sin(time * 40.0) * 0.05
	brush.pose(&"root", Transform2D.IDENTITY)
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, sway * 0.018 - motion.recoil() * 0.1)
	brush.pose(&"crown_back", trunk, sin(time * 1.2 - 0.6) * 0.03 - bristle, Vector2.ZERO, Vector2.ONE * (1.0 + 0.1 * absf(motion.recoil(0.05))))
	brush.pose(&"arm_left", trunk, sin(time * 1.5) * 0.05 - motion.recoil(0.05) * 0.3 + bristle)
	brush.show(&"trunk", trunk)
	brush.pose(&"mouth", trunk, 0.0, Vector2(0.0, 0.4 * sway), Vector2(1.0 - 0.2 * absf(motion.recoil()), 1.0))
	for side: StringName in [&"eye_left", &"eye_right"]:
		brush.pose(side, trunk, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, 0.85))
	brush.pose(&"brow_left", trunk, 0.18 + 0.2 * absf(motion.recoil()), Vector2(0.0, 1.0 + 0.6 * sin(time * 0.7)))
	brush.pose(&"brow_right", trunk, -0.18 - 0.2 * absf(motion.recoil()), Vector2(0.0, 1.0 + 0.6 * sin(time * 0.7)))
	brush.pose(&"crown", trunk, sin(time * 1.2 - 0.3) * 0.025 + bristle, Vector2.ZERO, Vector2.ONE * (1.0 + 0.01 * sway + 0.08 * absf(motion.recoil(0.03))))
	brush.pose(&"arm", trunk, -sin(time * 1.5 + 0.7) * 0.05 + motion.recoil(0.05) * 0.3 - bristle)
