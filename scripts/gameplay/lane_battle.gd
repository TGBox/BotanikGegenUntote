class_name LaneBattle
extends RefCounted

## Pure rules of a battle across several lanes, decoupled from nodes and rendering.
## Positions are measured in tiles: tile 0 is next to the heart tree on the left.

enum DefenderKind { THORN_WOLF, SPORE_CIRCLE, OLD_YEW, OWL_WILLOW, SPRING_NYMPH, GRIM_BADGER }
enum EnemyKind { BONE_SERVANT, BELL_RINGER, GRAVE_LADY }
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
}
const DEFENDER_HEALTH: Dictionary = {
	DefenderKind.THORN_WOLF: 90.0,
	DefenderKind.SPORE_CIRCLE: 40.0,
	DefenderKind.OLD_YEW: 180.0,
	DefenderKind.OWL_WILLOW: 50.0,
	DefenderKind.SPRING_NYMPH: 50.0,
	DefenderKind.GRIM_BADGER: 70.0,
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

const ENEMY_HEALTH: Dictionary = {
	EnemyKind.BONE_SERVANT: 60.0,
	EnemyKind.BELL_RINGER: 90.0,
	EnemyKind.GRAVE_LADY: 160.0,
}
const ENEMY_SPEED: Dictionary = {
	EnemyKind.BONE_SERVANT: 0.45,
	EnemyKind.BELL_RINGER: 0.35,
	EnemyKind.GRAVE_LADY: 0.3,
}
const ENEMY_DAMAGE: Dictionary = {
	EnemyKind.BONE_SERVANT: 9.0,
	EnemyKind.BELL_RINGER: 6.0,
	EnemyKind.GRAVE_LADY: 16.0,
}
const RISEN_HEALTH: float = 40.0
const BELL_INTERVAL: float = 7.0
const LADY_SOIL_REACH: float = 1.0
const LADY_SHIELD_PER_SOIL: float = 40.0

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
	var shot_timer: float = 0.0


class Enemy extends RefCounted:
	var kind: EnemyKind
	var lane: int
	var position: float
	var health: float
	var max_health: float
	var shield: float = 0.0
	var bell_timer: float = 0.0
	## The yew currently holding this enemy, or null.
	var held_by: Defender = null
	## Risen servants crumble completely, so the cycle always ends.
	var leaves_soil: bool = true

	func take_damage(amount: float) -> void:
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
	enemy.position = position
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


func _update_defenders(delta: float) -> void:
	for enemy: Enemy in enemies:
		enemy.held_by = null
	for defender: Defender in defenders:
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
			var max_health: float = float(DEFENDER_HEALTH[defender.kind])
			defender.health = minf(defender.health + NYMPH_HEALING * delta, max_health)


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
		match enemy.kind:
			EnemyKind.BELL_RINGER:
				_update_bell(enemy, delta)
			EnemyKind.GRAVE_LADY:
				_absorb_soil(enemy)
		var target: Defender = _find_blocking_defender(enemy)
		if target != null:
			target.health -= float(ENEMY_DAMAGE[enemy.kind]) * delta
		elif enemy.held_by == null:
			enemy.position -= float(ENEMY_SPEED[enemy.kind]) * delta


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


func _raise_servant(soil: GraveSoil) -> void:
	var servant: Enemy = spawn_enemy(EnemyKind.BONE_SERVANT, soil.lane, float(soil.tile))
	servant.health = RISEN_HEALTH
	servant.max_health = RISEN_HEALTH
	servant.leaves_soil = false


func _find_blocking_defender(enemy: Enemy) -> Defender:
	for defender: Defender in defenders:
		if defender.lane != enemy.lane or defender.health <= 0.0:
			continue
		if absf(defender.position - enemy.position) <= CONTACT_RANGE:
			return defender
	return null


func _remove_fallen() -> void:
	var standing_defenders: Array[Defender] = []
	for defender: Defender in defenders:
		if defender.health > 0.0:
			standing_defenders.append(defender)
	defenders = standing_defenders

	var standing_enemies: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.health <= 0.0:
			if enemy.leaves_soil:
				add_soil(enemy.lane, roundi(enemy.position))
		elif enemy.position <= HEART_POSITION:
			life_rings = maxi(life_rings - 1, 0)
		else:
			standing_enemies.append(enemy)
	enemies = standing_enemies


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
