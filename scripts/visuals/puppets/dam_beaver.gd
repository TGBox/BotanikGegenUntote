extends Puppet

## A stout builder behind his dam of logs. Every wound of the dam shows, and he
## gnaws the next log as fast as he can.

const SHEET: Texture2D = preload("res://assets/sprites/figures/dam_beaver.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 62, 65), Vector2(31, 56), Vector2(-8, 0)],
	&"twigs": [Rect2(67, 2, 30, 52), Vector2(16, 26), Vector2(36, -20)],
	&"head": [Rect2(100, 2, 58, 43), Vector2(21, 31), Vector2(-2, -48)],
	&"tail": [Rect2(161, 2, 51, 36), Vector2(42, 23), Vector2(-24, -4)],
	&"upper_arm": [Rect2(215, 2, 17, 27), Vector2(7, 7), Vector2(1, -36)],
	&"foot": [Rect2(2, 70, 46, 20), Vector2(20, 14), Vector2(-6, 2)],
	&"fore_arm": [Rect2(51, 70, 32, 19), Vector2(6, 9), Vector2(4, -23), Vector2(18, -24)],
	&"ear": [Rect2(86, 70, 18, 18), Vector2(12, 11), Vector2(-9, -70)],
	&"dam_0": [Rect2(107, 70, 43, 18), Vector2(21, 9.5), Vector2(36, -0.5)],
	&"teeth": [Rect2(153, 70, 16, 16), Vector2(7, 4), Vector2(18, -45)],
	&"eye": [Rect2(172, 70, 16, 16), Vector2(8, 8), Vector2(9, -62)],
	&"dam_1": [Rect2(191, 70, 39, 16), Vector2(19, 7.5), Vector2(38, -9.5)],
	&"whiskers": [Rect2(2, 93, 25, 15), Vector2(18, 6), Vector2(18, -51)],
	&"branch": [Rect2(30, 93, 41, 15), Vector2(20, 8), Vector2(23, -26)],
	&"dam_2": [Rect2(74, 93, 37, 14), Vector2(18, 7.5), Vector2(36, -18.5)],
	&"brow": [Rect2(114, 93, 17, 10), Vector2(8, 5), Vector2(8, -68)],
	&"puddle": [Rect2(134, 93, 42, 10), Vector2(20, 5), Vector2(36, 4)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 40.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var beaver: LaneBattle.Defender = unit as LaneBattle.Defender
	var dam: float = 1.0 if beaver == null else clampf(beaver.resin / LaneBattle.DAM_STRENGTH, 0.0, 1.0)
	var breath: float = sin(time * 1.9)
	# He only gnaws while something is missing.
	var gnaw: float = sin(time * 19.0) * (1.0 if dam < 1.0 else 0.35 * maxf(sin(time * 0.8), 0.0))
	brush.pose(&"tail", Transform2D.IDENTITY, sin(time * 1.4) * 0.04 + motion.recoil(0.06) * 0.35 + maxf(motion.release(), 0.0) * 0.3)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, breath * 0.012 - motion.recoil() * 0.1, Vector2(-motion.recoil() * 3.0, 0.0), Vector2(1.0 - breath * 0.008, 1.0 + breath * 0.016))
	brush.show(&"body", body)
	brush.pose(&"foot", Transform2D.IDENTITY)
	var head: Transform2D = brush.turned(&"head", body, 0.06 + sin(time * 0.7) * 0.04 + gnaw * 0.03 - motion.recoil(0.05) * 0.2, Vector2(0.0, breath * 0.6 + gnaw * 0.5))
	brush.pose(&"teeth", head, 0.0, Vector2(0.0, gnaw * 0.8))
	brush.pose(&"ear", head, (sin(time * 38.0) * 0.14 if fposmod(time, 4.6) < 0.3 else 0.0) - motion.recoil(0.05) * 0.4)
	brush.show(&"head", head)
	brush.pose(&"whiskers", head, gnaw * 0.05)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"brow", head, 0.12 * (1.0 - dam), Vector2(0.0, 1.0 - dam))
	brush.pose(&"puddle", Transform2D.IDENTITY, 0.0, Vector2(sin(time * 1.7) * 2.0, 0.0))
	var shake: Vector2 = Vector2(motion.recoil() * 2.0, 0.0)
	if dam > 0.6:
		brush.pose(&"twigs", Transform2D.IDENTITY, motion.recoil(0.03) * 0.1, shake)
	for log: int in range(clampi(ceili(dam * 3.0), 0, 3)):
		brush.pose([&"dam_0", &"dam_1", &"dam_2"][log], Transform2D.IDENTITY, motion.recoil(0.02 * log) * 0.05, shake)
	var hand: Vector2 = body * Vector2(18.0, -27.0 + gnaw * 1.2)
	var arm: Transform2D = brush.turned(&"branch", Transform2D(0.0, hand - Vector2(18.0, -24.0)), -0.1 + gnaw * 0.03, Vector2(0.0, -1.0))
	brush.show(&"branch", arm)
	brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
