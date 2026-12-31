extends Puppet

## Sits so still that snow settles on her ears. Then she leaps across the lanes,
## strikes once and trots back.

const SHEET: Texture2D = preload("res://assets/sprites/figures/lynx.svg")

const PARTS: Dictionary = {
	&"head": [Rect2(2, 2, 56, 46), Vector2(18, 26), Vector2(26, -52)],
	&"ear": [Rect2(61, 2, 24, 44), Vector2(11, 38), Vector2(36, -69)],
	&"ruff_back": [Rect2(88, 2, 42, 42), Vector2(14, 20), Vector2(24, -52)],
	&"body": [Rect2(133, 2, 68, 41), Vector2(32, 22), Vector2(-2, -34)],
	&"shoulder": [Rect2(204, 2, 26, 37), Vector2(13, 12), Vector2(18, -36), Vector2(15, -18)],
	&"ear_back": [Rect2(2, 51, 22, 37), Vector2(10, 31), Vector2(28, -68)],
	&"thigh": [Rect2(27, 51, 28, 36), Vector2(15, 12), Vector2(-19, -36), Vector2(-26, -20)],
	&"hind_shank": [Rect2(58, 51, 26, 33), Vector2(6, 6), Vector2(-26, -20), Vector2(-20, 0)],
	&"fore_shank": [Rect2(87, 51, 26, 31), Vector2(9, 6), Vector2(15, -18), Vector2(18, 0)],
	&"beard": [Rect2(116, 51, 28, 27), Vector2(16, 8), Vector2(36, -42)],
	&"tail": [Rect2(147, 51, 35, 26), Vector2(26, 18), Vector2(-28, -40)],
	&"eye": [Rect2(185, 51, 18, 18), Vector2(9, 9), Vector2(41, -61)],
	&"streak": [Rect2(206, 51, 38, 18), Vector2(34, 4), Vector2(0, 0)],
	&"brow": [Rect2(2, 91, 18, 11), Vector2(8, 5), Vector2(40, -66)],
}

const BOUNDS_PER_TILE: float = 0.75


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 38.0
	can_turn = true


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var time: float = motion.time
	var lynx: LaneBattle.Defender = unit as LaneBattle.Defender
	var leap: float = motion.walk if lynx != null and lynx.is_charging else 0.0
	var run: float = motion.walk * (1.0 - leap)
	var bound: float = motion.stride * BOUNDS_PER_TILE * signf(motion.facing)
	var load: float = motion.load_up(0.22) * (1.0 - motion.walk)
	var breath: float = sin(time * 1.8)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, sin(bound * TAU) * 0.05 * run + 0.07 * load - 0.16 * leap - motion.recoil() * 0.1, Vector2(-motion.recoil() * 4.0 - 3.0 * load, breath * 0.5 + 6.0 * load + cos(bound * TAU * 2.0) * 1.8 * run))
	if leap > 0.3:
		brush.part(&"streak", Transform2D(-0.1, Vector2(-38.0, -40.0)), 0.0, leap)
	_paint_leg(brush, &"thigh", &"hind_shank", body, 7.0, bound + 0.1, run, leap, 0.28)
	_paint_leg(brush, &"shoulder", &"fore_shank", body, 7.0, bound + 0.6, run, leap, 0.28)
	brush.pose(&"tail", body, sin(time * 2.2) * 0.12 + 0.2 * leap + sin(time * 13.0) * 0.18 * load)
	brush.pose(&"ruff_back", body, 0.04 * breath)
	brush.show(&"body", body)
	_paint_leg(brush, &"thigh", &"hind_shank", body, 0.0, bound, run, leap, 0.0)
	_paint_leg(brush, &"shoulder", &"fore_shank", body, 0.0, bound + 0.5, run, leap, 0.0)
	var head: Transform2D = brush.turned(&"head", body, sin(time * 0.8) * 0.05 - 0.05 * load + 0.14 * leap - motion.recoil(0.05) * 0.2, Vector2(1.0, breath * 0.5 + 2.0 * load))
	var twitch: float = sin(time * 34.0) * 0.16 if fposmod(time, 3.7) < 0.28 else 0.0
	brush.pose(&"ear_back", head, twitch * 0.6 - 0.3 * leap)
	brush.show(&"head", head)
	brush.pose(&"beard", head, sin(time * 1.8 - 0.6) * 0.05 + 0.2 * leap)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion) * Vector2(1.0, 0.8 + 0.2 * maxf(load, leap)))
	brush.pose(&"brow", head, 0.1 * load, Vector2(0.0, load))
	brush.pose(&"ear", head, twitch - 0.35 * leap - motion.recoil(0.06) * 0.3)


## Paws stay planted while she trots and stretch out in a leap.
func _paint_leg(brush: PuppetBrush, upper: StringName, lower: StringName, body: Transform2D, shift: float, bound: float, run: float, leap: float, shade: float) -> void:
	var is_hind: bool = upper == &"thigh"
	var rest: Vector2 = parts[lower][3] + Vector2(shift, 0.0)
	var phase: float = fposmod(bound, 1.0)
	var paw: Vector2 = Vector2(lerpf(14.0, -14.0, phase / 0.5), 0.0)
	if phase > 0.5:
		var swing: float = (phase - 0.5) / 0.5
		paw = Vector2(lerpf(-14.0, 14.0, smoothstep(0.0, 1.0, swing)), -sin(swing * PI) * 10.0)
	paw = paw * run + (Vector2(-20.0, -12.0) if is_hind else Vector2(22.0, -22.0)) * leap
	brush.reach(upper, lower, body * Transform2D(0.0, Vector2(shift, 0.0)), rest + paw, 1.0 if is_hind else -1.0, shade)
