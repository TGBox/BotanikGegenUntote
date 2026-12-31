extends UndeadPuppet

## A drowned giant with a ship's anchor over his shoulder. One blow with it,
## then he goes on with bare fists.

const SHEET: Texture2D = preload("res://assets/sprites/figures/anchor_hauler.svg")

const PARTS: Dictionary = {
	&"anchor": [Rect2(2, 2, 92, 97), Vector2(46, 30), Vector2(-12, -84)],
	&"body": [Rect2(97, 2, 71, 69), Vector2(35, 59), Vector2(2, -22)],
	&"chain": [Rect2(171, 2, 57, 56), Vector2(26, 20), Vector2(2, -60)],
	&"leg": [Rect2(2, 102, 36, 41), Vector2(20, 11), Vector2(2, -22)],
	&"skull": [Rect2(41, 102, 42, 39), Vector2(26, 32), Vector2(-7, -74)],
	&"upper_arm": [Rect2(86, 102, 25, 37), Vector2(16, 9), Vector2(21, -63)],
	&"upper_back": [Rect2(114, 102, 25, 36), Vector2(16, 9), Vector2(-19, -62)],
	&"cap": [Rect2(142, 102, 48, 33), Vector2(25, 15), Vector2(-6, -98)],
	&"fist": [Rect2(193, 102, 23, 25), Vector2(12, 13), Vector2(-10, -46)],
	&"fore_arm": [Rect2(2, 146, 38, 21), Vector2(30, 12), Vector2(14, -44), Vector2(-8, -46)],
	&"belt": [Rect2(43, 146, 57, 20), Vector2(29, 7), Vector2(2, -24)],
	&"fore_back": [Rect2(103, 146, 30, 18), Vector2(22, 8), Vector2(-26, -44), Vector2(-40, -42)],
	&"jaw": [Rect2(136, 146, 27, 17), Vector2(19, 2), Vector2(-9, -76)],
	&"glow": [Rect2(166, 146, 24, 14), Vector2(26, 20), Vector2(-5, -72)],
}

const REACH: float = 26.0
## Turns of the anchor: over the shoulder, high above the head, on the ground.
const CARRIED: float = 3.95
const RAISED: float = 3.45
const LANDED: float = 1.05


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 38.0
	fight_distance = 15.0
	attack_time = 1.2


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var has_anchor: bool = enemy == null or enemy.has_anchor
	var step: float = steps(motion, REACH)
	var lift: float = smoothstep(0.0, 0.85, motion.charge) if has_anchor else 0.0
	var slam: float = maxf(motion.release(), 0.0)
	var strike: float = 0.0 if has_anchor else motion.attack(STRIKE)
	for far: int in [1, 0]:
		var place: Vector2 = foot(step + 0.5 * far, motion.walk, REACH, 8.0) + Vector2(9.0 if far == 1 else -8.0, 0.0)
		brush.pose(&"leg", Transform2D.IDENTITY, -place.y * 0.02, place, Vector2.ONE, 0.28 * far)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, sin((step - 0.1) * TAU) * 0.05 * motion.walk - 0.03 * motion.walk + lift * 0.12 - slam * 0.2 - strike * 0.12 + motion.recoil() * 0.07, Vector2(motion.recoil() * 3.0 - strike * 4.0 - slam * 6.0, cos((step - 0.06) * TAU * 2.0) * 2.0 * motion.walk + sin(time * 1.6) * 0.5))
	var grip: Vector2 = Vector2(-13.0, -52.0).lerp(Vector2(-6.0, -80.0), lift).lerp(Vector2(-31.0, -42.0), clampf(slam * 1.6, 0.0, 1.0)) if has_anchor or slam > 0.05 else _clawing(motion, Vector2(-14.0, -44.0))
	grip = body * grip if has_anchor else grip
	var turn: float = lerpf(CARRIED + sin(time * 1.6) * 0.02 + motion.recoil(0.05) * 0.08, RAISED, lift)
	if has_anchor:
		brush.part(&"anchor", Transform2D(turn, grip))
	var other: Vector2 = grip + Vector2(-9.0, 7.0) if has_anchor else _clawing(motion, Vector2(-34.0, -40.0), 0.12)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, other, ahead, 0.25)
	brush.pose(&"fist", back, 0.0, Vector2(-30.0, 4.0), Vector2.ONE, 0.25)
	brush.show(&"body", body)
	brush.pose(&"belt", body)
	brush.pose(&"chain", body, sin(time * 1.6 - 0.4) * 0.02 + motion.recoil(0.08) * 0.1)
	var head: Transform2D = _paint_skull(brush, body, motion, 0.5 * maxf(lift, slam))
	brush.pose(&"cap", head, motion.recoil(0.1) * 0.12)
	if not has_anchor and motion.release_age() < 1.2:
		# The anchor crashes down and stays behind in the mud.
		var landed: float = smoothstep(0.0, 0.12, motion.release_age())
		brush.part(&"anchor", Transform2D(lerpf(RAISED, LANDED, landed), Vector2(-6.0, -80.0).lerp(Vector2(-31.0, -40.0), landed)), 0.0, 1.0 - smoothstep(0.6, 1.2, motion.release_age()))
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, grip, ahead)
	brush.pose(&"fist", arm, 0.0, Vector2(2.0, 0.0))
