extends Puppet

## He stands on one leg and seems to sleep. Then he spreads his wings, spears one
## of the dead and glides home.

const SHEET: Texture2D = preload("res://assets/sprites/figures/grey_heron.svg")

const PARTS: Dictionary = {
	&"wing_open": [Rect2(2, 2, 75, 74), Vector2(62, 62), Vector2(2, -54)],
	&"wing": [Rect2(80, 2, 62, 44), Vector2(52, 11), Vector2(4, -54)],
	&"neck_low": [Rect2(145, 2, 24, 39), Vector2(13, 28), Vector2(10, -50), Vector2(8, -70)],
	&"body": [Rect2(172, 2, 52, 35), Vector2(27, 19), Vector2(-2, -46)],
	&"shin": [Rect2(2, 79, 28, 34), Vector2(7, 7), Vector2(-6, -20), Vector2(0, 1)],
	&"neck_high": [Rect2(33, 79, 29, 33), Vector2(10, 25), Vector2(8, -70), Vector2(19, -88)],
	&"tail": [Rect2(65, 79, 40, 31), Vector2(30, 11), Vector2(-16, -46)],
	&"thigh": [Rect2(108, 79, 15, 30), Vector2(10, 5), Vector2(-1, -40), Vector2(-6, -20)],
	&"head": [Rect2(126, 79, 53, 25), Vector2(14, 16), Vector2(19, -89)],
	&"crest": [Rect2(182, 79, 38, 23), Vector2(32, 7), Vector2(18, -93)],
	&"eye": [Rect2(223, 79, 14, 15), Vector2(7, 7.4), Vector2(23, -92.6)],
	&"beak_low": [Rect2(2, 116, 34, 13), Vector2(7, 5), Vector2(27, -88)],
}

const FLIGHT_HEIGHT: float = 16.0


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 26.0
	can_turn = true


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var air: float = motion.walk
	var flap: float = sin(time * 13.0)
	var sway: float = sin(time * 1.2)
	var dive: float = air * maxf(motion.facing, 0.0)
	var root: Transform2D = Transform2D(0.16 * dive - motion.recoil() * 0.12, Vector2(-motion.recoil() * 4.0, (-FLIGHT_HEIGHT - flap * 3.0) * air + 0.5 * sway))
	var body: Transform2D = brush.turned(&"body", root, sway * 0.02 - 0.06 * air)
	# On the ground one foot is hidden in the feathers, in the air both trail behind.
	for far: int in [1, 0]:
		var stand: Vector2 = Vector2(0.0, 1.0) if far == 0 else Vector2(3.0, -20.0)
		var foot_place: Vector2 = stand.lerp(root * Vector2(-34.0 - far * 5.0, -30.0 + far * 3.0), air)
		brush.reach(&"thigh", &"shin", body * Transform2D(0.0, Vector2(4.0 * far, 0.0)), foot_place, 1.0, 0.25 * far)
	brush.pose(&"tail", body, sway * 0.03 - 0.25 * air + motion.recoil(0.06) * 0.2)
	if air > 0.3:
		brush.pose(&"wing_open", body, 0.35 + flap * 0.5, Vector2(5.0, 1.0), Vector2(1.0, 1.0 - 0.15 * flap), 0.3)
	brush.show(&"body", body)
	# The neck folds back like an S and shoots forward in a dive.
	var crouch: float = motion.load_up(0.2) * 0.12 * (1.0 - air)
	var stretch: float = dive * 0.75
	var low: Transform2D = brush.pose(&"neck_low", body, sway * 0.03 - crouch + stretch + motion.recoil(0.03) * -0.15)
	var high: Transform2D = brush.pose(&"neck_high", low, -sway * 0.05 + crouch + stretch * 0.35)
	var head: Transform2D = brush.turned(&"head", high, sway * 0.04 - stretch * 1.15 - motion.recoil(0.06) * 0.25 + 0.1)
	brush.pose(&"crest", head, sin(time * 1.6 - 0.7) * 0.07 - 0.15 * air - motion.recoil(0.1) * 0.4)
	brush.pose(&"beak_low", head, 0.05 + 0.28 * maxf(motion.release(), 0.0) + 0.2 * absf(motion.recoil()))
	brush.show(&"head", head)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, 0.75 + 0.25 * air))
	if air > 0.3:
		brush.pose(&"wing_open", body, 0.1 + flap * 0.55, Vector2.ZERO, Vector2(1.0, 1.0 - 0.15 * flap))
	else:
		brush.pose(&"wing", body, sway * 0.02 - motion.recoil(0.04) * 0.15)
