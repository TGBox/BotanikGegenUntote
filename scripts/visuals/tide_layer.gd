class_name TideLayer
extends RefCounted

## Draws the sea on the battle field: the tide, waves, nets, venom and the beam
## of the lighthouse.

const SHEET: Texture2D = preload("res://assets/sprites/figures/tide_layer.svg")

const PARTS: Dictionary = {
	&"crest": [Rect2(2, 2, 120, 93), Vector2(57, 80), Vector2(0, 8)],
	&"net": [Rect2(125, 2, 88, 80), Vector2(44, 70), Vector2(0, 0)],
	&"venom": [Rect2(2, 98, 50, 50), Vector2(25, 25), Vector2(0, 0)],
	&"foam": [Rect2(55, 98, 48, 22), Vector2(25, 11), Vector2(0, 0)],
	&"star": [Rect2(106, 98, 22, 22), Vector2(11, 11), Vector2(0, 0)],
}

const DEEP: Color = Color("2f6f86")
const FOAM: Color = Color("e4f8fa")
## The water reaches past the last tile up to the gates.
const SHORE_END: float = 1280.0
const EDGE_STEPS: int = 8


## The water lies on the ground, below all figures.
static func draw_water(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	if battle.tide.edge >= Tide.LOW_EDGE and is_zero_approx(battle.tide.warning()):
		return
	for lane: int in range(LaneBattle.LANE_COUNT):
		var shore: float = _shore(battle, lane)
		if shore < SHORE_END:
			_draw_lane_water(canvas, lane, shore, time)
		if battle.tide.warning() > 0.0:
			_draw_warning(canvas, lane, battle.tide.warning(), time)


## A shallow film in front of the figures of one lane, so that they stand in
## the water and not on it.
static func draw_shallows(canvas: CanvasItem, battle: LaneBattle, lane: int, time: float) -> void:
	var shore: float = _shore(battle, lane) + 12.0
	if shore >= SHORE_END:
		return
	var bottom: float = _lane_top(lane) + BattleField.TILE_SIZE.y
	var surface: PackedVector2Array = PackedVector2Array()
	for step: int in range(13):
		var x: float = lerpf(shore, SHORE_END, step / 12.0)
		surface.append(Vector2(x, bottom - 19.0 + sin(x * 0.045 + time * 2.2 + lane) * 2.5))
	var body: PackedVector2Array = surface.duplicate()
	body.append(Vector2(SHORE_END, bottom))
	body.append(Vector2(shore, bottom))
	canvas.draw_colored_polygon(body, Color(Palette.WATER, 0.42))
	canvas.draw_polyline(surface, Color(FOAM, 0.55), 2.0, true)


static func draw_surges(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	for surge: LaneBattle.Surge in battle.surges:
		var base: Vector2 = BattleField.ground_point(surge.lane, surge.position) + Vector2(0.0, 4.0)
		if surge.delay > 0.0:
			var threat: float = 1.0 - surge.delay / LaneBattle.SURGE_WARNING
			var strip: Rect2 = Rect2(BattleField.LANE_ORIGIN.x, _lane_top(surge.lane), BattleField.TILE_SIZE.x * LaneBattle.TILE_COUNT, BattleField.TILE_SIZE.y)
			canvas.draw_rect(strip, Color(Palette.WATER, 0.12 + 0.12 * absf(sin(time * 9.0))))
			_draw_crest(canvas, base + Vector2(30.0, 0.0), 0.3 + 0.7 * threat, time)
		else:
			_draw_crest(canvas, base, 1.0 + 0.05 * sin(time * 12.0), time)


## The beam falls from the lamp of the keeper onto the lane it blinds.
static func draw_beams(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	for keeper: LaneBattle.Enemy in battle.enemies:
		if keeper.kind != LaneBattle.EnemyKind.LIGHTHOUSE_KEEPER or keeper.daze_time > 0.0:
			continue
		var lamp: Vector2 = BattleField.ground_point(keeper.visible_lane, keeper.position) + Vector2(-8.0, -70.0)
		var near: Vector2 = BattleField.ground_point(keeper.beam_lane, keeper.position - 0.4)
		var far: Vector2 = BattleField.ground_point(keeper.beam_lane, maxf(keeper.position - LaneBattle.BEAM_RANGE, -0.5))
		# The light fades in while the lamp turns to another lane.
		var strength: float = smoothstep(0.0, 0.5, keeper.ability_timer) * (0.9 + 0.1 * sin(time * 7.0))
		var light: Color = Color("ffe9a0")
		var middle: Vector2 = (near + far) * 0.5
		canvas.draw_primitive(
			PackedVector2Array([lamp, far + Vector2(0.0, -34.0), far + Vector2(0.0, 12.0)]),
			PackedColorArray([Color(light, 0.42 * strength), Color(light, 0.05 * strength), Color(light, 0.05 * strength)]), PackedVector2Array()
		)
		canvas.draw_primitive(
			PackedVector2Array([lamp, far + Vector2(0.0, 12.0), near + Vector2(0.0, 12.0)]),
			PackedColorArray([Color(light, 0.42 * strength), Color(light, 0.05 * strength), Color(light, 0.1 * strength)]), PackedVector2Array()
		)
		SceneryArt.glow(canvas, middle + Vector2(0.0, -4.0), Vector2(absf(near.x - far.x) * 0.56, 40.0), Color(light, 0.5 * strength))


static func draw_net(canvas: CanvasItem, base: Vector2, time_left: float, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base + Vector2(0.0, 4.0), Vector2.ONE)
	# It drops from above and trembles while its catch struggles.
	var landed: float = clampf((LaneBattle.NET_TIME - time_left) / 0.18, 0.0, 1.0)
	brush.part(&"net", Transform2D(sin(time * 17.0) * 0.03, Vector2(1.0, 1.1) * lerpf(1.5, 1.0, landed), 0.0, Vector2(0.0, -60.0 * (1.0 - landed))), 0.0, landed)
	brush.finish()


static func draw_venom(canvas: CanvasItem, center: Vector2, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, center, Vector2.ONE)
	brush.part(&"venom", Transform2D(sin(time * 20.0) * 0.12, Vector2.ONE * (1.0 + 0.08 * sin(time * 27.0)), 0.0, Vector2.ZERO))
	brush.finish()


## Small flames on a figure that the venom still burns.
static func draw_burning(canvas: CanvasItem, base: Vector2, time: float) -> void:
	for flame: int in range(4):
		var rise: float = fposmod(time * 1.3 + flame * 0.25, 1.0)
		var place: Vector2 = base + Vector2(-18.0 + flame * 12.0 + sin(time * 5.0 + flame) * 3.0, -8.0 - rise * 46.0)
		SceneryArt.glow(canvas, place, Vector2(9.0, 13.0) * (1.2 - rise), Color(Color("ffc040").lerp(Color("ff5a20"), rise), 1.0 - rise))


## Stars circle around the head of a dazed enemy.
static func draw_daze(canvas: CanvasItem, head: Vector2, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, head, Vector2.ONE)
	for star: int in range(3):
		var turn: float = time * 4.0 + star * TAU / 3.0
		brush.part(&"star", Transform2D(turn, Vector2.ONE * (0.85 + 0.2 * sin(turn)), 0.0, Vector2(cos(turn) * 24.0, sin(turn) * 7.0)))
	brush.finish()


## Sticky threads between a sundew and its meal.
static func draw_threads(canvas: CanvasItem, from: Vector2, to: Vector2, time: float) -> void:
	for thread: int in range(4):
		var start: Vector2 = from + Vector2(6.0, -26.0 - thread * 11.0)
		var end: Vector2 = to + Vector2(-8.0, -14.0 - thread * 13.0)
		var points: PackedVector2Array = PackedVector2Array()
		for step: int in range(7):
			var share: float = step / 6.0
			points.append(start.lerp(end, share) + Vector2(0.0, sin(share * PI) * (7.0 + 2.0 * sin(time * 6.0 + thread))))
		canvas.draw_polyline(points, Color("8c2440"), 4.0, true)
		canvas.draw_polyline(points, Color("f08aa4"), 1.8, true)
		canvas.draw_circle(points[3], 3.0, Color("ffd0dc"), true, -1.0, true)


## Left edge of the water in a lane. A dam holds it back.
static func _shore(battle: LaneBattle, lane: int) -> float:
	var edge: float = battle.tide.edge
	for beaver: LaneBattle.Defender in battle.defenders:
		if beaver.kind == LaneBattle.DefenderKind.DAM_BEAVER and beaver.lane == lane:
			edge = maxf(edge, beaver.position + 0.35)
	return BattleField.LANE_ORIGIN.x + (edge + 0.5) * BattleField.TILE_SIZE.x


static func _lane_top(lane: int) -> float:
	return BattleField.LANE_ORIGIN.y + lane * BattleField.TILE_SIZE.y


static func _draw_lane_water(canvas: CanvasItem, lane: int, shore: float, time: float) -> void:
	var top: float = _lane_top(lane)
	var edge: PackedVector2Array = PackedVector2Array()
	for step: int in range(EDGE_STEPS + 1):
		var y: float = top + BattleField.TILE_SIZE.y * step / EDGE_STEPS
		edge.append(Vector2(minf(shore + sin(y * 0.06 + time * 1.8) * 6.0 + sin(y * 0.021 - time) * 5.0, SHORE_END), y))
	var body: PackedVector2Array = edge.duplicate()
	body.append(Vector2(SHORE_END + 12.0, top + BattleField.TILE_SIZE.y))
	body.append(Vector2(SHORE_END + 12.0, top))
	canvas.draw_colored_polygon(body, Color(DEEP, 0.62))
	canvas.draw_polyline(edge, Color(Palette.WATER.lightened(0.2), 0.5), 14.0, true)
	canvas.draw_polyline(edge, Color(FOAM, 0.85), 4.0, true)
	# Slow glints drift towards the forest.
	for glint: int in range(12):
		var x: float = SHORE_END - fposmod(glint * 171.0 + lane * 67.0 + time * (14.0 + glint % 3 * 5.0), 1080.0)
		if x < shore + 26.0:
			continue
		var y: float = top + 12.0 + fposmod(glint * 37.0 + lane * 23.0, 84.0)
		var width: float = 13.0 + 5.0 * sin(time * 1.4 + glint)
		canvas.draw_polyline(PackedVector2Array([Vector2(x - width, y), Vector2(x - width * 0.3, y - 2.5), Vector2(x + width * 0.4, y), Vector2(x + width, y - 2.0)]), Color(FOAM, 0.4), 2.0, true)


## Before the water rises, foam already licks at the edge of the field.
static func _draw_warning(canvas: CanvasItem, lane: int, strength: float, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, Vector2(BattleField.LANE_ORIGIN.x + BattleField.TILE_SIZE.x * LaneBattle.TILE_COUNT, _lane_top(lane)), Vector2.ONE)
	for patch: int in range(3):
		var lick: float = absf(sin(time * 2.6 + patch * 1.3 + lane))
		brush.part(&"foam", Transform2D(0.0, Vector2.ONE * (0.7 + 0.5 * strength), 0.0, Vector2(20.0 - lick * 46.0 * strength, 20.0 + patch * 32.0)), 0.0, strength * (0.4 + 0.6 * lick))
	brush.finish()


static func _draw_crest(canvas: CanvasItem, base: Vector2, height: float, time: float) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base, Vector2.ONE)
	brush.pose(&"crest", Transform2D.IDENTITY, sin(time * 8.0) * 0.03, Vector2.ZERO, Vector2(1.05, 1.15 * height))
	for patch: int in range(3):
		brush.part(&"foam", Transform2D(0.0, Vector2.ONE * (0.9 - patch * 0.2), 0.0, Vector2(62.0 + patch * 30.0 + sin(time * 9.0 + patch) * 4.0, 6.0)), 0.0, 0.8 - patch * 0.22)
	brush.finish()
