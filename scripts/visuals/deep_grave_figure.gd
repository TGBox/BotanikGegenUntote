class_name DeepGraveFigure
extends RefCounted

## Paper-cut figures of the dead that rule the withered land.

static var KNIGHT_ARMOUR: PackedVector2Array = PaperBrush.smooth([
	Vector2(-17.0, -16.0), Vector2(-21.0, -44.0), Vector2(-12.0, -60.0), Vector2(6.0, -63.0), Vector2(20.0, -52.0), Vector2(20.0, -30.0), Vector2(14.0, -14.0), Vector2(0.0, -18.0),
])
static var KNIGHT_HELMET: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, -2.0), Vector2(-10.0, -16.0), Vector2(2.0, -22.0), Vector2(13.0, -14.0), Vector2(14.0, 4.0), Vector2(2.0, 8.0), Vector2(-10.0, 6.0),
])
static var GARDENER_COAT: PackedVector2Array = PaperBrush.smooth([
	Vector2(-17.0, 4.0), Vector2(-14.0, -24.0), Vector2(-11.0, -50.0), Vector2(2.0, -58.0), Vector2(15.0, -48.0), Vector2(18.0, -22.0), Vector2(24.0, 4.0), Vector2(10.0, 0.0), Vector2(-4.0, 5.0),
])
static var STRAW_HAT: PackedVector2Array = PaperBrush.smooth([
	Vector2(-26.0, 2.0), Vector2(-10.0, -4.0), Vector2(-7.0, -15.0), Vector2(7.0, -15.0), Vector2(11.0, -4.0), Vector2(26.0, 3.0), Vector2(8.0, 7.0), Vector2(-10.0, 7.0),
])
static var SHADE: PackedVector2Array = PaperBrush.smooth([
	Vector2(-16.0, 2.0), Vector2(-12.0, -22.0), Vector2(-15.0, -46.0), Vector2(-8.0, -66.0), Vector2(6.0, -70.0), Vector2(16.0, -58.0), Vector2(13.0, -34.0), Vector2(17.0, -14.0), Vector2(12.0, 6.0), Vector2(4.0, -2.0), Vector2(-4.0, 7.0), Vector2(-9.0, -2.0),
])
static var FOG_CLOAK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-28.0, 5.0), Vector2(-20.0, -20.0), Vector2(-14.0, -48.0), Vector2(0.0, -64.0), Vector2(16.0, -54.0), Vector2(22.0, -26.0), Vector2(32.0, 5.0), Vector2(12.0, 1.0), Vector2(0.0, 7.0), Vector2(-12.0, 1.0),
])
static var STITCHER_GOWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-22.0, 5.0), Vector2(-15.0, -22.0), Vector2(-10.0, -48.0), Vector2(3.0, -58.0), Vector2(14.0, -48.0), Vector2(17.0, -22.0), Vector2(27.0, 5.0), Vector2(12.0, 1.0), Vector2(0.0, 6.0), Vector2(-10.0, 1.0),
])
static var PIPER_TUNIC: PackedVector2Array = PaperBrush.smooth([
	Vector2(-13.0, -16.0), Vector2(-12.0, -46.0), Vector2(0.0, -58.0), Vector2(13.0, -48.0), Vector2(15.0, -20.0), Vector2(8.0, -10.0), Vector2(-4.0, -14.0),
])
static var QUEEN_GOWN: PackedVector2Array = PaperBrush.smooth([
	Vector2(-46.0, 6.0), Vector2(-30.0, -24.0), Vector2(-15.0, -52.0), Vector2(-20.0, -82.0), Vector2(0.0, -92.0), Vector2(20.0, -82.0), Vector2(15.0, -52.0), Vector2(32.0, -24.0), Vector2(52.0, 6.0), Vector2(30.0, 0.0), Vector2(12.0, 8.0), Vector2(-10.0, 0.0), Vector2(-28.0, 8.0),
])


## Returns an empty Callable for figures that are drawn elsewhere.
static func painter_for(enemy: LaneBattle.Enemy, time: float, action: float, stride: float) -> Callable:
	match enemy.kind:
		LaneBattle.EnemyKind.MIRROR_KNIGHT:
			return _paint_knight.bind(time, action, stride, enemy.mirror)
		LaneBattle.EnemyKind.DROUGHT_GARDENER:
			return _paint_gardener.bind(time, stride, enemy.ability_timer)
		LaneBattle.EnemyKind.TWIN_SHADE:
			return _paint_shade.bind(time, action, enemy.twin_timer)
		LaneBattle.EnemyKind.FOG_BEARER:
			return _paint_fog_bearer.bind(time, stride)
		LaneBattle.EnemyKind.BONE_STITCHER:
			return _paint_stitcher.bind(time, stride)
		LaneBattle.EnemyKind.BONE_PIPER:
			return _paint_piper.bind(time, stride)
		LaneBattle.EnemyKind.DROUGHT_QUEEN:
			return _paint_queen.bind(time, action, enemy.ability_timer)
	return Callable()


static func _paint_legs(brush: PaperBrush, stride: float, hip: Vector2, width: float, color: Color) -> void:
	for side: float in [1.0, -1.0]:
		var swing: float = sin(stride) * side
		var foot: Vector2 = Vector2(hip.x - swing * 11.0, 4.0 - maxf(cos(stride) * side, 0.0) * 5.0)
		brush.stroke([hip, Vector2(hip.x - 3.0 - swing * 5.0, hip.y * 0.5), foot, foot + Vector2(-6.0, 0.0)], width, color.darkened(0.2 if side > 0.0 else 0.0))


## Rusty armour behind a tall silver mirror that cracks with each shot.
static func _paint_knight(brush: PaperBrush, time: float, action: float, stride: float, mirror: int) -> void:
	var steel: Color = Palette.FUR.lerp(Palette.WATER, 0.2)
	_paint_legs(brush, stride, Vector2(2.0, -20.0), 7.0, steel.darkened(0.15))
	brush.paper(KNIGHT_ARMOUR, steel)
	brush.detail_stroke([Vector2(-12.0, -36.0), Vector2(16.0, -34.0)], 2.0, steel.darkened(0.4))
	brush.part(Vector2(-1.0, -66.0), sin(stride * 0.5) * 0.06)
	brush.paper(KNIGHT_HELMET, steel.lightened(0.12))
	brush.detail_stroke([Vector2(-11.0, -4.0), Vector2(4.0, -3.0)], 4.0, Palette.GROUND)
	brush.detail_dot(Vector2(-5.0, -4.0), 1.8, Palette.WATER.lightened(0.5))
	brush.stroke([Vector2(4.0, -20.0), Vector2(16.0, -30.0), Vector2(24.0, -24.0)], 4.0, Palette.BERRY.darkened(0.2))
	brush.part(Vector2(-25.0 - absf(sin(time * 6.0)) * 6.0 * action, -36.0), 0.06)
	var glass: Color = Palette.WATER.lightened(0.45) if mirror > 0 else Palette.GROUND.lightened(0.15)
	brush.dot(Vector2.ZERO, 21.0, Palette.AMBER.darkened(0.45))
	brush.dot(Vector2.ZERO, 16.5, glass)
	if mirror > 0:
		var glint: float = fposmod(time * 0.6, 1.0) * 24.0 - 12.0
		brush.detail_stroke([Vector2(glint - 5.0, 8.0), Vector2(glint + 3.0, -8.0)], 3.0, Color(1.0, 1.0, 1.0, 0.75))
	for crack: int in range(LaneBattle.MIRROR_STRENGTH - mirror):
		var turn: Vector2 = Vector2.from_angle(crack * 2.1 + 0.5)
		brush.detail_stroke([Vector2.ZERO, turn * 8.0 + Vector2(2.0, -1.0), turn * 16.0], 2.0, Palette.GROUND.lightened(0.05) if mirror > 0 else Palette.FUR)


## He tips his can and nothing but dust runs out.
static func _paint_gardener(brush: PaperBrush, time: float, stride: float, ability_timer: float) -> void:
	var charge: float = clampf(ability_timer / LaneBattle.GARDENER_INTERVAL, 0.0, 1.0)
	brush.part(Vector2.ZERO, sin(stride) * 0.04)
	brush.paper(GARDENER_COAT, Palette.ROOT.lerp(Palette.MOSS, 0.4).darkened(0.1))
	brush.detail_stroke([Vector2(-9.0, -20.0), Vector2(16.0, -18.0)], 3.0, Palette.BARK)
	brush.part(Vector2(0.0, -66.0), sin(stride) * 0.06)
	brush.paper(EnemyFigure.SKULL, Palette.BONE)
	brush.detail_dot(Vector2(-5.0, -3.0), 2.8, Palette.GROUND)
	brush.part(Vector2(1.0, -75.0), -0.08)
	brush.paper(STRAW_HAT, Palette.AMBER.darkened(0.25))
	brush.detail_stroke([Vector2(-7.0, -5.0), Vector2(9.0, -5.0)], 3.0, Palette.BERRY.darkened(0.2))
	brush.part()
	var hand: Vector2 = Vector2(-22.0, -40.0)
	brush.stroke([Vector2(3.0, -46.0), hand], 6.0, Palette.ROOT.lerp(Palette.MOSS, 0.4))
	brush.part(hand, -0.7 * charge)
	brush.stroke([Vector2(-4.0, 9.0), Vector2(-21.0, -1.0)], 4.0, Palette.FUR)
	brush.stroke([Vector2(-5.0, 9.0), Vector2(8.0, 9.0)], 15.0, Palette.FUR.lightened(0.1))
	brush.part()
	for grain: int in range(6):
		var fall: float = fposmod(time * 1.4 + grain / 6.0, 1.0)
		brush.detail_dot(Vector2(-44.0 - (grain % 3) * 3.0, -34.0 + fall * 36.0), 2.2, Color(Palette.AMBER.darkened(0.1), charge * (1.0 - fall)))


## Half transparent. While calling the lost twin it beats like a heart.
static func _paint_shade(brush: PaperBrush, time: float, action: float, twin_timer: float) -> void:
	var call: float = clampf(twin_timer / LaneBattle.TWIN_RETURN_TIME, 0.0, 1.0)
	var veil: Color = Palette.VIOLET.darkened(0.45 - 0.35 * absf(sin(time * 5.0)) * call)
	var wave: float = sin(time * 3.2)
	brush.part(Vector2(wave * 2.0, -4.0), wave * 0.05)
	brush.paper(SHADE, Color(veil, 0.9))
	brush.detail_stroke([Vector2(7.0, -62.0), Vector2(9.0, -36.0), Vector2(6.0, -10.0)], 2.0, Color(Palette.PALE, 0.35))
	brush.stroke([Vector2(-6.0, -46.0), Vector2(-20.0, -44.0), Vector2(-30.0, -50.0 + sin(time * 9.0) * 8.0 * action)], 4.0, veil)
	brush.eye(Vector2(-7.0, -56.0), 3.0, Palette.PALE, time)
	brush.eye(Vector2(2.0, -57.0), 3.0, Palette.PALE, time)
	if call > 0.0:
		brush.detail_dot(Vector2(0.0, -34.0), 4.0 + 5.0 * call, Color(Palette.VIOLET.lightened(0.5), 0.9))


## Swings a censer. The fog itself is drawn by the field.
static func _paint_fog_bearer(brush: PaperBrush, time: float, stride: float) -> void:
	var cloth: Color = Palette.MIST.lerp(Palette.PALE, 0.25)
	brush.part(Vector2.ZERO, sin(stride) * 0.04)
	brush.paper(FOG_CLOAK, cloth)
	for fold: float in [-12.0, 2.0, 16.0]:
		brush.detail_stroke([Vector2(fold * 0.3, -40.0), Vector2(fold, -3.0)], 2.0, cloth.darkened(0.25))
	brush.dot(Vector2(-3.0, -56.0), 9.0, Palette.GROUND)
	brush.detail_dot(Vector2(-7.0, -57.0), 1.8, Palette.PALE)
	brush.detail_dot(Vector2(-1.0, -57.0), 1.8, Palette.PALE)
	var hand: Vector2 = Vector2(-25.0, -50.0)
	brush.stroke([Vector2(0.0, -44.0), hand], 6.0, cloth.lightened(0.1))
	brush.part(hand, sin(time * 2.4) * 0.5)
	brush.stroke([Vector2.ZERO, Vector2(0.0, 22.0)], 1.8, Palette.BONE)
	brush.dot(Vector2(0.0, 28.0), 8.0, Palette.AMBER.darkened(0.45))
	brush.detail_dot(Vector2(0.0, 27.0), 3.0, Palette.PALE)


## Wields a needle as long as her arm. A thread trails behind it.
static func _paint_stitcher(brush: PaperBrush, time: float, stride: float) -> void:
	var cloth: Color = Palette.GOWN.lerp(Palette.ROBE, 0.5)
	brush.part(Vector2.ZERO, sin(stride) * 0.04)
	brush.paper(STITCHER_GOWN, cloth)
	for patch: Vector3 in [Vector3(-8.0, -16.0, 0.0), Vector3(8.0, -30.0, 1.0), Vector3(12.0, -9.0, 2.0)]:
		var tint: Color = [Palette.MUSHROOM, Palette.WATER, Palette.THORN][int(patch.z)]
		brush.detail_stroke([Vector2(patch.x - 5.0, patch.y), Vector2(patch.x + 5.0, patch.y)], 9.0, tint.darkened(0.25))
		brush.detail_stroke([Vector2(patch.x - 7.0, patch.y - 5.0), Vector2(patch.x + 7.0, patch.y - 5.0)], 1.5, Palette.BONE)
	brush.part(Vector2(0.0, -67.0), sin(stride) * 0.05)
	brush.paper(EnemyFigure.SKULL, Palette.BONE)
	brush.dot(Vector2(8.0, -11.0), 7.0, Palette.FUR)
	brush.detail_dot(Vector2(-5.0, -3.0), 3.0, Palette.GROUND)
	brush.detail_stroke([Vector2(-8.0, 3.0), Vector2(4.0, 3.0)], 1.8, Palette.BERRY)
	brush.part()
	var stitch: float = sin(time * 4.0)
	var hand: Vector2 = Vector2(-21.0, -46.0 + stitch * 7.0)
	brush.stroke([Vector2(2.0, -46.0), hand], 5.0, cloth.lightened(0.12))
	brush.stroke([hand + Vector2(8.0, 8.0), hand + Vector2(-19.0, -17.0)], 2.8, Palette.PALE)
	brush.detail_stroke([hand + Vector2(8.0, 8.0), hand + Vector2(16.0, 24.0 - stitch * 5.0), hand + Vector2(4.0, 36.0)], 1.6, Palette.BERRY)


## Dances on thin legs and plays a flute made of bone.
static func _paint_piper(brush: PaperBrush, time: float, stride: float) -> void:
	var hop: float = absf(sin(time * 5.0)) * 5.0
	_paint_legs(brush, stride * 1.3, Vector2(1.0, -20.0 - hop), 4.5, Palette.BONE)
	brush.part(Vector2(0.0, -hop), sin(time * 5.0) * 0.07)
	brush.paper(PIPER_TUNIC, Palette.MUSHROOM.darkened(0.25))
	for button: float in [-24.0, -33.0, -42.0]:
		brush.detail_dot(Vector2(-4.0, button), 2.0, Palette.AMBER)
	brush.part(Vector2(0.0, -65.0 - hop), sin(time * 5.0) * 0.12)
	brush.paper(EnemyFigure.SKULL, Palette.BONE)
	brush.detail_dot(Vector2(-4.0, -4.0), 2.8, Palette.GROUND)
	brush.stroke([Vector2(-9.0, -10.0), Vector2(4.0, -15.0), Vector2(16.0, -12.0)], 6.0, Palette.THORN.darkened(0.3))
	brush.stroke([Vector2(11.0, -13.0), Vector2(20.0, -27.0)], 3.0, Palette.BERRY)
	brush.stroke([Vector2(-9.0, 3.0), Vector2(-31.0, 9.0)], 4.0, Palette.PALE)
	brush.part(Vector2(0.0, -hop))
	brush.stroke([Vector2(4.0, -46.0), Vector2(-9.0, -44.0), Vector2(-16.0, -58.0)], 3.8, Palette.BONE.darkened(0.12))
	for note: int in range(3):
		var rise: float = fposmod(time * 0.7 + note / 3.0, 1.0)
		var place: Vector2 = Vector2(-36.0 - rise * 12.0 + sin(time * 3.0 + note) * 4.0, -62.0 - rise * 30.0)
		var ink: Color = Color(Palette.AMBER.lightened(0.2), 1.0 - rise)
		brush.detail_dot(place, 3.4, ink)
		brush.detail_stroke([place + Vector2(3.0, 0.0), place + Vector2(3.0, -11.0), place + Vector2(8.0, -8.0)], 1.8, ink)


## Crowned with dead branches, her gown is cracked like dry clay.
static func _paint_queen(brush: PaperBrush, time: float, action: float, ability_timer: float) -> void:
	var charge: float = clampf(ability_timer / LaneBattle.QUEEN_INTERVAL, 0.0, 1.0)
	var clay: Color = Palette.ROOT.lerp(Palette.AMBER, 0.3).darkened(0.12)
	var sway: float = sin(time * 1.2)
	if not brush.is_shadow:
		brush.dot(Vector2(0.0, -54.0), 60.0, Color(Palette.AMBER, 0.07 + 0.12 * charge))
	brush.part(Vector2.ZERO, sway * 0.02)
	brush.paper(QUEEN_GOWN, clay)
	for crack: Array in [
		[Vector2(-26.0, -8.0), Vector2(-14.0, -20.0), Vector2(-16.0, -36.0)],
		[Vector2(4.0, 0.0), Vector2(8.0, -18.0), Vector2(-2.0, -34.0), Vector2(4.0, -52.0)],
		[Vector2(34.0, -6.0), Vector2(22.0, -18.0), Vector2(20.0, -32.0)],
	]:
		brush.detail_stroke(PackedVector2Array(crack), 2.5, clay.darkened(0.5).lerp(Palette.AMBER, charge * 0.8))
	for side: float in [-1.0, 1.0]:
		var hand: Vector2 = Vector2(side * 34.0 - 6.0, -74.0 - charge * 20.0 + sin(time * 5.0) * 8.0 * action)
		brush.stroke([Vector2(side * 14.0, -78.0), Vector2(side * 28.0, -66.0), hand], 6.0, clay.lightened(0.15))
		for finger: float in [-0.5, 0.0, 0.5]:
			brush.stroke([hand, hand + Vector2(sin(finger + side * 0.3), -cos(finger)) * 13.0], 2.2, Palette.BONE)
	brush.part(Vector2(-1.0, -102.0), sway * 0.05)
	for branch: int in range(5):
		var angle: float = -1.0 + branch * 0.5
		var tip: Vector2 = Vector2(sin(angle), -cos(angle)) * 36.0
		brush.stroke([Vector2(0.0, -6.0), tip * 0.6 + Vector2(sin(branch * 2.0) * 3.0, 0.0), tip], 3.5, Palette.BARK.lightened(0.25))
		brush.stroke([tip * 0.65, tip * 0.8 + Vector2(6.0, -3.0)], 2.2, Palette.BARK.lightened(0.25))
	brush.dot(Vector2.ZERO, 13.0, Palette.BONE.lerp(Palette.AMBER, 0.2))
	brush.detail_stroke([Vector2(2.0, -12.0), Vector2(5.0, -3.0), Vector2(2.0, 4.0)], 1.8, clay.darkened(0.4))
	brush.eye(Vector2(-7.0, 0.0), 2.8, Palette.BERRY, time)
	brush.eye(Vector2(1.0, 0.0), 2.8, Palette.BERRY, time)
	brush.detail_stroke([Vector2(-8.0, 7.0), Vector2(0.0, 6.0)], 2.0, Palette.GROUND)
