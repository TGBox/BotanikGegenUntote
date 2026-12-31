extends Puppet

## Her candles of blossom nod in the wind. She reaches far back and throws a
## prickly chestnut.

const SHEET: Texture2D = preload("res://assets/sprites/figures/horse_chestnut.svg")

const PARTS: Dictionary = {
	&"trunk": [Rect2(2, 2, 64, 76), Vector2(32, 69), Vector2(0, 4)],
	&"leaves_top": [Rect2(69, 2, 76, 52), Vector2(38, 42), Vector2(0, -66)],
	&"leaves_left": [Rect2(148, 2, 70, 48), Vector2(35, 37), Vector2(-19, -57)],
	&"leaves_right": [Rect2(2, 81, 70, 48), Vector2(35, 37), Vector2(18, -58)],
	&"candle": [Rect2(75, 81, 22, 30), Vector2(11, 25), Vector2(0, -72)],
	&"burr": [Rect2(100, 81, 30, 30), Vector2(15, 15), Vector2(0, 0)],
	&"nut": [Rect2(133, 81, 24, 24), Vector2(12, 12), Vector2(0, 0)],
	&"arm": [Rect2(160, 81, 34, 20), Vector2(29, 6), Vector2(-12, -39)],
	&"fore_arm": [Rect2(197, 81, 23, 20), Vector2(5, 15), Vector2(24, -31), Vector2(34, -41)],
	&"upper_arm": [Rect2(223, 81, 22, 18), Vector2(5, 5), Vector2(12, -39)],
	&"eye_left": [Rect2(2, 132, 15, 16), Vector2(7.5, 8), Vector2(-5.5, -34)],
	&"eye_right": [Rect2(20, 132, 16, 16), Vector2(8, 8), Vector2(6, -34)],
	&"mouth": [Rect2(39, 132, 21, 16), Vector2(10.5, 7), Vector2(0.5, -24)],
	&"nose": [Rect2(63, 132, 13, 13), Vector2(6.5, 6), Vector2(0.5, -30)],
	&"brow_left": [Rect2(79, 132, 17, 10), Vector2(9, 5), Vector2(-6, -39)],
	&"brow_right": [Rect2(99, 132, 17, 10), Vector2(8.5, 5), Vector2(6.5, -39)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 30.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.4)
	var release: float = motion.release()
	var throw: float = maxf(release, 0.0)
	var lean: float = sin(time * 1.2) * 0.018 - load * 0.09 + release * 0.13 - motion.recoil() * 0.09
	var trunk: Transform2D = brush.turned(&"trunk", Transform2D.IDENTITY, lean)
	brush.pose(&"leaves_left", trunk, sin(time * 1.2 - 0.7) * 0.05 - motion.release(0.08) * 0.18 - motion.recoil(0.08) * 0.2)
	brush.pose(&"leaves_right", trunk, sin(time * 1.2 - 1.1) * 0.05 - motion.release(0.1) * 0.18 - motion.recoil(0.1) * 0.2)
	brush.show(&"trunk", trunk)
	brush.pose(&"arm", trunk, sin(time * 1.5) * 0.08 + throw * 0.5 - load * 0.35)
	brush.pose(&"eye_left", trunk, 0.0, Vector2.ZERO, blink(motion, 1.1))
	brush.pose(&"eye_right", trunk, 0.0, Vector2.ZERO, blink(motion, 1.1))
	brush.pose(&"brow_left", trunk, 0.2 * load + 0.1 * throw, Vector2(0.0, load))
	brush.pose(&"brow_right", trunk, -0.2 * load - 0.1 * throw, Vector2(0.0, load))
	brush.pose(&"mouth", trunk, 0.0, Vector2.ZERO, Vector2(1.0, 0.7 + 0.6 * throw))
	brush.pose(&"nose", trunk)
	var leaves: Transform2D = brush.pose(&"leaves_top", trunk, sin(time * 1.2 - 0.5) * 0.04 - motion.release(0.06) * 0.15 - motion.recoil(0.06) * 0.17)
	brush.pose(&"candle", leaves, sin(time * 1.9) * 0.08 - motion.release(0.12) * 0.3)
	var hand: Vector2 = Vector2(33.0, -41.0 + sin(time * 1.5) * 1.5).lerp(Vector2(17.0, -66.0), load).lerp(Vector2(37.0, -48.0), minf(throw * 1.5, 1.0))
	if load > 0.0:
		brush.part(&"burr", Transform2D(time * 0.5, Vector2.ONE * load, 0.0, hand + Vector2(1.0, -8.0)))
	brush.reach(&"upper_arm", &"fore_arm", trunk, hand, ahead)
