extends Puppet

## A weeping willow with an owl as a lodger. The owl leans out of its hollow
## whenever it sends a ghost owl on its way.

const SHEET: Texture2D = preload("res://assets/sprites/figures/owl_willow.svg")

const PARTS: Dictionary = {
	&"trunk": [Rect2(2, 2, 50, 92), Vector2(24, 85), Vector2(0, 4)],
	&"strand": [Rect2(55, 2, 20, 53), Vector2(10, 4), Vector2(0, -72)],
	&"crown": [Rect2(78, 2, 87, 49), Vector2(42, 35), Vector2(0, -72)],
	&"strand_short": [Rect2(168, 2, 20, 43), Vector2(10, 4), Vector2(0, -72)],
	&"hollow": [Rect2(191, 2, 36, 38), Vector2(18, 19), Vector2(1, -55)],
	&"owl": [Rect2(2, 97, 36, 36), Vector2(18, 31), Vector2(1, -42)],
	&"wing": [Rect2(41, 97, 18, 24), Vector2(9, 6), Vector2(-10, -52)],
	&"eye_left": [Rect2(62, 97, 20, 20), Vector2(10, 10), Vector2(-5, -57)],
	&"eye_right": [Rect2(85, 97, 20, 20), Vector2(10, 10), Vector2(7, -57)],
	&"beak": [Rect2(108, 97, 12, 15), Vector2(6, 7), Vector2(1, -53)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 24.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var release: float = motion.release()
	var sway: float = sin(time * 1.3)
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, sway * 0.018 - release * 0.07 - motion.recoil() * 0.1)
	for strand: int in range(4):
		_paint_strand(brush, trunk, Vector2(-23.0 + strand * 15.0, 6.0), motion, strand, 0.3)
	brush.show(&"trunk", trunk)
	brush.pose(&"hollow", trunk)
	var peek: float = maxf(release, 0.0) + 0.5 * motion.load_up()
	var glance: float = sin(time * 0.8) * (1.0 - peek)
	var owl: Transform2D = brush.pose(&"owl", trunk, glance * 0.07 + peek * 0.1, Vector2(peek * 3.0, -peek * 1.5 + sin(time * 2.2) * 0.4))
	brush.pose(&"wing", owl, 0.15 + 0.9 * maxf(release, 0.0) + sin(time * 2.2) * 0.04)
	brush.pose(&"eye_left", owl, 0.0, Vector2(glance, 0.0), blink(motion, 1.3) * (1.0 + 0.15 * peek))
	brush.pose(&"eye_right", owl, 0.0, Vector2(glance, 0.0), blink(motion, 1.3) * (1.0 + 0.15 * peek))
	brush.pose(&"beak", owl, 0.0, Vector2(glance, 0.0), Vector2(1.0, 1.0 + 0.35 * peek))
	var crown: Transform2D = brush.pose(&"crown", trunk, sin(time * 1.3 - 0.4) * 0.025 - motion.release(0.05) * 0.08 - motion.recoil(0.05) * 0.12)
	for strand: int in range(5):
		var x: float = [-33.0, -25.0, -17.0, 22.0, 32.0][strand]
		_paint_strand(brush, crown, Vector2(x, 2.0 + 2.0 * absf(sin(strand * 1.9))), motion, strand + 4, 0.0)


## The branches trail behind the trunk one after the other.
func _paint_strand(brush: PuppetBrush, tree: Transform2D, place: Vector2, motion: FigureMotion, index: int, shade: float) -> void:
	var swing: float = sin(motion.time * 1.5 - index * 0.6) * 0.08 + motion.release(0.08 + index * 0.01) * 0.28 + motion.recoil(0.08 + index * 0.01) * 0.3
	brush.pose(&"strand_short" if index % 3 == 1 else &"strand", tree, swing, place, Vector2.ONE, shade)
