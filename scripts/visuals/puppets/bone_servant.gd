extends Puppet

## A hooded skeleton with a rusty sickle. It drags itself forward, strikes from
## above and falls apart into its bones. It faces left.

const SHEET: Texture2D = preload("res://assets/sprites/figures/bone_servant.svg")
const STEPS_PER_TILE: float = 2.43
const LEG: Vector2 = Vector2(17.0, 16.0)

const PARTS: Dictionary = {
	&"skull": [Rect2(2, 2, 49, 45), Vector2(32, 40)],
	&"jaw": [Rect2(54, 2, 31, 18), Vector2(25, 5)],
	&"glow": [Rect2(88, 2, 18, 18), Vector2(9, 9)],
	&"hood_back": [Rect2(109, 2, 53, 57), Vector2(29, 42)],
	&"hood": [Rect2(165, 2, 55, 62), Vector2(30, 47)],
	&"hood_tip": [Rect2(2, 67, 34, 33), Vector2(9, 9)],
	&"ribs": [Rect2(39, 67, 34, 41), Vector2(19, 35)],
	&"collar": [Rect2(76, 67, 34, 22), Vector2(17, 9)],
	&"pelvis": [Rect2(113, 67, 24, 17), Vector2(12, 8)],
	&"rag": [Rect2(140, 67, 22, 27), Vector2(11, 4)],
	&"cloak_top": [Rect2(165, 67, 33, 33), Vector2(13, 5)],
	&"cloak_tail": [Rect2(201, 67, 36, 33), Vector2(14, 6)],
	&"arm": [Rect2(2, 111, 16, 28), Vector2(8, 7)],
	&"forearm": [Rect2(21, 111, 16, 27), Vector2(8, 7)],
	&"claw": [Rect2(40, 111, 21, 24), Vector2(10, 5)],
	&"fist": [Rect2(64, 111, 17, 17), Vector2(8, 6)],
	&"sickle": [Rect2(84, 111, 34, 50), Vector2(26, 38)],
	&"thigh": [Rect2(121, 111, 16, 30), Vector2(8, 7)],
	&"shin": [Rect2(140, 111, 16, 29), Vector2(8, 7)],
	&"foot": [Rect2(159, 111, 23, 12), Vector2(16, 6)],
}

# Attack curves: wind up slowly, strike fast, spring back.
const LEAN: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.4, 0.24), Vector2(0.5, -0.42), Vector2(0.62, -0.32), Vector2(1.0, 0.0)]
const UPPER_ARM: PackedVector2Array = [Vector2(0.0, 0.1), Vector2(0.38, 2.75), Vector2(0.44, 2.75), Vector2(0.52, 0.75), Vector2(0.64, 0.95), Vector2(1.0, 0.1)]
const FOREARM: PackedVector2Array = [Vector2(0.0, 0.95), Vector2(0.4, 3.75), Vector2(0.45, 3.6), Vector2(0.53, 0.9), Vector2(0.66, 1.2), Vector2(1.0, 0.95)]
const SICKLE: PackedVector2Array = [Vector2(0.0, -0.75), Vector2(0.4, 1.0), Vector2(0.45, 0.8), Vector2(0.54, -1.75), Vector2(0.68, -1.45), Vector2(1.0, -0.75)]
const FREE_ARM: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.4, 0.75), Vector2(0.52, -0.9), Vector2(0.66, -0.7), Vector2(1.0, 0.0)]
const JAW: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.38, 0.5), Vector2(0.5, 0.6), Vector2(0.56, 0.0), Vector2(1.0, 0.0)]


func _init() -> void:
	super(SHEET, PARTS)
	fight_distance = 12.0
	shadow_radius = 25.0
	ahead = -1.0


## Risen servants glow violet because grave magic keeps them together.
func _tint(unit: RefCounted) -> Color:
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	return Color("c9a2ff") if enemy != null and enemy.is_risen else Color.WHITE


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var walk: float = motion.walk
	var step: float = -motion.stride * STEPS_PER_TILE
	var breath: float = sin(time * 2.1)
	var recoil: float = motion.recoil()
	var lean: float = motion.attack(LEAN)

	# The body sinks when a foot lands and lurches over the standing leg.
	var hip: Vector2 = Vector2(2.0 - lean * 9.0 + recoil * 5.0, -33.5 + breath * 0.4)
	hip += Vector2(sin(step * TAU * 2.0) * 1.2, cos((step - 0.06) * TAU * 2.0) * 1.7) * walk
	var lurch: float = sin((step - 0.1) * TAU) * walk
	var torso: Transform2D = Transform2D(-0.1 - 0.07 * walk + lean + lurch * 0.05 + breath * 0.015 + recoil * 0.3, hip + Vector2(-1.0, -3.0))

	# Cloth follows the body late and flutters in the end.
	var pull: float = motion.attack(LEAN, 0.09) - lean + (motion.recoil(0.08) - recoil) * 0.3
	var cloak: Transform2D = Transform2D(-0.1 + 0.12 * walk + pull * 0.9 + sin(time * 1.7) * 0.03 + sin((step - 0.2) * TAU * 2.0) * 0.05 * walk, torso * Vector2(5.0, -28.0))
	var late_pull: float = motion.attack(LEAN, 0.16) - lean + (motion.recoil(0.15) - recoil) * 0.3
	var tail: Transform2D = Transform2D(-0.1 + 0.2 * walk + late_pull * 1.5 + sin(time * 1.7 - 0.9) * 0.07 + sin((step - 0.32) * TAU * 2.0) * 0.1 * walk, cloak * Vector2(3.0, 21.0))
	brush.part(&"cloak_tail", tail)
	brush.part(&"cloak_top", cloak)

	var free: float = motion.attack(FREE_ARM)
	_paint_free_arm(brush, torso, 0.55 - free + lurch * 0.3 + recoil * 0.5, 1.35 - free * 0.5 + lurch * 0.2 + breath * 0.06 + motion.recoil(0.06) * 0.9, motion)
	_paint_leg(brush, hip + Vector2(-3.0, 1.0), step + 0.5, walk, Vector2(-9.0 + lean * 6.0, -4.0), 0.28)

	var head_angle: float = 0.08 + lean * -0.35 + sin((step - 0.18) * TAU) * 0.09 * walk + sin(time * 1.3) * 0.035 + motion.recoil(0.05) * 0.4
	var head: Transform2D = Transform2D(torso.get_rotation() * 0.5 + head_angle, torso * Vector2(1.0, -28.0))
	brush.part(&"hood_back", head)

	brush.part(&"pelvis", Transform2D(lurch * 0.08, hip))
	_paint_leg(brush, hip + Vector2(3.0, 1.0), step, walk, Vector2(8.0, -4.0), 0.0)
	brush.part(&"rag", Transform2D(0.05 + pull * 0.5 - lurch * 0.16 + sin(time * 1.9) * 0.04, hip + Vector2(0.0, 1.0)))
	brush.part(&"ribs", torso)
	brush.part(&"collar", Transform2D(torso.get_rotation(), torso * Vector2(-1.0, -26.0)))

	_paint_head(brush, head, motion, head_angle)

	var upper: float = motion.attack(UPPER_ARM) - lurch * 0.22 + recoil * 0.4
	var fore: float = motion.attack(FOREARM) - lurch * 0.16 + breath * 0.05 + motion.recoil(0.05) * 0.8
	var shoulder: Vector2 = torso * Vector2(6.0, -20.5)
	var elbow: Vector2 = shoulder + Vector2.DOWN.rotated(upper) * 15.0
	var hand: Vector2 = elbow + Vector2.DOWN.rotated(fore) * 14.0
	brush.part(&"arm", Transform2D(upper, shoulder))
	brush.part(&"forearm", Transform2D(fore, elbow))
	var grip: float = motion.attack(SICKLE) - lurch * 0.1 + motion.recoil(0.08) * 0.5
	brush.part(&"sickle", Transform2D(grip, hand + Vector2(0.0, 2.0).rotated(grip)))
	brush.part(&"fist", Transform2D(grip, hand))


static func _paint_head(brush: PuppetBrush, head: Transform2D, motion: FigureMotion, head_angle: float) -> void:
	var chatter: float = maxf(sin(motion.time * 0.9), 0.0) * absf(sin(motion.time * 17.0)) * 0.1
	var jaw: float = motion.attack(JAW) + chatter + absf(motion.recoil(0.04)) * 0.5
	brush.part(&"hood_tip", head * Transform2D(0.1 - head_angle * 0.8 + sin(motion.time * 1.7 - 0.6) * 0.08 + motion.recoil(0.12) * 0.6, Vector2(12.0, -34.0)))
	brush.part(&"jaw", head * Transform2D(-jaw, Vector2(-3.0, -4.0)))
	brush.part(&"skull", head)
	if motion.fall < 0.0:
		var glow: float = 0.75 + 0.25 * sin(motion.time * 3.1) + 0.5 * motion.attack(JAW)
		brush.part(&"glow", head * Transform2D(0.0, Vector2.ONE * 0.62 * glow, 0.0, Vector2(-11.0, -16.0)))
		brush.part(&"glow", head * Transform2D(0.0, Vector2.ONE * 0.5 * glow, 0.0, Vector2(-23.8, -16.0)))
	brush.part(&"hood", head)


static func _paint_free_arm(brush: PuppetBrush, torso: Transform2D, upper: float, fore: float, motion: FigureMotion) -> void:
	var shoulder: Vector2 = torso * Vector2(-8.0, -20.5)
	var elbow: Vector2 = shoulder + Vector2.DOWN.rotated(upper) * 15.0
	brush.part(&"arm", Transform2D(upper, shoulder), 0.28)
	brush.part(&"forearm", Transform2D(fore, elbow), 0.28)
	brush.part(&"claw", Transform2D(fore + 0.15 + sin(motion.time * 2.6) * 0.12, elbow + Vector2.DOWN.rotated(fore) * 14.0), 0.2)


## The planted foot moves back exactly as fast as the body moves forward.
static func _paint_leg(brush: PuppetBrush, hip: Vector2, step: float, walk: float, rest: Vector2, shade: float) -> void:
	var phase: float = fposmod(step, 1.0)
	var ankle: Vector2 = Vector2(lerpf(-14.0, 15.0, phase / STANCE), -4.0)
	var tilt: float = 0.0
	if phase > STANCE:
		var swing: float = (phase - STANCE) / (1.0 - STANCE)
		ankle = Vector2(lerpf(15.0, -14.0, smoothstep(0.0, 1.0, swing)), -4.0 - sin(swing * PI) * 7.5)
		tilt = lerpf(-0.75, 0.35, swing) * sin(swing * PI)
	ankle = rest.lerp(ankle, walk)
	ankle = brush.limb(&"thigh", &"shin", hip, ankle, LEG, 1.0, shade)
	brush.part(&"foot", Transform2D(tilt * walk, ankle), shade)
