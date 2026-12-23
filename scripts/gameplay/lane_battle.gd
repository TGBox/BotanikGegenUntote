class_name LaneBattle
extends RefCounted

## Pure rules of a single-lane battle, decoupled from nodes and rendering.
## Positions are measured in tiles: tile 0 is next to the heart tree on the left.

enum DefenderKind { THORN_WOLF, SPORE_CIRCLE }
enum Outcome { RUNNING, WON, LOST }

const TILE_COUNT: int = 10
const MAX_LIFE_RINGS: int = 3
const START_SAP: int = 100
const HEART_SAP: int = 10
const HEART_INTERVAL: float = 4.0

const COSTS: Dictionary = {
	DefenderKind.THORN_WOLF: 50,
	DefenderKind.SPORE_CIRCLE: 40,
}
const DEFENDER_HEALTH: Dictionary = {
	DefenderKind.THORN_WOLF: 90.0,
	DefenderKind.SPORE_CIRCLE: 40.0,
}

const WOLF_REACH: float = 1.0
const WOLF_SPEED: float = 2.5
const WOLF_DAMAGE: float = 32.0

const SPORE_REACH: int = 2
const COMPOST_TIME: float = 3.0
const COMPOST_SAP: int = 20

const SERVANT_HEALTH: float = 60.0
const RISEN_HEALTH: float = 40.0
const SERVANT_SPEED: float = 0.45
const SERVANT_DAMAGE: float = 9.0
const CONTACT_RANGE: float = 0.55
const SPAWN_POSITION: float = 10.0
const HEART_POSITION: float = -0.8

## Grave soil left alone for this long rises again as a weakened servant.
const SOIL_RISE_TIME: float = 14.0

const WAVES: Array[Dictionary] = [
	{"start": 8.0, "count": 3, "interval": 6.0},
	{"start": 38.0, "count": 6, "interval": 3.5},
	{"start": 72.0, "count": 10, "interval": 3.0},
]


class Defender extends RefCounted:
	var kind: DefenderKind
	var tile: int
	var position: float
	var health: float


class Servant extends RefCounted:
	var position: float
	var health: float
	var max_health: float
	## Risen servants crumble completely, so the cycle always ends.
	var leaves_soil: bool


class GraveSoil extends RefCounted:
	var tile: int
	var age: float = 0.0
	var compost_progress: float = 0.0


var sap: int = START_SAP
var life_rings: int = MAX_LIFE_RINGS
var outcome: Outcome = Outcome.RUNNING
var elapsed: float = 0.0
var defenders: Array[Defender] = []
var servants: Array[Servant] = []
var soils: Array[GraveSoil] = []

var _heart_timer: float = 0.0
var _spawn_times: Array[float] = []


func _init(waves: Array[Dictionary] = WAVES) -> void:
	for wave: Dictionary in waves:
		for index: int in range(int(wave["count"])):
			_spawn_times.append(float(wave["start"]) + index * float(wave["interval"]))
	_spawn_times.sort()


func can_place(kind: DefenderKind, tile: int) -> bool:
	return (
		outcome == Outcome.RUNNING
		and tile >= 0
		and tile < TILE_COUNT
		and sap >= int(COSTS[kind])
		and defender_at(tile) == null
	)


func place(kind: DefenderKind, tile: int) -> bool:
	if not can_place(kind, tile):
		return false
	var defender: Defender = Defender.new()
	defender.kind = kind
	defender.tile = tile
	defender.position = float(tile)
	defender.health = float(DEFENDER_HEALTH[kind])
	defenders.append(defender)
	sap -= int(COSTS[kind])
	return true


func defender_at(tile: int) -> Defender:
	for defender: Defender in defenders:
		if defender.tile == tile:
			return defender
	return null


## Number of the wave that started last, or 0 before the first one.
func current_wave() -> int:
	var number: int = 0
	for wave: Dictionary in WAVES:
		if elapsed >= float(wave["start"]):
			number += 1
	return number


func step(delta: float) -> void:
	if outcome != Outcome.RUNNING or delta <= 0.0:
		return
	elapsed += delta
	_grow_heart_sap(delta)
	_spawn_due_servants()
	_update_defenders(delta)
	_update_servants(delta)
	_remove_fallen()
	_update_soils(delta)
	_update_outcome()


func spawn_servant(position: float, health: float = SERVANT_HEALTH, leaves_soil: bool = true) -> Servant:
	var servant: Servant = Servant.new()
	servant.position = position
	servant.health = health
	servant.max_health = health
	servant.leaves_soil = leaves_soil
	servants.append(servant)
	return servant


func add_soil(tile: int) -> GraveSoil:
	var soil: GraveSoil = GraveSoil.new()
	soil.tile = clampi(tile, 0, TILE_COUNT - 1)
	soils.append(soil)
	return soil


func _grow_heart_sap(delta: float) -> void:
	_heart_timer += delta
	while _heart_timer >= HEART_INTERVAL:
		_heart_timer -= HEART_INTERVAL
		sap += HEART_SAP


func _spawn_due_servants() -> void:
	while not _spawn_times.is_empty() and _spawn_times[0] <= elapsed:
		_spawn_times.pop_front()
		spawn_servant(SPAWN_POSITION)


func _update_defenders(delta: float) -> void:
	for defender: Defender in defenders:
		match defender.kind:
			DefenderKind.THORN_WOLF:
				_update_wolf(defender, delta)
			DefenderKind.SPORE_CIRCLE:
				_compost(defender, delta)


func _update_wolf(wolf: Defender, delta: float) -> void:
	var prey: Servant = _find_prey(wolf)
	if prey == null:
		wolf.position = move_toward(wolf.position, float(wolf.tile), WOLF_SPEED * delta)
	elif absf(prey.position - wolf.position) <= CONTACT_RANGE:
		prey.health -= WOLF_DAMAGE * delta
	else:
		wolf.position = move_toward(wolf.position, prey.position, WOLF_SPEED * delta)


## Prefers the servant that is closest to the heart tree. Servants in biting
## contact count as prey even slightly outside the patrol area.
func _find_prey(wolf: Defender) -> Servant:
	var prey: Servant = null
	for servant: Servant in servants:
		var in_patrol_area: bool = absf(servant.position - wolf.tile) <= WOLF_REACH
		var in_contact: bool = absf(servant.position - wolf.position) <= CONTACT_RANGE
		if servant.health > 0.0 and (in_patrol_area or in_contact):
			if prey == null or servant.position < prey.position:
				prey = servant
	return prey


func _compost(spores: Defender, delta: float) -> void:
	for soil: GraveSoil in soils:
		if soil.compost_progress < 1.0 and absi(soil.tile - spores.tile) <= SPORE_REACH:
			soil.compost_progress += delta / COMPOST_TIME
			return


func _update_servants(delta: float) -> void:
	for servant: Servant in servants:
		if servant.health <= 0.0:
			continue
		var target: Defender = _find_blocking_defender(servant)
		if target != null:
			target.health -= SERVANT_DAMAGE * delta
		else:
			servant.position -= SERVANT_SPEED * delta


func _find_blocking_defender(servant: Servant) -> Defender:
	for defender: Defender in defenders:
		if defender.health > 0.0 and absf(defender.position - servant.position) <= CONTACT_RANGE:
			return defender
	return null


func _remove_fallen() -> void:
	var standing_defenders: Array[Defender] = []
	for defender: Defender in defenders:
		if defender.health > 0.0:
			standing_defenders.append(defender)
	defenders = standing_defenders

	var standing_servants: Array[Servant] = []
	for servant: Servant in servants:
		if servant.health <= 0.0:
			if servant.leaves_soil:
				add_soil(roundi(servant.position))
		elif servant.position <= HEART_POSITION:
			life_rings = maxi(life_rings - 1, 0)
		else:
			standing_servants.append(servant)
	servants = standing_servants


func _update_soils(delta: float) -> void:
	var remaining: Array[GraveSoil] = []
	for soil: GraveSoil in soils:
		soil.age += delta
		if soil.compost_progress >= 1.0:
			sap += COMPOST_SAP
		elif soil.age >= SOIL_RISE_TIME:
			spawn_servant(float(soil.tile), RISEN_HEALTH, false)
		else:
			remaining.append(soil)
	soils = remaining


func _update_outcome() -> void:
	if life_rings <= 0:
		outcome = Outcome.LOST
	elif _spawn_times.is_empty() and servants.is_empty() and soils.is_empty():
		outcome = Outcome.WON
