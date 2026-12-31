extends Puppet

## The strongest wrestler of the forest. He lowers his antlers, takes hold and
## flings his guest over his back.

const SHEET: Texture2D = preload("res://assets/sprites/figures/stag_beetle.svg")

const PARTS: Dictionary = {
	&"jaw_back": [Rect2(2, 2, 46, 49), Vector2(6, 40), Vector2(35, -28)],
	&"jaw": [Rect2(51, 2, 46, 49), Vector2(6, 41), Vector2(35, -27)],
	&"body": [Rect2(100, 2, 59, 46), Vector2(36, 34), Vector2(-8, -14)],
	&"chest": [Rect2(162, 2, 37, 44), Vector2(15, 23), Vector2(8, -26)],
	&"wing": [Rect2(2, 54, 58, 37), Vector2(44, 26), Vector2(-8, -34)],
	&"leg_mid": [Rect2(63, 54, 28, 35), Vector2(23, 13), Vector2(-2, -14)],
	&"leg_front": [Rect2(94, 54, 31, 35), Vector2(5, 11), Vector2(16, -16)],
	&"head": [Rect2(128, 54, 34, 34), Vector2(10, 17), Vector2(22, -28)],
	&"leg_back": [Rect2(165, 54, 32, 32), Vector2(27, 8), Vector2(-18, -16)],
	&"feeler": [Rect2(200, 54, 17, 27), Vector2(7, 23), Vector2(36, -37)],
	&"eye": [Rect2(220, 54, 16, 16), Vector2(8, 8), Vector2(28, -33)],
	&"brow": [Rect2(2, 94, 19, 11), Vector2(9, 6), Vector2(27, -38)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 42.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.35)
	var toss: float = motion.release()
	var heave: float = maxf(toss, 0.0)
	var breath: float = sin(time * 1.7)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, 0.05 * load - 0.24 * toss - motion.recoil() * 0.08 + breath * 0.008, Vector2(-motion.recoil() * 3.0 - 2.0 * load + 3.0 * toss, breath * 0.6))
	for leg: int in range(3):
		var tap: float = maxf(sin(time * 1.6 + leg * 2.1) - 0.8, 0.0) * 0.3
		brush.pose([&"leg_back", &"leg_mid", &"leg_front"][leg], Transform2D.IDENTITY, -tap, Vector2(8.0, -2.0), Vector2.ONE, 0.35)
	# The wings whirr for a moment under the strain.
	var whirr: float = heave * sin(time * 60.0) * 0.12
	brush.pose(&"wing", body, 0.32 - 0.5 * heave + whirr, Vector2.ZERO, Vector2.ONE, 0.0, clampf(heave * 2.0, 0.0, 1.0))
	brush.pose(&"jaw_back", body, 0.1 * sin(time * 1.1) * 0.4 + 0.12 * load - 0.5 * toss, Vector2(4.0, -3.0), Vector2.ONE, 0.2)
	brush.show(&"body", body)
	brush.pose(&"chest", body, 0.03 * load - 0.08 * toss)
	var head: Transform2D = brush.turned(&"head", body, 0.03 * sin(time * 0.9) + 0.14 * load - 0.3 * toss - motion.recoil(0.05) * 0.2)
	brush.show(&"head", head)
	brush.pose(&"feeler", head, sin(time * 2.7) * 0.12 - motion.recoil(0.1) * 0.5 - toss * 0.3)
	brush.pose(&"jaw", head, sin(time * 1.1) * 0.05 + 0.1 * load - 0.35 * toss)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"brow", head, 0.14 * load, Vector2(0.0, load))
	for leg: int in range(3):
		var tap: float = maxf(sin(time * 1.6 + leg * 2.1 + 3.0) - 0.8, 0.0) * 0.3
		brush.pose([&"leg_back", &"leg_mid", &"leg_front"][leg], Transform2D.IDENTITY, -tap)
