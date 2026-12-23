class_name LaneBattle
extends RefCounted

## Pure rules of a battle across several lanes, decoupled from nodes and rendering.
## Positions are measured in tiles: tile 0 is next to the heart tree on the left.

enum DefenderKind {
	THORN_WOLF, SPORE_CIRCLE, OLD_YEW, OWL_WILLOW, SPRING_NYMPH, GRIM_BADGER,
	WEAVER_SPIDER, BELL_TOAD, MOON_MOTH, MOSS_BEAR, GHOST_STAG, SEED_BIRCH,
}
enum EnemyKind {
	BONE_SERVANT, BELL_RINGER, GRAVE_LADY,
	WISP, GRAVE_BEETLE, CANDLE_MONK, WAILING_WIDOW, FERRYMAN, PEAT_COLOSSUS, HOLLOW_KING,
}
enum Outcome { RUNNING, WON, LOST }

const LANE_COUNT: int = 4
const TILE_COUNT: int = 10
const MAX_LIFE_RINGS: int = 3
const DEFAULT_START_SAP: int = 200
const HEART_SAP: int = 10
const DEFAULT_HEART_INTERVAL: float = 2.0

const COSTS: Dictionary = {
	DefenderKind.THORN_WOLF: 50,
	DefenderKind.SPORE_CIRCLE: 40,
	DefenderKind.OLD_YEW: 60,
	DefenderKind.OWL_WILLOW: 80,
	DefenderKind.SPRING_NYMPH: 60,
	DefenderKind.GRIM_BADGER: 70,
	DefenderKind.WEAVER_SPIDER: 50,
	DefenderKind.BELL_TOAD: 80,
	DefenderKind.MOON_MOTH: 60,
	DefenderKind.MOSS_BEAR: 90,
	DefenderKind.GHOST_STAG: 110,
	DefenderKind.SEED_BIRCH: 70,
}
const DEFENDER_HEALTH: Dictionary = {
	DefenderKind.THORN_WOLF: 90.0,
	DefenderKind.SPORE_CIRCLE: 40.0,
	DefenderKind.OLD_YEW: 180.0,
	DefenderKind.OWL_WILLOW: 50.0,
	DefenderKind.SPRING_NYMPH: 50.0,
	DefenderKind.GRIM_BADGER: 70.0,
	DefenderKind.WEAVER_SPIDER: 45.0,
	DefenderKind.BELL_TOAD: 60.0,
	DefenderKind.MOON_MOTH: 40.0,
	DefenderKind.MOSS_BEAR: 200.0,
	DefenderKind.GHOST_STAG: 80.0,
	DefenderKind.SEED_BIRCH: 60.0,
}

const WOLF_REACH: float = 1.0
const WOLF_SPEED: float = 2.5
const WOLF_DAMAGE: float = 32.0

const SPORE_TILE_REACH: int = 2
const SPORE_LANE_REACH: int = 1
const COMPOST_TIME: float = 3.0
const COMPOST_SAP: int = 20

const YEW_REACH: float = 1.5
const YEW_MAX_HELD: int = 2
## Holding is exhausting: the yew loses health per second and held enemy.
const YEW_HOLD_STRAIN: float = 5.0

const WILLOW_LANE_REACH: int = 1
const WILLOW_RANGE: float = 5.0
const WILLOW_INTERVAL: float = 1.8
const OWL_SPEED: float = 7.0
const OWL_DAMAGE: float = 18.0

const NYMPH_REACH: int = 1
const NYMPH_HEALING: float = 5.0

const BADGER_SOIL_REACH: int = 3
const BADGER_RANGE: float = 6.0
const BADGER_INTERVAL: float = 1.5
const CLOD_SPEED: float = 8.0
const CLOD_DAMAGE: float = 45.0

## Webs hang across the own and the neighbouring lanes.
const WEB_LANE_REACH: int = 1
const WEB_RANGE: float = 1.0
const WEB_SPEED_FACTOR: float = 0.5

const TOAD_RANGE: float = 4.0
const TOAD_INTERVAL: float = 8.0
const TOAD_PUSH: float = 1.0
## Several toads must not hold an enemy in place forever.
const PUSH_IMMUNITY: float = 8.0

const MOTH_LANE_REACH: int = 1
const MOTH_RANGE: float = 2.5
const MOTH_DAMAGE_FACTOR: float = 1.5

const BEAR_SOIL_REACH: int = 1
const BEAR_GROWTH: float = 70.0
const BEAR_MAX_GROWTHS: int = 3
const BEAR_DAMAGE: float = 14.0

const STAG_RANGE: float = 5.0
const STAG_INTERVAL: float = 8.0
const STAG_CHARGE_SPEED: float = 9.0
const STAG_RETURN_SPEED: float = 5.0
const STAG_DAMAGE: float = 45.0

const BIRCH_REACH: int = 1
const BIRCH_MAX_SEEDS: int = 3
const BIRCH_SEED_TIME: float = 20.0
const REGROWN_HEALTH_SHARE: float = 0.5

const ENEMY_HEALTH: Dictionary = {
	EnemyKind.BONE_SERVANT: 60.0,
	EnemyKind.BELL_RINGER: 90.0,
	EnemyKind.GRAVE_LADY: 160.0,
	EnemyKind.WISP: 35.0,
	EnemyKind.GRAVE_BEETLE: 70.0,
	EnemyKind.CANDLE_MONK: 100.0,
	EnemyKind.WAILING_WIDOW: 110.0,
	EnemyKind.FERRYMAN: 130.0,
	EnemyKind.PEAT_COLOSSUS: 420.0,
	EnemyKind.HOLLOW_KING: 1400.0,
}
const ENEMY_SPEED: Dictionary = {
	EnemyKind.BONE_SERVANT: 0.45,
	EnemyKind.BELL_RINGER: 0.35,
	EnemyKind.GRAVE_LADY: 0.3,
	EnemyKind.WISP: 0.6,
	EnemyKind.GRAVE_BEETLE: 0.55,
	EnemyKind.CANDLE_MONK: 0.35,
	EnemyKind.WAILING_WIDOW: 0.32,
	EnemyKind.FERRYMAN: 0.35,
	EnemyKind.PEAT_COLOSSUS: 0.2,
	EnemyKind.HOLLOW_KING: 0.12,
}
const ENEMY_DAMAGE: Dictionary = {
	EnemyKind.BONE_SERVANT: 9.0,
	EnemyKind.BELL_RINGER: 6.0,
	EnemyKind.GRAVE_LADY: 16.0,
	EnemyKind.WISP: 6.0,
	EnemyKind.GRAVE_BEETLE: 7.0,
	EnemyKind.CANDLE_MONK: 5.0,
	EnemyKind.WAILING_WIDOW: 6.0,
	EnemyKind.FERRYMAN: 8.0,
	EnemyKind.PEAT_COLOSSUS: 24.0,
	EnemyKind.HOLLOW_KING: 40.0,
}
const RISEN_HEALTH: float = 40.0
const BELL_INTERVAL: float = 7.0
const LADY_SOIL_REACH: float = 1.0
const LADY_SHIELD_PER_SOIL: float = 40.0

const WISP_INTERVAL: float = 3.5

const BEETLE_SOIL_REACH: float = 0.6
const BEETLE_MAX_SOIL: int = 3
## Soil from a beetle's ball is already restless.
const BEETLE_SOIL_AGE: float = 9.0

const CANDLE_LANE_REACH: int = 1
const CANDLE_RANGE: float = 1.6
const CANDLE_DAMAGE_FACTOR: float = 0.5

const WAIL_INTERVAL: float = 9.0
const WAIL_LANE_REACH: int = 1
const WAIL_RANGE: float = 3.0
const WAIL_STUN: float = 2.5

const KING_INTERVAL: float = 10.0
const KING_SOIL_DISTANCE: int = 2
const KING_DAMAGE_FACTOR: float = 0.5

## Too heavy to be held by roots.
const HEAVY_KINDS: Array[EnemyKind] = [EnemyKind.PEAT_COLOSSUS, EnemyKind.HOLLOW_KING]
## Life rings lost in a breakthrough, 1 for all others.
const RINGS_LOST: Dictionary = {EnemyKind.PEAT_COLOSSUS: 2, EnemyKind.HOLLOW_KING: MAX_LIFE_RINGS}

const LANE_CHANGE_SPEED: float = 3.0
const CONTACT_RANGE: float = 0.55
const SPAWN_POSITION: float = 10.0
const HEART_POSITION: float = -0.8

## Grave soil left alone for this long rises again as a weakened servant.
const SOIL_RISE_TIME: float = 18.0


class Defender extends RefCounted:
	var kind: DefenderKind
	var lane: int
	var tile: int
	var position: float
	var health: float
	var max_health: float
	var shot_timer: float = 0.0
	## Seconds until a frightened defender acts again.
	var stun_time: float = 0.0
	## Soil eaten by a moss bear.
	var growths: int = 0
	var seeds: int = 0
	## A charging stag runs through everything and cannot be bitten.
	var is_charging: bool = false
	var trampled: Array[Enemy] = []


class Enemy extends RefCounted:
	var kind: EnemyKind
	var lane: int
	## Follows the lane smoothly when an enemy changes it.
	var visible_lane: float
	var position: float
	var health: float
	var max_health: float
	var shield: float = 0.0
	var bell_timer: float = 0.0
	## Counts up to the next special ability.
	var ability_timer: float = 0.0
	var carried_soil: int = 0
	var damage_factor: float = 1.0
	var speed_factor: float = 1.0
	var is_lit: bool = false
	var is_guarded: bool = false
	## Remaining seconds in which no toad can push this enemy.
	var push_immunity: float = 0.0
	## The yew currently holding this enemy, or null.
	var held_by: Defender = null
	## Risen servants crumble completely, so the cycle always ends.
	var leaves_soil: bool = true
	var is_risen: bool = false

	func take_damage(base_amount: float) -> void:
		var amount: float = base_amount * damage_factor
		var absorbed: float = minf(shield, amount)
		shield -= absorbed
		health -= amount - absorbed


class GraveSoil extends RefCounted:
	var lane: int
	var tile: int
	var age: float = 0.0
	var compost_progress: float = 0.0


class Projectile extends RefCounted:
	var lane: float
	var position: float
	var target: Enemy
	var speed: float
	var damage: float
	## Clods of grave soil look different from ghost owls.
	var is_clod: bool


class PendingSpawn extends RefCounted:
	var time: float
	var kind: EnemyKind
	var lane: int


var sap: int = DEFAULT_START_SAP
var life_rings: int = MAX_LIFE_RINGS
var outcome: Outcome = Outcome.RUNNING
var elapsed: float = 0.0
var defenders: Array[Defender] = []
var enemies: Array[Enemy] = []
var soils: Array[GraveSoil] = []
var projectiles: Array[Projectile] = []

var _waves: Array[Dictionary] = []
var _heart_interval: float = DEFAULT_HEART_INTERVAL
var _heart_timer: float = 0.0
var _pending: Array[PendingSpawn] = []
var _random: RandomNumberGenerator = RandomNumberGenerator.new()


## The same seed always produces the same order of enemies and lanes.
func _init(waves: Array[Dictionary], random_seed: int = 1) -> void:
	_waves = waves
	_random.seed = random_seed
	for wave: Dictionary in waves:
		_schedule_wave(wave)
	_pending.sort_custom(func(a: PendingSpawn, b: PendingSpawn) -> bool: return a.time < b.time)


## Creates a battle from an entry of LevelCatalog.LEVELS.
static func from_level(level: Dictionary, random_seed: int) -> LaneBattle:
	var waves: Array[Dictionary] = []
	waves.assign(level["waves"])
	var battle: LaneBattle = LaneBattle.new(waves, random_seed)
	battle.sap = int(level["start_sap"])
	battle._heart_interval = float(level["heart_interval"])
	for grave: Vector2i in level["old_graves"]:
		battle.add_soil(grave.y, grave.x)
	return battle


func can_place(kind: DefenderKind, lane: int, tile: int) -> bool:
	return (
		outcome == Outcome.RUNNING
		and lane >= 0
		and lane < LANE_COUNT
		and tile >= 0
		and tile < TILE_COUNT
		and sap >= int(COSTS[kind])
		and defender_at(lane, tile) == null
	)


func place(kind: DefenderKind, lane: int, tile: int) -> bool:
	if not can_place(kind, lane, tile):
		return false
	var defender: Defender = Defender.new()
	defender.kind = kind
	defender.lane = lane
	defender.tile = tile
	defender.position = float(tile)
	defender.health = float(DEFENDER_HEALTH[kind])
	defender.max_health = defender.health
	defender.seeds = BIRCH_MAX_SEEDS if kind == DefenderKind.SEED_BIRCH else 0
	defenders.append(defender)
	sap -= int(COSTS[kind])
	return true


func defender_at(lane: int, tile: int) -> Defender:
	for defender: Defender in defenders:
		if defender.lane == lane and defender.tile == tile:
			return defender
	return null


## Number of the wave that started last, or 0 before the first one.
func current_wave() -> int:
	var number: int = 0
	for wave: Dictionary in _waves:
		if elapsed >= float(wave["start"]):
			number += 1
	return number


func wave_count() -> int:
	return _waves.size()


func step(delta: float) -> void:
	if outcome != Outcome.RUNNING or delta <= 0.0:
		return
	elapsed += delta
	_grow_heart_sap(delta)
	_spawn_due_enemies()
	_update_auras()
	_update_defenders(delta)
	_update_projectiles(delta)
	_update_enemies(delta)
	_remove_fallen()
	_update_soils(delta)
	_update_outcome()


func spawn_enemy(kind: EnemyKind, lane: int, position: float) -> Enemy:
	var enemy: Enemy = Enemy.new()
	enemy.kind = kind
	enemy.lane = lane
	enemy.visible_lane = float(lane)
	enemy.position = position
	enemy.leaves_soil = kind != EnemyKind.WISP and kind != EnemyKind.FERRYMAN
	enemy.health = float(ENEMY_HEALTH[kind])
	enemy.max_health = enemy.health
	enemies.append(enemy)
	return enemy


func add_soil(lane: int, tile: int) -> GraveSoil:
	var soil: GraveSoil = GraveSoil.new()
	soil.lane = lane
	soil.tile = clampi(tile, 0, TILE_COUNT - 1)
	soils.append(soil)
	return soil


func _schedule_wave(wave: Dictionary) -> void:
	var kinds: Array[EnemyKind] = []
	var counts: Dictionary = wave["enemies"]
	for kind: EnemyKind in counts:
		for _index: int in range(int(counts[kind])):
			kinds.append(kind)
	var previous_lane: int = -1
	for index: int in range(kinds.size()):
		var swap_index: int = _random.randi_range(index, kinds.size() - 1)
		var kind: EnemyKind = kinds[swap_index]
		kinds[swap_index] = kinds[index]
		var spawn: PendingSpawn = PendingSpawn.new()
		spawn.time = float(wave["start"]) + index * float(wave["interval"])
		spawn.kind = kind
		spawn.lane = _pick_lane(previous_lane)
		previous_lane = spawn.lane
		_pending.append(spawn)


## Never picks the same lane twice in a row.
func _pick_lane(previous_lane: int) -> int:
	if previous_lane < 0:
		return _random.randi_range(0, LANE_COUNT - 1)
	return (previous_lane + _random.randi_range(1, LANE_COUNT - 1)) % LANE_COUNT


func _grow_heart_sap(delta: float) -> void:
	_heart_timer += delta
	while _heart_timer >= _heart_interval:
		_heart_timer -= _heart_interval
		sap += HEART_SAP


func _spawn_due_enemies() -> void:
	while not _pending.is_empty() and _pending[0].time <= elapsed:
		var spawn: PendingSpawn = _pending.pop_front()
		spawn_enemy(spawn.kind, spawn.lane, SPAWN_POSITION)


## Light, candles and webs only work while their source is standing and awake.
func _update_auras() -> void:
	for enemy: Enemy in enemies:
		enemy.speed_factor = 1.0
		enemy.is_lit = false
		enemy.is_guarded = false
	for defender: Defender in defenders:
		if defender.stun_time > 0.0:
			continue
		if defender.kind == DefenderKind.WEAVER_SPIDER:
			for enemy: Enemy in _enemies_near(defender, WEB_LANE_REACH, WEB_RANGE):
				enemy.speed_factor = WEB_SPEED_FACTOR
		elif defender.kind == DefenderKind.MOON_MOTH:
			for enemy: Enemy in _enemies_near(defender, MOTH_LANE_REACH, MOTH_RANGE):
				enemy.is_lit = true
	for monk: Enemy in enemies:
		if monk.kind != EnemyKind.CANDLE_MONK:
			continue
		for enemy: Enemy in enemies:
			var in_reach: bool = absi(enemy.lane - monk.lane) <= CANDLE_LANE_REACH and absf(enemy.position - monk.position) <= CANDLE_RANGE
			if in_reach and enemy.kind != EnemyKind.CANDLE_MONK:
				enemy.is_guarded = true
	for enemy: Enemy in enemies:
		enemy.damage_factor = _damage_factor(enemy)


## Moonlight outshines the candles. The king draws his strength from grave soil.
func _damage_factor(enemy: Enemy) -> float:
	var factor: float = 1.0
	if enemy.is_lit:
		factor = MOTH_DAMAGE_FACTOR
	elif enemy.is_guarded:
		factor = CANDLE_DAMAGE_FACTOR
	if is_king_protected(enemy):
		factor *= KING_DAMAGE_FACTOR
	return factor


func is_king_protected(enemy: Enemy) -> bool:
	return enemy.kind == EnemyKind.HOLLOW_KING and not soils.is_empty()


func _enemies_near(defender: Defender, lane_reach: int, tile_range: float) -> Array[Enemy]:
	var near: Array[Enemy] = []
	for enemy: Enemy in enemies:
		var in_reach: bool = (
			absi(enemy.lane - defender.lane) <= lane_reach
			and absf(enemy.position - defender.position) <= tile_range
		)
		if in_reach and enemy.health > 0.0:
			near.append(enemy)
	return near


func _update_defenders(delta: float) -> void:
	for enemy: Enemy in enemies:
		enemy.held_by = null
	for defender: Defender in defenders:
		if defender.stun_time > 0.0:
			defender.stun_time = maxf(defender.stun_time - delta, 0.0)
			continue
		match defender.kind:
			DefenderKind.THORN_WOLF:
				_update_wolf(defender, delta)
			DefenderKind.SPORE_CIRCLE:
				_compost(defender, delta)
			DefenderKind.OLD_YEW:
				_hold_enemies(defender, delta)
			DefenderKind.OWL_WILLOW:
				_update_willow(defender, delta)
			DefenderKind.SPRING_NYMPH:
				_heal_neighbours(defender, delta)
			DefenderKind.GRIM_BADGER:
				_update_badger(defender, delta)
			DefenderKind.BELL_TOAD:
				_update_toad(defender, delta)
			DefenderKind.MOSS_BEAR:
				_update_bear(defender, delta)
			DefenderKind.GHOST_STAG:
				_update_stag(defender, delta)
			DefenderKind.SEED_BIRCH:
				_grow_seeds(defender, delta)


func _update_wolf(wolf: Defender, delta: float) -> void:
	var prey: Enemy = _find_prey(wolf)
	if prey == null:
		wolf.position = move_toward(wolf.position, float(wolf.tile), WOLF_SPEED * delta)
	elif absf(prey.position - wolf.position) <= CONTACT_RANGE:
		prey.take_damage(WOLF_DAMAGE * delta)
	else:
		wolf.position = move_toward(wolf.position, prey.position, WOLF_SPEED * delta)


## Prefers the enemy that is closest to the heart tree. Enemies in biting
## contact count as prey even slightly outside the patrol area.
func _find_prey(wolf: Defender) -> Enemy:
	var prey: Enemy = null
	for enemy: Enemy in enemies:
		if enemy.lane != wolf.lane or enemy.health <= 0.0:
			continue
		var in_patrol_area: bool = absf(enemy.position - wolf.tile) <= WOLF_REACH
		var in_contact: bool = absf(enemy.position - wolf.position) <= CONTACT_RANGE
		if (in_patrol_area or in_contact) and (prey == null or enemy.position < prey.position):
			prey = enemy
	return prey


func _compost(spores: Defender, delta: float) -> void:
	for soil: GraveSoil in soils:
		var in_reach: bool = (
			absi(soil.lane - spores.lane) <= SPORE_LANE_REACH
			and absi(soil.tile - spores.tile) <= SPORE_TILE_REACH
		)
		if in_reach and soil.compost_progress < 1.0:
			soil.compost_progress += delta / COMPOST_TIME
			return


func _hold_enemies(yew: Defender, delta: float) -> void:
	var held: int = 0
	for enemy: Enemy in enemies:
		if held >= YEW_MAX_HELD:
			return
		if enemy.lane != yew.lane or enemy.health <= 0.0 or enemy.held_by != null:
			continue
		if HEAVY_KINDS.has(enemy.kind):
			continue
		if absf(enemy.position - yew.position) <= YEW_REACH:
			enemy.held_by = yew
			yew.health -= YEW_HOLD_STRAIN * delta
			held += 1


func _update_willow(willow: Defender, delta: float) -> void:
	willow.shot_timer = maxf(willow.shot_timer - delta, 0.0)
	if willow.shot_timer > 0.0:
		return
	var target: Enemy = _find_target(willow, WILLOW_LANE_REACH, WILLOW_RANGE)
	if target == null:
		return
	_launch(willow, target, OWL_SPEED, OWL_DAMAGE, false)
	willow.shot_timer = WILLOW_INTERVAL


func _find_target(shooter: Defender, lane_reach: int, tile_range: float) -> Enemy:
	var target: Enemy = null
	for enemy: Enemy in enemies:
		var in_reach: bool = (
			absi(enemy.lane - shooter.lane) <= lane_reach
			and absf(enemy.position - shooter.position) <= tile_range
		)
		if in_reach and enemy.health > 0.0 and (target == null or enemy.position < target.position):
			target = enemy
	return target


func _launch(shooter: Defender, target: Enemy, speed: float, damage: float, is_clod: bool) -> void:
	var projectile: Projectile = Projectile.new()
	projectile.lane = float(shooter.lane)
	projectile.position = shooter.position
	projectile.target = target
	projectile.speed = speed
	projectile.damage = damage
	projectile.is_clod = is_clod
	projectiles.append(projectile)


func _heal_neighbours(nymph: Defender, delta: float) -> void:
	for defender: Defender in defenders:
		var is_neighbour: bool = (
			defender != nymph
			and absi(defender.lane - nymph.lane) <= NYMPH_REACH
			and absi(defender.tile - nymph.tile) <= NYMPH_REACH
		)
		if is_neighbour and defender.health > 0.0:
			defender.health = minf(defender.health + NYMPH_HEALING * delta, defender.max_health)


## The badger throws grave soil from its lane, so it competes with the spores.
func _update_badger(badger: Defender, delta: float) -> void:
	badger.shot_timer = maxf(badger.shot_timer - delta, 0.0)
	if badger.shot_timer > 0.0:
		return
	var target: Enemy = _find_target(badger, 0, BADGER_RANGE)
	if target == null:
		return
	for soil: GraveSoil in soils:
		if soil.lane == badger.lane and absi(soil.tile - badger.tile) <= BADGER_SOIL_REACH:
			soils.erase(soil)
			_launch(badger, target, CLOD_SPEED, CLOD_DAMAGE, true)
			badger.shot_timer = BADGER_INTERVAL
			return


## The call pushes the dead of the lane back and breaks the rhythm of bells and wails.
func _update_toad(toad: Defender, delta: float) -> void:
	toad.shot_timer = maxf(toad.shot_timer - delta, 0.0)
	if toad.shot_timer > 0.0:
		return
	for enemy: Enemy in _enemies_near(toad, 0, TOAD_RANGE):
		if enemy.push_immunity > 0.0 or enemy.held_by != null or enemy.kind == EnemyKind.HOLLOW_KING:
			continue
		var push: float = TOAD_PUSH * (0.5 if HEAVY_KINDS.has(enemy.kind) else 1.0)
		enemy.position = minf(enemy.position + push, SPAWN_POSITION)
		enemy.push_immunity = PUSH_IMMUNITY
		enemy.bell_timer = 0.0
		enemy.ability_timer = 0.0
		toad.shot_timer = TOAD_INTERVAL


## Every portion of grave soil makes the bear tougher until it is full.
func _update_bear(bear: Defender, delta: float) -> void:
	for soil: GraveSoil in soils:
		if bear.growths < BEAR_MAX_GROWTHS and soil.lane == bear.lane and absi(soil.tile - bear.tile) <= BEAR_SOIL_REACH:
			soils.erase(soil)
			bear.growths += 1
			bear.max_health += BEAR_GROWTH
			bear.health += BEAR_GROWTH
			break
	var target: Enemy = _find_target(bear, 0, CONTACT_RANGE)
	if target != null:
		target.take_damage(BEAR_DAMAGE * delta)


## Tramples everything on the way out and trots back to its tile.
func _update_stag(stag: Defender, delta: float) -> void:
	if stag.is_charging:
		stag.position += STAG_CHARGE_SPEED * delta
		for enemy: Enemy in _enemies_near(stag, 0, CONTACT_RANGE):
			if not stag.trampled.has(enemy):
				stag.trampled.append(enemy)
				enemy.take_damage(STAG_DAMAGE)
		stag.is_charging = stag.position < minf(stag.tile + STAG_RANGE, SPAWN_POSITION)
		return
	stag.position = move_toward(stag.position, float(stag.tile), STAG_RETURN_SPEED * delta)
	stag.shot_timer = maxf(stag.shot_timer - delta, 0.0)
	if stag.shot_timer <= 0.0 and _find_target(stag, 0, STAG_RANGE) != null:
		stag.trampled.clear()
		stag.is_charging = true
		stag.shot_timer = STAG_INTERVAL


func _grow_seeds(birch: Defender, delta: float) -> void:
	if birch.seeds >= BIRCH_MAX_SEEDS:
		return
	birch.shot_timer += delta
	if birch.shot_timer >= BIRCH_SEED_TIME:
		birch.shot_timer = 0.0
		birch.seeds += 1


## A birch next to a fallen defender spends a seed to let it grow back.
func _regrow(fallen: Defender) -> bool:
	if fallen.kind == DefenderKind.SEED_BIRCH:
		return false
	for birch: Defender in defenders:
		var can_help: bool = (
			birch.kind == DefenderKind.SEED_BIRCH and birch.seeds > 0
			and birch.health > 0.0 and birch.stun_time <= 0.0
			and absi(birch.lane - fallen.lane) <= BIRCH_REACH
			and absi(birch.tile - fallen.tile) <= BIRCH_REACH
		)
		if can_help:
			birch.seeds -= 1
			fallen.health = fallen.max_health * REGROWN_HEALTH_SHARE
			fallen.position = float(fallen.tile)
			return true
	return false


func _update_projectiles(delta: float) -> void:
	var flying: Array[Projectile] = []
	for projectile: Projectile in projectiles:
		if projectile.target.health <= 0.0 or not enemies.has(projectile.target):
			continue
		var destination: Vector2 = Vector2(projectile.target.position, projectile.target.lane)
		var next: Vector2 = Vector2(projectile.position, projectile.lane).move_toward(destination, projectile.speed * delta)
		projectile.position = next.x
		projectile.lane = next.y
		if next.is_equal_approx(destination):
			projectile.target.take_damage(projectile.damage)
		else:
			flying.append(projectile)
	projectiles = flying


func _update_enemies(delta: float) -> void:
	# Bells may add risen servants, which start acting in the next step.
	for enemy: Enemy in enemies.duplicate():
		if enemy.health <= 0.0:
			continue
		enemy.push_immunity = maxf(enemy.push_immunity - delta, 0.0)
		enemy.visible_lane = move_toward(enemy.visible_lane, float(enemy.lane), LANE_CHANGE_SPEED * delta)
		match enemy.kind:
			EnemyKind.BELL_RINGER:
				_update_bell(enemy, delta)
			EnemyKind.GRAVE_LADY:
				_absorb_soil(enemy)
			EnemyKind.WISP:
				_change_lane(enemy, delta)
			EnemyKind.GRAVE_BEETLE:
				_collect_soil(enemy)
			EnemyKind.WAILING_WIDOW:
				_update_wail(enemy, delta)
			EnemyKind.HOLLOW_KING:
				_update_king(enemy, delta)
		var target: Defender = _find_blocking_defender(enemy)
		if target != null:
			target.health -= float(ENEMY_DAMAGE[enemy.kind]) * delta
		elif enemy.held_by == null:
			enemy.position -= float(ENEMY_SPEED[enemy.kind]) * enemy.speed_factor * delta


func _update_bell(ringer: Enemy, delta: float) -> void:
	ringer.bell_timer += delta
	if ringer.bell_timer < BELL_INTERVAL:
		return
	ringer.bell_timer -= BELL_INTERVAL
	var resting: Array[GraveSoil] = []
	for soil: GraveSoil in soils:
		if soil.lane == ringer.lane:
			_raise_servant(soil)
		else:
			resting.append(soil)
	soils = resting


func _absorb_soil(lady: Enemy) -> void:
	var remaining: Array[GraveSoil] = []
	for soil: GraveSoil in soils:
		if soil.lane == lady.lane and absf(soil.tile - lady.position) <= LADY_SOIL_REACH:
			lady.shield += LADY_SHIELD_PER_SOIL
		else:
			remaining.append(soil)
	soils = remaining


## Jumps to the neighbouring lane with fewer defenders in its way.
func _change_lane(wisp: Enemy, delta: float) -> void:
	wisp.ability_timer += delta
	if wisp.ability_timer < WISP_INTERVAL or wisp.held_by != null:
		return
	wisp.ability_timer = 0.0
	if wisp.lane == 0:
		wisp.lane = 1
	elif wisp.lane == LANE_COUNT - 1:
		wisp.lane = LANE_COUNT - 2
	else:
		var above: int = _count_defenders_ahead(wisp.lane - 1, wisp.position)
		var below: int = _count_defenders_ahead(wisp.lane + 1, wisp.position)
		wisp.lane += -1 if above < below else 1


func _count_defenders_ahead(lane: int, position: float) -> int:
	var count: int = 0
	for defender: Defender in defenders:
		if defender.lane == lane and defender.position <= position:
			count += 1
	return count


func _collect_soil(beetle: Enemy) -> void:
	for soil: GraveSoil in soils:
		if beetle.carried_soil >= BEETLE_MAX_SOIL:
			return
		if soil.lane == beetle.lane and absf(soil.tile - beetle.position) <= BEETLE_SOIL_REACH:
			beetle.carried_soil += 1
			soils.erase(soil)
			return


## Waits for listeners, then frightens all defenders in reach.
func _update_wail(widow: Enemy, delta: float) -> void:
	widow.ability_timer = minf(widow.ability_timer + delta, WAIL_INTERVAL)
	if widow.ability_timer < WAIL_INTERVAL:
		return
	for defender: Defender in defenders:
		var hears: bool = (
			absi(defender.lane - widow.lane) <= WAIL_LANE_REACH
			and absf(defender.position - widow.position) <= WAIL_RANGE
		)
		if hears and not defender.is_charging:
			defender.stun_time = WAIL_STUN
			widow.ability_timer = 0.0


## The king strews grave soil across all lanes in front of him.
func _update_king(king: Enemy, delta: float) -> void:
	king.ability_timer += delta
	if king.ability_timer < KING_INTERVAL:
		return
	king.ability_timer = 0.0
	for lane: int in range(LANE_COUNT):
		add_soil(lane, roundi(king.position) - KING_SOIL_DISTANCE)


func _raise_servant(soil: GraveSoil) -> void:
	_spawn_risen_servant(soil.lane, float(soil.tile))


func _spawn_risen_servant(lane: int, position: float) -> void:
	var servant: Enemy = spawn_enemy(EnemyKind.BONE_SERVANT, lane, position)
	servant.is_risen = true
	servant.health = RISEN_HEALTH
	servant.max_health = RISEN_HEALTH
	servant.leaves_soil = false


func _find_blocking_defender(enemy: Enemy) -> Defender:
	for defender: Defender in defenders:
		if defender.lane != enemy.lane or defender.health <= 0.0 or defender.is_charging:
			continue
		if absf(defender.position - enemy.position) <= CONTACT_RANGE:
			return defender
	return null


func _remove_fallen() -> void:
	var standing_defenders: Array[Defender] = []
	for defender: Defender in defenders:
		if defender.health > 0.0 or _regrow(defender):
			standing_defenders.append(defender)
	defenders = standing_defenders

	# Fallen ferrymen add their passengers, so the list is rebuilt first.
	var fallen: Array[Enemy] = []
	var standing_enemies: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.health <= 0.0:
			fallen.append(enemy)
		elif enemy.position <= HEART_POSITION:
			life_rings = maxi(life_rings - int(RINGS_LOST.get(enemy.kind, 1)), 0)
		else:
			standing_enemies.append(enemy)
	enemies = standing_enemies
	for enemy: Enemy in fallen:
		_leave_remains(enemy)


func _leave_remains(enemy: Enemy) -> void:
	var tile: int = roundi(enemy.position)
	if enemy.leaves_soil:
		add_soil(enemy.lane, tile)
	for _index: int in range(enemy.carried_soil):
		add_soil(enemy.lane, tile).age = BEETLE_SOIL_AGE
	for lane: int in [enemy.lane - 1, enemy.lane + 1]:
		if lane < 0 or lane >= LANE_COUNT:
			continue
		if enemy.kind == EnemyKind.PEAT_COLOSSUS:
			add_soil(lane, tile)
		elif enemy.kind == EnemyKind.FERRYMAN:
			_spawn_risen_servant(lane, enemy.position)


func _update_soils(delta: float) -> void:
	var remaining: Array[GraveSoil] = []
	for soil: GraveSoil in soils:
		soil.age += delta
		if soil.compost_progress >= 1.0:
			sap += COMPOST_SAP
		elif soil.age >= SOIL_RISE_TIME:
			_raise_servant(soil)
		else:
			remaining.append(soil)
	soils = remaining


func _update_outcome() -> void:
	if life_rings <= 0:
		outcome = Outcome.LOST
	elif _pending.is_empty() and enemies.is_empty() and soils.is_empty():
		outcome = Outcome.WON
