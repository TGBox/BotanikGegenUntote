class_name HedgehogAlley
extends RefCounted

## Rules of the hedgehog alley: aimed rollers sweep the dead off all lanes.
## Places are measured in tiles as Vector2(position, lane).

enum RollerKind { HEDGEHOG, BOULDER, EMBER_CONE }

const NAMES: Dictionary = {
	RollerKind.HEDGEHOG: "Igel",
	RollerKind.BOULDER: "Findling",
	RollerKind.EMBER_CONE: "Glutzapfen",
}
const HINTS: Dictionary = {
	RollerKind.HEDGEHOG: "Prallt an Gegnern und am Rand ab. Kommt er zurück, ist er sofort wieder bereit.",
	RollerKind.BOULDER: "Rollt langsam und geradeaus durch alles hindurch.",
	RollerKind.EMBER_CONE: "Zerspringt beim ersten Treffer und verbrennt alles ringsum.",
}
const SPEEDS: Dictionary = {
	RollerKind.HEDGEHOG: 7.5,
	RollerKind.BOULDER: 4.0,
	RollerKind.EMBER_CONE: 7.0,
}
const DAMAGES: Dictionary = {
	RollerKind.HEDGEHOG: 70.0,
	RollerKind.BOULDER: 180.0,
	RollerKind.EMBER_CONE: 110.0,
}
const SLOT_COUNT: int = 3
const REFILL_TIME: float = 2.3
## Out of ten rollers this many are boulders and ember cones.
const RARE_SHARE: float = 0.15
const LAUNCH_PLACE: Vector2 = Vector2(-0.7, 1.5)
const TOP_EDGE: float = -0.35
const BOTTOM_EDGE: float = LaneBattle.LANE_COUNT - 0.65
const MAX_ANGLE: float = 1.35
const HIT_RANGE: float = 0.55
const SOIL_RANGE: float = 0.6
const BLAST_RANGE: float = 1.5
## How strongly a hit pushes a hedgehog aside.
const DEFLECTION: float = 0.9
const MAX_HITS: int = 6
## The second hit of a roller counts four times, the third nine times and so on.
const POINTS_PER_HIT: int = 10
const POINTS_PER_SOIL: int = 5
const WAVE_COUNT: int = 10
const WALKING_PACE: float = 2.0
## Price of each guest and the wave from which on it may appear.
const GUESTS: Dictionary = {
	LaneBattle.EnemyKind.WISP: Vector2i(1, 2),
	LaneBattle.EnemyKind.BELL_RINGER: Vector2i(2, 3),
	LaneBattle.EnemyKind.GRAVE_BEETLE: Vector2i(2, 4),
	LaneBattle.EnemyKind.MIRROR_KNIGHT: Vector2i(3, 5),
	LaneBattle.EnemyKind.CANDLE_MONK: Vector2i(3, 6),
	LaneBattle.EnemyKind.BONE_PIPER: Vector2i(3, 7),
	LaneBattle.EnemyKind.FERRYMAN: Vector2i(3, 8),
	LaneBattle.EnemyKind.PEAT_COLOSSUS: Vector2i(7, 9),
}


class Roller extends RefCounted:
	var kind: RollerKind
	var place: Vector2
	var velocity: Vector2
	var hits: int = 0
	## Enemies that are still touched do not count twice.
	var touching: Array[LaneBattle.Enemy] = []
	var is_done: bool = false


## A short report about something that just happened, for effects and sounds.
class Strike extends RefCounted:
	var place: Vector2
	var points: int
	var chain: int
	var is_blast: bool = false


var battle: LaneBattle
var points: int = 0
var longest_chain: int = 0
## Loaded rollers. Empty slots hold -1.
var slots: Array[int] = []
var rollers: Array[Roller] = []
## Collected during a step and emptied by whoever shows them.
var strikes: Array[Strike] = []

var _refill_timer: float = 0.0
var _random: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(random_seed: int) -> void:
	_random.seed = random_seed
	var level: Dictionary = GameMode.BATTLES[GameMode.Kind.ALLEY].duplicate()
	level["waves"] = _create_waves()
	battle = LaneBattle.from_level(level, random_seed)
	battle.walking_pace = WALKING_PACE
	slots.resize(SLOT_COUNT)
	slots.fill(RollerKind.HEDGEHOG)


func _create_waves() -> Array[Dictionary]:
	var waves: Array[Dictionary] = []
	var start: float = 4.0
	for number: int in range(1, WAVE_COUNT + 1):
		var budget: int = 6 + number * 4 + number * number / 3
		var enemies: Dictionary = {}
		var guests: Array = GUESTS.keys().filter(func(kind: LaneBattle.EnemyKind) -> bool: return GUESTS[kind].y <= number)
		for _index: int in range(mini(2, guests.size())):
			var kind: LaneBattle.EnemyKind = guests.pop_at(_random.randi_range(0, guests.size() - 1))
			var price: int = GUESTS[kind].x
			var count: int = mini(_random.randi_range(1, 1 + number / 3), budget / 2 / price)
			if count > 0:
				enemies[kind] = count
				budget -= count * price
		enemies[LaneBattle.EnemyKind.BONE_SERVANT] = budget
		var interval: float = 1.3 - number * 0.085
		var size: int = 0
		for kind: LaneBattle.EnemyKind in enemies:
			size += int(enemies[kind])
		waves.append({"start": start, "interval": interval, "enemies": enemies})
		start += size * interval + 6.0
	return waves


func step(delta: float) -> void:
	if battle.outcome != LaneBattle.Outcome.RUNNING or delta <= 0.0:
		return
	_refill(delta)
	for roller: Roller in rollers:
		_roll(roller, delta)
	rollers = rollers.filter(func(roller: Roller) -> bool: return not roller.is_done)
	battle.step(delta)


func can_launch(slot: int) -> bool:
	return battle.outcome == LaneBattle.Outcome.RUNNING and slot >= 0 and slot < slots.size() and slots[slot] >= 0


## The direction is limited, so that no roller leaves the alley backwards.
static func aim(goal: Vector2) -> Vector2:
	var angle: float = clampf((goal - LAUNCH_PLACE).angle(), -MAX_ANGLE, MAX_ANGLE)
	return Vector2.from_angle(angle)


func launch(slot: int, goal: Vector2) -> bool:
	if not can_launch(slot):
		return false
	var roller: Roller = Roller.new()
	roller.kind = slots[slot] as RollerKind
	roller.place = LAUNCH_PLACE
	roller.velocity = aim(goal) * float(SPEEDS[roller.kind])
	rollers.append(roller)
	slots[slot] = -1
	return true


## Share of the waiting time that has passed for the next free slot.
func refill_progress() -> float:
	return _refill_timer / REFILL_TIME


func _refill(delta: float) -> void:
	if not slots.has(-1):
		_refill_timer = 0.0
		return
	_refill_timer += delta
	if _refill_timer < REFILL_TIME:
		return
	_refill_timer = 0.0
	var luck: float = _random.randf()
	var kind: RollerKind = RollerKind.HEDGEHOG
	if luck < RARE_SHARE:
		kind = RollerKind.BOULDER
	elif luck < RARE_SHARE * 2.0:
		kind = RollerKind.EMBER_CONE
	slots[slots.find(-1)] = kind


func _roll(roller: Roller, delta: float) -> void:
	roller.place += roller.velocity * delta
	if (roller.place.y < TOP_EDGE and roller.velocity.y < 0.0) or (roller.place.y > BOTTOM_EDGE and roller.velocity.y > 0.0):
		roller.velocity.y *= -1.0
	if roller.place.x > LaneBattle.SPAWN_POSITION + 0.4:
		roller.is_done = true
	elif roller.place.x < LAUNCH_PLACE.x and roller.velocity.x < 0.0:
		_return_home(roller)
	for soil: LaneBattle.GraveSoil in battle.soils.duplicate():
		if roller.place.distance_to(Vector2(soil.tile, soil.lane)) <= SOIL_RANGE:
			battle.soils.erase(soil)
			_report(roller.place, POINTS_PER_SOIL, 0)
	for enemy: LaneBattle.Enemy in battle.enemies:
		var is_touched: bool = enemy.health > 0.0 and roller.place.distance_to(Vector2(enemy.position, enemy.visible_lane)) <= HIT_RANGE
		if not is_touched:
			roller.touching.erase(enemy)
		elif not roller.touching.has(enemy) and not roller.is_done:
			roller.touching.append(enemy)
			_hit(roller, enemy)


## A hedgehog that finds its way back is ready again at once.
func _return_home(roller: Roller) -> void:
	roller.is_done = true
	if roller.kind == RollerKind.HEDGEHOG and slots.has(-1):
		slots[slots.find(-1)] = RollerKind.HEDGEHOG


func _hit(roller: Roller, enemy: LaneBattle.Enemy) -> void:
	roller.hits += 1
	longest_chain = maxi(longest_chain, roller.hits)
	_report(roller.place, POINTS_PER_HIT * roller.hits * roller.hits, roller.hits)
	if roller.kind == RollerKind.EMBER_CONE:
		_explode(roller)
		return
	enemy.take_damage(float(DAMAGES[roller.kind]))
	if roller.kind == RollerKind.BOULDER:
		return
	var speed: float = roller.velocity.length()
	var away: Vector2 = (roller.place - Vector2(enemy.position, enemy.visible_lane)).normalized()
	if enemy.mirror > 0:
		enemy.mirror -= 1
		roller.velocity.x = -absf(roller.velocity.x)
	elif LaneBattle.HEAVY_KINDS.has(enemy.kind):
		roller.velocity = roller.velocity.bounce(away) if roller.velocity.dot(away) < 0.0 else roller.velocity
	else:
		roller.velocity = _slanted(roller.velocity.normalized() + away * DEFLECTION) * speed
	if roller.hits >= MAX_HITS:
		roller.is_done = true


## Keeps a hedgehog from running straight up and down forever.
static func _slanted(direction: Vector2) -> Vector2:
	var slanted: Vector2 = direction.normalized()
	if absf(slanted.x) < 0.3:
		slanted.x = 0.3 if slanted.x >= 0.0 else -0.3
	return slanted.normalized()


func _explode(roller: Roller) -> void:
	roller.is_done = true
	var chain: int = 0
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.health > 0.0 and roller.place.distance_to(Vector2(enemy.position, enemy.visible_lane)) <= BLAST_RANGE:
			enemy.take_damage(float(DAMAGES[roller.kind]))
			chain += 1
	# The first enemy has already been counted by the hit itself.
	for number: int in range(2, chain + 1):
		_report(roller.place, POINTS_PER_HIT * number * number, number)
	longest_chain = maxi(longest_chain, chain)
	strikes.back().is_blast = true


func _report(place: Vector2, earned: int, chain: int) -> void:
	points += earned
	var strike: Strike = Strike.new()
	strike.place = place
	strike.points = earned
	strike.chain = chain
	strikes.append(strike)
