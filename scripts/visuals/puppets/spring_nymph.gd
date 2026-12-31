extends Puppet

## A figure of spring water. She lifts her glowing drop and sprinkles
## everybody around her while she heals.

const SHEET: Texture2D = preload("res://assets/sprites/figures/spring_nymph.svg")

const PARTS: Dictionary = {
	&"hair_back": [Rect2(2, 2, 49, 66), Vector2(30, 20), Vector2(0, -74)],
	&"gown": [Rect2(54, 2, 76, 60), Vector2(38, 10), Vector2(0, -34)],
	&"orb_light": [Rect2(133, 2, 52, 52), Vector2(26, 26), Vector2(29, -65)],
	&"ring": [Rect2(188, 2, 48, 48), Vector2(24, 24), Vector2(0, 3)],
	&"torso": [Rect2(2, 71, 28, 37), Vector2(14, 30), Vector2(0, -36)],
	&"head": [Rect2(33, 71, 28, 31), Vector2(12, 27), Vector2(0, -60)],
	&"fringe": [Rect2(64, 71, 36, 31), Vector2(18, 13), Vector2(0, -82)],
	&"fore_arm": [Rect2(103, 71, 24, 27), Vector2(5, 22), Vector2(16, -42), Vector2(27, -55)],
	&"fore_back": [Rect2(130, 71, 17, 22), Vector2(5, 5), Vector2(-16, -43), Vector2(-12, -34)],
	&"orb": [Rect2(150, 71, 22, 22), Vector2(11, 11), Vector2(29, -65)],
	&"upper_arm": [Rect2(175, 71, 19, 18), Vector2(5, 5), Vector2(7, -50)],
	&"upper_back": [Rect2(197, 71, 19, 17), Vector2(14, 5), Vector2(-7, -50)],
	&"drop": [Rect2(219, 71, 14, 16), Vector2(7, 9), Vector2(0, 0)],
	&"eye_left": [Rect2(236, 71, 13, 14), Vector2(6.6, 7), Vector2(2.6, -71)],
	&"eye_right": [Rect2(2, 111, 12, 12), Vector2(6, 6), Vector2(9, -71)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 0.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var busy: float = motion.busy
	var sway: float = sin(time * 1.5)
	for ring: int in range(3):
		var spread: float = fposmod(time * 0.35 + ring / 3.0, 1.0)
		brush.part(&"ring", Transform2D(0.0, Vector2(1.0, 0.25) * (0.5 + spread * 1.6), 0.0, Vector2(0.0, 3.0)), 0.0, 0.8 * (1.0 - spread))
	var float_up: Vector2 = Vector2(sway * 1.2, -2.0 + sin(time * 2.1) * 1.3 - busy * 2.0)
	var gown: Transform2D = brush.turned(&"gown", Transform2D.IDENTITY, sin(time * 1.5 - 0.6) * 0.035 + motion.recoil(0.06) * 0.12, float_up, Vector2(1.0 + sin(time * 2.1) * 0.02, 1.0))
	var torso: Transform2D = brush.turned(&"torso", Transform2D.IDENTITY, sway * 0.03 - busy * 0.05 - motion.recoil() * 0.18, float_up)
	var head: Transform2D = brush.turned(&"head", torso, sin(time * 1.5 - 0.5) * 0.05 - busy * 0.12 - motion.recoil(0.05) * 0.2)
	brush.pose(&"hair_back", head, sin(time * 1.5 - 1.1) * 0.08 + busy * 0.12 + motion.recoil(0.12) * 0.4)
	var hip: Vector2 = torso * Vector2(-13.0, -36.0 + sway)
	brush.reach(&"upper_back", &"fore_back", torso, hip + Vector2(-6.0, -4.0) * busy, ahead, 0.12)
	brush.show(&"gown", gown)
	brush.show(&"torso", torso)
	brush.show(&"head", head)
	brush.pose(&"eye_left", head, 0.0, Vector2.ZERO, blink(motion, 0.6))
	brush.pose(&"eye_right", head, 0.0, Vector2.ZERO, blink(motion, 0.6))
	brush.pose(&"fringe", head, sin(time * 1.5 - 0.9) * 0.02)
	var hand: Vector2 = Vector2(27.0, -54.0) + float_up + Vector2(sin(time * 2.4) * 2.0 - busy * 5.0, sway * 2.0 - busy * (18.0 + 3.0 * sin(time * 5.0)))
	brush.reach(&"upper_arm", &"fore_arm", torso, hand, ahead)
	var orb: Vector2 = hand + Vector2(2.0, -11.0 + sin(time * 2.1 - 0.5) * 1.5)
	brush.part(&"orb_light", Transform2D(0.0, Vector2.ONE * (0.85 + 0.5 * busy + 0.06 * sin(time * 4.0)), 0.0, orb))
	brush.part(&"orb", Transform2D(0.0, Vector2.ONE * (1.0 + 0.2 * busy), 0.0, orb))
	for drop: int in range(5):
		var fall: float = fposmod(time * 0.9 + drop * 0.2, 1.0)
		var side: float = sin(drop * 2.2) * 34.0
		brush.part(&"drop", Transform2D(0.0, orb + Vector2(side * fall, -sin(fall * PI) * 16.0 + fall * 34.0)), 0.0, busy * sin(fall * PI))
