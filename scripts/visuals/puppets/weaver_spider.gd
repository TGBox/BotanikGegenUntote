extends Puppet

## A mossy garden spider. She plucks her threads one leg after the other and
## knits faster once something is caught.

const SHEET: Texture2D = preload("res://assets/sprites/figures/weaver_spider.svg")

const PARTS: Dictionary = {
	&"leg_lower": [Rect2(2, 2, 22, 58), Vector2(7, 7), Vector2(24, -42), Vector2(34, 4)],
	&"abdomen": [Rect2(27, 2, 49, 48), Vector2(41, 30), Vector2(2, -24)],
	&"head": [Rect2(79, 2, 35, 35), Vector2(9, 19), Vector2(6, -24)],
	&"leg_upper": [Rect2(117, 2, 26, 28), Vector2(5, 23), Vector2(8, -24)],
	&"palp": [Rect2(146, 2, 27, 23), Vector2(5, 18), Vector2(26, -12)],
	&"eyes": [Rect2(176, 2, 26, 22), Vector2(13, 14), Vector2(18, -26)],
	&"fang_left": [Rect2(205, 2, 14, 19), Vector2(7, 6), Vector2(15, -17)],
	&"fang_right": [Rect2(222, 2, 14, 19), Vector2(7, 6), Vector2(22, -17)],
	&"thread": [Rect2(2, 63, 16, 16), Vector2(8, 8), Vector2(0, 0)],
	&"smile": [Rect2(21, 63, 16, 9), Vector2(8, 4), Vector2(18, -19)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 36.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var busy: float = motion.busy
	var bob: Vector2 = Vector2(-motion.recoil() * 4.0, sin(time * 2.0) * 1.3 - busy * absf(sin(time * 5.0)) * 2.0)
	var trunk: Transform2D = Transform2D(-motion.recoil() * 0.1 + sin(time * 1.3) * 0.02, bob)
	for leg: int in range(4):
		_paint_leg(brush, trunk, leg, -1.0, motion, 0.3)
	for leg: int in range(4):
		_paint_leg(brush, trunk, leg, 1.0, motion, 0.0)
	brush.pose(&"abdomen", trunk, sin(time * 2.0 - 0.7) * 0.05 + sin(time * 9.0) * 0.03 * busy + motion.recoil(0.07) * 0.25, Vector2.ZERO, Vector2.ONE * (1.0 + sin(time * 2.0) * 0.012))
	# She knits with her front feet.
	var knit: float = time * (2.2 + 9.0 * roundf(busy))
	brush.pose(&"palp", trunk, sin(knit + 2.6) * 0.22 - 0.12, Vector2(-3.0, 0.0), Vector2.ONE, 0.25)
	var head: Transform2D = brush.pose(&"head", trunk, 0.03 * sin(time * 0.9) + busy * 0.08 - motion.recoil(0.03) * 0.2)
	brush.pose(&"smile", head)
	brush.pose(&"fang_left", head, sin(time * 3.0) * 0.08 - 0.2 * busy * sin(time * 9.0))
	brush.pose(&"fang_right", head, -sin(time * 3.0) * 0.08 + 0.2 * busy * sin(time * 9.0))
	brush.pose(&"eyes", head, 0.0, Vector2.ZERO, blink(motion))
	brush.part(&"thread", Transform2D(time * (1.0 + 5.0 * roundf(busy)), Vector2(44.0, -21.0 + bob.y)), 0.0, 0.55 + 0.45 * busy)
	brush.pose(&"palp", trunk, sin(knit) * 0.22 + 0.1)


## Legs in front are light, those behind the body are dark.
func _paint_leg(brush: PuppetBrush, trunk: Transform2D, leg: int, side: float, motion: FigureMotion, shade: float) -> void:
	var is_near: bool = side > 0.0
	var tip_x: float = [-46.0, -31.0, 33.0, 46.0][leg] + (0.0 if is_near else 7.0)
	var tip: Vector2 = Vector2(tip_x, 3.0 if is_near else -1.0)
	var beat: float = motion.time * (2.2 + 8.0 * roundf(motion.busy)) + leg * 1.7 + (0.0 if is_near else 2.6)
	tip.y -= maxf(sin(beat * 0.6) - 0.6, 0.0) * (6.0 + 8.0 * motion.busy)
	var root: Vector2 = Vector2([-12.0, -7.0, 8.0, 10.0][leg], 1.0)
	brush.reach(&"leg_upper", &"leg_lower", trunk * Transform2D(0.0, root), tip, 1.0 if tip_x < 5.0 else -1.0, shade)
