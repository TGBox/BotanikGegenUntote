class_name UndeadPuppet
extends Puppet

## Poses that many of the dead share: shuffling boots, swaying robes, hooded
## skulls and clawing hands. They all face left.

const WAVE_TIME: float = 0.9


func _init(own_sheet: Texture2D, own_parts: Dictionary) -> void:
	super(own_sheet, own_parts)
	ahead = -1.0
	fight_distance = 12.0


## The body dips when a foot lands, lurches over the standing leg, leans into
## a blow and jerks back when hit.
func _body(brush: PuppetBrush, name: StringName, motion: FigureMotion, reach: float, weight: float = 1.0) -> Transform2D:
	var step: float = steps(motion, reach)
	var strike: float = motion.attack(STRIKE)
	var lurch: float = sin((step - 0.1) * TAU) * motion.walk
	var bob: float = cos((step - 0.06) * TAU * 2.0) * 1.6 * motion.walk
	var breath: float = sin(motion.time * 2.0 / weight)
	return brush.turned(
		name, Transform2D.IDENTITY,
		(lurch * 0.055 - 0.05 * motion.walk - strike * 0.13 + motion.recoil() * 0.13) / weight,
		Vector2((motion.recoil() * 4.0 - strike * 4.0) / weight, bob + breath * 0.3),
		Vector2(1.0 - breath * 0.008, 1.0 + breath * 0.012)
	)


## The far foot comes half a step after the near one.
func _paint_boots(brush: PuppetBrush, motion: FigureMotion, reach: float, width: float = 6.0) -> void:
	for far: int in [1, 0]:
		var place: Vector2 = foot(steps(motion, reach) + 0.5 * far, motion.walk, reach, 6.0)
		brush.pose(&"boot", Transform2D.IDENTITY, -place.y * 0.05, place + Vector2(width if far == 1 else -width, 0.0), Vector2.ONE, 0.28 * far)


## Skull, eyes and hood follow the body a little late.
func _paint_skull(brush: PuppetBrush, body: Transform2D, motion: FigureMotion, bite: float = 0.0) -> Transform2D:
	var lag: float = motion.attack(STRIKE, 0.05)
	var step: float = sin(motion.stride * 9.0) * motion.walk
	var head: Transform2D = brush.turned(&"skull", body, step * 0.06 + sin(motion.time * 1.3) * 0.04 + lag * 0.12 + motion.recoil(0.05) * 0.25)
	if brush.has(&"hood_back"):
		brush.pose(&"hood_back", head, 0.03 * sin(motion.time * 1.7))
	var chatter: float = maxf(sin(motion.time * 0.9), 0.0) * absf(sin(motion.time * 17.0)) * 0.1
	brush.pose(&"jaw", head, -(chatter + bite + 0.45 * absf(motion.attack(STRIKE)) + absf(motion.recoil(0.04)) * 0.5))
	brush.show(&"skull", head)
	_paint_glow(brush, head, motion)
	if brush.has(&"hood"):
		brush.pose(&"hood", head, 0.03 * sin(motion.time * 1.7 - 0.5) + motion.recoil(0.1) * 0.12)
	return head


## The light in the eyes goes out when the figure falls.
func _paint_glow(brush: PuppetBrush, head: Transform2D, motion: FigureMotion, extra: float = 0.0) -> void:
	if motion.fall < 0.0:
		var pulse: float = 0.85 + 0.15 * sin(motion.time * 3.1) + 0.2 * absf(motion.attack(STRIKE)) + extra
		brush.pose(&"glow", head, 0.0, Vector2.ZERO, Vector2(1.0, pulse), 0.0, minf(pulse, 1.0))


## Place of a hand that swings up and claws at the prey.
static func _clawing(motion: FigureMotion, rest: Vector2, lag: float = 0.0, force: float = 1.0) -> Vector2:
	var strike: float = motion.attack(STRIKE, lag)
	var up: float = maxf(-strike, 0.0)
	var down: float = maxf(strike, 0.0)
	return rest + (Vector2(5.0, -20.0) * up + Vector2(-9.0, 9.0) * down) * force + Vector2(motion.recoil(0.05) * 4.0, sin(motion.time * 1.8 + lag * 20.0) * 1.2)


## A part that hangs from a turned limb stays upright and only swings.
static func _hanging(parent: Transform2D, swing: float) -> float:
	return swing - parent.get_rotation()


## Sound runs to both sides after a release.
func _paint_waves(brush: PuppetBrush, motion: FigureMotion, from: Vector2) -> void:
	for ring: int in range(3):
		var age: float = (motion.release_age() - ring * 0.13) / WAVE_TIME
		if age <= 0.0 or age >= 1.0 or motion.fall >= 0.0:
			continue
		for side: float in [0.0, PI]:
			brush.part(&"wave", Transform2D(side, Vector2.ONE * (0.8 + age * 1.8), 0.0, from + Vector2.LEFT.rotated(side) * (12.0 + age * 44.0)), 0.0, 1.0 - age)
