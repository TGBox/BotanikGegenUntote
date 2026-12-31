extends UndeadPuppet

## Rusty armour behind a silver mirror that cracks with each shot.

const SHEET: Texture2D = preload("res://assets/sprites/figures/mirror_knight.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 47, 60), Vector2(22, 46), Vector2(4, -22)],
	&"mirror": [Rect2(52, 2, 52, 52), Vector2(26, 26), Vector2(-25, -36)],
	&"helmet": [Rect2(107, 2, 47, 46), Vector2(25, 38), Vector2(3, -62)],
	&"plume": [Rect2(157, 2, 40, 44), Vector2(12, 22), Vector2(12, -92)],
	&"mirror_dull": [Rect2(200, 2, 38, 38), Vector2(19, 19), Vector2(-25, -36)],
	&"leg": [Rect2(2, 65, 22, 32), Vector2(11, 9), Vector2(4, -20)],
	&"pauldron": [Rect2(27, 65, 32, 28), Vector2(16, 14), Vector2(10, -49)],
	&"upper_arm": [Rect2(62, 65, 23, 27), Vector2(16, 7), Vector2(10, -49)],
	&"crack_0": [Rect2(88, 65, 23, 23), Vector2(18, 19), Vector2(-25, -36)],
	&"crack_2": [Rect2(114, 65, 22, 23), Vector2(14, 4), Vector2(-25, -36)],
	&"crack_1": [Rect2(139, 65, 22, 20), Vector2(3, 16), Vector2(-25, -36)],
	&"boot": [Rect2(164, 65, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"fore_arm": [Rect2(193, 65, 29, 14), Vector2(23, 8), Vector2(1, -36), Vector2(-16, -38)],
	&"glow": [Rect2(225, 65, 24, 12), Vector2(11, 6), Vector2(-6, -79)],
}

const REACH: float = 24.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0
	fight_distance = 14.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var mirror: int = LaneBattle.MIRROR_STRENGTH if enemy == null else enemy.mirror
	var step: float = steps(motion, REACH)
	var strike: float = motion.attack(STRIKE)
	var body: Transform2D = _body(brush, &"body", motion, REACH)
	for far: int in [1, 0]:
		var place: Vector2 = foot(step + 0.5 * far, motion.walk, REACH) + Vector2(6.0 if far == 1 else -6.0, 0.0)
		brush.pose(&"boot", Transform2D.IDENTITY, -place.y * 0.05, place, Vector2.ONE, 0.28 * far)
		brush.pose(&"leg", body, -(place.x - body.origin.x) * 0.02, Vector2(place.x * 0.55, place.y * 0.6), Vector2.ONE, 0.28 * far)
	brush.show(&"body", body)
	var head: Transform2D = brush.turned(&"helmet", body, sin(motion.time * 1.2) * 0.03 + sin((step - 0.2) * TAU) * 0.04 * motion.walk + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.04) * 0.2)
	brush.pose(&"plume", head, sin(motion.time * 1.8) * 0.05 + 0.15 * motion.walk + motion.attack(STRIKE, 0.1) * 0.3 - motion.recoil(0.1) * 0.5)
	brush.show(&"helmet", head)
	_paint_glow(brush, head, motion)
	# He draws the mirror back and rams it forward.
	var hand: Vector2 = body * Vector2(-16.0 - strike * 9.0 + motion.recoil() * 5.0, -38.0 + sin(motion.time * 2.0) * 0.6)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
	var shield: Transform2D = brush.turned(&"mirror", arm, _hanging(arm, -strike * 0.18 + motion.recoil() * 0.15))
	brush.show(&"mirror", shield)
	if mirror <= 0:
		brush.show(&"mirror_dull", shield)
	for crack: int in range(clampi(LaneBattle.MIRROR_STRENGTH - mirror, 0, 3)):
		brush.show(StringName("crack_%d" % crack), shield)
	brush.pose(&"pauldron", body, -strike * 0.12)
