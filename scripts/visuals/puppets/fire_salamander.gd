extends Puppet

## He warms the wet ground with his belly. His throat glows before he spits a
## burning flake of venom.

const SHEET: Texture2D = preload("res://assets/sprites/figures/fire_salamander.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 100, 100), Vector2(50, 50), Vector2(0, -20)],
	&"tail": [Rect2(105, 2, 58, 52), Vector2(46, 38), Vector2(-20, -10)],
	&"body": [Rect2(166, 2, 67, 42), Vector2(29, 28), Vector2(-4, -6)],
	&"head": [Rect2(2, 105, 50, 35), Vector2(13, 23), Vector2(18, -28)],
	&"flame": [Rect2(55, 105, 26, 26), Vector2(13, 13), Vector2(0, 0)],
	&"leg_front": [Rect2(84, 105, 22, 25), Vector2(6, 7), Vector2(14, -10)],
	&"leg_back": [Rect2(109, 105, 21, 23), Vector2(15, 7), Vector2(-14, -8)],
	&"throat": [Rect2(133, 105, 32, 23), Vector2(15, 10), Vector2(26, -22)],
	&"jaw": [Rect2(168, 105, 39, 20), Vector2(8, 10), Vector2(22, -27)],
	&"eye": [Rect2(210, 105, 18, 18), Vector2(9, 10), Vector2(29, -42)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 42.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.35)
	var release: float = motion.release()
	var spit: float = maxf(release, 0.0)
	var breath: float = sin(time * 2.1)
	brush.pose(&"light", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2.ONE * (0.85 + 0.05 * sin(time * 6.0) + 0.2 * load), 0.0, 0.45 + 0.35 * load)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, -0.05 * load + 0.06 * release - motion.recoil() * 0.08, Vector2(-3.0 * load + 4.0 * release - motion.recoil() * 3.0, 0.0), Vector2(1.0, 1.0 + breath * 0.02))
	brush.pose(&"leg_back", Transform2D.IDENTITY, 0.0, Vector2(9.0, -1.0), Vector2.ONE, 0.3)
	brush.pose(&"leg_front", Transform2D.IDENTITY, 0.0, Vector2(6.0, -1.0), Vector2.ONE, 0.3)
	brush.pose(&"tail", body, sin(time * 1.5) * 0.06 + 0.12 * load - motion.release(0.08) * 0.25 + motion.recoil(0.08) * 0.3)
	brush.show(&"body", body)
	var head: Transform2D = brush.turned(&"head", body, -0.05 + sin(time * 0.8) * 0.04 - 0.2 * load + 0.16 * release - motion.recoil(0.04) * 0.2, Vector2(-2.0 * load + 3.0 * spit, 0.0))
	brush.pose(&"throat", head, 0.0, Vector2.ZERO, Vector2.ONE * (0.95 + 0.05 * breath + 0.3 * load - 0.15 * spit))
	brush.pose(&"jaw", head, 0.02 + 0.45 * spit + 0.08 * load)
	brush.show(&"head", head)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"leg_back", Transform2D.IDENTITY)
	brush.pose(&"leg_front", Transform2D.IDENTITY)
	for flame: int in range(3):
		var rise: float = fposmod(time * 0.8 + flame / 3.0, 1.0)
		var place: Vector2 = body * Vector2(-22.0 + flame * 13.0, -22.0) + Vector2(sin(time * 3.0 + flame) * 2.0, -rise * 16.0)
		brush.part(&"flame", Transform2D(0.0, Vector2.ONE * (0.65 - 0.35 * rise) * (0.7 + 0.5 * load), 0.0, place), 0.0, sin(rise * PI))
