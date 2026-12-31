extends Puppet

## An ancient tree with a stern face. It groans, spreads its arms and pulls at
## its roots while it holds somebody.

const SHEET: Texture2D = preload("res://assets/sprites/figures/old_yew.svg")

const PARTS: Dictionary = {
	&"trunk": [Rect2(2, 2, 89, 76), Vector2(44, 68), Vector2(0, 4)],
	&"crown_top": [Rect2(94, 2, 69, 53), Vector2(34, 39), Vector2(0, -68)],
	&"crown_right": [Rect2(166, 2, 58, 50), Vector2(24, 33), Vector2(18, -58)],
	&"crown_left": [Rect2(2, 81, 58, 49), Vector2(34, 32), Vector2(-18, -58)],
	&"arm_right": [Rect2(63, 81, 37, 27), Vector2(6, 12), Vector2(15, -40)],
	&"arm": [Rect2(103, 81, 37, 26), Vector2(31, 11), Vector2(-15, -40)],
	&"beard": [Rect2(143, 81, 28, 24), Vector2(14, 5), Vector2(0, -19)],
	&"nose": [Rect2(174, 81, 14, 19), Vector2(7, 8), Vector2(0, -36)],
	&"mouth": [Rect2(191, 81, 26, 17), Vector2(13, 7), Vector2(0, -24)],
	&"eye_left": [Rect2(220, 81, 17, 16), Vector2(8.5, 8), Vector2(-7.5, -37)],
	&"eye_right": [Rect2(2, 133, 17, 16), Vector2(8.5, 8), Vector2(7.5, -37)],
	&"root": [Rect2(22, 133, 40, 16), Vector2(5, 11), Vector2(0, 3)],
	&"brow_left": [Rect2(65, 133, 20, 12), Vector2(8, 6), Vector2(-10, -43)],
	&"brow_right": [Rect2(88, 133, 20, 12), Vector2(11, 6), Vector2(9, -43)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 38.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var busy: float = motion.busy
	var strain: float = sin(time * 21.0) * 0.8 * busy
	var sway: float = sin(time * 1.1)
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, sway * 0.012 - 0.05 * busy - motion.recoil() * 0.06, Vector2(strain, 0.0), Vector2(1.0, 1.0 + sin(time * 1.6) * 0.008))
	for side: int in range(2):
		var name: StringName = [&"crown_left", &"crown_right"][side]
		brush.pose(name, trunk, sin(time * 1.1 - 0.7 - side) * 0.035 - 0.05 * busy - motion.recoil(0.08) * 0.12, Vector2(0.0, sin(time * 1.3 + side * 2.0) * 0.8))
	brush.show(&"trunk", trunk)
	var lift: float = sin(time * 1.2) * 0.07
	brush.pose(&"arm", trunk, 0.05 + lift + busy * (0.35 + 0.12 * sin(time * 7.0)) + motion.recoil(0.05) * 0.3)
	brush.pose(&"arm_right", trunk, -0.05 - lift * 0.8 - busy * (0.35 + 0.12 * sin(time * 7.0 + 1.0)) - motion.recoil(0.05) * 0.3)
	brush.pose(&"mouth", trunk, 0.0, Vector2.ZERO, Vector2(1.0 - 0.15 * busy, 0.55 + 0.6 * busy + 0.05 * sin(time * 1.6)))
	brush.pose(&"beard", trunk, sin(time * 1.4 - 0.5) * 0.06 - motion.recoil(0.1) * 0.3, Vector2(0.0, -1.0 + busy * 2.4))
	brush.pose(&"eye_left", trunk, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"eye_right", trunk, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"nose", trunk)
	brush.pose(&"brow_left", trunk, 0.12 + 0.22 * busy, Vector2(0.0, sin(time * 0.7) * 0.8 + 1.6 * busy))
	brush.pose(&"brow_right", trunk, -0.12 - 0.22 * busy, Vector2(0.0, sin(time * 0.7) * 0.8 + 1.6 * busy))
	brush.pose(&"crown_top", trunk, sin(time * 1.1 - 0.4) * 0.03 - 0.04 * busy - motion.recoil(0.05) * 0.1, Vector2(0.0, sin(time * 1.3) * 0.7))
	brush.pose(&"root", trunk, sin(time * 8.0) * 0.12 * busy, Vector2(0.0, 0.5), Vector2(1.0 + 0.1 * busy, 1.0))
