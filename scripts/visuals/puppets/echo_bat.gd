extends Puppet

## Hangs upside down from a twig. She spreads her wings and ears whenever she
## sends back an echo.

const SHEET: Texture2D = preload("res://assets/sprites/figures/echo_bat.svg")

const PARTS: Dictionary = {
	&"branch": [Rect2(2, 2, 97, 101), Vector2(24, 94), Vector2(-28, 4)],
	&"wing": [Rect2(102, 2, 44, 60), Vector2(38, 16), Vector2(0, -60)],
	&"body": [Rect2(149, 2, 32, 43), Vector2(16, 6), Vector2(4, -70)],
	&"ear": [Rect2(184, 2, 30, 33), Vector2(19, 8), Vector2(-3, -30)],
	&"head": [Rect2(217, 2, 30, 28), Vector2(15, 6), Vector2(4, -40)],
	&"wave": [Rect2(2, 106, 16, 28), Vector2(4, 14), Vector2(0, 0)],
	&"feet": [Rect2(21, 106, 20, 22), Vector2(10, 7), Vector2(4, -79)],
	&"snout": [Rect2(44, 106, 16, 18), Vector2(8, 13), Vector2(4, -34)],
	&"eye_left": [Rect2(63, 106, 16, 16), Vector2(8, 8), Vector2(-1, -29)],
	&"eye_right": [Rect2(82, 106, 16, 16), Vector2(8, 8), Vector2(9, -29)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.WILT
	shadow_radius = 22.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var call: float = motion.busy
	var branch: Transform2D = brush.pose(&"branch", Transform2D.IDENTITY, sin(time * 1.1) * 0.012 - motion.recoil() * 0.06)
	var swing: float = sin(time * 1.5) * 0.07 + motion.recoil(0.03) * 0.35
	var feet: Transform2D = brush.pose(&"feet", branch, swing * 0.6)
	var body: Transform2D = brush.turned(&"body", feet, swing * 0.5, Vector2.ZERO, Vector2(1.0, 1.0 + sin(time * 1.9) * 0.02))
	var flap: float = 0.62 + 0.03 * sin(time * 1.9) + call * (0.45 + 0.14 * sin(time * 17.0))
	for side: float in [-1.0, 1.0]:
		brush.pose(&"wing", body * Transform2D(0.0, Vector2(-side, 1.0), 0.0, Vector2(4.0 + 4.0 * side, 0.0)), 0.1 - 0.35 * call, Vector2.ZERO, Vector2(flap, 1.0))
	brush.show(&"body", body)
	var head: Transform2D = brush.turned(&"head", body, sin(time * 1.5 - 0.7) * 0.1 + motion.recoil(0.08) * 0.4)
	for side: float in [-1.0, 1.0]:
		var twitch: float = sin(time * 42.0) * 0.12 if fposmod(time + side, 3.7) < 0.25 else 0.0
		brush.pose(&"ear", head * Transform2D(0.0, Vector2(-side, 1.0), 0.0, Vector2(4.0 + 4.0 * side, 0.0)), twitch + 0.3 * call, Vector2.ZERO, Vector2.ONE * (1.0 + 0.2 * call))
	brush.show(&"head", head)
	brush.pose(&"snout", head, 0.0, Vector2.ZERO, Vector2.ONE * (1.0 + 0.35 * call))
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion, 2.9))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion, 2.9))
	for ring: int in range(3):
		var spread: float = fposmod(time * 2.0 + ring / 3.0, 1.0)
		brush.part(&"wave", Transform2D(0.0, Vector2.ONE * (0.6 + spread), 0.0, Vector2(20.0 + spread * 26.0, -32.0)), 0.0, call * (1.0 - spread))
