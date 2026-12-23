class_name BattleField
extends Node2D

## Draws a LaneBattle with placeholder shapes and reports tile clicks.

signal tile_clicked(lane: int, tile: int)

## Tile coordinates are stored as Vector2i(tile, lane).
const NO_TILE: Vector2i = Vector2i(-1, -1)
const FIGURE_SCALE: float = 0.85
const TILE_SIZE: Vector2 = Vector2(100.0, 104.0)
const LANE_ORIGIN: Vector2 = Vector2(210.0, 190.0)

const SKY: Color = Color("14201c")
const MIST: Color = Color("2b4038")
const GROUND: Color = Color("0c1411")
const MOSS: Color = Color("3c5a35")
const FLOOR: Color = Color("2a2a25")
const FLOOR_LIGHT: Color = Color("33322b")
const AMBER: Color = Color("f2b04a")
const BARK: Color = Color("1f1712")
const THORN: Color = Color("7fa556")
const MUSHROOM: Color = Color("d9794a")
const ASH: Color = Color("b9b5c4")
const VIOLET: Color = Color("7d5fb2")
const PALE: Color = Color("cfe3dc")
const BERRY: Color = Color("c2413c")
const SOIL_COLOR: Color = Color("3a2b45")

var battle: LaneBattle = null
var selected_kind: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF

var _hovered_tile: Vector2i = NO_TILE


func _process(_delta: float) -> void:
	_hovered_tile = tile_from_point(get_local_mouse_position())
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return
	var local_event: InputEventMouseButton = make_input_local(button) as InputEventMouseButton
	var tile: Vector2i = tile_from_point(local_event.position)
	if tile != NO_TILE:
		tile_clicked.emit(tile.y, tile.x)


## Returns NO_TILE for points outside the lanes.
static func tile_from_point(point: Vector2) -> Vector2i:
	var field_size: Vector2 = Vector2(TILE_SIZE.x * LaneBattle.TILE_COUNT, TILE_SIZE.y * LaneBattle.LANE_COUNT)
	if not Rect2(LANE_ORIGIN, field_size).has_point(point):
		return NO_TILE
	return Vector2i((point - LANE_ORIGIN) / TILE_SIZE)


## Point on the ground line for a lane and a position measured in tiles.
static func ground_point(lane: float, lane_position: float) -> Vector2:
	return LANE_ORIGIN + Vector2((lane_position + 0.5) * TILE_SIZE.x, (lane + 1.0) * TILE_SIZE.y - 14.0)


func _draw() -> void:
	if battle == null:
		return
	_draw_background()
	_draw_heart_tree()
	_draw_crypt()
	_draw_lanes()
	_draw_hover()
	for soil: LaneBattle.GraveSoil in battle.soils:
		_draw_soil(soil)
	for lane: int in range(LaneBattle.LANE_COUNT):
		_draw_lane_figures(lane)
	for owl: LaneBattle.GhostOwl in battle.owls:
		_draw_owl(ground_point(owl.lane, owl.position) + Vector2(0.0, -46.0))


## Lanes are drawn from back to front so that tall figures overlap correctly.
func _draw_lane_figures(lane: int) -> void:
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.lane != lane:
			continue
		var base: Vector2 = ground_point(lane, defender.position)
		_draw_defender(defender.kind, base, 1.0)
		_draw_health(base, defender.health / float(LaneBattle.DEFENDER_HEALTH[defender.kind]), THORN)
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane != lane:
			continue
		var base: Vector2 = ground_point(lane, enemy.position)
		if enemy.held_by != null:
			_draw_roots(ground_point(lane, enemy.held_by.position), base)
		_draw_enemy(enemy, base)
		_draw_health(base, enemy.health / enemy.max_health, VIOLET)


func _draw_defender(kind: LaneBattle.DefenderKind, base: Vector2, alpha: float) -> void:
	draw_set_transform(base, 0.0, Vector2.ONE * FIGURE_SCALE)
	match kind:
		LaneBattle.DefenderKind.THORN_WOLF:
			_draw_wolf(Vector2.ZERO, alpha)
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			_draw_spores(Vector2.ZERO, alpha)
		LaneBattle.DefenderKind.OLD_YEW:
			_draw_yew(alpha)
		LaneBattle.DefenderKind.OWL_WILLOW:
			_draw_willow(alpha)
	draw_set_transform(Vector2.ZERO)


func _draw_enemy(enemy: LaneBattle.Enemy, base: Vector2) -> void:
	draw_set_transform(base, 0.0, Vector2.ONE * FIGURE_SCALE)
	match enemy.kind:
		LaneBattle.EnemyKind.BONE_SERVANT:
			_draw_servant(enemy)
		LaneBattle.EnemyKind.BELL_RINGER:
			_draw_ringer(enemy)
		LaneBattle.EnemyKind.GRAVE_LADY:
			_draw_lady(enemy)
	draw_set_transform(Vector2.ZERO)


func _draw_background() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), SKY)
	draw_circle(Vector2(1130.0, 130.0), 34.0, Color(AMBER, 0.35))
	for layer: int in range(3):
		var tint: Color = MIST.lerp(GROUND, layer * 0.4)
		for index: int in range(12):
			var x: float = index * 118.0 + layer * 43.0
			var height: float = 60.0 + float((index * 37 + layer * 61) % 50)
			var base: float = 190.0 + layer * 8.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 46.0, base), Vector2(x, base - height), Vector2(x + 46.0, base),
			]), tint)
	draw_rect(Rect2(0.0, 190.0, 1280.0, 530.0), GROUND)


func _draw_lanes() -> void:
	for lane: int in range(LaneBattle.LANE_COUNT):
		for tile: int in range(LaneBattle.TILE_COUNT):
			var rect: Rect2 = Rect2(LANE_ORIGIN + Vector2(tile, lane) * TILE_SIZE, TILE_SIZE)
			draw_rect(rect, FLOOR if (tile + lane) % 2 == 0 else FLOOR_LIGHT)


func _draw_hover() -> void:
	if _hovered_tile == NO_TILE:
		return
	var allowed: bool = battle.can_place(selected_kind, _hovered_tile.y, _hovered_tile.x)
	var tint: Color = AMBER if allowed else BERRY
	draw_rect(Rect2(LANE_ORIGIN + Vector2(_hovered_tile) * TILE_SIZE, TILE_SIZE), Color(tint, 0.3))
	match selected_kind:
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			_draw_reach(LaneBattle.SPORE_LANE_REACH, LaneBattle.SPORE_TILE_REACH)
		LaneBattle.DefenderKind.OWL_WILLOW:
			_draw_reach(LaneBattle.WILLOW_LANE_REACH, int(LaneBattle.WILLOW_RANGE))
		_:
			_draw_reach(0, 1)
	if allowed:
		_draw_defender(selected_kind, ground_point(_hovered_tile.y, _hovered_tile.x), 0.4)


func _draw_reach(lane_reach: int, tile_reach: int) -> void:
	var field: Rect2i = Rect2i(0, 0, LaneBattle.TILE_COUNT, LaneBattle.LANE_COUNT)
	var reach: Vector2i = Vector2i(tile_reach, lane_reach)
	var area: Rect2i = Rect2i(_hovered_tile - reach, reach * 2 + Vector2i.ONE).intersection(field)
	draw_rect(Rect2(LANE_ORIGIN + Vector2(area.position) * TILE_SIZE, Vector2(area.size) * TILE_SIZE), AMBER, false, 2.0)


func _draw_heart_tree() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(24.0, 606.0), Vector2(70.0, 480.0), Vector2(66.0, 290.0),
		Vector2(134.0, 290.0), Vector2(128.0, 480.0), Vector2(184.0, 606.0),
	]), BARK)
	for crown: Vector3 in [Vector3(56.0, 260.0, 54.0), Vector3(146.0, 256.0, 58.0), Vector3(100.0, 200.0, 66.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, MOSS)
	for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
		var alive: bool = ring < battle.life_rings
		draw_arc(Vector2(99.0, 410.0), 9.0 + ring * 9.0, 0.0, TAU, 32, AMBER if alive else Color(ASH, 0.2), 5.0)


## One glowing gate per lane.
func _draw_crypt() -> void:
	for lane: int in range(LaneBattle.LANE_COUNT):
		var top: float = LANE_ORIGIN.y + lane * TILE_SIZE.y
		draw_rect(Rect2(1210.0, top, 70.0, TILE_SIZE.y), Color("2a2433"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(1222.0, top + 96.0), Vector2(1222.0, top + 40.0), Vector2(1248.0, top + 12.0),
			Vector2(1274.0, top + 40.0), Vector2(1274.0, top + 96.0),
		]), VIOLET.darkened(0.3))


func _draw_soil(soil: LaneBattle.GraveSoil) -> void:
	var base: Vector2 = ground_point(soil.lane, soil.tile) + Vector2(0.0, 6.0)
	var danger: float = clampf(soil.age / LaneBattle.SOIL_RISE_TIME, 0.0, 1.0)
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-34.0, 6.0), base + Vector2(-16.0, -12.0), base + Vector2(4.0, -16.0),
		base + Vector2(20.0, -9.0), base + Vector2(34.0, 6.0),
	]), SOIL_COLOR.lerp(VIOLET, danger))
	if soil.compost_progress > 0.0:
		draw_arc(base, 24.0, -PI / 2.0, -PI / 2.0 + TAU * soil.compost_progress, 24, AMBER, 4.0)


## Bramble wolf: a low, spiky silhouette with one amber eye.
func _draw_wolf(base: Vector2, alpha: float) -> void:
	var body: Color = Color(THORN.darkened(0.15), alpha)
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-36.0, -26.0), base + Vector2(-24.0, -46.0), base + Vector2(-14.0, -34.0),
		base + Vector2(-4.0, -52.0), base + Vector2(6.0, -38.0), base + Vector2(18.0, -58.0),
		base + Vector2(24.0, -44.0), base + Vector2(44.0, -32.0), base + Vector2(24.0, -22.0),
		base + Vector2(-28.0, -16.0),
	]), body)
	for leg: float in [-24.0, -12.0, 10.0, 20.0]:
		draw_line(base + Vector2(leg, -22.0), base + Vector2(leg - 3.0, 4.0), body, 6.0)
	draw_polyline(PackedVector2Array([
		base + Vector2(-34.0, -28.0), base + Vector2(-50.0, -40.0), base + Vector2(-46.0, -54.0),
	]), Color(THORN, alpha), 5.0)
	draw_circle(base + Vector2(26.0, -38.0), 3.5, Color(AMBER, alpha))


## Ring of small mushrooms around a glowing centre.
func _draw_spores(base: Vector2, alpha: float) -> void:
	draw_circle(base + Vector2(0.0, -8.0), 26.0, Color(AMBER, 0.15 * alpha))
	for cap: Vector3 in [Vector3(-26.0, -20.0, 11.0), Vector3(0.0, -34.0, 14.0), Vector3(25.0, -18.0, 12.0), Vector3(-6.0, -8.0, 9.0)]:
		var top: Vector2 = base + Vector2(cap.x, cap.y)
		draw_line(top, Vector2(top.x, base.y + 4.0), Color(ASH, alpha), 5.0)
		draw_colored_polygon(PackedVector2Array([
			top + Vector2(-cap.z, 2.0), top + Vector2(-cap.z * 0.6, -cap.z * 0.7),
			top + Vector2(cap.z * 0.6, -cap.z * 0.7), top + Vector2(cap.z, 2.0),
		]), Color(MUSHROOM, alpha))


## Bone servant: a stooped skeleton under a torn hood.
func _draw_servant(servant: LaneBattle.Enemy) -> void:
	var base: Vector2 = Vector2.ZERO
	var bone: Color = ASH if servant.leaves_soil else ASH.lerp(VIOLET, 0.5)
	var sway: float = sin(servant.position * 14.0) * 5.0
	draw_line(base + Vector2(4.0, -34.0), base + Vector2(-8.0 + sway, 4.0), bone, 5.0)
	draw_line(base + Vector2(4.0, -34.0), base + Vector2(12.0 - sway, 4.0), bone, 5.0)
	draw_line(base + Vector2(4.0, -34.0), base + Vector2(-4.0, -68.0), bone, 6.0)
	for rib: int in range(3):
		draw_line(base + Vector2(-12.0, -46.0 - rib * 7.0), base + Vector2(10.0, -44.0 - rib * 7.0), bone, 3.0)
	draw_line(base + Vector2(-4.0, -62.0), base + Vector2(-28.0, -48.0 + sway), bone, 4.0)
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-26.0, -70.0), base + Vector2(-10.0, -98.0), base + Vector2(18.0, -72.0), base + Vector2(8.0, -58.0),
	]), VIOLET.darkened(0.45))
	draw_circle(base + Vector2(-12.0, -74.0), 10.0, bone)
	draw_circle(base + Vector2(-16.0, -75.0), 2.5, GROUND)


## Bell ringer: a hunched monk who carries a heavy bell in front of him.
func _draw_ringer(ringer: LaneBattle.Enemy) -> void:
	var robe: Color = Color("4b4a63")
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18.0, 4.0), Vector2(-12.0, -60.0), Vector2(6.0, -84.0), Vector2(24.0, -58.0), Vector2(28.0, 4.0),
	]), robe)
	draw_circle(Vector2(-4.0, -66.0), 8.0, ASH)
	draw_circle(Vector2(-8.0, -67.0), 2.0, GROUND)
	draw_line(Vector2(4.0, -46.0), Vector2(-30.0, -56.0), robe.lightened(0.2), 6.0)
	# The bell swings harder shortly before it rings.
	var charge: float = ringer.bell_timer / LaneBattle.BELL_INTERVAL
	var swing: float = sin(ringer.bell_timer * 9.0) * 8.0 * charge
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34.0, -54.0), Vector2(-26.0, -54.0), Vector2(-18.0 + swing, -30.0), Vector2(-44.0 + swing, -30.0),
	]), AMBER.darkened(0.25))
	draw_circle(Vector2(-31.0 + swing * 1.3, -27.0), 4.0, AMBER)
	if ringer.bell_timer < 0.6:
		draw_arc(Vector2(-31.0, -40.0), 20.0 + ringer.bell_timer * 60.0, 0.0, TAU, 32, Color(AMBER, 0.6 - ringer.bell_timer), 3.0)


## Grave lady: a tall veiled figure wearing a crown of bones.
func _draw_lady(lady: LaneBattle.Enemy) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-32.0, 4.0), Vector2(-10.0, -56.0), Vector2(-12.0, -80.0), Vector2(12.0, -80.0),
		Vector2(12.0, -56.0), Vector2(36.0, 4.0),
	]), Color("5a2f52"))
	draw_circle(Vector2(-1.0, -86.0), 11.0, PALE)
	draw_circle(Vector2(-5.0, -87.0), 2.0, BERRY)
	for spike: float in [-10.0, -3.0, 4.0, 11.0]:
		draw_line(Vector2(spike, -94.0), Vector2(spike * 1.4, -108.0), ASH, 3.0)
	draw_line(Vector2(-8.0, -62.0), Vector2(-34.0, -50.0), PALE, 4.0)
	if lady.shield > 0.0:
		var strength: float = clampf(lady.shield / (3.0 * LaneBattle.LADY_SHIELD_PER_SOIL), 0.3, 1.0)
		draw_arc(Vector2(0.0, -48.0), 58.0, PI * 0.6, PI * 1.4, 24, Color(VIOLET.lightened(0.3), strength), 6.0)


## Old yew: a broad, twisted trunk with needles and red berries.
func _draw_yew(alpha: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-32.0, 4.0), Vector2(-14.0, -22.0), Vector2(-18.0, -60.0), Vector2(16.0, -60.0),
		Vector2(12.0, -22.0), Vector2(34.0, 4.0),
	]), Color(Color("6b4a35"), alpha))
	for crown: Vector3 in [Vector3(-22.0, -64.0, 17.0), Vector3(20.0, -66.0, 18.0), Vector3(-2.0, -80.0, 19.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, Color(MOSS.lightened(0.05), alpha))
	for berry: Vector2 in [Vector2(-26.0, -60.0), Vector2(-6.0, -84.0), Vector2(14.0, -70.0), Vector2(28.0, -60.0)]:
		draw_circle(berry, 3.0, Color(BERRY, alpha))
	draw_line(Vector2(-7.0, -40.0), Vector2(-2.0, -37.0), Color(AMBER, alpha), 3.0)
	draw_line(Vector2(9.0, -40.0), Vector2(4.0, -37.0), Color(AMBER, alpha), 3.0)


## Owl willow: drooping branches with pale owl eyes between them.
func _draw_willow(alpha: float) -> void:
	draw_line(Vector2(0.0, 4.0), Vector2(4.0, -70.0), Color(Color("57483a"), alpha), 10.0)
	for branch: int in range(7):
		var x: float = -33.0 + branch * 11.0
		var length: float = 40.0 + float((branch * 17) % 20)
		draw_polyline(PackedVector2Array([
			Vector2(3.0, -84.0), Vector2(x, -74.0), Vector2(x * 1.15, -74.0 + length),
		]), Color(THORN.lerp(PALE, 0.35), alpha), 5.0)
	for eye: float in [-9.0, 9.0]:
		draw_circle(Vector2(eye + 3.0, -56.0), 6.0, Color(PALE, alpha))
		draw_circle(Vector2(eye + 3.0, -56.0), 2.5, Color(GROUND, alpha))


func _draw_owl(center: Vector2) -> void:
	draw_circle(center, 15.0, Color(PALE, 0.15))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-20.0, -10.0), center + Vector2(0.0, -2.0), center + Vector2(20.0, -10.0),
		center + Vector2(7.0, 8.0), center + Vector2(-7.0, 8.0),
	]), PALE)
	draw_circle(center + Vector2(4.0, 0.0), 2.0, GROUND)


func _draw_roots(from: Vector2, to: Vector2) -> void:
	draw_line(from, to, Color("8a6244"), 5.0)
	draw_arc(to + Vector2(0.0, -6.0), 14.0, 0.0, TAU, 16, Color("8a6244"), 4.0)


func _draw_health(base: Vector2, ratio: float, tint: Color) -> void:
	if ratio >= 1.0:
		return
	var origin: Vector2 = base + Vector2(-25.0, 6.0)
	draw_rect(Rect2(origin, Vector2(50.0, 5.0)), GROUND)
	draw_rect(Rect2(origin, Vector2(50.0 * clampf(ratio, 0.0, 1.0), 5.0)), tint)
