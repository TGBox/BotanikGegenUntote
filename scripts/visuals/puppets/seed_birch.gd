extends Puppet

## A gentle birch. Glowing seeds with little wings spin down from her twigs.

const SHEET: Texture2D = preload("res://assets/sprites/figures/seed_birch.svg")

const PARTS: Dictionary = {
	&"trunk": [Rect2(2, 2, 47, 87), Vector2(23, 80), Vector2(0, 4)],
	&"crown_top": [Rect2(52, 2, 67, 51), Vector2(33, 38), Vector2(0, -72)],
	&"crown_left": [Rect2(122, 2, 54, 48), Vector2(34, 33), Vector2(-14, -64)],
	&"crown_right": [Rect2(179, 2, 55, 48), Vector2(21, 33), Vector2(14, -64)],
	&"arm_right": [Rect2(2, 92, 32, 22), Vector2(5, 9), Vector2(9, -46)],
	&"arm": [Rect2(37, 92, 32, 20), Vector2(27, 8), Vector2(-8, -46)],
	&"seed": [Rect2(72, 92, 30, 18), Vector2(15, 11), Vector2(0, 0)],
	&"eye_left": [Rect2(105, 92, 14, 14), Vector2(7, 7), Vector2(-4, -41)],
	&"eye_right": [Rect2(122, 92, 14, 14), Vector2(7, 7), Vector2(5, -41)],
	&"smile": [Rect2(139, 92, 25, 12), Vector2(12.5, 7), Vector2(0.5, -34)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 24.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var sway: float = sin(time * 1.3)
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, sway * 0.022 - motion.recoil() * 0.1)
	brush.pose(&"crown_left", trunk, sin(time * 1.3 - 0.8) * 0.05 - motion.recoil(0.07) * 0.15)
	brush.pose(&"crown_right", trunk, sin(time * 1.3 - 1.2) * 0.05 - motion.recoil(0.09) * 0.15)
	brush.show(&"trunk", trunk)
	brush.pose(&"arm", trunk, sin(time * 1.6) * 0.12 + motion.recoil(0.05) * 0.4)
	brush.pose(&"arm_right", trunk, -sin(time * 1.6 + 0.8) * 0.12 - motion.recoil(0.05) * 0.4 - 0.3 * maxf(sin(time * 0.5), 0.0))
	brush.pose(&"eye_left", trunk, 0.0, Vector2.ZERO, blink(motion, 0.4))
	brush.pose(&"eye_right", trunk, 0.0, Vector2.ZERO, blink(motion, 0.4))
	brush.pose(&"smile", trunk)
	brush.pose(&"crown_top", trunk, sin(time * 1.3 - 0.5) * 0.04 - motion.recoil(0.05) * 0.13, Vector2(0.0, sin(time * 1.7) * 0.8))
	for seed_index: int in range(3):
		var fall: float = fposmod(time * 0.2 + seed_index / 3.0, 1.0)
		var place: Vector2 = Vector2(-26.0 + seed_index * 26.0 + sin(time * 1.7 + seed_index * 2.0) * 6.0, -62.0 + fall * 62.0)
		brush.part(&"seed", Transform2D(sin(time * 2.0 + seed_index) * 0.3, Vector2(cos(time * 9.0 + seed_index * 2.0), 1.0) * 0.62, 0.0, place), 0.0, minf(minf(fall * 6.0, (1.0 - fall) * 5.0), 1.0))
