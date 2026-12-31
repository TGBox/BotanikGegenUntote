extends Puppet

## A sleepy bear overgrown with moss. He rears up, swings his paw with all his
## weight and grumbles on.

const SHEET: Texture2D = preload("res://assets/sprites/figures/moss_bear.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 82, 78), Vector2(43, 68), Vector2(-6, 0)],
	&"moss": [Rect2(87, 2, 72, 63), Vector2(33, 24), Vector2(-20, -52)],
	&"head": [Rect2(162, 2, 63, 44), Vector2(21, 29), Vector2(12, -48)],
	&"fore_arm": [Rect2(2, 83, 37, 43), Vector2(14, 10), Vector2(12, -20), Vector2(20, 0)],
	&"hind_leg": [Rect2(42, 83, 44, 36), Vector2(21, 16), Vector2(-22, -12)],
	&"fore_leg": [Rect2(89, 83, 37, 34), Vector2(17, 12), Vector2(12, -14)],
	&"upper_arm": [Rect2(129, 83, 30, 33), Vector2(14, 12), Vector2(8, -34)],
	&"mushroom": [Rect2(162, 83, 33, 27), Vector2(13, 20), Vector2(-18, -64)],
	&"ear": [Rect2(198, 83, 22, 22), Vector2(12, 15), Vector2(6, -64)],
	&"jaw": [Rect2(2, 129, 35, 21), Vector2(14, 9), Vector2(26, -42)],
	&"ear_back": [Rect2(40, 129, 18, 18), Vector2(6, 11), Vector2(26, -66)],
	&"eye": [Rect2(61, 129, 16, 16), Vector2(8, 8), Vector2(24, -59)],
	&"brow": [Rect2(80, 129, 19, 11), Vector2(9, 5), Vector2(23, -64)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	fight_distance = 12.0
	shadow_radius = 40.0
	attack_time = 1.5


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var breath: float = sin(time * 1.6)
	var strike: float = motion.attack(STRIKE)
	var windup: float = maxf(-strike, 0.0)
	var blow: float = maxf(strike, 0.0)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, strike * 0.12 - motion.recoil() * 0.07, Vector2(strike * 4.0 - motion.recoil() * 3.0, 0.0), Vector2(1.0 - breath * 0.01, 1.0 + breath * 0.022 + windup * 0.05))
	brush.pose(&"fore_leg", Transform2D.IDENTITY, 0.0, Vector2(4.0, 0.0), Vector2.ONE, 0.25)
	brush.pose(&"hind_leg", Transform2D.IDENTITY, 0.0, Vector2(8.0, 0.0), Vector2.ONE, 0.25)
	brush.show(&"body", body)
	brush.pose(&"mushroom", body, sin(time * 1.6 - 0.8) * 0.06 + motion.attack(STRIKE, 0.08) * -0.25 - motion.recoil(0.08) * 0.4)
	brush.pose(&"moss", body, 0.0, Vector2.ZERO, Vector2.ONE * (1.0 + breath * 0.012))
	brush.pose(&"hind_leg", Transform2D.IDENTITY)
	var head: Transform2D = brush.turned(&"head", body, 0.1 + breath * 0.02 + sin(time * 0.6) * 0.05 - windup * 0.28 + motion.attack(STRIKE, 0.03) * 0.1 - motion.recoil(0.05) * 0.2, Vector2(0.0, breath * 0.7))
	brush.pose(&"ear_back", head, -motion.recoil(0.06) * 0.4)
	brush.pose(&"jaw", head, 0.02 + 0.02 * breath + 0.42 * windup + 0.25 * blow)
	brush.show(&"head", head)
	brush.pose(&"ear", head, (sin(time * 38.0) * 0.14 if fposmod(time, 5.1) < 0.3 else 0.0) - motion.recoil(0.05) * 0.4 - windup * 0.25)
	# He is always half asleep unless there is something to fight.
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, 0.55 + 0.45 * motion.fight))
	brush.pose(&"brow", head, 0.18 * motion.fight, Vector2(0.0, 0.8 * sin(time * 0.6) + motion.fight))
	var hand: Vector2 = Vector2(20.0, 0.0).lerp(Vector2(39.0, -46.0), windup).lerp(Vector2(40.0, -14.0), blow)
	brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
