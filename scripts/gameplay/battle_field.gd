class_name BattleField
extends Node2D

## Draws the moving parts of a LaneBattle and reports tile clicks.

signal tile_clicked(lane: int, tile: int)
signal tile_dug(lane: int, tile: int)

## Tile coordinates are stored as Vector2i(tile, lane).
const NO_TILE: Vector2i = Vector2i(-1, -1)
const FIGURE_SCALE: float = 0.85
const HEAVY_SCALE: float = 1.2
const FLIGHT_HEIGHT: float = 90.0
const LEAP_HEIGHT: float = 46.0
const TILE_SIZE: Vector2 = Vector2(100.0, 104.0)
const LANE_ORIGIN: Vector2 = Vector2(210.0, 190.0)
const HEART_PLACE: Vector2 = Vector2(99.0, 606.0)

const BITING_KINDS: Array[LaneBattle.DefenderKind] = [LaneBattle.DefenderKind.THORN_WOLF, LaneBattle.DefenderKind.MOSS_BEAR]
const SHOT_INTERVALS: Dictionary = {
	LaneBattle.DefenderKind.OWL_WILLOW: LaneBattle.WILLOW_INTERVAL,
	LaneBattle.DefenderKind.GRIM_BADGER: LaneBattle.BADGER_INTERVAL,
	LaneBattle.DefenderKind.BELL_TOAD: LaneBattle.TOAD_INTERVAL,
	LaneBattle.DefenderKind.HORSE_CHESTNUT: LaneBattle.CHESTNUT_INTERVAL,
	LaneBattle.DefenderKind.RESIN_PINE: LaneBattle.RESIN_INTERVAL,
	LaneBattle.DefenderKind.GREY_HERON: LaneBattle.HERON_INTERVAL,
	LaneBattle.DefenderKind.FIRE_SALAMANDER: LaneBattle.SALAMANDER_INTERVAL,
	LaneBattle.DefenderKind.STAG_BEETLE: LaneBattle.BEETLE_INTERVAL,
	LaneBattle.DefenderKind.LYNX: LaneBattle.LYNX_INTERVAL,
}
const ABILITY_INTERVALS: Dictionary = {
	LaneBattle.EnemyKind.WISP: LaneBattle.WISP_INTERVAL,
	LaneBattle.EnemyKind.WAILING_WIDOW: LaneBattle.WAIL_INTERVAL,
	LaneBattle.EnemyKind.HOLLOW_KING: LaneBattle.KING_INTERVAL,
	LaneBattle.EnemyKind.DROUGHT_GARDENER: LaneBattle.GARDENER_INTERVAL,
	LaneBattle.EnemyKind.DROUGHT_QUEEN: LaneBattle.QUEEN_INTERVAL,
	LaneBattle.EnemyKind.NET_FISHER: LaneBattle.NET_INTERVAL,
	LaneBattle.EnemyKind.BEACHCOMBER: LaneBattle.LOOT_INTERVAL,
	LaneBattle.EnemyKind.LIGHTHOUSE_KEEPER: LaneBattle.BEAM_INTERVAL,
	LaneBattle.EnemyKind.DEEP_ADMIRAL: LaneBattle.ADMIRAL_INTERVAL,
	LaneBattle.EnemyKind.FROST_ARCHER: LaneBattle.ICICLE_INTERVAL,
	LaneBattle.EnemyKind.FROST_GIANT: LaneBattle.GIANT_INTERVAL,
}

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
	if battle != null:
		_advance_puppets(delta)
	queue_redraw()


## Puppets remember their movement and turn the rules into poses.
func _advance_puppets(delta: float) -> void:
	for defender: LaneBattle.Defender in battle.defenders:
		var motion: FigureMotion = _effects.motion_of(defender)
		if motion == null:
			continue
		var action: float = _defender_action(defender)
		var is_attacking: bool = action > 0.0 and BITING_KINDS.has(defender.kind)
		motion.advance(delta, is_attacking, PuppetCatalog.defender(defender.kind).attack_time, defender.position, _prey_side(defender))
		motion.work(delta, action, _defender_charge(defender))
	for enemy: LaneBattle.Enemy in battle.enemies:
		var motion: FigureMotion = _effects.motion_of(enemy)
		if motion == null:
			continue
		motion.advance(delta, _is_biting(enemy), PuppetCatalog.enemy(enemy.kind).attack_time, enemy.position)
		motion.work(delta, 0.0, _enemy_charge(enemy))


## Share of the time until the next shot that has passed.
func _defender_charge(defender: LaneBattle.Defender) -> float:
	if defender.kind == LaneBattle.DefenderKind.GHOST_STAG:
		return 1.0 - defender.shot_timer / LaneBattle.STAG_INTERVAL
	if defender.kind == LaneBattle.DefenderKind.DORMOUSE:
		return defender.shot_timer / LaneBattle.DORMOUSE_INTERVAL
	if not SHOT_INTERVALS.has(defender.kind):
		return 0.0
	return FigureMotion.READY_CHARGE if defender.shot_timer <= 0.0 else 1.0 - defender.shot_timer / float(SHOT_INTERVALS[defender.kind])


func _enemy_charge(enemy: LaneBattle.Enemy) -> float:
	match enemy.kind:
		LaneBattle.EnemyKind.BELL_RINGER:
			return enemy.bell_timer / LaneBattle.BELL_INTERVAL
		LaneBattle.EnemyKind.TWIN_SHADE:
			return enemy.twin_timer / LaneBattle.TWIN_RETURN_TIME
		LaneBattle.EnemyKind.ANCHOR_HAULER:
			return enemy.ability_timer / LaneBattle.ANCHOR_WINDUP
	if not ABILITY_INTERVALS.has(enemy.kind):
		return 0.0
	var charge: float = enemy.ability_timer / float(ABILITY_INTERVALS[enemy.kind])
	return FigureMotion.READY_CHARGE if charge >= 1.0 else charge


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
	HeartTreeFigure.draw(self, HEART_PLACE, _time, battle.life_rings, _effects.heart_hit_age)
	for root: LaneBattle.SleepingRoot in battle.roots:
		RootLayer.draw_bed(self, root, _time)
	_draw_gate_glow()
	_draw_hover()
	_draw_ground()
	FrostLayer.draw_ice(self, battle, _time)
	TideLayer.draw_water(self, battle, _time)
	for soil: LaneBattle.GraveSoil in battle.soils:
		_draw_soil(soil)
	_draw_auras()
	for lane: int in range(LaneBattle.LANE_COUNT):
		_draw_lane_figures(lane)
		RootLayer.draw_strike(self, battle.roots[lane])
		TideLayer.draw_shallows(self, battle, lane, _time)
	TideLayer.draw_surges(self, battle, _time)
	TideLayer.draw_beams(self, battle, _time)
	FrostLayer.draw_icicles(self, battle, _time)
	FrostLayer.draw_cold(self, battle, _time)
	for projectile: LaneBattle.Projectile in battle.projectiles:
		var center: Vector2 = ground_point(projectile.lane, projectile.position) + Vector2(0.0, -46.0)
		_draw_trail(projectile, center)
		match projectile.kind:
			LaneBattle.ProjectileKind.CHESTNUT:
				PropFigure.draw_chestnut(self, center, _time)
			LaneBattle.ProjectileKind.CLOD:
				PropFigure.draw_clod(self, center, _time)
			LaneBattle.ProjectileKind.VENOM:
				TideLayer.draw_venom(self, center, _time)
			_:
				PropFigure.draw_owl(self, center, _time)
	_draw_air()


## Owls leave a trail of light, thrown things a trail of dust.
func _draw_trail(projectile: LaneBattle.Projectile, center: Vector2) -> void:
	var direction: float = 1.0 if projectile.target == null or projectile.target.position >= projectile.position else -1.0
	var is_owl: bool = projectile.kind != LaneBattle.ProjectileKind.CHESTNUT and projectile.kind != LaneBattle.ProjectileKind.CLOD
	var tint: Color = Color("c8fff4") if is_owl else Palette.ROOT.lightened(0.35)
	if projectile.kind == LaneBattle.ProjectileKind.VENOM:
		tint = Color("ff9a30")
	for step: int in range(1, 7):
		var share: float = 1.0 - step / 7.0
		var place: Vector2 = center + Vector2(-direction * step * 11.0, sin(_time * 14.0 + step) * 2.5)
		SceneryArt.glow(self, place, Vector2.ONE * (5.0 + 11.0 * share), Color(tint, 0.5 * share))


## Lanes are drawn from back to front so that tall figures overlap correctly.
func _draw_lane_figures(lane: int) -> void:
	for figure: BattleEffects.Fallen in _effects.fallen:
		if figure.lane == lane:
			_draw_fallen(figure)
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.lane != lane:
			continue
		var base: Vector2 = ground_point(defender.visible_lane, defender.position)
		base.y -= _leap_height(defender)
		DefenderFigure.draw(
			self, defender.kind, base, _grown_scale(defender) * _size_of(defender), _time,
			0.0, 1.0, _effects.hit_flash(defender), _effects.motion_of(defender), defender
		)
		_draw_health(base, defender.health / defender.max_health, Palette.THORN)
		if battle.can_regret(defender):
			_draw_regret(base + Vector2(34.0, -78.0), battle.regret_time_left(defender) / LaneBattle.REGRET_TIME)
		for seed_index: int in range(defender.seeds):
			draw_circle(base + Vector2(-12.0 + seed_index * 12.0, 12.0), 4.0, Palette.AMBER)
		if defender.resin > 0.0 and defender.kind != LaneBattle.DefenderKind.DAM_BEAVER:
			draw_arc(base + Vector2(0.0, -36.0), 42.0, 0.0, TAU, 32, Color(Palette.AMBER, 0.25 + 0.5 * defender.resin / LaneBattle.RESIN_STRENGTH), 3.0, true)
		if defender.stun_time > 0.0 and defender.is_netted:
			TideLayer.draw_net(self, base, defender.stun_time, _time)
		elif defender.stun_time > 0.0 and defender.is_frozen:
			FrostLayer.draw_block(self, base, defender.stun_time, _time)
		elif defender.stun_time > 0.0:
			_draw_fright(base + Vector2(0.0, -88.0))
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane != lane:
			continue
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.trapped_time > 0.0:
			base.y += 16.0
		if enemy.flight_left > 0.0:
			base.y -= sin(enemy.flight_left / LaneBattle.BEETLE_THROW * PI) * FLIGHT_HEIGHT
		if enemy.held_by != null:
			var holder: Vector2 = ground_point(lane, enemy.held_by.position)
			if enemy.held_by.kind == LaneBattle.DefenderKind.SUNDEW:
				TideLayer.draw_threads(self, holder, base, _time)
			else:
				_draw_roots(holder, base)
		EnemyFigure.draw(
			self, enemy, base, _grown_scale(enemy) * _size_of(enemy), _time,
			_effects.hit_flash(enemy), _effects.motion_of(enemy)
		)
		if enemy.venom_time > 0.0:
			TideLayer.draw_burning(self, base, _time)
		if enemy.daze_time > 0.0:
			TideLayer.draw_daze(self, base + Vector2(0.0, -92.0 * _size_of(enemy)), _time)
		_draw_health(base, enemy.health / enemy.max_health, Palette.VIOLET)


## A lynx flies in an arc, highest halfway to her prey.
func _leap_height(defender: LaneBattle.Defender) -> float:
	if defender.kind != LaneBattle.DefenderKind.LYNX or not defender.is_charging or defender.prey == null:
		return 0.0
	var place: Vector2 = Vector2(defender.position, defender.visible_lane)
	var from_home: float = place.distance_to(Vector2(defender.tile, defender.lane))
	var to_prey: float = place.distance_to(Vector2(defender.prey.position, defender.prey.lane))
	return LEAP_HEIGHT * sin(clampf(from_home / maxf(from_home + to_prey, 0.01), 0.0, 1.0) * PI)


func _draw_fallen(figure: BattleEffects.Fallen) -> void:
	var figure_scale: Vector2 = Vector2.ONE * FIGURE_SCALE * _size_of(figure.unit)
	if figure.unit is LaneBattle.Defender:
		var defender: LaneBattle.Defender = figure.unit as LaneBattle.Defender
		DefenderFigure.draw(self, defender.kind, figure.place, figure_scale, _time, 0.0, 1.0, 0.0, figure.motion, defender)
	else:
		EnemyFigure.draw(self, figure.unit as LaneBattle.Enemy, figure.place, figure_scale, _time, 0.0, figure.motion)


## Fed bears grow, and the heaviest enemies tower above all others.
static func _size_of(unit: RefCounted) -> float:
	if unit is LaneBattle.Defender:
		return 1.0 + 0.08 * (unit as LaneBattle.Defender).growths
	return HEAVY_SCALE if LaneBattle.HEAVY_KINDS.has((unit as LaneBattle.Enemy).kind) else 1.0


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
			SceneryArt.glow(self, base, Vector2(LaneBattle.MOTH_RANGE * TILE_SIZE.x, 160.0), Color(Palette.PALE, 0.26 + 0.04 * sin(_time * 1.5)))
		elif defender.kind == LaneBattle.DefenderKind.BELL_TOAD:
			var age: float = LaneBattle.TOAD_INTERVAL - defender.shot_timer
			for ring: int in range(3):
				var radius: float = (age - ring * 0.15) * 420.0
				if age < 1.0 and radius > 0.0:
					draw_arc(base + Vector2(0.0, -28.0), radius, -0.18, 0.18, 12, Color(Palette.AMBER, 1.0 - age), 5.0, true)
	for enemy: LaneBattle.Enemy in battle.enemies:
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.kind == LaneBattle.EnemyKind.CANDLE_MONK:
			SceneryArt.glow(self, base, Vector2(LaneBattle.CANDLE_RANGE * TILE_SIZE.x, 140.0), Color(Palette.AMBER, 0.3 + 0.04 * sin(_time * 9.0) * sin(_time * 5.3)))
		elif battle.is_king_protected(enemy):
			for soil: LaneBattle.GraveSoil in battle.soils:
				var ground: Vector2 = ground_point(soil.lane, soil.tile)
				var pulse: float = 0.35 + 0.2 * sin(_time * 4.0 + soil.lane)
				draw_line(ground, base, Color(Palette.VIOLET, pulse * 0.5), 9.0, true)
				draw_line(ground, base, Color(Palette.VIOLET.lightened(0.35), pulse), 3.0, true)


## Springs, withered tiles and pits belong to the ground.
func _draw_ground() -> void:
	for spring: Vector2i in battle.springs:
		var center: Vector2 = ground_point(spring.y, spring.x) + Vector2(0.0, -2.0)
		SceneryArt.ground(self, &"pond", center)
		for ring: int in range(2):
			var spread: float = fposmod(_time * 0.4 + ring * 0.5 + spring.x * 0.3, 1.0)
			SceneryArt.wave(self, center, Vector2(33.0, 9.5) * spread, Color(Palette.WATER.lightened(0.6), 0.6 * (1.0 - spread)))
	for dry_tile: LaneBattle.WitheredTile in battle.withered:
		_draw_withered(dry_tile)
	for mole: LaneBattle.Defender in battle.defenders:
		if mole.kind == LaneBattle.DefenderKind.PIT_MOLE and mole.shot_timer <= 0.0:
			_draw_pit(ground_point(mole.lane, mole.tile + 1.0))
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.trapped_time > 0.0:
			_draw_pit(ground_point(enemy.lane, enemy.position))


func _draw_pit(center: Vector2) -> void:
	SceneryArt.ground(self, &"pit", center)


## The plates of dry earth fade while the ground is being watered again.
func _draw_withered(dry_tile: LaneBattle.WitheredTile) -> void:
	var middle: Vector2 = LANE_ORIGIN + (Vector2(dry_tile.tile, dry_tile.lane) + Vector2(0.5, 0.5)) * TILE_SIZE
	var side: float = -1.0 if (dry_tile.tile + dry_tile.lane) % 2 == 0 else 1.0
	SceneryArt.ground(self, &"parched", middle, Vector2(side * 0.98, 0.98), Color(0.82, 0.8, 0.8, 0.95 * (1.0 - dry_tile.revival)))


## Fog, swarms and the bond between twins float above all figures.
func _draw_air() -> void:
	for enemy: LaneBattle.Enemy in battle.enemies:
		var base: Vector2 = ground_point(enemy.visible_lane, enemy.position)
		if enemy.kind == LaneBattle.EnemyKind.FOG_BEARER:
			for puff: int in range(9):
				var angle: float = puff * TAU / 9.0 + _time * 0.15
				var place: Vector2 = Vector2.from_angle(angle) * Vector2(105.0, 75.0) * (0.55 + 0.4 * absf(sin(puff * 2.3)))
				SceneryArt.glow(self, base + place + Vector2(0.0, -30.0), Vector2(92.0, 66.0) * (1.0 + 0.1 * sin(_time + puff)), Color(Palette.PALE.darkened(0.15), 0.3))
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
		SceneryArt.glow(self, center, Vector2.ONE * 58.0, Color(Palette.AMBER, 0.45))
		for light: int in range(8):
			var offset: Vector2 = Vector2(sin(_time * (3.0 + light * 0.4) + light), cos(_time * (2.6 + light * 0.5) + light * 2.0)) * 19.0
			draw_circle(center + offset, 2.6, Palette.AMBER.lightened(0.35))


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
		LaneBattle.DefenderKind.DAM_BEAVER:
			return 0.0 if defender.resin >= LaneBattle.DAM_STRENGTH else 1.0
		LaneBattle.DefenderKind.SUNDEW:
			return 1.0 if defender.prey != null else 0.0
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


## 1 when the prey in biting contact stands ahead, -1 when it stands behind.
func _prey_side(defender: LaneBattle.Defender) -> float:
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane == defender.lane and absf(enemy.position - defender.position) <= LaneBattle.CONTACT_RANGE:
			return 1.0 if enemy.position >= defender.position else -1.0
	return 1.0


func _draw_hover() -> void:
	if _hovered_tile == NO_TILE or not is_interactive:
		return
	if is_digging:
		var is_occupied: bool = hovered_defender() != null
		_draw_marked_area(Rect2i(_hovered_tile, Vector2i.ONE), Palette.AMBER if is_occupied else Palette.BERRY, 0.3)
		return
	var allowed: bool = battle.can_place(selected_kind, _hovered_tile.y, _hovered_tile.x)
	var tint: Color = Palette.AMBER if allowed else Palette.BERRY
	_draw_marked_area(Rect2i(_hovered_tile, Vector2i.ONE), tint, 0.3)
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
		LaneBattle.DefenderKind.MANDRAKE:
			_draw_reach(LaneBattle.SCREAM_LANE_REACH, int(LaneBattle.SCREAM_RANGE))
		LaneBattle.DefenderKind.GREY_HERON:
			_draw_reach(0, int(LaneBattle.HERON_RANGE))
		LaneBattle.DefenderKind.FIRE_SALAMANDER:
			_draw_reach(0, int(LaneBattle.SALAMANDER_RANGE))
		LaneBattle.DefenderKind.LYNX:
			_draw_reach(LaneBattle.LYNX_LANE_REACH, int(LaneBattle.LYNX_RANGE))
		LaneBattle.DefenderKind.DORMOUSE, LaneBattle.DefenderKind.HOLLY:
			_draw_reach(0, 0)
		_:
			_draw_reach(0, 1)
	if allowed:
		DefenderFigure.draw(self, selected_kind, ground_point(_hovered_tile.y, _hovered_tile.x), Vector2.ONE * FIGURE_SCALE, _time, 0.0, 0.45)


func _draw_reach(lane_reach: int, tile_reach: int) -> void:
	var field: Rect2i = Rect2i(0, 0, LaneBattle.TILE_COUNT, LaneBattle.LANE_COUNT)
	var reach: Vector2i = Vector2i(tile_reach, lane_reach)
	var area: Rect2i = Rect2i(_hovered_tile - reach, reach * 2 + Vector2i.ONE).intersection(field)
	_draw_marked_area(area, Palette.AMBER, 0.07)


func _draw_marked_area(tiles: Rect2i, tint: Color, strength: float) -> void:
	var area: Rect2 = Rect2(LANE_ORIGIN + Vector2(tiles.position) * TILE_SIZE, Vector2(tiles.size) * TILE_SIZE).grow(-3.0)
	var outline: PackedVector2Array = PaperStyle.cut(area, 11.0, 2.0)
	draw_colored_polygon(outline, Color(tint, strength))
	outline.append(outline[0])
	draw_polyline(outline, Color(Palette.GROUND, 0.45), 4.5, true)
	draw_polyline(outline, Color(tint, 0.9), 2.0, true)


## The gates flare up whenever somebody steps out.
func _draw_gate_glow() -> void:
	for lane: int in range(LaneBattle.LANE_COUNT):
		var center: Vector2 = LANE_ORIGIN + Vector2(1034.0, lane * TILE_SIZE.y + 62.0)
		var flare: float = _effects.gate_flare(lane)
		var pulse: float = 0.5 + 0.5 * sin(_time * 1.4 + lane * 1.1)
		SceneryArt.glow(self, center + Vector2(-26.0 * flare, 0.0), Vector2(26.0 + 70.0 * flare, 44.0 + 26.0 * flare), Color(Palette.VIOLET, 0.55 + 0.25 * pulse))
		for ring: int in range(3):
			var depth: float = fposmod(_time * 0.22 + ring / 3.0 + lane * 0.17, 1.0)
			SceneryArt.wave(self, center, Vector2(19.0, 33.0) * (1.0 - depth), Color(Palette.VIOLET.lightened(0.35 + 0.4 * flare), 0.6 * sin(depth * PI)))
		SceneryArt.glow(self, center, Vector2(9.0, 15.0), Color(Palette.PALE, 0.35 + 0.65 * flare))


func _draw_soil(soil: LaneBattle.GraveSoil) -> void:
	var base: Vector2 = ground_point(soil.lane, soil.tile) + Vector2(0.0, 6.0)
	var danger: float = clampf(soil.age / LaneBattle.SOIL_RISE_TIME, 0.0, 1.0)
	PropFigure.draw_mound(self, base, minf(_effects.appearance(soil), 1.0), danger, _time + soil.tile)
	if soil.compost_progress > 0.0:
		SceneryArt.glow(self, base, Vector2(56.0, 26.0), Color(Palette.THORN.lightened(0.3), 0.6 * soil.compost_progress))
		draw_arc(base, 26.0, -PI / 2.0, -PI / 2.0 + TAU * soil.compost_progress, 32, Palette.AMBER, 4.0, true)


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
	var left: Vector2 = base + Vector2(-23.0, 9.0)
	var right: Vector2 = left + Vector2(46.0, 0.0)
	_draw_bar(left, right, 9.0, Palette.GROUND)
	if ratio > 0.0:
		_draw_bar(left, left.lerp(right, ratio), 5.0, tint)
		draw_line(left + Vector2(0.0, -1.2), left.lerp(right, ratio) + Vector2(0.0, -1.2), Color(tint.lightened(0.5), 0.7), 1.2, true)


func _draw_bar(from: Vector2, to: Vector2, width: float, tint: Color) -> void:
	draw_line(from, to, tint, width, true)
	draw_circle(from, width * 0.5, tint, true, -1.0, true)
	draw_circle(to, width * 0.5, tint, true, -1.0, true)
