extends Puppet

## A pale spirit whose antlers carry young leaves. It paws the ground when it is
## ready and gallops through its lane.

const SHEET: Texture2D = preload("res://assets/sprites/figures/ghost_stag.svg")

const PARTS: Dictionary = {
	&"neck": [Rect2(2, 2, 35, 51), Vector2(15, 31), Vector2(18, -44)],
	&"body": [Rect2(40, 2, 72, 44), Vector2(36, 20), Vector2(-4, -38)],
	&"antler": [Rect2(115, 2, 38, 42), Vector2(23, 37), Vector2(27, -77)],
	&"thigh": [Rect2(156, 2, 26, 35), Vector2(13, 13), Vector2(-24, -36)],
	&"shoulder": [Rect2(185, 2, 26, 35), Vector2(13, 13), Vector2(16, -36)],
	&"hind_shank": [Rect2(214, 2, 16, 35), Vector2(7, 7), Vector2(-25, -20), Vector2(-25, -1)],
	&"fore_shank": [Rect2(233, 2, 16, 35), Vector2(7, 7), Vector2(15, -20), Vector2(15, -1)],
	&"head": [Rect2(2, 56, 44, 35), Vector2(10, 16), Vector2(26, -68)],
	&"tail": [Rect2(49, 56, 23, 20), Vector2(16, 12), Vector2(-32, -42)],
	&"ear": [Rect2(75, 56, 25, 18), Vector2(18, 12), Vector2(21, -72)],
	&"eye": [Rect2(103, 56, 15, 15), Vector2(7.5, 7.5), Vector2(33.5, -70.5)],
	&"wisp": [Rect2(121, 56, 36, 11), Vector2(32, 6), Vector2(0, 0)],
}

const BOUNDS_PER_TILE: float = 0.55


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 30.0
	can_turn = true


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var run: float = motion.walk
	var bound: float = motion.stride * BOUNDS_PER_TILE * signf(motion.facing)
	var rock: float = sin(bound * TAU) * run
	var load: float = motion.load_up(0.2) * (1.0 - run)
	var breath: float = sin(time * 1.8)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, rock * 0.1 + load * 0.05 - motion.recoil() * 0.12, Vector2(-motion.recoil() * 4.0, breath * 0.6 - 2.0 + cos(bound * TAU * 2.0) * 3.0 * run))
	for streak: int in range(3):
		brush.part(&"wisp", Transform2D(sin(time * 9.0 + streak) * 0.05, Vector2(1.0 + 0.4 * streak, 1.0), 0.0, Vector2(-36.0 - streak * 4.0, -50.0 + streak * 13.0)), 0.0, run * (0.8 - streak * 0.2))
	_paint_leg(brush, &"thigh", &"hind_shank", body, 6.0, bound + 0.12, run, 0.0, 0.28)
	_paint_leg(brush, &"shoulder", &"fore_shank", body, 6.0, bound + 0.62, run, 0.0, 0.28)
	brush.pose(&"tail", body, sin(time * 2.4) * 0.12 + run * 0.5 + (sin(time * 30.0) * 0.25 if fposmod(time, 3.3) < 0.3 else 0.0))
	brush.show(&"body", body)
	_paint_leg(brush, &"thigh", &"hind_shank", body, 0.0, bound, run, 0.0, 0.0)
	_paint_leg(brush, &"shoulder", &"fore_shank", body, 0.0, bound + 0.5, run, load * maxf(sin(time * 9.0), 0.0), 0.0)
	var neck: Transform2D = brush.pose(&"neck", body, sin(time * 0.9) * 0.04 + 0.42 * run + 0.22 * load - rock * 0.1 - motion.recoil(0.03) * 0.15)
	var head: Transform2D = brush.turned(&"head", neck, sin(time * 0.9 - 0.7) * 0.06 + 0.05 * run + 0.2 * load - motion.recoil(0.06) * 0.2)
	brush.pose(&"antler", head, 0.12, Vector2(-1.0, 1.0), Vector2(0.92, 0.96), 0.25)
	brush.pose(&"ear", head, -0.3 * run + (sin(time * 40.0) * 0.2 if fposmod(time, 4.1) < 0.25 else 0.0))
	brush.pose(&"antler", head, -0.1)
	brush.show(&"head", head)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion, 0.9))


## Planted hooves stay on their place while the stag leaps over them.
func _paint_leg(brush: PuppetBrush, upper: StringName, lower: StringName, body: Transform2D, shift: float, bound: float, run: float, lift: float, shade: float) -> void:
	var rest: Vector2 = parts[lower][3] + Vector2(shift, 0.0)
	var phase: float = fposmod(bound, 1.0)
	var hoof: Vector2 = Vector2(lerpf(18.0, -20.0, phase / 0.3), 0.0)
	if phase > 0.3:
		var swing: float = (phase - 0.3) / 0.7
		hoof = Vector2(lerpf(-20.0, 18.0, smoothstep(0.0, 1.0, swing)), -sin(swing * PI) * 15.0)
	hoof = hoof * run + Vector2(5.0, -9.0) * lift
	brush.reach(upper, lower, body * Transform2D(0.0, Vector2(shift, 0.0)), rest + hoof, 1.0 if upper == &"thigh" else -1.0, shade)
