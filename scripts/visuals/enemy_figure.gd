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


static func draw(
	canvas: CanvasItem, enemy: LaneBattle.Enemy, base: Vector2, figure_scale: Vector2,
	time: float, action: float, flash: float
) -> void:
	var brush: PaperBrush = PaperBrush.new(canvas)
	brush.flash = flash
	# The stride follows the position, so held enemies stop walking.
	var stride: float = enemy.position * 13.0
	var painter: Callable
	match enemy.kind:
		LaneBattle.EnemyKind.BONE_SERVANT:
			painter = _paint_servant.bind(time, action, stride, not enemy.leaves_soil)
		LaneBattle.EnemyKind.BELL_RINGER:
			painter = _paint_ringer.bind(time, stride, enemy.bell_timer)
		LaneBattle.EnemyKind.GRAVE_LADY:
			painter = _paint_lady.bind(time, action, enemy.shield)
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
