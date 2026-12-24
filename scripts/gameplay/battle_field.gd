class_name BattleField
extends Node2D

## Draws the moving parts of a LaneBattle and reports tile clicks.

signal tile_clicked(lane: int, tile: int)
signal tile_dug(lane: int, tile: int)

## Tile coordinates are stored as Vector2i(tile, lane).
const NO_TILE: Vector2i = Vector2i(-1, -1)
const FIGURE_SCALE: float = 0.85
const HEAVY_SCALE: float = 1.2
const TILE_SIZE: Vector2 = Vector2(100.0, 104.0)
const LANE_ORIGIN: Vector2 = Vector2(210.0, 190.0)

## Crowns of the heart tree as x, y and scale.
const HEART_CROWNS: Array[Vector3] = [Vector3(-44.0, -338.0, 0.95), Vector3(46.0, -342.0, 0.95), Vector3(0.0, -400.0, 1.1)]

static var HEART_TRUNK: PackedVector2Array = PaperBrush.smooth([
	Vector2(-88.0, 6.0), Vector2(-44.0, -40.0), Vector2(-32.0, -150.0), Vector2(-40.0, -318.0),
	Vector2(0.0, -300.0), Vector2(40.0, -318.0), Vector2(32.0, -150.0), Vector2(46.0, -40.0),
	Vector2(90.0, 6.0), Vector2(30.0, -6.0), Vector2(0.0, 8.0), Vector2(-30.0, -6.0),
])
static var HEART_LEAVES: PackedVector2Array = PaperBrush.smooth([
	Vector2(-54.0, 6.0), Vector2(-46.0, -30.0), Vector2(-14.0, -50.0), Vector2(24.0, -48.0),
	Vector2(54.0, -20.0), Vector2(52.0, 18.0), Vector2(20.0, 36.0), Vector2(-24.0, 36.0),
])
static var MOUND: PackedVector2Array = PaperBrush.smooth([
	Vector2(-37.0, 7.0), Vector2(-26.0, -7.0), Vector2(-8.0, -17.0), Vector2(10.0, -15.0),
	Vector2(28.0, -6.0), Vector2(38.0, 7.0), Vector2(0.0, 11.0),
])
static var CLOD: PackedVector2Array = PaperBrush.smooth([
	Vector2(-11.0, 2.0), Vector2(-6.0, -10.0), Vector2(5.0, -9.0), Vector2(11.0, 0.0),
	Vector2(6.0, 10.0), Vector2(-5.0, 9.0),
])

var battle: LaneBattle = null
var selected_kind: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF

## Off while another layer takes the clicks.
var is_interactive: bool = true
var is_digging: bool = false

var _hovered_tile: Vector2i = NO_TILE
var _time: float = 0.0

@onready var _effects: BattleEffects = $Effects


func show_battle(new_battle: LaneBattle) -> void:
	battle = new_battle
	_effects.watch(new_battle)


func _process(delta: float) -> void:
	_time += delta
	_hovered_tile = tile_from_point(get_local_mouse_position())
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed or not is_interactive:
		return
	var local_event: InputEventMouseButton = make_input_local(button) as InputEventMouseButton
	var tile: Vector2i = tile_from_point(local_event.position)
	if tile == NO_TILE:
		return
	if button.button_index == MOUSE_BUTTON_LEFT:
		tile_clicked.emit(tile.y, tile.x)
	elif button.button_index == MOUSE_BUTTON_RIGHT:
		tile_dug.emit(tile.y, tile.x)


func hovered_defender() -> LaneBattle.Defender:
	return null if _hovered_tile == NO_TILE else battle.defender_at(_hovered_tile.y, _hovered_tile.x)


func hovered_enemy() -> LaneBattle.Enemy:
	if _hovered_tile == NO_TILE:
		return null
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane == _hovered_tile.y and roundi(enemy.position) == _hovered_tile.x:
			return enemy
	return null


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
	_draw_heart_tree()
	_draw_gate_glow()
	_draw_hover()
	_draw_ground()
	for soil: LaneBattle.GraveSoil in battle.soils:
		_draw_soil(soil)
	_draw_auras()
	for lane: int in range(LaneBattle.LANE_COUNT):
		_draw_lane_figures(lane)
	for projectile: LaneBattle.Projectile in battle.projectiles:
		var center: Vector2 = ground_point(projectile.lane, projectile.position) + Vector2(0.0, -46.0)
		if projectile.kind == LaneBattle.ProjectileKind.CHESTNUT:
			_draw_chestnut(center)
		elif projectile.kind == LaneBattle.ProjectileKind.CLOD:
			draw_set_transform(center, _time * 9.0)
			draw_colored_polygon(CLOD, Palette.SOIL.lightened(0.2))
			draw_circle(Vector2(-3.0, -3.0), 3.5, Palette.VIOLET)
			draw_set_transform(Vector2.ZERO)
		else:
			_draw_owl(center)
	_draw_air()


## Lanes are drawn from back to front so that tall figures overlap correctly.
func _draw_lane_figures(lane: int) -> void:
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.lane != lane:
			continue
		var base: Vector2 = ground_point(lane, defender.position)
		DefenderFigure.draw(
			self, defender.kind, base, _grown_scale(defender) * (1.0 + 0.08 * defender.growths), _time + defender.tile * 0.7 + lane * 1.3,
			_defender_action(defender), 1.0, _effects.hit_flash(defender)
		)
		_draw_health(base, defender.health / defender.max_health, Palette.THORN)
		if battle.can_regret(defender):
			_draw_regret(base + Vector2(34.0, -78.0), battle.regret_time_left(defender) / LaneBattle.REGRET_TIME)
		for seed_index: int in range(defender.seeds):
			draw_circle(base + Vector2(-12.0 + seed_index * 12.0, 12.0), 4.0, Palette.AMBER)
		if defender.resin > 0.0:
			draw_arc(base + Vector2(0.0, -36.0), 42.0, 0.0, TAU, 32, Color(Palette.AMBER, 0.25 + 0.5 * defender.resin / LaneBattle.RESIN_STRENGTH), 3.0, true)
		if defender.stun_time > 0.0:
			_draw_fright(base + Vector2(0.0, -88.0))
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane != lane:
			continue
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.trapped_time > 0.0:
			base.y += 16.0
		if enemy.held_by != null:
			_draw_roots(ground_point(lane, enemy.held_by.position), base)
		EnemyFigure.draw(
			self, enemy, base, _grown_scale(enemy) * (HEAVY_SCALE if LaneBattle.HEAVY_KINDS.has(enemy.kind) else 1.0), _time + enemy.position * 0.2,
			1.0 if _is_biting(enemy) else 0.0, _effects.hit_flash(enemy)
		)
		_draw_health(base, enemy.health / enemy.max_health, Palette.VIOLET)


## Marks a purchase that can still be taken back for its full price.
func _draw_regret(center: Vector2, share: float) -> void:
	draw_circle(center, 12.0, Color(Palette.GROUND, 0.8), true, -1.0, true)
	Glyph.draw(self, Glyph.Kind.UNDO, center, 6.5, Palette.PARCHMENT)
	draw_arc(center, 12.0, -PI / 2.0, -PI / 2.0 + TAU * share, 28, Palette.AMBER, 2.5, true)


## Webs, light and candle glow lie on the ground below all figures.
func _draw_auras() -> void:
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.stun_time > 0.0:
			continue
		var base: Vector2 = ground_point(defender.lane, defender.position)
		if defender.kind == LaneBattle.DefenderKind.WEAVER_SPIDER:
			_draw_web(defender)
		elif defender.kind == LaneBattle.DefenderKind.MOON_MOTH:
			for halo: int in range(4):
				_draw_glow(base, Vector2(LaneBattle.MOTH_RANGE * TILE_SIZE.x, 150.0) * (1.0 - halo * 0.2), Color(Palette.PALE, 0.035))
		elif defender.kind == LaneBattle.DefenderKind.BELL_TOAD:
			var age: float = LaneBattle.TOAD_INTERVAL - defender.shot_timer
			for ring: int in range(3):
				var radius: float = (age - ring * 0.15) * 420.0
				if age < 1.0 and radius > 0.0:
					draw_arc(base + Vector2(0.0, -28.0), radius, -0.18, 0.18, 12, Color(Palette.AMBER, 1.0 - age), 5.0, true)
	for enemy: LaneBattle.Enemy in battle.enemies:
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.kind == LaneBattle.EnemyKind.CANDLE_MONK:
			for halo: int in range(3):
				_draw_glow(base, Vector2(LaneBattle.CANDLE_RANGE * TILE_SIZE.x, 130.0) * (1.0 - halo * 0.25), Color(Palette.AMBER, 0.05 + 0.01 * sin(_time * 9.0)))
		elif battle.is_king_protected(enemy):
			for soil: LaneBattle.GraveSoil in battle.soils:
				var ground: Vector2 = ground_point(soil.lane, soil.tile)
				var pulse: float = 0.35 + 0.2 * sin(_time * 4.0 + soil.lane)
				draw_line(ground, base, Color(Palette.VIOLET, pulse), 4.0, true)


## Springs, withered tiles and pits belong to the ground.
func _draw_ground() -> void:
	for spring: Vector2i in battle.springs:
		var center: Vector2 = ground_point(spring.y, spring.x) + Vector2(0.0, -2.0)
		_draw_glow(center, Vector2(40.0, 15.0), Palette.WATER.darkened(0.35))
		for ring: int in range(2):
			var spread: float = fposmod(_time * 0.4 + ring * 0.5 + spring.x * 0.3, 1.0)
			_draw_glow(center, Vector2(38.0, 14.0) * spread, Color(Palette.WATER.lightened(0.3), 0.35 * (1.0 - spread)))
	for dry_tile: LaneBattle.WitheredTile in battle.withered:
		_draw_withered(dry_tile)
	for mole: LaneBattle.Defender in battle.defenders:
		if mole.kind == LaneBattle.DefenderKind.PIT_MOLE and mole.shot_timer <= 0.0:
			_draw_pit(ground_point(mole.lane, mole.tile + 1.0))
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.trapped_time > 0.0:
			_draw_pit(ground_point(enemy.lane, enemy.position))


func _draw_pit(center: Vector2) -> void:
	_draw_glow(center, Vector2(40.0, 15.0), Palette.ROOT.darkened(0.35))
	_draw_glow(center, Vector2(33.0, 11.0), Palette.GROUND.darkened(0.4))


func _draw_withered(dry_tile: LaneBattle.WitheredTile) -> void:
	var strength: float = 1.0 - dry_tile.revival
	var corner: Vector2 = LANE_ORIGIN + Vector2(dry_tile.tile, dry_tile.lane) * TILE_SIZE
	draw_rect(Rect2(corner, TILE_SIZE).grow(-3.0), Color(Palette.ROOT.lerp(Palette.AMBER, 0.25).darkened(0.35), 0.75 * strength))
	var middle: Vector2 = corner + TILE_SIZE * Vector2(0.45, 0.55)
	var ink: Color = Color(Palette.GROUND, 0.8 * strength)
	for crack: int in range(6):
		var direction: Vector2 = Vector2.from_angle(crack * TAU / 6.0 + dry_tile.tile * 0.7 + dry_tile.lane)
		var bend: Vector2 = middle + direction * 22.0
		var end: Vector2 = middle + direction.rotated(0.35) * 42.0
		draw_polyline([middle, bend, end], ink, 2.5, true)
		draw_line(bend, bend + direction.rotated(-0.9) * 16.0, ink, 1.8, true)


## Fog, swarms and the bond between twins float above all figures.
func _draw_air() -> void:
	for enemy: LaneBattle.Enemy in battle.enemies:
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.kind == LaneBattle.EnemyKind.FOG_BEARER:
			for puff: int in range(9):
				var angle: float = puff * TAU / 9.0 + _time * 0.15
				var place: Vector2 = Vector2.from_angle(angle) * Vector2(105.0, 75.0) * (0.55 + 0.4 * absf(sin(puff * 2.3)))
				for layer: int in range(4):
					draw_circle(base + place + Vector2(0.0, -30.0), 24.0 + layer * 12.0 + 6.0 * sin(_time + puff), Color(Palette.PALE.darkened(0.2), 0.045))
		elif enemy.kind == LaneBattle.EnemyKind.DROUGHT_QUEEN:
			for dry_tile: LaneBattle.WitheredTile in battle.withered:
				var rise: float = fposmod(_time * 0.5 + dry_tile.tile * 0.37 + dry_tile.lane * 0.21, 1.0)
				draw_circle(ground_point(dry_tile.lane, dry_tile.tile).lerp(base + Vector2(0.0, -50.0), rise), 3.5, Color(Palette.AMBER, 1.0 - rise * 0.6))
		elif enemy.kind == LaneBattle.EnemyKind.TWIN_SHADE and enemy.twin != null and enemy.twin.health > 0.0 and enemy.lane < enemy.twin.lane:
			var other: Vector2 = ground_point(enemy.twin.visible_lane, enemy.twin.position)
			draw_line(base + Vector2(0.0, -34.0), other + Vector2(0.0, -34.0), Color(Palette.VIOLET.lightened(0.3), 0.35 + 0.2 * sin(_time * 4.0)), 2.5, true)
	for lantern: LaneBattle.Defender in battle.defenders:
		if lantern.kind != LaneBattle.DefenderKind.FIREFLY_SWARM:
			continue
		var center: Vector2 = ground_point(lantern.swarm_place.y, lantern.swarm_place.x) + Vector2(4.0, -34.0)
		draw_circle(center, 24.0, Color(Palette.AMBER, 0.1))
		for light: int in range(8):
			var offset: Vector2 = Vector2(sin(_time * (3.0 + light * 0.4) + light), cos(_time * (2.6 + light * 0.5) + light * 2.0)) * 19.0
			draw_circle(center + offset, 2.6, Palette.AMBER.lightened(0.35))


func _draw_chestnut(center: Vector2) -> void:
	draw_circle(center, 9.0, Palette.ROOT.darkened(0.1))
	draw_circle(center + Vector2.from_angle(_time * 10.0) * 4.0, 4.0, Palette.BONE)


func _draw_glow(center: Vector2, radius: Vector2, color: Color) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, radius.y / radius.x))
	draw_circle(Vector2.ZERO, radius.x, color)
	draw_set_transform(Vector2.ZERO)


func _draw_web(spider: LaneBattle.Defender) -> void:
	var top: int = maxi(spider.lane - LaneBattle.WEB_LANE_REACH, 0)
	var bottom: int = mini(spider.lane + LaneBattle.WEB_LANE_REACH, LaneBattle.LANE_COUNT - 1)
	var silk: Color = Color(Palette.PALE, 0.3)
	for lane: int in range(top, bottom + 1):
		var center: Vector2 = ground_point(lane, spider.tile) + Vector2(0.0, -34.0)
		var reach: Vector2 = Vector2(LaneBattle.WEB_RANGE * TILE_SIZE.x, 48.0)
		for spoke: int in range(5):
			var direction: Vector2 = Vector2.from_angle(spoke * PI / 5.0 + 0.3) * reach
			draw_line(center - direction, center + direction, silk, 1.5, true)
		for ring: int in range(1, 4):
			var points: PackedVector2Array = PackedVector2Array()
			for corner: int in range(11):
				points.append(center + Vector2.from_angle(corner * PI / 5.0 + 0.3) * reach * (ring / 3.5) * (1.0 + 0.02 * sin(_time * 2.0 + corner)))
			draw_polyline(points, silk, 1.5, true)


## Trembling strokes above a defender that has lost its nerve.
func _draw_fright(center: Vector2) -> void:
	for side: float in [-1.0, 0.0, 1.0]:
		var foot: Vector2 = center + Vector2(side * 12.0 + sin(_time * 30.0 + side) * 1.5, 0.0)
		draw_line(foot, foot + Vector2(side * 6.0, -13.0), Palette.VIOLET.lightened(0.45), 4.0, true)


func _grown_scale(thing: RefCounted) -> Vector2:
	var growth: float = _effects.appearance(thing)
	return Vector2(2.0 - growth if growth > 1.0 else growth, growth) * FIGURE_SCALE


func _defender_action(defender: LaneBattle.Defender) -> float:
	if defender.stun_time > 0.0:
		return 0.0
	match defender.kind:
		LaneBattle.DefenderKind.THORN_WOLF, LaneBattle.DefenderKind.MOSS_BEAR:
			for enemy: LaneBattle.Enemy in battle.enemies:
				if enemy.lane == defender.lane and absf(enemy.position - defender.position) <= LaneBattle.CONTACT_RANGE:
					return 1.0
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			for soil: LaneBattle.GraveSoil in battle.soils:
				if soil.compost_progress > 0.0 and absi(soil.lane - defender.lane) <= LaneBattle.SPORE_LANE_REACH and absi(soil.tile - defender.tile) <= LaneBattle.SPORE_TILE_REACH:
					return 1.0
		LaneBattle.DefenderKind.OLD_YEW:
			for enemy: LaneBattle.Enemy in battle.enemies:
				if enemy.held_by == defender:
					return 1.0
		LaneBattle.DefenderKind.OWL_WILLOW:
			return clampf(1.0 - (LaneBattle.WILLOW_INTERVAL - defender.shot_timer) * 3.0, 0.0, 1.0)
		LaneBattle.DefenderKind.GRIM_BADGER:
			return clampf(1.0 - (LaneBattle.BADGER_INTERVAL - defender.shot_timer) * 3.0, 0.0, 1.0)
		LaneBattle.DefenderKind.SPRING_NYMPH:
			for other: LaneBattle.Defender in battle.defenders:
				var is_near: bool = absi(other.lane - defender.lane) <= LaneBattle.NYMPH_REACH and absi(other.tile - defender.tile) <= LaneBattle.NYMPH_REACH
				if is_near and other != defender and other.health < other.max_health:
					return 1.0
		LaneBattle.DefenderKind.WEAVER_SPIDER:
			return 1.0 if _is_enemy_near(defender, LaneBattle.WEB_LANE_REACH, LaneBattle.WEB_RANGE) else 0.0
		LaneBattle.DefenderKind.MOON_MOTH:
			return 1.0 if _is_enemy_near(defender, LaneBattle.MOTH_LANE_REACH, LaneBattle.MOTH_RANGE) else 0.0
		LaneBattle.DefenderKind.BELL_TOAD:
			return clampf(1.0 - (LaneBattle.TOAD_INTERVAL - defender.shot_timer), 0.0, 1.0)
		LaneBattle.DefenderKind.GHOST_STAG:
			return 1.0 if defender.is_charging or defender.position > defender.tile else 0.0
		LaneBattle.DefenderKind.PIT_MOLE:
			return 1.0 if defender.shot_timer <= 0.0 else 0.0
		LaneBattle.DefenderKind.HORSE_CHESTNUT:
			return clampf(1.0 - (LaneBattle.CHESTNUT_INTERVAL - defender.shot_timer) * 3.0, 0.0, 1.0)
		LaneBattle.DefenderKind.FIREFLY_SWARM:
			return 1.0 if defender.swarm_place.distance_to(Vector2(defender.tile, defender.lane)) > 0.4 else 0.0
		LaneBattle.DefenderKind.ECHO_BAT:
			return defender.shot_timer
		LaneBattle.DefenderKind.RESIN_PINE:
			return clampf(1.0 - (LaneBattle.RESIN_INTERVAL - defender.shot_timer), 0.0, 1.0)
		LaneBattle.DefenderKind.DEW_SNAIL:
			for dry_tile: LaneBattle.WitheredTile in battle.withered:
				if dry_tile.revival > 0.0 and absi(dry_tile.lane - defender.lane) <= LaneBattle.SNAIL_LANE_REACH:
					return 1.0
	return 0.0


func _is_enemy_near(defender: LaneBattle.Defender, lane_reach: int, tile_range: float) -> bool:
	for enemy: LaneBattle.Enemy in battle.enemies:
		if absi(enemy.lane - defender.lane) <= lane_reach and absf(enemy.position - defender.position) <= tile_range:
			return true
	return false


func _is_biting(enemy: LaneBattle.Enemy) -> bool:
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.lane == enemy.lane and absf(defender.position - enemy.position) <= LaneBattle.CONTACT_RANGE:
			return true
	return false


func _draw_hover() -> void:
	if _hovered_tile == NO_TILE or not is_interactive:
		return
	if is_digging:
		var is_occupied: bool = hovered_defender() != null
		draw_rect(Rect2(LANE_ORIGIN + Vector2(_hovered_tile) * TILE_SIZE, TILE_SIZE), Color(Palette.AMBER if is_occupied else Palette.BERRY, 0.3))
		return
	var allowed: bool = battle.can_place(selected_kind, _hovered_tile.y, _hovered_tile.x)
	var tint: Color = Palette.AMBER if allowed else Palette.BERRY
	draw_rect(Rect2(LANE_ORIGIN + Vector2(_hovered_tile) * TILE_SIZE, TILE_SIZE), Color(tint, 0.3))
	match selected_kind:
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			_draw_reach(LaneBattle.SPORE_LANE_REACH, LaneBattle.SPORE_TILE_REACH)
		LaneBattle.DefenderKind.OWL_WILLOW:
			_draw_reach(LaneBattle.WILLOW_LANE_REACH, int(LaneBattle.WILLOW_RANGE))
		LaneBattle.DefenderKind.SPRING_NYMPH:
			_draw_reach(LaneBattle.NYMPH_REACH, LaneBattle.NYMPH_REACH)
		LaneBattle.DefenderKind.GRIM_BADGER:
			_draw_reach(0, LaneBattle.BADGER_SOIL_REACH)
		LaneBattle.DefenderKind.WEAVER_SPIDER:
			_draw_reach(LaneBattle.WEB_LANE_REACH, int(LaneBattle.WEB_RANGE))
		LaneBattle.DefenderKind.MOON_MOTH:
			_draw_reach(LaneBattle.MOTH_LANE_REACH, int(LaneBattle.MOTH_RANGE))
		LaneBattle.DefenderKind.BELL_TOAD:
			_draw_reach(0, int(LaneBattle.TOAD_RANGE))
		LaneBattle.DefenderKind.GHOST_STAG:
			_draw_reach(0, int(LaneBattle.STAG_RANGE))
		LaneBattle.DefenderKind.SEED_BIRCH:
			_draw_reach(LaneBattle.BIRCH_REACH, LaneBattle.BIRCH_REACH)
		LaneBattle.DefenderKind.DEW_SNAIL:
			_draw_reach(LaneBattle.SNAIL_LANE_REACH, LaneBattle.SNAIL_TILE_REACH)
		LaneBattle.DefenderKind.HORSE_CHESTNUT:
			_draw_reach(0, int(LaneBattle.CHESTNUT_RANGE))
		LaneBattle.DefenderKind.FIREFLY_SWARM:
			_draw_reach(LaneBattle.LANE_COUNT, int(LaneBattle.SWARM_RANGE))
		LaneBattle.DefenderKind.ECHO_BAT:
			_draw_reach(LaneBattle.ECHO_REACH, LaneBattle.ECHO_REACH)
		LaneBattle.DefenderKind.RESIN_PINE:
			_draw_reach(LaneBattle.RESIN_REACH, LaneBattle.RESIN_REACH)
		_:
			_draw_reach(0, 1)
	if allowed:
		DefenderFigure.draw(self, selected_kind, ground_point(_hovered_tile.y, _hovered_tile.x), Vector2.ONE * FIGURE_SCALE, _time, 0.0, 0.45)


func _draw_reach(lane_reach: int, tile_reach: int) -> void:
	var field: Rect2i = Rect2i(0, 0, LaneBattle.TILE_COUNT, LaneBattle.LANE_COUNT)
	var reach: Vector2i = Vector2i(tile_reach, lane_reach)
	var area: Rect2i = Rect2i(_hovered_tile - reach, reach * 2 + Vector2i.ONE).intersection(field)
	draw_rect(Rect2(LANE_ORIGIN + Vector2(area.position) * TILE_SIZE, Vector2(area.size) * TILE_SIZE), Palette.AMBER, false, 2.0)


## The rings glow like embers. A breakthrough shakes the whole tree.
func _draw_heart_tree() -> void:
	var shake: float = sin(_time * 50.0) * 7.0 * maxf(1.0 - _effects.heart_hit_age * 2.0, 0.0)
	var brush: PaperBrush = PaperBrush.new(self)
	brush.draw_figure(Vector2(99.0 + shake, 606.0), Vector2.ONE, _paint_heart_tree)
	for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
		var is_alive: bool = ring < battle.life_rings
		var glow: float = 0.75 + 0.25 * sin(_time * 2.0 - ring * 0.8)
		var tint: Color = Color(Palette.AMBER, glow) if is_alive else Color(Palette.BONE, 0.15)
		draw_arc(Vector2(99.0 + shake, 410.0), 9.0 + ring * 9.0, 0.0, TAU, 40, tint, 5.0, true)


func _paint_heart_tree(brush: PaperBrush) -> void:
	brush.paper(HEART_TRUNK, Palette.BARK)
	for groove: float in [-26.0, 24.0]:
		brush.detail_stroke([Vector2(groove * 1.7, -20.0), Vector2(groove, -130.0), Vector2(groove * 0.9, -290.0)], 3.0, Palette.BARK.lightened(0.12))
	for index: int in range(HEART_CROWNS.size()):
		var crown: Vector3 = HEART_CROWNS[index]
		var sway: float = sin(_time * 0.8 + index)
		brush.part(Vector2(crown.x + sway * 3.0, crown.y), sway * 0.03, Vector2.ONE * crown.z)
		brush.paper(HEART_LEAVES, Palette.MOSS.darkened(0.2).lightened(index * 0.06))
		for leaf: int in range(6):
			var place: Vector2 = Vector2.from_angle(leaf * 1.05 + index) * (12.0 + leaf * 4.0)
			brush.detail_dot(place, 2.5, Palette.THORN)


func _draw_gate_glow() -> void:
	for lane: int in range(LaneBattle.LANE_COUNT):
		var center: Vector2 = LANE_ORIGIN + Vector2(1038.0, lane * TILE_SIZE.y + 66.0)
		var pulse: float = 0.5 + 0.5 * sin(_time * 1.4 + lane * 1.1)
		for halo: int in range(4):
			draw_circle(center, 24.0 - halo * 5.0, Color(Palette.VIOLET, 0.12 + 0.1 * pulse))


## The mound cracks open and glows shortly before the dead rise.
func _draw_soil(soil: LaneBattle.GraveSoil) -> void:
	var base: Vector2 = ground_point(soil.lane, soil.tile) + Vector2(0.0, 6.0)
	var danger: float = clampf(soil.age / LaneBattle.SOIL_RISE_TIME, 0.0, 1.0)
	var tremble: float = sin(_time * 40.0) * 2.0 * maxf(danger - 0.75, 0.0) * 4.0
	var growth: float = minf(_effects.appearance(soil), 1.0)
	draw_set_transform(base + Vector2(tremble, 0.0), 0.0, Vector2.ONE * growth)
	draw_circle(Vector2(0.0, -4.0), 34.0, Color(Palette.VIOLET, 0.18 * danger))
	draw_colored_polygon(MOUND, Palette.SOIL.lerp(Palette.VIOLET, danger * 0.5))
	for crack: Vector2 in [Vector2(-14.0, -5.0), Vector2(2.0, -10.0), Vector2(16.0, -4.0)]:
		draw_line(crack, crack + Vector2(5.0, 8.0), Color(Palette.VIOLET.lightened(0.5), danger), 2.0, true)
	draw_set_transform(Vector2.ZERO)
	if soil.compost_progress > 0.0:
		draw_arc(base, 26.0, -PI / 2.0, -PI / 2.0 + TAU * soil.compost_progress, 32, Palette.AMBER, 4.0, true)


func _draw_owl(center: Vector2) -> void:
	var flap: float = sin(_time * 18.0) * 11.0
	draw_circle(center, 17.0, Color(Palette.PALE, 0.13))
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon([
			center + Vector2(side * 4.0, -5.0), center + Vector2(side * 23.0, -6.0 - flap),
			center + Vector2(side * 17.0, 2.0 - flap * 0.5), center + Vector2(side * 5.0, 6.0),
		], Color(Palette.PALE, 0.85))
	draw_circle(center, 8.0, Palette.PALE)
	draw_circle(center + Vector2(2.0, -2.0), 1.8, Palette.GROUND)
	draw_circle(center + Vector2(6.0, -2.0), 1.8, Palette.GROUND)


func _draw_roots(from: Vector2, to: Vector2) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for step: int in range(9):
		var progress: float = step / 8.0
		points.append(from.lerp(to, progress) + Vector2(0.0, sin(progress * 9.0 + _time * 5.0) * 3.0))
	draw_polyline(points, Palette.ROOT, 5.0, true)
	for coil: int in range(3):
		draw_arc(to + Vector2(0.0, -4.0 - coil * 9.0), 13.0 - coil * 2.0, 0.2, PI - 0.2, 12, Palette.ROOT, 4.0, true)


func _draw_health(base: Vector2, ratio: float, tint: Color) -> void:
	if ratio >= 1.0:
		return
	var origin: Vector2 = base + Vector2(-25.0, 6.0)
	draw_rect(Rect2(origin, Vector2(50.0, 5.0)), Palette.GROUND)
	draw_rect(Rect2(origin, Vector2(50.0 * clampf(ratio, 0.0, 1.0), 5.0)), tint)
