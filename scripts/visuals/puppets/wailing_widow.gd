extends UndeadPuppet

## She weeps and drifts along. When her grief is too great, her wail stuns
## everything around her.

const SHEET: Texture2D = preload("res://assets/sprites/figures/wailing_widow.svg")

const PARTS: Dictionary = {
	&"hair_back": [Rect2(2, 2, 47, 80), Vector2(17, 22), Vector2(2, -74)],
	&"dress": [Rect2(52, 2, 67, 62), Vector2(31, 10), Vector2(0, -36)],
	&"dress_back": [Rect2(122, 2, 46, 58), Vector2(6, 12), Vector2(4, -34)],
	&"head": [Rect2(171, 2, 35, 37), Vector2(21, 29), Vector2(1, -60)],
	&"wave": [Rect2(209, 2, 17, 34), Vector2(13, 17), Vector2(0, 0)],
	&"torso": [Rect2(2, 85, 28, 33), Vector2(14, 25), Vector2(0, -38)],
	&"fringe": [Rect2(33, 85, 36, 30), Vector2(22, 14), Vector2(1, -80)],
	&"hand": [Rect2(72, 85, 25, 22), Vector2(18, 10), Vector2(-12, -46)],
	&"hand_back": [Rect2(100, 85, 25, 22), Vector2(18, 10), Vector2(-26, -46)],
	&"upper_arm": [Rect2(128, 85, 17, 21), Vector2(12, 5), Vector2(7, -50)],
	&"upper_back": [Rect2(148, 85, 17, 20), Vector2(12, 5), Vector2(-7, -50)],
	&"tears": [Rect2(168, 85, 16, 18), Vector2(9, 4), Vector2(-6, -66)],
	&"fore_arm": [Rect2(187, 85, 22, 17), Vector2(17, 12), Vector2(0, -39), Vector2(-12, -46)],
	&"eye_right": [Rect2(212, 85, 14, 16), Vector2(7, 8), Vector2(-3, -71)],
	&"fore_back": [Rect2(229, 85, 22, 16), Vector2(17, 11), Vector2(-14, -40), Vector2(-26, -46)],
	&"mouth": [Rect2(2, 121, 14, 15), Vector2(7, 7.5), Vector2(-7, -61.5)],
	&"eye_left": [Rect2(19, 121, 13, 14), Vector2(6.4, 7), Vector2(-10.6, -71)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 24.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var load: float = motion.load_up(0.3)
	var wail: float = exp(-motion.release_age() * 1.6)
	var sob: float = sin(time * 5.0) * (0.4 + load)
	var hover: float = sin(time * 1.6) * 2.5 - 3.0
	var root: Transform2D = Transform2D(-0.06 * motion.walk - strike * 0.12 + load * 0.12 - wail * 0.16 + motion.recoil() * 0.14, Vector2(-strike * 5.0 + motion.recoil() * 4.0, hover))
	var drag: float = 0.12 * motion.walk + sin(time * 1.5) * 0.04
	brush.pose(&"dress_back", root, -drag * 1.4 - sin(time * 1.5 - 1.2) * 0.06)
	var torso: Transform2D = brush.turned(&"torso", root, sob * 0.02, Vector2(0.0, sob * 0.4))
	var head: Transform2D = brush.turned(&"head", torso, -0.04 - load * 0.18 + wail * 0.35 + sob * 0.03 + motion.recoil(0.05) * 0.25)
	brush.pose(&"hair_back", head, -0.1 * motion.walk - sin(time * 1.4 - 0.8) * 0.06 - wail * (0.35 + 0.1 * sin(time * 13.0)) + motion.recoil(0.12) * 0.3)
	# She buries her face in her hands before she wails.
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", torso, _clawing(motion, Vector2(-26.0, -46.0 + hover).lerp(Vector2(-19.0, -58.0), load) + Vector2(-4.0, -10.0) * wail, 0.07), ahead, 0.2)
	brush.pose(&"hand_back", back, sin(time * 2.2) * 0.1 + load * 0.9 + wail * 0.4, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.pose(&"dress", root, -drag, Vector2.ZERO, Vector2(1.0 + sin(time * 2.1) * 0.02, 1.0))
	brush.show(&"torso", torso)
	brush.show(&"head", head)
	var is_grieving: float = 1.0 - 0.55 * load - 0.5 * wail
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, is_grieving))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, is_grieving))
	brush.pose(&"tears", head, 0.0, Vector2(0.0, fposmod(time, 1.0) * 5.0), Vector2.ONE, 0.0, 1.0 - fposmod(time, 1.0) * 0.8)
	brush.pose(&"mouth", head, 0.0, Vector2(0.0, wail), Vector2(0.75 + 0.45 * wail, 0.55 + 0.1 * sob + 1.0 * wail + 0.4 * absf(strike)))
	brush.pose(&"fringe", head)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", torso, _clawing(motion, Vector2(-15.0, -45.0 + hover).lerp(Vector2(-10.0, -56.0), load) + Vector2(-8.0, -8.0) * wail), ahead)
	brush.pose(&"hand", arm, sin(time * 2.0) * 0.1 + load * 0.9 + wail * 0.4 - strike * 0.3)
	_paint_waves(brush, motion, head * Vector2(-7.0, -61.0))
