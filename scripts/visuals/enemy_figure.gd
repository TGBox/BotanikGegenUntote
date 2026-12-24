class_name EnemyFigure
extends RefCounted

## Animated paper-cut figures of the dead. They all face the heart tree.

static var SERVANT_HOOD: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, -2.0), Vector2(-8.0, -17.0), Vector2(6.0, -21.0), Vector2(17.0, -12.0),
	Vector2(22.0, 8.0), Vector2(10.0, 12.0), Vector2(7.0, 0.0), Vector2(-2.0, -9.0),
])
static var SKULL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-11.0, -3.0), Vector2(-8.0, -11.0), Vector2(2.0, -12.0), Vector2(9.0, -5.0),
	Vector2(7.0, 4.0), Vector2(-1.0, 6.0), Vector2(-9.0, 4.0),
])
static var RINGER_ROBE: PackedVector2Array = PaperBrush.smooth([
	Vector2(-20.0, 4.0), Vector2(-15.0, -28.0), Vector2(-11.0, -54.0), Vector2(4.0, -66.0),
	Vector2(19.0, -58.0), Vector2(27.0, -28.0), Vector2(31.0, 4.0), Vector2(16.0, 0.0),
	Vector2(4.0, 5.0), Vector2(-8.0, 0.0),
])
static var RINGER_COWL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, 4.0), Vector2(-11.0, -12.0), Vector2(2.0, -20.0), Vector2(16.0, -13.0),
	Vector2(20.0, 6.0), Vector2(6.0, 10.0),
])
static var BELL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-6.0, 0.0), Vector2(-7.0, 12.0), Vector2(-14.0, 24.0), Vector2(0.0, 27.0),
	Vector2(14.0, 24.0), Vector2(7.0, 12.0), Vector2(6.0, 0.0),
])
static var LADY_GOWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-34.0, 5.0), Vector2(-22.0, -16.0), Vector2(-9.0, -42.0), Vector2(-12.0, -62.0),
	Vector2(0.0, -70.0), Vector2(12.0, -62.0), Vector2(10.0, -42.0), Vector2(24.0, -16.0),
	Vector2(38.0, 5.0), Vector2(22.0, 0.0), Vector2(8.0, 6.0), Vector2(-8.0, 0.0),
	Vector2(-22.0, 6.0),
])
static var LADY_VEIL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-8.0, -10.0), Vector2(4.0, -13.0), Vector2(13.0, -4.0), Vector2(18.0, 20.0),
	Vector2(28.0, 46.0), Vector2(13.0, 38.0), Vector2(9.0, 14.0), Vector2(6.0, 0.0),
])

static var WISP_FLAME: PackedVector2Array = PaperBrush.smooth([
	Vector2(-14.0, -22.0), Vector2(-17.0, -36.0), Vector2(-8.0, -46.0), Vector2(-4.0, -62.0), Vector2(4.0, -50.0), Vector2(14.0, -42.0), Vector2(16.0, -28.0), Vector2(8.0, -17.0), Vector2(-4.0, -15.0),
])
static var BEETLE_SHELL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-14.0, -10.0), Vector2(-10.0, -26.0), Vector2(6.0, -34.0), Vector2(24.0, -28.0), Vector2(32.0, -12.0), Vector2(24.0, -5.0), Vector2(-4.0, -5.0),
])
static var MONK_HABIT: PackedVector2Array = PaperBrush.smooth([
	Vector2(-22.0, 4.0), Vector2(-17.0, -24.0), Vector2(-13.0, -50.0), Vector2(2.0, -62.0), Vector2(17.0, -52.0), Vector2(21.0, -24.0), Vector2(27.0, 4.0), Vector2(10.0, 0.0), Vector2(-8.0, 5.0),
])
static var WIDOW_DRESS: PackedVector2Array = PaperBrush.smooth([
	Vector2(-24.0, 4.0), Vector2(-12.0, -20.0), Vector2(-9.0, -46.0), Vector2(0.0, -60.0), Vector2(11.0, -52.0), Vector2(13.0, -24.0), Vector2(24.0, -4.0), Vector2(34.0, 6.0), Vector2(12.0, 1.0), Vector2(-6.0, 6.0),
])
static var WIDOW_HAIR: PackedVector2Array = PaperBrush.smooth([
	Vector2(-10.0, -4.0), Vector2(-4.0, -14.0), Vector2(8.0, -13.0), Vector2(15.0, 0.0), Vector2(20.0, 22.0), Vector2(14.0, 38.0), Vector2(9.0, 20.0), Vector2(4.0, 4.0), Vector2(-2.0, -7.0),
])
static var FERRY_HULL: PackedVector2Array = PaperBrush.smooth([
	Vector2(-48.0, -22.0), Vector2(-34.0, -12.0), Vector2(0.0, -9.0), Vector2(32.0, -12.0), Vector2(46.0, -26.0), Vector2(40.0, -2.0), Vector2(20.0, 5.0), Vector2(-24.0, 5.0), Vector2(-42.0, -4.0),
])
static var FERRYMAN_CLOAK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-9.0, -12.0), Vector2(-8.0, -38.0), Vector2(-3.0, -60.0), Vector2(10.0, -66.0), Vector2(20.0, -54.0), Vector2(23.0, -30.0), Vector2(22.0, -12.0),
])
static var COLOSSUS_BODY: PackedVector2Array = PaperBrush.smooth([
	Vector2(-36.0, -14.0), Vector2(-44.0, -46.0), Vector2(-36.0, -78.0), Vector2(-12.0, -96.0), Vector2(20.0, -94.0), Vector2(40.0, -72.0), Vector2(42.0, -38.0), Vector2(34.0, -12.0), Vector2(0.0, -8.0),
])
static var KING_MANTLE: PackedVector2Array = PaperBrush.smooth([
	Vector2(-40.0, 6.0), Vector2(-30.0, -30.0), Vector2(-34.0, -70.0), Vector2(-14.0, -90.0), Vector2(14.0, -90.0), Vector2(36.0, -68.0), Vector2(34.0, -28.0), Vector2(48.0, 6.0), Vector2(26.0, 0.0), Vector2(4.0, 7.0), Vector2(-20.0, 0.0),
])


## A resting enemy for menus.
static func model(kind: LaneBattle.EnemyKind) -> LaneBattle.Enemy:
	var enemy: LaneBattle.Enemy = LaneBattle.Enemy.new()
	enemy.kind = kind
	enemy.mirror = LaneBattle.MIRROR_STRENGTH
	return enemy


static func draw(
	canvas: CanvasItem, enemy: LaneBattle.Enemy, base: Vector2, figure_scale: Vector2,
	time: float, action: float, flash: float
) -> void:
	var brush: PaperBrush = PaperBrush.new(canvas)
	brush.flash = flash
	# The stride follows the position, so held enemies stop walking.
	var stride: float = enemy.position * 13.0
	var painter: Callable = DeepGraveFigure.painter_for(enemy, time, action, stride)
	match enemy.kind:
		LaneBattle.EnemyKind.BONE_SERVANT:
			painter = _paint_servant.bind(time, action, stride, enemy.is_risen)
		LaneBattle.EnemyKind.BELL_RINGER:
			painter = _paint_ringer.bind(time, stride, enemy.bell_timer)
		LaneBattle.EnemyKind.GRAVE_LADY:
			painter = _paint_lady.bind(time, action, enemy.shield)
		LaneBattle.EnemyKind.WISP:
			painter = _paint_wisp.bind(time, action, enemy.ability_timer)
		LaneBattle.EnemyKind.GRAVE_BEETLE:
			painter = _paint_beetle.bind(time, action, stride, enemy.carried_soil)
		LaneBattle.EnemyKind.CANDLE_MONK:
			painter = _paint_monk.bind(time, stride)
		LaneBattle.EnemyKind.WAILING_WIDOW:
			painter = _paint_widow.bind(time, enemy.ability_timer)
		LaneBattle.EnemyKind.FERRYMAN:
			painter = _paint_ferryman.bind(time, stride)
		LaneBattle.EnemyKind.PEAT_COLOSSUS:
			painter = _paint_colossus.bind(time, action, stride)
		LaneBattle.EnemyKind.HOLLOW_KING:
			painter = _paint_king.bind(time, action, enemy.ability_timer)
	brush.draw_figure(base, figure_scale, painter)


## Risen servants glow violet because grave magic keeps them together.
static func _paint_servant(brush: PaperBrush, time: float, action: float, stride: float, is_risen: bool) -> void:
	var bone: Color = Palette.BONE.lerp(Palette.VIOLET, 0.55) if is_risen else Palette.BONE
	var bob: float = absf(sin(stride)) * 3.0
	var hip: Vector2 = Vector2(5.0, -34.0 - bob)
	for side: float in [1.0, -1.0]:
		var swing: float = sin(stride) * side
		var foot: Vector2 = Vector2(3.0 - swing * 13.0, 4.0 - maxf(cos(stride) * side, 0.0) * 6.0)
		brush.stroke([hip, Vector2(-2.0 - swing * 7.0, -16.0 - bob * 0.5), foot, foot + Vector2(-7.0, 0.0)], 4.5, bone.darkened(0.2 if side > 0.0 else 0.0))
	var neck: Vector2 = Vector2(-5.0, -66.0 - bob)
	brush.stroke([hip, Vector2(4.0, -50.0 - bob), neck], 5.0, bone)
	for rib: int in range(3):
		var y: float = -43.0 - rib * 7.0 - bob
		brush.stroke([Vector2(-11.0 - rib, y + 3.0), Vector2(-3.0, y - 2.0), Vector2(11.0 - rib * 2.0, y)], 3.0, bone)
	var reach: float = sin(time * 10.0) * 9.0 * action + sin(time * 2.0) * 2.0
	brush.stroke([neck + Vector2(4.0, 6.0), Vector2(-14.0, -48.0 - bob), Vector2(-29.0, -54.0 - bob + reach)], 4.0, bone)
	brush.stroke([neck + Vector2(8.0, 6.0), Vector2(-8.0, -42.0 - bob), Vector2(-24.0, -44.0 - bob - reach)], 4.0, bone.darkened(0.2))
	brush.part(neck + Vector2(-3.0, -9.0), sin(stride * 0.5) * 0.12)
	brush.paper(SERVANT_HOOD, Palette.HOOD)
	brush.stroke([Vector2(-8.0, 7.0 + 2.5 * action * absf(sin(time * 10.0))), Vector2(2.0, 8.0)], 3.5, bone)
	brush.paper(SKULL, bone)
	brush.detail_dot(Vector2(-5.0, -3.0), 3.2, Palette.GROUND)
	brush.detail_dot(Vector2(-5.5, -3.0), 1.3, Palette.VIOLET.lightened(0.4))


## The bell swings harder the closer it is to ringing.
static func _paint_ringer(brush: PaperBrush, time: float, stride: float, bell_timer: float) -> void:
	var charge: float = bell_timer / LaneBattle.BELL_INTERVAL
	var shuffle: float = sin(stride)
	brush.part(Vector2.ZERO, shuffle * 0.05)
	brush.paper(RINGER_ROBE, Palette.ROBE)
	brush.detail_stroke([Vector2(4.0, -50.0), Vector2(6.0, -26.0), Vector2(3.0, -4.0)], 2.0, Palette.ROBE.darkened(0.35))
	brush.detail_stroke([Vector2(-14.0, -26.0), Vector2(4.0, -23.0), Vector2(26.0, -26.0)], 3.0, Palette.ROOT)
	brush.part(Vector2(-3.0, -66.0), shuffle * 0.08)
	brush.paper(RINGER_COWL, Palette.ROBE.darkened(0.25))
	brush.paper(SKULL, Palette.BONE)
	brush.detail_dot(Vector2(-5.0, -3.0), 2.8, Palette.GROUND)
	brush.part()
	var hand: Vector2 = Vector2(-31.0, -58.0)
	brush.stroke([Vector2(2.0, -48.0), Vector2(-16.0, -46.0), hand], 7.0, Palette.ROBE.lightened(0.12))
	brush.part(hand, sin(time * 8.0) * 0.6 * charge)
	brush.dot(Vector2(0.0, 27.0), 4.0, Palette.AMBER.lightened(0.2))
	brush.paper(BELL, Palette.AMBER.darkened(0.25))
	brush.detail_stroke([Vector2(-9.0, 18.0), Vector2(9.0, 18.0)], 2.0, Palette.AMBER.lightened(0.3))
	brush.part(hand + Vector2(0.0, 14.0))
	if bell_timer < 0.9 and not brush.is_shadow:
		for ring: int in range(2):
			var points: PackedVector2Array = PackedVector2Array()
			for step: int in range(25):
				points.append(Vector2.from_angle(step * TAU / 24.0) * (16.0 + bell_timer * (60.0 + ring * 30.0)))
			brush.stroke(points, 3.0, Color(Palette.AMBER, (0.9 - bell_timer) * 0.8))


## She floats above the ground. Stolen grave soil circles her as a shield.
static func _paint_lady(brush: PaperBrush, time: float, action: float, shield: float) -> void:
	var hover: float = sin(time * 1.7) * 3.0 - 4.0
	brush.part(Vector2(0.0, hover), sin(time * 1.3) * 0.03)
	brush.paper(LADY_GOWN, Palette.GOWN)
	for fold: float in [-16.0, -2.0, 14.0]:
		brush.detail_stroke([Vector2(fold * 0.3, -40.0), Vector2(fold + sin(time * 2.0 + fold) * 2.0, -4.0)], 2.0, Palette.GOWN.lightened(0.2))
	var reach: float = sin(time * 6.0) * 10.0 * action
	brush.stroke([Vector2(-8.0, -58.0), Vector2(-22.0, -50.0), Vector2(-37.0, -58.0 + reach)], 4.0, Palette.PALE)
	brush.part(Vector2(-1.0, -80.0 + hover), sin(time * 1.3) * 0.05)
	brush.dot(Vector2.ZERO, 10.5, Palette.PALE)
	brush.paper(LADY_VEIL, Color(Palette.VIOLET.darkened(0.2), 0.85))
	for spike: int in range(5):
		var x: float = -9.0 + spike * 4.5
		brush.stroke([Vector2(x, -8.0), Vector2(x * 1.5, -20.0 - (4.0 if spike % 2 == 0 else 0.0))], 3.0, Palette.BONE)
	brush.eye(Vector2(-5.0, 0.0), 2.2, Palette.BERRY, time)
	if shield <= 0.0:
		return
	var clods: int = clampi(ceili(shield / LaneBattle.LADY_SHIELD_PER_SOIL) * 4, 4, 12)
	for clod: int in range(clods):
		var angle: float = time * 1.6 + clod * TAU / clods
		brush.part(Vector2(cos(angle) * 46.0, -46.0 + sin(angle) * 40.0))
		brush.dot(Vector2.ZERO, 6.5, Palette.VIOLET.darkened(0.1))
		brush.detail_dot(Vector2(-1.5, -2.0), 2.5, Palette.VIOLET.lightened(0.4))


## A cold flame with a face. It flickers wildly before it changes the lane.
static func _paint_wisp(brush: PaperBrush, time: float, action: float, ability_timer: float) -> void:
	var haste: float = clampf(ability_timer / LaneBattle.WISP_INTERVAL, 0.0, 1.0)
	var flicker: float = sin(time * (7.0 + 12.0 * haste))
	var glow: Color = Palette.WATER.lerp(Palette.VIOLET, 0.3)
	var place: Vector2 = Vector2(-6.0 * action, sin(time * 3.0) * 6.0 - 6.0)
	if not brush.is_shadow:
		brush.dot(place + Vector2(0.0, -32.0), 32.0 + flicker * 3.0, Color(glow, 0.2))
	brush.part(place, flicker * 0.06, Vector2(1.0 - flicker * 0.06, 1.0 + flicker * 0.1))
	brush.paper(WISP_FLAME, glow.lightened(0.15))
	brush.detail_dot(Vector2(-1.0, -28.0), 9.0, Palette.PALE)
	brush.detail_dot(Vector2(-6.0, -30.0), 2.4, Palette.GROUND)
	brush.detail_dot(Vector2(2.0, -30.0), 2.4, Palette.GROUND)
	brush.detail_stroke([Vector2(-6.0, -24.0), Vector2(-2.0, -22.0), Vector2(2.0, -25.0)], 1.8, Palette.GROUND)
	brush.part(place)
	for spark: int in range(3):
		var rise: float = fposmod(time * 0.8 + spark / 3.0, 1.0)
		brush.detail_dot(Vector2(10.0 + spark * 4.0 + rise * 8.0, -26.0 - rise * 36.0), 2.6, Color(glow.lightened(0.4), 1.0 - rise))


## Pushes a ball that grows with every portion of grave soil.
static func _paint_beetle(brush: PaperBrush, time: float, action: float, stride: float, cargo: int) -> void:
	for leg: int in range(3):
		var x: float = -2.0 + leg * 12.0
		var swing: float = sin(stride * 2.0 + leg * 2.0) * 5.0
		brush.stroke([Vector2(x, -12.0), Vector2(x + 5.0, -4.0), Vector2(x + swing, 4.0)], 3.5, Palette.GROUND.lightened(0.18))
	brush.part(Vector2.ZERO, sin(stride * 2.0) * 0.03)
	brush.paper(BEETLE_SHELL, Palette.HOOD.lerp(Palette.WATER, 0.2))
	brush.detail_stroke([Vector2(-8.0, -20.0), Vector2(10.0, -22.0), Vector2(29.0, -12.0)], 2.0, Palette.VIOLET.lightened(0.3))
	for rune: float in [3.0, 14.0]:
		brush.detail_dot(Vector2(rune, -27.0), 2.6, Palette.BONE)
	var bite: float = sin(time * 12.0) * 3.0 * action
	brush.dot(Vector2(-16.0, -14.0), 8.0, Palette.GROUND.lightened(0.12))
	brush.eye(Vector2(-18.0, -17.0), 2.2, Palette.BERRY, time)
	brush.stroke([Vector2(-20.0, -10.0), Vector2(-28.0, -12.0 + bite)], 3.0, Palette.BONE)
	if cargo <= 0:
		return
	var radius: float = 9.0 + cargo * 4.0
	brush.part(Vector2(-26.0 - radius, 4.0 - radius), -stride * 1.5)
	brush.dot(Vector2.ZERO, radius, Palette.SOIL.lightened(0.12))
	for clod: int in range(5):
		brush.detail_dot(Vector2.from_angle(clod * TAU / 5.0) * radius * 0.6, 3.2, Palette.VIOLET)


## Carries a crown of candles. Wax has run down his whole habit.
static func _paint_monk(brush: PaperBrush, time: float, stride: float) -> void:
	var habit: Color = Palette.ROOT.lerp(Palette.HOOD, 0.45).darkened(0.1)
	brush.part(Vector2.ZERO, sin(stride) * 0.04)
	brush.paper(MONK_HABIT, habit)
	for drip: Vector2 in [Vector2(-9.0, -34.0), Vector2(1.0, -26.0), Vector2(10.0, -38.0)]:
		brush.detail_stroke([Vector2(drip.x * 0.7, -54.0), drip], 4.0, Palette.PALE.darkened(0.1))
	brush.stroke([Vector2(6.0, -46.0), Vector2(-12.0, -40.0), Vector2(-25.0, -46.0)], 6.0, habit.lightened(0.15))
	_paint_candle(brush, Vector2(-26.0, -46.0), 15.0, time)
	brush.part(Vector2(0.0, -67.0), sin(stride) * 0.06)
	brush.dot(Vector2(4.0, 2.0), 13.0, habit.darkened(0.25))
	brush.paper(SKULL, Palette.BONE)
	brush.detail_dot(Vector2(-5.0, -3.0), 2.8, Palette.AMBER)
	for candle: int in range(3):
		_paint_candle(brush, Vector2(-7.0 + candle * 8.0, -9.0), 9.0 + (candle % 2) * 4.0, time + candle)


static func _paint_candle(brush: PaperBrush, foot: Vector2, height: float, time: float) -> void:
	var tip: Vector2 = foot + Vector2(0.0, -height)
	brush.stroke([foot, tip], 5.0, Palette.PALE)
	if not brush.is_shadow:
		brush.dot(tip + Vector2(0.0, -5.0), 9.0 + sin(time * 11.0), Color(Palette.AMBER, 0.25))
	brush.detail_dot(tip + Vector2(sin(time * 9.0), -4.0), 3.2, Palette.AMBER.lightened(0.3))


## Her mouth opens wider and wider until the wail breaks out.
static func _paint_widow(brush: PaperBrush, time: float, ability_timer: float) -> void:
	var charge: float = clampf(ability_timer / LaneBattle.WAIL_INTERVAL, 0.0, 1.0)
	var hover: float = sin(time * 2.1) * 3.0 - 5.0
	var cloth: Color = Palette.ROBE.lerp(Palette.PALE, 0.25)
	brush.part(Vector2(0.0, hover), sin(time * 1.4) * 0.04)
	brush.paper(WIDOW_DRESS, cloth)
	for fold: float in [-10.0, 4.0, 18.0]:
		brush.detail_stroke([Vector2(fold * 0.3, -36.0), Vector2(fold, -4.0)], 2.0, cloth.darkened(0.3))
	var raised: float = charge * 14.0
	for side: float in [-1.0, 1.0]:
		brush.stroke([Vector2(side * 7.0, -50.0), Vector2(side * 17.0, -48.0 - raised * 0.4), Vector2(side * 13.0 - 3.0, -60.0 - raised)], 4.0, Palette.PALE.darkened(0.1))
	brush.part(Vector2(-1.0, -72.0 + hover), -0.15 * charge)
	brush.dot(Vector2.ZERO, 11.0, Palette.PALE)
	brush.paper(WIDOW_HAIR, Palette.GROUND.lightened(0.15))
	brush.detail_stroke([Vector2(-8.0, -3.0), Vector2(-4.0, -1.0)], 2.2, Palette.GROUND)
	brush.detail_stroke([Vector2(-7.0, 0.0), Vector2(-8.0, 7.0)], 1.8, Palette.WATER)
	brush.detail_dot(Vector2(-4.0, 6.0), 1.6 + charge * 3.2, Palette.GROUND)


## Pushes his boat over dry land. Two passengers peek over the edge.
static func _paint_ferryman(brush: PaperBrush, time: float, stride: float) -> void:
	var sway: float = sin(stride * 0.8)
	for wave: float in [-34.0, 0.0, 32.0]:
		brush.detail_stroke([Vector2(wave - 14.0, 6.0), Vector2(wave, 3.0 + sin(time * 3.0 + wave)), Vector2(wave + 14.0, 6.0)], 3.0, Color(Palette.WATER, 0.5))
	brush.part(Vector2(0.0, -3.0), sway * 0.05)
	for passenger: float in [-22.0, -4.0]:
		brush.dot(Vector2(passenger, -19.0 + sin(time * 2.0 + passenger) * 2.0), 8.0, Palette.BONE.lerp(Palette.VIOLET, 0.5))
		brush.detail_dot(Vector2(passenger - 3.0, -20.0 + sin(time * 2.0 + passenger) * 2.0), 2.0, Palette.GROUND)
	brush.part(Vector2(10.0, -3.0), sway * 0.09)
	brush.paper(FERRYMAN_CLOAK, Palette.HOOD.darkened(0.15))
	brush.dot(Vector2(4.0, -56.0), 7.0, Palette.GROUND)
	brush.detail_dot(Vector2(1.0, -57.0), 1.8, Palette.WATER.lightened(0.4))
	brush.detail_dot(Vector2(6.0, -57.0), 1.8, Palette.WATER.lightened(0.4))
	brush.part(Vector2(0.0, -3.0), sway * 0.05)
	brush.stroke([Vector2(-2.0 + sway * 8.0, -80.0), Vector2(8.0 - sway * 14.0, 6.0)], 4.0, Palette.ROOT)
	brush.stroke([Vector2(16.0, -46.0), Vector2(3.0 - sway, -42.0)], 5.0, Palette.HOOD.lightened(0.1))
	brush.paper(FERRY_HULL, Palette.BARK.lightened(0.12))
	brush.detail_stroke([Vector2(-36.0, -6.0), Vector2(0.0, -2.0), Vector2(36.0, -7.0)], 2.0, Palette.ROOT)


## A walking heap of peat with roots, bones and old gravestones in it.
static func _paint_colossus(brush: PaperBrush, time: float, action: float, stride: float) -> void:
	var peat: Color = Palette.BARK.lerp(Palette.SOIL, 0.35).lightened(0.06)
	var step: float = sin(stride * 1.6)
	for side: float in [1.0, -1.0]:
		brush.stroke([Vector2(side * 18.0, -20.0), Vector2(side * 19.0 - step * side * 6.0, 1.0 - maxf(step * side, 0.0) * 5.0)], 20.0, peat.darkened(0.25))
	brush.part(Vector2(0.0, absf(step) * -2.0), step * 0.03)
	brush.stroke([Vector2(14.0, -88.0), Vector2(18.0, -106.0)], 14.0, Palette.FUR)
	brush.paper(COLOSSUS_BODY, peat)
	for patch: Vector3 in [Vector3(-22.0, -84.0, 9.0), Vector3(-6.0, -94.0, 10.0), Vector3(30.0, -76.0, 8.0)]:
		brush.dot(Vector2(patch.x, patch.y), patch.z, Palette.MOSS)
	brush.detail_stroke([Vector2(8.0, -26.0), Vector2(20.0, -40.0), Vector2(34.0, -36.0)], 4.0, Palette.BONE)
	brush.detail_stroke([Vector2(-6.0, -18.0), Vector2(2.0, -34.0), Vector2(-4.0, -46.0)], 3.0, Palette.ROOT)
	brush.detail_dot(Vector2(-25.0, -64.0), 5.5, Palette.GROUND)
	brush.detail_dot(Vector2(-6.0, -66.0), 5.5, Palette.GROUND)
	brush.detail_dot(Vector2(-26.0, -64.0), 2.6, Palette.AMBER)
	brush.detail_dot(Vector2(-7.0, -66.0), 2.6, Palette.AMBER)
	brush.detail_stroke([Vector2(-27.0, -46.0), Vector2(-15.0, -50.0), Vector2(-3.0, -46.0)], 5.0, Palette.GROUND)
	var slam: float = absf(sin(time * 4.0)) * action
	brush.stroke([Vector2(22.0, -66.0), Vector2(8.0, -44.0), Vector2(-34.0, -30.0 - slam * 40.0)], 15.0, peat.lightened(0.08))


## An empty mantle with a crown. Only violet dusk is inside.
static func _paint_king(brush: PaperBrush, time: float, action: float, ability_timer: float) -> void:
	var charge: float = clampf(ability_timer / LaneBattle.KING_INTERVAL, 0.0, 1.0)
	var sway: float = sin(time * 1.1)
	if not brush.is_shadow:
		brush.dot(Vector2(0.0, -56.0), 60.0, Color(Palette.VIOLET, 0.1 + 0.12 * charge))
	brush.part(Vector2.ZERO, sway * 0.02)
	brush.paper(KING_MANTLE, Palette.GOWN.darkened(0.25))
	for tuft: int in range(5):
		brush.dot(Vector2(-28.0 + tuft * 14.0, -78.0 - 6.0 * sin((tuft + 0.5) * PI / 5.0)), 9.0, Palette.PALE.darkened(0.15))
	brush.dot(Vector2(-4.0, -52.0), 17.0, Palette.GROUND)
	brush.dot(Vector2(-4.0, -34.0), 13.0, Palette.GROUND)
	for ember: int in range(4):
		var drift: Vector2 = Vector2.from_angle(time * 1.4 + ember * TAU / 4.0) * Vector2(9.0, 14.0)
		brush.detail_dot(Vector2(-4.0, -46.0) + drift, 3.0, Palette.VIOLET.lightened(0.2 + 0.3 * charge))
	var staff: Vector2 = Vector2(-42.0, -60.0 - charge * 12.0 + sin(time * 5.0) * 8.0 * action)
	brush.stroke([Vector2(-20.0, -66.0), Vector2(-32.0, -56.0), staff], 7.0, Palette.GOWN.lightened(0.08))
	brush.stroke([staff + Vector2(2.0, -30.0), staff + Vector2(-2.0, 58.0 + charge * 6.0)], 4.0, Palette.BONE)
	brush.dot(staff + Vector2(2.0, -34.0), 7.0 + charge * 3.0, Palette.VIOLET.lightened(0.2))
	brush.part(Vector2(-3.0, -98.0 + sin(time * 1.7) * 3.0), sway * 0.06)
	brush.dot(Vector2(0.0, 3.0), 13.0, Palette.GROUND)
	brush.eye(Vector2(-7.0, 2.0), 2.8, Palette.VIOLET.lightened(0.5), time)
	brush.eye(Vector2(2.0, 2.0), 2.8, Palette.VIOLET.lightened(0.5), time)
	brush.stroke([Vector2(-14.0, -7.0), Vector2(14.0, -7.0)], 6.0, Palette.AMBER)
	for spike: int in range(4):
		var x: float = -12.0 + spike * 8.0
		brush.stroke([Vector2(x, -8.0), Vector2(x * 1.15, -21.0 - (spike % 2) * 5.0)], 4.0, Palette.AMBER)
