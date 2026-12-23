class_name BattleField
extends Node2D

## Draws a LaneBattle with placeholder shapes and reports tile clicks.

signal tile_clicked(tile: int)

const TILE_SIZE: Vector2 = Vector2(100.0, 140.0)
const LANE_ORIGIN: Vector2 = Vector2(210.0, 360.0)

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
const SOIL_COLOR: Color = Color("3a2b45")

var battle: LaneBattle = null
var selected_kind: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF

var _hovered_tile: int = -1


func _process(_delta: float) -> void:
	_hovered_tile = tile_from_point(get_local_mouse_position())
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return
	var local_event: InputEventMouseButton = make_input_local(button) as InputEventMouseButton
	var tile: int = tile_from_point(local_event.position)
	if tile >= 0:
		tile_clicked.emit(tile)


## Returns -1 for points outside the lane.
static func tile_from_point(point: Vector2) -> int:
	var lane: Rect2 = Rect2(LANE_ORIGIN, Vector2(TILE_SIZE.x * LaneBattle.TILE_COUNT, TILE_SIZE.y))
	if not lane.has_point(point):
		return -1
	return int((point.x - LANE_ORIGIN.x) / TILE_SIZE.x)


## Point on the ground line for a position measured in tiles.
static func ground_point(lane_position: float) -> Vector2:
	return LANE_ORIGIN + Vector2((lane_position + 0.5) * TILE_SIZE.x, TILE_SIZE.y - 24.0)


func _draw() -> void:
	if battle == null:
		return
	_draw_background()
	_draw_lane()
	_draw_heart_tree()
	_draw_crypt()
	for soil: LaneBattle.GraveSoil in battle.soils:
		_draw_soil(soil)
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.kind == LaneBattle.DefenderKind.THORN_WOLF:
			_draw_wolf(ground_point(defender.position), 1.0)
		else:
			_draw_spores(ground_point(defender.position), 1.0)
		var max_health: float = float(LaneBattle.DEFENDER_HEALTH[defender.kind])
		_draw_health(ground_point(defender.position), defender.health / max_health, THORN)
	for servant: LaneBattle.Servant in battle.servants:
		_draw_servant(servant)
		_draw_health(ground_point(servant.position) + Vector2(0.0, -34.0), servant.health / servant.max_health, VIOLET)


func _draw_background() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), SKY)
	draw_circle(Vector2(960.0, 170.0), 54.0, Color(AMBER, 0.35))
	for layer: int in range(3):
		var tint: Color = MIST.lerp(GROUND, layer * 0.4)
		for index: int in range(12):
			var x: float = index * 118.0 + layer * 43.0
			var height: float = 150.0 + float((index * 37 + layer * 61) % 90)
			var base: float = 330.0 + layer * 14.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 46.0, base), Vector2(x, base - height), Vector2(x + 46.0, base),
			]), tint)
	draw_rect(Rect2(0.0, 340.0, 1280.0, 380.0), GROUND)


func _draw_lane() -> void:
	for tile: int in range(LaneBattle.TILE_COUNT):
		var rect: Rect2 = Rect2(LANE_ORIGIN + Vector2(tile * TILE_SIZE.x, 0.0), TILE_SIZE)
		draw_rect(rect, FLOOR if tile % 2 == 0 else FLOOR_LIGHT)
	if _hovered_tile < 0:
		return
	var allowed: bool = battle.can_place(selected_kind, _hovered_tile)
	var origin: Vector2 = LANE_ORIGIN + Vector2(_hovered_tile * TILE_SIZE.x, 0.0)
	draw_rect(Rect2(origin, TILE_SIZE), Color(AMBER if allowed else Color.INDIAN_RED, 0.3))
	if selected_kind == LaneBattle.DefenderKind.SPORE_CIRCLE:
		_draw_spore_reach(_hovered_tile)
	if allowed:
		if selected_kind == LaneBattle.DefenderKind.THORN_WOLF:
			_draw_wolf(ground_point(_hovered_tile), 0.4)
		else:
			_draw_spores(ground_point(_hovered_tile), 0.4)


func _draw_spore_reach(tile: int) -> void:
	var first: int = maxi(tile - LaneBattle.SPORE_REACH, 0)
	var last: int = mini(tile + LaneBattle.SPORE_REACH, LaneBattle.TILE_COUNT - 1)
	var origin: Vector2 = LANE_ORIGIN + Vector2(first * TILE_SIZE.x, 0.0)
	draw_rect(Rect2(origin, Vector2((last - first + 1) * TILE_SIZE.x, TILE_SIZE.y)), MUSHROOM, false, 3.0)


func _draw_heart_tree() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(60.0, 510.0), Vector2(88.0, 400.0), Vector2(78.0, 270.0),
		Vector2(122.0, 270.0), Vector2(116.0, 400.0), Vector2(160.0, 510.0),
	]), BARK)
	for crown: Vector3 in [Vector3(60.0, 250.0, 52.0), Vector3(142.0, 246.0, 56.0), Vector3(100.0, 200.0, 62.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, MOSS)
	for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
		var alive: bool = ring < battle.life_rings
		draw_arc(Vector2(101.0, 390.0), 8.0 + ring * 8.0, 0.0, TAU, 32, AMBER if alive else Color(ASH, 0.2), 4.0)


func _draw_crypt() -> void:
	draw_circle(Vector2(1246.0, 420.0), 50.0, Color("2a2433"))
	draw_rect(Rect2(1196.0, 420.0, 100.0, 80.0), Color("2a2433"))
	draw_circle(Vector2(1246.0, 428.0), 32.0, Color(VIOLET, 0.55))
	draw_rect(Rect2(1214.0, 428.0, 64.0, 72.0), Color(VIOLET, 0.55))


func _draw_soil(soil: LaneBattle.GraveSoil) -> void:
	var base: Vector2 = ground_point(soil.tile) + Vector2(0.0, 12.0)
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
func _draw_servant(servant: LaneBattle.Servant) -> void:
	var base: Vector2 = ground_point(servant.position)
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


func _draw_health(base: Vector2, ratio: float, tint: Color) -> void:
	if ratio >= 1.0:
		return
	var origin: Vector2 = base + Vector2(-25.0, -76.0)
	draw_rect(Rect2(origin, Vector2(50.0, 5.0)), GROUND)
	draw_rect(Rect2(origin, Vector2(50.0 * clampf(ratio, 0.0, 1.0), 5.0)), tint)
