extends UndeadPuppet

## An empty mantle under a crown. His staff calls the dead out of their graves.

const SHEET: Texture2D = preload("res://assets/sprites/figures/hollow_king.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 140, 140), Vector2(70, 70), Vector2(0, -58)],
	&"scepter": [Rect2(145, 2, 30, 117), Vector2(15, 52), Vector2(-43, -60)],
	&"mantle_back": [Rect2(2, 145, 102, 103), Vector2(46, 13), Vector2(0, -80)],
	&"mantle_right": [Rect2(107, 145, 57, 101), Vector2(15, 11), Vector2(14, -80)],
	&"mantle_left": [Rect2(167, 145, 46, 100), Vector2(32, 11), Vector2(-14, -80)],
	&"void": [Rect2(2, 251, 56, 97), Vector2(28, 40), Vector2(-4, -50)],
	&"crown": [Rect2(61, 251, 61, 43), Vector2(30, 35), Vector2(-1, -114)],
	&"fur": [Rect2(125, 251, 85, 41), Vector2(41, 21), Vector2(0, -82)],
	&"face": [Rect2(2, 351, 42, 41), Vector2(20, 21), Vector2(-2, -104)],
	&"orb": [Rect2(47, 351, 40, 40), Vector2(20, 22), Vector2(-43, -104)],
	&"upper_arm": [Rect2(90, 351, 25, 31), Vector2(17, 8), Vector2(-19, -69)],
	&"fore_arm": [Rect2(118, 351, 26, 26), Vector2(18, 17), Vector2(-28, -54), Vector2(-42, -60)],
	&"eyes": [Rect2(147, 351, 34, 24), Vector2(15, 12), Vector2(-6, -105)],
	&"glove": [Rect2(184, 351, 22, 20), Vector2(12, 10), Vector2(-42, -60)],
	&"grin": [Rect2(209, 351, 25, 10), Vector2(10, 5), Vector2(-5, -97)],
}


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 46.0
	fight_distance = 16.0
	attack_time = 1.7


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var load: float = motion.load_up(0.3)
	var call: float = exp(-motion.release_age() * 1.8)
	var power: float = maxf(load, call)
	var hover: float = sin(time * 1.2) * 2.0 - 3.0 - load * 5.0
	var root: Transform2D = Transform2D(-0.03 * motion.walk - strike * 0.07 + motion.recoil() * 0.04, Vector2(-strike * 5.0 + motion.recoil() * 2.0, hover))
	brush.pose(&"light", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.9 + sin(time * 2.3) * 0.05 + power * 0.25), 0.0, 0.7 + 0.3 * power)
	var wind: float = sin(time * 1.4) * 0.02 + power * (0.05 + 0.02 * sin(time * 9.0))
	brush.pose(&"mantle_back", root, -0.05 * motion.walk, Vector2.ZERO, Vector2(1.0 + wind * 2.0, 1.0))
	brush.pose(&"void", root)
	brush.pose(&"mantle_right", root, -wind - 0.06 * motion.walk + motion.attack(STRIKE, 0.1) * 0.04)
	brush.pose(&"mantle_left", root, wind - 0.03 * motion.walk + motion.attack(STRIKE, 0.1) * 0.05)
	for ember: int in range(4):
		var rise: float = fposmod(time * 0.35 + ember * 0.27, 1.0)
		brush.part(&"orb", root * Transform2D(0.0, Vector2.ONE * 0.22 * (1.0 - rise * 0.6), 0.0, Vector2(-14.0 + ember * 7.0 + sin(time * 2.0 + ember) * 4.0, -10.0 - rise * 58.0)), 0.0, 1.0 - rise)
	brush.pose(&"fur", root)
	var head: Transform2D = brush.turned(&"face", root, sin(time * 0.9) * 0.04 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.05) * 0.1, Vector2(0.0, sin(time * 1.2 - 0.6) * 1.2))
	brush.show(&"face", head)
	if motion.fall < 0.0:
		brush.pose(&"eyes", head, 0.0, Vector2.ZERO, Vector2(1.0 + power * 0.2, (0.85 + 0.1 * sin(time * 2.7) + power * 0.35) * blink(motion).y))
	brush.pose(&"grin", head, 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + power * 1.2 + absf(strike)))
	brush.pose(&"crown", head, sin(time * 0.9 - 0.7) * 0.03 + motion.recoil(0.1) * 0.15, Vector2(0.0, -power * 3.0))
	# He raises the staff for a call and strikes with it in a fight.
	var hand: Vector2 = Vector2(-42.0, -60.0 + hover) + Vector2(2.0, -16.0) * load + Vector2(0.0, 5.0) * call + Vector2(12.0, -18.0) * maxf(-strike, 0.0) + Vector2(-6.0, 6.0) * maxf(strike, 0.0)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", root, hand, ahead)
	var staff: Transform2D = brush.turned(&"scepter", arm, _hanging(arm, sin(time * 1.2) * 0.02 - strike * 0.55 - 0.06 * load))
	brush.show(&"scepter", staff)
	brush.pose(&"orb", staff, 0.0, Vector2(0.0, -absf(sin(time * 2.0)) * 1.5), Vector2.ONE * (1.0 + 0.05 * sin(time * 4.0) + power * 0.45))
	brush.pose(&"glove", arm)
