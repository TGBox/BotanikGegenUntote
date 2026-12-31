extends Puppet

## Fast asleep in a nest of leaves. Now and then it digs an acorn out of its
## hoard without waking up.

const SHEET: Texture2D = preload("res://assets/sprites/figures/dormouse.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 88, 88), Vector2(44, 44), Vector2(0, -16)],
	&"body": [Rect2(93, 2, 66, 51), Vector2(34, 37), Vector2(0, -8)],
	&"tail": [Rect2(162, 2, 59, 47), Vector2(25, 34), Vector2(-22, -14)],
	&"nest_back": [Rect2(2, 93, 100, 41), Vector2(50, 33), Vector2(0, 0)],
	&"head": [Rect2(105, 93, 55, 41), Vector2(18, 24), Vector2(6, -18)],
	&"nut": [Rect2(163, 93, 26, 33), Vector2(13, 20), Vector2(0, 0)],
	&"nest": [Rect2(2, 137, 106, 28), Vector2(53, 12), Vector2(0, 2)],
	&"ear_back": [Rect2(111, 137, 20, 22), Vector2(12, 15), Vector2(6, -34)],
	&"ear": [Rect2(134, 137, 22, 22), Vector2(12, 17), Vector2(14, -34)],
	&"whiskers": [Rect2(159, 137, 20, 22), Vector2(6, 12), Vector2(30, -14)],
	&"eye": [Rect2(182, 137, 16, 16), Vector2(8, 9), Vector2(18, -24)],
	&"paw": [Rect2(201, 137, 24, 16), Vector2(13, 8), Vector2(16, -6)],
	&"lid": [Rect2(228, 137, 16, 10), Vector2(8, 5), Vector2(18, -24)],
	&"mouth": [Rect2(2, 168, 14, 10), Vector2(7, 5), Vector2(27, -11)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 40.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.2)
	var gift: float = maxf(motion.release(), 0.0)
	var breath: float = sin(time * 1.1)
	var is_startled: bool = absf(motion.recoil()) > 0.12
	brush.pose(&"nest_back", Transform2D.IDENTITY)
	if gift > 0.0:
		brush.pose(&"light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * (0.7 + 0.4 * gift), 0.0, gift)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, -motion.recoil() * 0.08 + sin(time * 24.0) * 0.012 * load, Vector2.ZERO, Vector2(1.0 - 0.012 * breath, 1.0 + 0.04 * breath))
	brush.pose(&"ear_back", body, 0.04 * breath)
	brush.show(&"body", body)
	brush.pose(&"tail", body, 0.03 * sin(time * 1.1 - 0.8) + motion.recoil(0.06) * 0.2)
	var head: Transform2D = brush.turned(&"head", body, 0.06 + 0.03 * sin(time * 1.1 - 0.5) - 0.1 * absf(motion.recoil(0.04)), Vector2(0.0, 0.8 * breath))
	brush.show(&"head", head)
	brush.pose(&"eye" if is_startled else &"lid", head)
	brush.pose(&"mouth", head)
	brush.pose(&"whiskers", head, sin(time * 23.0) * 0.08 if fposmod(time, 3.4) < 0.35 else 0.0)
	brush.pose(&"ear", head, (sin(time * 30.0) * 0.16 if fposmod(time, 5.2) < 0.3 else 0.0) - motion.recoil(0.05) * 0.3)
	brush.pose(&"paw", body, 0.35 * load * sin(time * 16.0) + 0.02 * breath)
	brush.pose(&"nest", Transform2D.IDENTITY)
	var age: float = motion.release_age()
	if age < 0.9 and motion.fall < 0.0:
		var hop: float = age / 0.9
		brush.part(&"nut", Transform2D(hop * 5.0, Vector2.ONE * 0.95, 0.0, Vector2(22.0 + 8.0 * hop, -14.0 - sin(hop * PI) * 40.0 - 10.0 * hop)), 0.0, 1.0 - smoothstep(0.7, 1.0, hop))
