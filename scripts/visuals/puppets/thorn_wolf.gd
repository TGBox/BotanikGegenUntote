extends Puppet

## A wolf woven from brambles. It gallops to its prey, crouches, leaps
## and shakes it. It faces right.

const SHEET: Texture2D = preload("res://assets/sprites/figures/thorn_wolf.svg")
const BOUNDS_PER_TILE: float = 1.0
## Share of a bound in which a paw stands on the ground.
const BOUND_STANCE: float = 0.3
const FORELEG: Vector2 = Vector2(15.0, 14.0)
const HIND_LEG: Vector2 = Vector2(17.0, 14.0)

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 72, 44), Vector2(34, 24)],
	&"head": [Rect2(77, 2, 67, 48), Vector2(23, 28)],
	&"lid": [Rect2(147, 2, 20, 14), Vector2(-2, 16)],
	&"jaw": [Rect2(170, 2, 38, 19), Vector2(7, 7)],
	&"ear": [Rect2(211, 2, 22, 35), Vector2(10, 30)],
	&"leaf": [Rect2(236, 2, 18, 27), Vector2(9, 25)],
	&"autumn_leaf": [Rect2(2, 53, 18, 27), Vector2(9, 25)],
	&"thorn": [Rect2(23, 53, 15, 23), Vector2(7, 20)],
	&"thigh": [Rect2(41, 53, 28, 37), Vector2(14, 15)],
	&"shoulder": [Rect2(72, 53, 19, 30), Vector2(9, 10)],
	&"shank": [Rect2(94, 53, 13, 24), Vector2(6, 5)],
	&"paw": [Rect2(110, 53, 22, 13), Vector2(7, 6)],
	&"vine": [Rect2(135, 53, 12, 21), Vector2(6, 17)],
	&"brush": [Rect2(150, 53, 28, 41), Vector2(14, 37)],
}

# Attack curves: crouch, leap, bite and shake, settle.
const CROUCH: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.3, 1.0), Vector2(0.42, -0.45), Vector2(0.55, 0.15), Vector2(0.72, 0.1), Vector2(1.0, 0.0)]
const LEAP: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.32, -0.65), Vector2(0.43, 1.0), Vector2(0.7, 0.8), Vector2(1.0, 0.0)]
const PAW: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.3, 0.0), Vector2(0.4, 1.0), Vector2(0.47, 0.0), Vector2(1.0, 0.0)]
const JAW: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.28, 0.55), Vector2(0.4, 0.95), Vector2(0.46, 0.12), Vector2(0.7, 0.12), Vector2(1.0, 0.0)]
const SHAKE: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.46, 0.0), Vector2(0.52, 1.0), Vector2(0.62, 1.0), Vector2(0.74, 0.0), Vector2(1.0, 0.0)]

## Joint on the body as x and y, then angle and size.
const BACK_THORNS: Array[Vector4] = [
	Vector4(-25.0, -14.0, -0.75, 0.75), Vector4(-15.0, -15.0, -0.5, 0.95), Vector4(-4.0, -14.5, -0.35, 1.05), Vector4(7.0, -15.5, -0.3, 1.0),
]
const MANE: Array[Vector4] = [
	Vector4(10.0, -14.0, -1.05, 0.95), Vector4(16.0, -18.0, -0.75, 1.15), Vector4(13.0, -8.0, -1.55, 1.0), Vector4(22.0, -20.0, -0.4, 1.1), Vector4(15.0, 0.0, -2.0, 1.0), Vector4(21.0, 6.0, -2.5, 0.9),
]


func _init() -> void:
	super(SHEET, PARTS)
	attack_time = 1.15
	fight_distance = 14.0
	shadow_radius = 0.0
	can_turn = true


## The wolf sinks down by itself, only its colour fades here.
func _collapse(brush: PuppetBrush, decay: float) -> void:
	brush.tint = brush.tint.lerp(Color("a08a6c"), smoothstep(0.1, 0.6, decay))


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var breath: float = sin(time * 2.4)
	var recoil: float = motion.recoil()
	var crouch: float = motion.attack(CROUCH)
	var leap: float = motion.attack(LEAP)
	var shake: float = motion.attack(SHAKE) * sin(motion.attack_phase * 62.0)
	# The dying wolf rears up once, then its legs give way.
	var rear: float = sin(clampf(motion.fall / 0.3, 0.0, 1.0) * PI)
	var sink: float = smoothstep(0.12, 0.5, motion.fall)

	var run: float = motion.walk
	var bound: float = motion.stride * BOUNDS_PER_TILE * signf(motion.facing)
	var rock: float = sin((bound - 0.1) * TAU) * run

	var place: Vector2 = Vector2(-7.0 + leap * 13.0 - recoil * 5.0 - rear * 4.0, -34.0 + crouch * 5.0 + breath * 0.6 + sink * 20.0 + (2.0 + cos(bound * TAU * 2.0) * 3.0) * run)
	var body: Transform2D = Transform2D(crouch * 0.13 - leap * 0.06 - recoil * 0.12 - rear * 0.3 + sink * 0.08 + rock * 0.13, Vector2(1.0, 1.0 + breath * 0.012), 0.0, place)

	brush.shadow(-3.0 + leap * 7.0, 37.0)
	_paint_tail(brush, body, motion, sink, bound)

	var lift: float = motion.attack(PAW)
	var hind: Vector2 = body * Vector2(-20.0, 3.0)
	var fore: Vector2 = body * Vector2(19.0, 3.0)
	_paint_leg(brush, &"shoulder", fore + Vector2(5.0, -1.0), _paw_place(Vector2(23.0 + leap * 15.0 + sink * 9.0, -4.0 - lift * 13.0), 17.0, bound + 0.58, run), FORELEG, 0.32, lift)
	_paint_leg(brush, &"thigh", hind + Vector2(7.0, -1.0), _paw_place(Vector2(-17.0 - sink * 5.0, -4.0), -19.0, bound + 0.1, run), HIND_LEG, 0.32, 0.0)

	brush.is_loose = true
	for index: int in range(BACK_THORNS.size()):
		_paint_tuft(brush, &"thorn", body, BACK_THORNS[index], motion, index, 0.4)
	brush.is_loose = false
	brush.part(&"body", body)
	_paint_leg(brush, &"thigh", hind, _paw_place(Vector2(-27.0 - sink * 7.0, -4.0), -26.0, bound, run), HIND_LEG, 0.0, 0.0)
	_paint_leg(brush, &"shoulder", fore, _paw_place(Vector2(12.0 + leap * 13.0 + sink * 10.0, -4.0 - lift * 7.0), 12.0, bound + 0.48, run), FORELEG, 0.0, lift)

	# Slow glances around, quickly taken back when it attacks.
	var glance: float = (sin(time * 0.7) + sin(time * 1.13)) * 0.05 * (1.0 - absf(leap))
	var head_angle: float = 0.06 + glance + crouch * 0.1 - leap * 0.1 + shake * 0.26 - motion.recoil(0.04) * 0.4 - rear * 0.5 + sink * 0.35 - rock * 0.1 + run * 0.12
	var head: Transform2D = Transform2D(head_angle, body * Vector2(24.0, -10.0) + Vector2(leap * 4.0, breath * 0.5 + shake * 2.0 + sink * 3.0))

	brush.part(&"ear", head * Transform2D(0.35 + _ear_twitch(time + 1.9) - crouch * 0.5, Vector2(0.86, 0.9), 0.0, Vector2(4.0, -20.0)), 0.25)
	brush.is_loose = true
	for index: int in range(MANE.size()):
		_paint_tuft(brush, &"autumn_leaf" if index % 3 == 1 else &"leaf", body, MANE[index], motion, index, 1.0)
	brush.is_loose = false
	_paint_head(brush, head, motion, crouch, sink)


static func _paint_head(brush: PuppetBrush, head: Transform2D, motion: FigureMotion, crouch: float, sink: float) -> void:
	var pant: float = 0.1 + 0.05 * sin(motion.time * 4.8)
	brush.part(&"jaw", head * Transform2D(motion.attack(JAW) * 0.62 + pant + absf(motion.recoil()) * 0.3, Vector2(11.0, 5.0)))
	brush.part(&"head", head)
	var is_blinking: bool = fposmod(motion.time, 3.9) < 0.13 or absf(motion.recoil()) > 0.4 or sink > 0.6
	if is_blinking:
		brush.part(&"lid", head)
	brush.part(&"ear", head * Transform2D(-0.22 + _ear_twitch(motion.time) - crouch * 0.6 - absf(motion.recoil(0.05)) * 0.7, Vector2(-3.0, -17.0)))


static func _paint_leg(brush: PuppetBrush, upper: StringName, from: Vector2, ankle: Vector2, lengths: Vector2, shade: float, lift: float) -> void:
	var end: Vector2 = brush.limb(upper, &"shank", from, ankle, lengths, 1.0, shade)
	var tilt: float = lift * 0.7 + clampf((-4.0 - ankle.y) / 12.0, 0.0, 1.0) * 0.6
	brush.part(&"paw", Transform2D(tilt, end), shade)


## In a gallop the paws push off one after the other below the body.
static func _paw_place(rest: Vector2, center: float, bound: float, run: float) -> Vector2:
	var phase: float = fposmod(bound, 1.0)
	var paw: Vector2 = Vector2(center + lerpf(17.0, -18.0, phase / BOUND_STANCE), -4.0)
	if phase > BOUND_STANCE:
		var swing: float = (phase - BOUND_STANCE) / (1.0 - BOUND_STANCE)
		paw = Vector2(center + lerpf(-18.0, 17.0, smoothstep(0.0, 1.0, swing)), -4.0 - sin(swing * PI) * 12.0)
	return rest.lerp(paw, run)



## Each link follows the one before it a moment later.
static func _paint_tail(brush: PuppetBrush, body: Transform2D, motion: FigureMotion, sink: float, bound: float) -> void:
	var angle: float = -0.9 - 0.7 * motion.walk + body.get_rotation() - sink * 0.9
	var joint: Vector2 = body * Vector2(-27.0, -8.0)
	for link: int in range(4):
		var lag: float = link * 0.055
		var sway: float = sin(motion.time * 2.2 - link * 0.75) * (0.07 + link * 0.035)
		angle += (0.3 if link > 0 else 0.0) * (1.0 - sink * 0.7) + sway - motion.attack(LEAP, lag) * 0.16 + motion.attack(CROUCH, lag) * 0.12 + motion.recoil(lag) * 0.25
		angle += sin((bound - 0.2 - link * 0.12) * TAU) * 0.13 * motion.walk
		var place: Transform2D = Transform2D(angle, joint)
		brush.part(&"brush" if link == 3 else &"vine", place)
		joint = place * Vector2(0.0, -10.0)


## Leaves and thorns swing after the body.
static func _paint_tuft(brush: PuppetBrush, name: StringName, body: Transform2D, tuft: Vector4, motion: FigureMotion, index: int, softness: float) -> void:
	var lag: float = 0.05 + index * 0.012
	var swing: float = sin(motion.time * 2.0 - index * 0.8) * 0.05 + (motion.attack(LEAP) - motion.attack(LEAP, lag)) * -0.7 + motion.recoil(lag) * 0.35
	brush.part(name, body * Transform2D(tuft.z + swing * softness, Vector2.ONE * tuft.w, 0.0, Vector2(tuft.x, tuft.y)))


static func _ear_twitch(time: float) -> float:
	var moment: float = fposmod(time, 4.3)
	return sin(moment * 45.0) * 0.16 if moment < 0.28 else 0.0
