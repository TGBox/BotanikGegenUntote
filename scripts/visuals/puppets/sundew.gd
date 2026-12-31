extends Puppet

## Three red heads full of sticky drops. They bend down over whoever comes too
## close and do not let go.

const SHEET: Texture2D = preload("res://assets/sprites/figures/sundew.svg")

const PARTS: Dictionary = {
	&"head": [Rect2(2, 2, 54, 55), Vector2(27, 40), Vector2(1, -44)],
	&"stalk": [Rect2(59, 2, 13, 52), Vector2(7, 47), Vector2(0, 0)],
	&"trap": [Rect2(75, 2, 38, 39), Vector2(15, 27), Vector2(25, -34)],
	&"trap_left": [Rect2(116, 2, 38, 39), Vector2(23, 27), Vector2(-25, -34)],
	&"rosette": [Rect2(157, 2, 96, 33), Vector2(48, 26), Vector2(0, 4)],
	&"arm": [Rect2(2, 60, 30, 33), Vector2(4, 28), Vector2(3, -10), Vector2(25, -34)],
	&"arm_left": [Rect2(35, 60, 30, 33), Vector2(26, 28), Vector2(-3, -10), Vector2(-25, -34)],
	&"eye_left": [Rect2(68, 60, 16, 16), Vector2(8, 8), Vector2(-3, -57)],
	&"eye_right": [Rect2(87, 60, 16, 16), Vector2(8, 8), Vector2(8, -57)],
	&"mouth": [Rect2(106, 60, 20, 14), Vector2(10, 6), Vector2(3, -49)],
	&"drop": [Rect2(129, 60, 14, 14), Vector2(7, 7), Vector2(0, 0)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 36.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var busy: float = motion.busy
	var sway: float = sin(time * 1.3)
	var chew: float = sin(time * 8.0) * busy
	brush.pose(&"rosette", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2(1.0 + sway * 0.01, 1.0))
	for side: int in range(2):
		var stem: StringName = [&"arm_left", &"arm"][side]
		var bud: StringName = [&"trap_left", &"trap"][side]
		var turn: float = sin(time * 1.3 - 0.8 - side) * 0.06 - motion.recoil(0.05) * 0.25 + busy * (0.75 if side == 0 else 0.5) + chew * 0.05
		var arm: Transform2D = brush.pose(stem, Transform2D.IDENTITY, turn)
		brush.pose(bud, arm, sin(time * 1.3 - 1.5 - side) * 0.1 + busy * 0.7 - chew * 0.12, Vector2.ZERO, Vector2.ONE * (1.0 + 0.08 * chew))
	var stalk: Transform2D = brush.pose(&"stalk", Transform2D.IDENTITY, sway * 0.035 - motion.recoil() * 0.15 + busy * 0.34)
	var head: Transform2D = brush.pose(&"head", stalk, sin(time * 1.3 - 0.6) * 0.05 - motion.recoil(0.06) * 0.25 + busy * 0.22 + chew * 0.05, Vector2.ZERO, Vector2(1.0 - 0.03 * chew, 1.0 + 0.04 * chew))
	brush.pose(&"mouth", head, 0.0, Vector2.ZERO, Vector2(1.0, 0.7 + 0.1 * sway + 0.6 * absf(chew)))
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion))
	for drop: int in range(3):
		var fall_share: float = fposmod(time * 0.4 + drop / 3.0, 1.0)
		var from: Vector2 = Vector2(-26.0 + drop * 28.0, -38.0 - 12.0 * float(drop == 1))
		brush.part(&"drop", Transform2D(0.0, Vector2.ONE * (0.8 + 0.3 * (1.0 - fall_share)), 0.0, from.lerp(Vector2(from.x, 1.0), fall_share * fall_share)), 0.0, 0.8 * (1.0 - fall_share))
