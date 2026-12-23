class_name DeepForestFigure
extends RefCounted

## Paper-cut figures of the defenders that join in the withered land.

static var MOLE_BODY: PackedVector2Array = PaperBrush.smooth([
	Vector2(-34.0, 2.0), Vector2(-36.0, -22.0), Vector2(-20.0, -40.0), Vector2(4.0, -42.0), Vector2(24.0, -30.0), Vector2(38.0, -14.0), Vector2(32.0, -4.0), Vector2(14.0, 4.0), Vector2(-8.0, 6.0),
])
static var SNAIL_FOOT: PackedVector2Array = PaperBrush.smooth([
	Vector2(-38.0, 5.0), Vector2(-26.0, -6.0), Vector2(0.0, -9.0), Vector2(20.0, -12.0), Vector2(28.0, -28.0), Vector2(38.0, -26.0), Vector2(38.0, -8.0), Vector2(26.0, 4.0), Vector2(0.0, 6.0),
])
static var CHESTNUT_TRUNK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-20.0, 5.0), Vector2(-9.0, -14.0), Vector2(-10.0, -44.0), Vector2(-22.0, -58.0), Vector2(0.0, -54.0), Vector2(20.0, -60.0), Vector2(10.0, -42.0), Vector2(10.0, -14.0), Vector2(22.0, 5.0), Vector2(0.0, 1.0),
])
static var CHESTNUT_LEAF: PackedVector2Array = PaperBrush.smooth([
	Vector2(0.0, 0.0), Vector2(-7.0, -10.0), Vector2(-8.0, -22.0), Vector2(0.0, -34.0), Vector2(8.0, -22.0), Vector2(7.0, -10.0),
])
static var LANTERN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, -16.0), Vector2(-16.0, -34.0), Vector2(-9.0, -50.0), Vector2(9.0, -50.0), Vector2(16.0, -34.0), Vector2(13.0, -16.0), Vector2(0.0, -12.0),
])
static var BAT_WING: PackedVector2Array = PaperBrush.smooth([
	Vector2(0.0, -4.0), Vector2(14.0, -22.0), Vector2(36.0, -26.0), Vector2(50.0, -12.0), Vector2(38.0, -6.0), Vector2(32.0, 4.0), Vector2(22.0, -2.0), Vector2(14.0, 8.0), Vector2(6.0, 4.0),
])
static var PINE_LOWER: PackedVector2Array = PaperBrush.smooth([
	Vector2(-32.0, -16.0), Vector2(-14.0, -34.0), Vector2(0.0, -46.0), Vector2(14.0, -34.0), Vector2(32.0, -16.0), Vector2(12.0, -12.0), Vector2(-12.0, -12.0),
])
static var PINE_UPPER: PackedVector2Array = PaperBrush.smooth([
	Vector2(-23.0, -42.0), Vector2(-10.0, -60.0), Vector2(0.0, -80.0), Vector2(10.0, -60.0), Vector2(23.0, -42.0), Vector2(8.0, -38.0), Vector2(-8.0, -38.0),
])


## Returns an empty Callable for figures that are drawn elsewhere.
static func painter_for(kind: LaneBattle.DefenderKind, time: float, action: float) -> Callable:
	match kind:
		LaneBattle.DefenderKind.PIT_MOLE:
			return _paint_mole.bind(time, action)
		LaneBattle.DefenderKind.DEW_SNAIL:
			return _paint_snail.bind(time, action)
		LaneBattle.DefenderKind.HORSE_CHESTNUT:
			return _paint_chestnut.bind(time, action)
		LaneBattle.DefenderKind.FIREFLY_SWARM:
			return _paint_lantern.bind(time, action)
		LaneBattle.DefenderKind.ECHO_BAT:
			return _paint_bat.bind(time, action)
		LaneBattle.DefenderKind.RESIN_PINE:
			return _paint_pine.bind(time, action)
	return Callable()


## A velvet digger with big shovel paws. action shows the ready pit.
static func _paint_mole(brush: PaperBrush, time: float, action: float) -> void:
	var sniff: float = sin(time * 5.0)
	brush.part(Vector2(0.0, sin(time * 1.8)))
	brush.paper(MOLE_BODY, Palette.HOOD.lerp(Palette.FUR, 0.45))
	brush.dot(Vector2(38.0 + sniff, -15.0), 5.0, Palette.MUSHROOM.lightened(0.25))
	for side: float in [-1.0, 1.0]:
		brush.detail_stroke([Vector2(32.0, -14.0), Vector2(26.0, -14.0 + side * 9.0 + sniff)], 1.5, Palette.BONE)
	brush.eye(Vector2(21.0, -25.0), 2.0, Palette.AMBER, time)
	brush.dot(Vector2(8.0, -36.0), 6.0, Palette.THORN.darkened(0.2))
	brush.stroke([Vector2(2.0, -36.0), Vector2(16.0, -36.0)], 4.0, Palette.THORN.darkened(0.3))
	var dig: float = sin(time * 9.0) * 6.0 * (1.0 - action)
	for paw: Vector2 in [Vector2(-10.0, 0.0), Vector2(20.0, 1.0)]:
		var hand: Vector2 = paw + Vector2(6.0, -4.0 + dig)
		brush.stroke([paw + Vector2(-8.0, -12.0), hand], 9.0, Palette.MUSHROOM.lightened(0.15))
		for claw: float in [-4.0, 0.0, 4.0]:
			brush.detail_stroke([hand + Vector2(2.0, claw), hand + Vector2(11.0, claw * 1.4 + 1.0)], 2.4, Palette.BONE)


## Dew drops glitter on her shell and hurry everyone along.
static func _paint_snail(brush: PaperBrush, time: float, action: float) -> void:
	var glide: float = sin(time * 1.4) * 2.0
	brush.part(Vector2(glide, 0.0))
	brush.paper(SNAIL_FOOT, Palette.WATER.lerp(Palette.THORN, 0.45))
	for side: float in [0.0, 7.0]:
		var tip: Vector2 = Vector2(31.0 + side, -42.0 + sin(time * 2.2 + side) * 2.0)
		brush.stroke([Vector2(30.0 + side * 0.6, -26.0), tip], 2.5, Palette.WATER.lerp(Palette.THORN, 0.45))
		brush.dot(tip, 3.2, Palette.PALE)
		brush.detail_dot(tip + Vector2(0.8, 0.0), 1.5, Palette.GROUND)
	var shell: Vector2 = Vector2(-7.0, -28.0)
	brush.dot(shell, 25.0, Palette.MUSHROOM.lerp(Palette.AMBER, 0.35))
	var spiral: PackedVector2Array = PackedVector2Array()
	for step: int in range(26):
		spiral.append(shell + Vector2.from_angle(step * 0.55) * (22.0 - step * 0.8))
	brush.detail_stroke(spiral, 3.0, Palette.ROOT.darkened(0.1))
	for drop: int in range(4):
		var shine: float = 0.5 + 0.5 * sin(time * 3.0 + drop * 1.7)
		brush.detail_dot(shell + Vector2.from_angle(-2.6 + drop * 0.65) * 21.0, 2.5 + shine * (1.0 + action), Palette.PALE)


## Its candles of blossom glow. The branches swing when it throws.
static func _paint_chestnut(brush: PaperBrush, time: float, action: float) -> void:
	var sway: float = sin(time * 1.2)
	brush.paper(CHESTNUT_TRUNK, Palette.ROOT.darkened(0.25))
	brush.eye(Vector2(-4.0, -32.0), 2.4, Palette.AMBER, time)
	brush.eye(Vector2(5.0, -32.0), 2.4, Palette.AMBER, time)
	brush.detail_stroke([Vector2(-5.0, -23.0), Vector2(1.0, -20.0), Vector2(7.0, -24.0)], 2.2, Palette.BARK)
	for cluster: Vector2 in [Vector2(-20.0, -58.0), Vector2(20.0, -60.0), Vector2(0.0, -70.0)]:
		for leaf: int in range(5):
			brush.part(cluster + Vector2(sway * 2.0 + action * 6.0, 0.0), -1.3 + leaf * 0.65 + sway * 0.05 + action * 0.3)
			brush.paper(CHESTNUT_LEAF, Palette.MOSS.lightened(0.05 + 0.05 * (leaf % 2)))
		brush.part(cluster + Vector2(sway * 2.0 + action * 6.0, 0.0))
		brush.dot(Vector2(0.0, 2.0), 7.0, Palette.THORN)
		brush.detail_dot(Vector2(1.0, 2.0), 4.0, Palette.ROOT)
	brush.part()


## The lantern hangs from a bent twig. The swarm itself is drawn by the field.
static func _paint_lantern(brush: PaperBrush, time: float, action: float) -> void:
	var swing: float = sin(time * 1.7) * 0.1
	brush.stroke([Vector2(-20.0, 5.0), Vector2(-22.0, -36.0), Vector2(-12.0, -66.0), Vector2(6.0, -70.0)], 5.0, Palette.ROOT)
	brush.dot(Vector2(-22.0, -44.0), 5.0, Palette.THORN)
	brush.part(Vector2(6.0, -70.0), swing)
	brush.stroke([Vector2.ZERO, Vector2(0.0, 18.0)], 2.0, Palette.BONE)
	brush.part(Vector2(6.0, -4.0), swing * 0.5)
	if not brush.is_shadow:
		brush.dot(Vector2(0.0, -33.0), 30.0, Color(Palette.AMBER, 0.12 + 0.1 * (1.0 - action)))
	brush.paper(LANTERN, Palette.AMBER.darkened(0.35))
	for rib: float in [-6.0, 6.0]:
		brush.detail_stroke([Vector2(rib * 0.8, -48.0), Vector2(rib * 1.3, -33.0), Vector2(rib, -16.0)], 2.0, Palette.BARK)
	for light: int in range(5):
		var place: Vector2 = Vector2.from_angle(time * (1.5 + light * 0.3) + light) * Vector2(9.0, 12.0)
		brush.detail_dot(Vector2(0.0, -33.0) + place, 2.6, Color(Palette.AMBER.lightened(0.4), 1.0 - 0.7 * action))


## Hangs upside down from a twig and opens her ears wide for the echo.
static func _paint_bat(brush: PaperBrush, time: float, action: float) -> void:
	var fur: Color = Palette.FUR.lerp(Palette.VIOLET, 0.25)
	brush.stroke([Vector2(-26.0, 5.0), Vector2(-28.0, -50.0), Vector2(-14.0, -78.0), Vector2(20.0, -80.0)], 5.0, Palette.ROOT.darkened(0.15))
	brush.part(Vector2(4.0, -78.0), sin(time * 1.5) * 0.07)
	for side: float in [-3.0, 4.0]:
		brush.stroke([Vector2(side, 0.0), Vector2(side, 14.0)], 2.5, fur.darkened(0.3))
	for side: float in [-1.0, 1.0]:
		brush.part(Vector2(4.0, -50.0), 0.0, Vector2(side * (0.62 + 0.38 * action), -1.0 + 0.1 * sin(time * 3.0)))
		brush.paper(BAT_WING, fur.darkened(0.25))
	brush.part(Vector2(4.0, -46.0), sin(time * 1.5) * 0.07)
	brush.stroke([Vector2(0.0, -14.0), Vector2(0.0, 10.0)], 17.0, fur)
	brush.dot(Vector2(0.0, 18.0), 10.0, fur.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		brush.stroke([Vector2(side * 5.0, 23.0), Vector2(side * (10.0 + action * 4.0), 36.0)], 6.0, fur.lightened(0.08))
		brush.eye(Vector2(side * 4.0, 16.0), 2.2, Palette.AMBER, time)
	if action > 0.0:
		for ring: int in range(3):
			var points: PackedVector2Array = PackedVector2Array()
			for step: int in range(9):
				points.append(Vector2(0.0, 18.0) + Vector2.from_angle(-0.5 + step * 0.125) * (22.0 + ring * 10.0))
			brush.detail_stroke(points, 2.5, Color(Palette.PALE, action))


## A squat pine with amber resin running down its bark.
static func _paint_pine(brush: PaperBrush, time: float, action: float) -> void:
	var sway: float = sin(time * 1.1) * 0.03
	brush.stroke([Vector2(0.0, 5.0), Vector2(0.0, -30.0)], 15.0, Palette.BARK.lightened(0.18))
	brush.part(Vector2.ZERO, sway)
	brush.paper(PINE_LOWER, Palette.MOSS.darkened(0.05))
	brush.part(Vector2.ZERO, sway * 1.8)
	brush.paper(PINE_UPPER, Palette.MOSS.lightened(0.08))
	brush.eye(Vector2(-5.0, -30.0), 2.4, Palette.AMBER, time)
	brush.eye(Vector2(6.0, -30.0), 2.4, Palette.AMBER, time)
	for drip: int in range(4):
		var x: float = -18.0 + drip * 12.0
		var length: float = 7.0 + 5.0 * sin(time * 0.9 + drip * 1.9)
		brush.detail_stroke([Vector2(x, -18.0 - absf(x) * 0.1), Vector2(x, -18.0 + length)], 4.0, Palette.AMBER)
		brush.detail_dot(Vector2(x, -18.0 + length), 3.0 + action * 1.5, Palette.AMBER.lightened(0.2))
