class_name DefenderFigure
extends RefCounted

## Animated paper-cut figures of all defenders, for field and menus.

static var WOLF_BODY: PackedVector2Array = PaperBrush.smooth([
	Vector2(-34.0, -24.0), Vector2(-28.0, -40.0), Vector2(-10.0, -42.0), Vector2(10.0, -44.0),
	Vector2(28.0, -40.0), Vector2(30.0, -26.0), Vector2(12.0, -18.0), Vector2(-20.0, -17.0),
])
static var WOLF_THORNS: PackedVector2Array = [
	Vector2(-28.0, -38.0), Vector2(-26.0, -54.0), Vector2(-16.0, -41.0), Vector2(-8.0, -58.0),
	Vector2(0.0, -42.0), Vector2(9.0, -60.0), Vector2(16.0, -41.0), Vector2(26.0, -54.0),
	Vector2(28.0, -34.0), Vector2(0.0, -30.0),
]
static var WOLF_HEAD: PackedVector2Array = PaperBrush.smooth([
	Vector2(-6.0, -10.0), Vector2(4.0, -14.0), Vector2(14.0, -9.0), Vector2(27.0, -2.0),
	Vector2(26.0, 3.0), Vector2(8.0, 8.0), Vector2(-5.0, 6.0),
])
static var WOLF_EAR: PackedVector2Array = [
	Vector2(-2.0, -10.0), Vector2(-5.0, -26.0), Vector2(7.0, -12.0),
]
static var WOLF_JAW: PackedVector2Array = [
	Vector2(0.0, 0.0), Vector2(20.0, -2.0), Vector2(18.0, 4.0), Vector2(4.0, 6.0),
]
static var CAP: PackedVector2Array = PaperBrush.smooth([
	Vector2(-15.0, 2.0), Vector2(-12.0, -8.0), Vector2(0.0, -14.0), Vector2(12.0, -8.0),
	Vector2(15.0, 2.0), Vector2(0.0, 5.0),
])
static var YEW_TRUNK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-34.0, 5.0), Vector2(-16.0, -14.0), Vector2(-15.0, -38.0), Vector2(-20.0, -60.0),
	Vector2(-4.0, -54.0), Vector2(0.0, -66.0), Vector2(6.0, -54.0), Vector2(19.0, -62.0),
	Vector2(14.0, -38.0), Vector2(15.0, -14.0), Vector2(35.0, 5.0), Vector2(14.0, 0.0),
	Vector2(0.0, 6.0), Vector2(-14.0, 0.0),
])
static var YEW_CROWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-24.0, 2.0), Vector2(-20.0, -14.0), Vector2(-6.0, -20.0), Vector2(10.0, -19.0),
	Vector2(22.0, -10.0), Vector2(24.0, 4.0), Vector2(10.0, 12.0), Vector2(-10.0, 11.0),
])
static var WILLOW_TRUNK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, 5.0), Vector2(-5.0, -18.0), Vector2(-7.0, -48.0), Vector2(-14.0, -72.0),
	Vector2(0.0, -66.0), Vector2(14.0, -74.0), Vector2(8.0, -46.0), Vector2(6.0, -18.0),
	Vector2(16.0, 5.0), Vector2(0.0, 1.0),
])
static var WILLOW_CROWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-32.0, -68.0), Vector2(-24.0, -84.0), Vector2(-4.0, -93.0), Vector2(18.0, -88.0),
	Vector2(34.0, -70.0), Vector2(16.0, -64.0), Vector2(-14.0, -63.0),
])
static var NYMPH_GOWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-20.0, 2.0), Vector2(-10.0, -18.0), Vector2(-7.0, -36.0), Vector2(-9.0, -52.0),
	Vector2(0.0, -57.0), Vector2(9.0, -52.0), Vector2(6.0, -36.0), Vector2(11.0, -18.0),
	Vector2(20.0, 2.0), Vector2(0.0, 6.0),
])
static var NYMPH_HAIR: PackedVector2Array = PaperBrush.smooth([
	Vector2(9.0, -6.0), Vector2(4.0, -13.0), Vector2(-8.0, -12.0), Vector2(-13.0, 0.0),
	Vector2(-15.0, 18.0), Vector2(-22.0, 32.0), Vector2(-10.0, 26.0), Vector2(-6.0, 10.0),
	Vector2(0.0, -2.0),
])
static var BADGER_BODY: PackedVector2Array = PaperBrush.smooth([
	Vector2(-40.0, -8.0), Vector2(-36.0, -30.0), Vector2(-16.0, -45.0), Vector2(8.0, -43.0),
	Vector2(24.0, -30.0), Vector2(22.0, -8.0), Vector2(-8.0, -3.0),
])
static var BADGER_HEAD: PackedVector2Array = PaperBrush.smooth([
	Vector2(-10.0, -12.0), Vector2(6.0, -15.0), Vector2(26.0, 3.0), Vector2(24.0, 9.0),
	Vector2(4.0, 11.0), Vector2(-10.0, 6.0),
])
static var BADGER_STRIPE: PackedVector2Array = PaperBrush.smooth([
	Vector2(-8.0, -6.0), Vector2(6.0, -9.0), Vector2(22.0, 3.0), Vector2(6.0, 0.0),
])


## action runs from 0 to 1 while a defender bites, shoots or throws.
static func draw(
	canvas: CanvasItem, kind: LaneBattle.DefenderKind, base: Vector2, figure_scale: Vector2,
	time: float = 0.0, action: float = 0.0, alpha: float = 1.0, flash: float = 0.0
) -> void:
	var brush: PaperBrush = PaperBrush.new(canvas)
	brush.alpha = alpha
	brush.flash = flash
	var painter: Callable
	match kind:
		LaneBattle.DefenderKind.THORN_WOLF:
			painter = _paint_wolf.bind(time, action)
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			painter = _paint_spores.bind(time, action)
		LaneBattle.DefenderKind.OLD_YEW:
			painter = _paint_yew.bind(time, action)
		LaneBattle.DefenderKind.OWL_WILLOW:
			painter = _paint_willow.bind(time, action)
		LaneBattle.DefenderKind.SPRING_NYMPH:
			painter = _paint_nymph.bind(time, action)
		LaneBattle.DefenderKind.GRIM_BADGER:
			painter = _paint_badger.bind(time, action)
	brush.draw_figure(base, figure_scale, painter)


## A wolf woven from brambles. It snaps with its jaw while biting.
static func _paint_wolf(brush: PaperBrush, time: float, action: float) -> void:
	var breath: float = sin(time * 2.6)
	var snap: float = absf(sin(time * 11.0)) * action
	var bark: Color = Palette.THORN.darkened(0.45)
	for leg: int in range(4):
		var swing: float = sin(time * 9.0 + leg * 2.2) * 5.0 * action
		var x: float = [-26.0, -16.0, 14.0, 23.0][leg]
		brush.stroke([Vector2(x, -24.0), Vector2(x - 4.0, -11.0), Vector2(x + swing, 4.0)], 6.0, bark)
	brush.stroke([
		Vector2(-32.0, -30.0), Vector2(-44.0, -36.0 + breath * 2.0), Vector2(-50.0, -48.0 + breath * 4.0),
		Vector2(-45.0, -57.0 + breath * 5.0),
	], 5.0, bark)
	brush.part(Vector2(0.0, breath * 0.8))
	brush.paper(WOLF_THORNS, Palette.THORN.darkened(0.3))
	brush.paper(WOLF_BODY, Palette.THORN)
	brush.detail_stroke([Vector2(-24.0, -24.0), Vector2(-10.0, -34.0), Vector2(6.0, -26.0), Vector2(22.0, -35.0)], 2.0, bark)
	var head: Vector2 = Vector2(28.0 + snap * 7.0, -40.0 + breath)
	brush.part(head, 0.25 + snap * 0.5)
	brush.paper(WOLF_JAW, bark)
	brush.part(head, -snap * 0.35)
	brush.paper(WOLF_EAR, Palette.THORN.darkened(0.3))
	brush.paper(WOLF_HEAD, Palette.THORN.lightened(0.08))
	brush.eye(Vector2(8.0, -5.0), 2.8, Palette.AMBER, time)


## Mushrooms that puff out glowing spores while composting.
static func _paint_spores(brush: PaperBrush, time: float, action: float) -> void:
	if not brush.is_shadow:
		brush.dot(Vector2(0.0, -8.0), 27.0 + sin(time * 2.0) * 2.0, Color(Palette.AMBER, 0.12 + 0.12 * action))
	var stems: Array[Vector3] = [Vector3(-3.0, -38.0, 1.1), Vector3(-26.0, -22.0, 0.8), Vector3(24.0, -25.0, 0.85), Vector3(9.0, -11.0, 0.6)]
	for index: int in range(stems.size()):
		var stem: Vector3 = stems[index]
		var squash: float = sin(time * (2.0 + 5.0 * action) + index * 1.7) * (0.05 + 0.08 * action)
		var top: Vector2 = Vector2(stem.x + squash * 20.0, stem.y * (1.0 + squash))
		brush.part()
		brush.stroke([Vector2(stem.x * 0.8, 4.0), top], 7.0 * stem.z, Palette.BONE.darkened(0.15))
		brush.part(top, squash, Vector2(1.0 - squash, 1.0 + squash) * stem.z)
		brush.paper(CAP, Palette.MUSHROOM)
		brush.detail_dot(Vector2(-6.0, -4.0), 2.2, Palette.PALE)
		brush.detail_dot(Vector2(4.0, -8.0), 2.8, Palette.PALE)
	brush.part()
	for mote: int in range(5):
		var rise: float = fposmod(time * (0.25 + 0.5 * action) + mote * 0.2, 1.0)
		var drift: float = sin(time + mote * 2.4) * 22.0
		brush.detail_dot(Vector2(drift, -20.0 - rise * 48.0), 1.8, Color(Palette.AMBER, 1.0 - rise))


## An ancient tree with a stern face. It leans into its work while holding.
static func _paint_yew(brush: PaperBrush, time: float, action: float) -> void:
	var sway: float = sin(time * 1.1)
	var strain: float = sin(time * 22.0) * 1.2 * action
	brush.part(Vector2(strain, 0.0))
	brush.paper(YEW_TRUNK, Palette.ROOT.darkened(0.15))
	brush.detail_stroke([Vector2(-10.0, -8.0), Vector2(-7.0, -28.0)], 2.0, Palette.BARK)
	brush.detail_stroke([Vector2(9.0, -6.0), Vector2(6.0, -22.0)], 2.0, Palette.BARK)
	var crowns: Array[Vector3] = [Vector3(-20.0, -66.0, 0.85), Vector3(21.0, -68.0, 0.85), Vector3(0.0, -80.0, 1.0)]
	for index: int in range(crowns.size()):
		var crown: Vector3 = crowns[index]
		brush.part(Vector2(crown.x + sway * 2.0 + strain, crown.y), sway * 0.04, Vector2.ONE * crown.z)
		brush.paper(YEW_CROWN, Palette.MOSS.lightened(0.04 + index * 0.05))
		for berry: Vector2 in [Vector2(-12.0, 0.0), Vector2(5.0, -9.0), Vector2(12.0, 3.0)]:
			brush.detail_dot(berry, 2.8, Palette.BERRY)
	brush.part(Vector2(strain, 0.0))
	brush.detail_stroke([Vector2(-10.0, -46.0), Vector2(-3.0, -43.0 + action * 2.0)], 2.5, Palette.BARK)
	brush.detail_stroke([Vector2(10.0, -46.0), Vector2(3.0, -43.0 + action * 2.0)], 2.5, Palette.BARK)
	brush.eye(Vector2(-6.0, -40.0), 2.6, Palette.AMBER, time)
	brush.eye(Vector2(6.0, -40.0), 2.6, Palette.AMBER, time)
	brush.detail_stroke([Vector2(-5.0, -30.0), Vector2(0.0, -31.0 - action * 2.0), Vector2(5.0, -30.0)], 2.5, Palette.BARK)


## A weeping willow with an owl hidden behind its branches.
static func _paint_willow(brush: PaperBrush, time: float, action: float) -> void:
	var recoil: float = -5.0 * action
	brush.paper(WILLOW_TRUNK, Palette.BARK.lightened(0.18))
	brush.part(Vector2(recoil, 0.0))
	brush.dot(Vector2(2.0, -57.0), 14.0, Palette.BARK)
	for side: float in [-6.0, 7.0]:
		brush.detail_dot(Vector2(2.0 + side, -58.0), 6.0 + action, Palette.PALE)
		brush.eye(Vector2(2.0 + side + action * 2.0, -58.0), 2.8, Palette.GROUND, time + 1.3)
	brush.detail_stroke([Vector2(0.0, -53.0), Vector2(2.5, -48.0), Vector2(5.0, -53.0)], 2.5, Palette.AMBER)
	brush.paper(WILLOW_CROWN, Palette.THORN.lerp(Palette.PALE, 0.25).darkened(0.2))
	for strand: int in range(9):
		var x: float = -31.0 + strand * 8.0
		if absf(x - 2.0) < 11.0:
			continue
		var length: float = 38.0 + float((strand * 17) % 22)
		var sway: float = sin(time * 1.6 + strand * 0.5) * 4.0 + recoil * 0.6
		brush.stroke([
			Vector2(x, -73.0), Vector2(x * 1.08 + sway * 0.3, -73.0 + length * 0.5), Vector2(x * 1.1 + sway, -73.0 + length),
		], 4.0, Palette.THORN.lerp(Palette.PALE, 0.3 if strand % 2 == 0 else 0.12))


## A figure of spring water. Her light grows brighter while she heals.
static func _paint_nymph(brush: PaperBrush, time: float, action: float) -> void:
	var sway: float = sin(time * 1.8)
	for ring: int in range(3):
		var spread: float = fposmod(time * 0.35 + ring / 3.0, 1.0)
		brush.part(Vector2.ZERO, 0.0, Vector2(1.0, 0.22))
		brush.detail_dot(Vector2.ZERO, 12.0 + spread * 30.0, Color(Palette.WATER, 0.35 * (1.0 - spread)))
	brush.part(Vector2.ZERO, sway * 0.03)
	brush.paper(NYMPH_GOWN, Palette.WATER)
	for fold: float in [-7.0, 1.0, 8.0]:
		brush.detail_stroke([Vector2(fold * 0.4, -34.0), Vector2(fold + sway, -2.0)], 1.5, Palette.PALE)
	var hand: Vector2 = Vector2(27.0, -62.0 - sway * 3.0 - action * 5.0)
	brush.stroke([Vector2(7.0, -49.0), Vector2(18.0, -48.0), hand], 4.0, Palette.WATER.lightened(0.15))
	if not brush.is_shadow:
		brush.dot(hand + Vector2(2.0, -5.0), 13.0 + action * 6.0 + sway, Color(Palette.PALE, 0.2 + 0.2 * action))
	brush.dot(hand + Vector2(2.0, -5.0), 5.5, Palette.PALE)
	brush.part(Vector2(sway * 1.5, -66.0), sway * 0.05)
	brush.dot(Vector2.ZERO, 10.5, Palette.WATER.lightened(0.45))
	brush.paper(NYMPH_HAIR, Palette.MOSS.lightened(0.15))
	brush.eye(Vector2(5.0, 0.0), 1.8, Palette.GROUND, time)


## A stout digger that scratches the ground and hurls grave soil.
static func _paint_badger(brush: PaperBrush, time: float, action: float) -> void:
	var breath: float = sin(time * 2.0)
	var claw: float = sin(time * 6.0) * 2.0 - action * 22.0
	for x: float in [-28.0, -14.0, 6.0]:
		brush.stroke([Vector2(x, -14.0), Vector2(x, 3.0)], 10.0, Palette.FUR.darkened(0.45))
	brush.part(Vector2.ZERO, -0.12 * action, Vector2(1.0, 1.0 + breath * 0.015))
	brush.paper(BADGER_BODY, Palette.FUR)
	for tuft: float in [-24.0, -10.0, 4.0]:
		brush.detail_stroke([Vector2(tuft, -32.0), Vector2(tuft - 7.0, -26.0)], 2.0, Palette.FUR.lightened(0.25))
	brush.part(Vector2(22.0, -31.0 + breath), 0.1 - 0.35 * action)
	brush.dot(Vector2(-3.0, -13.0), 4.5, Palette.FUR.darkened(0.2))
	brush.paper(BADGER_HEAD, Palette.PALE)
	brush.paper(BADGER_STRIPE, Palette.GROUND)
	brush.eye(Vector2(7.0, -3.0), 2.2, Palette.AMBER, time)
	brush.dot(Vector2(25.0, 5.0), 3.0, Palette.GROUND)
	brush.part()
	var paw: Vector2 = Vector2(25.0, 1.0 + claw)
	brush.stroke([Vector2(14.0, -20.0), paw], 9.0, Palette.FUR.darkened(0.3))
	for nail: float in [-4.0, 0.0, 4.0]:
		brush.detail_stroke([paw + Vector2(nail, 1.0), paw + Vector2(nail + 6.0, 6.0)], 2.2, Palette.BONE)
