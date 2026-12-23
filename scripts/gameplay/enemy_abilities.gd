class_name EnemyAbilities
extends RefCounted

## What each enemy does during one step of a battle.


static func ring_bell(battle: LaneBattle, ringer: LaneBattle.Enemy, delta: float) -> void:
	ringer.bell_timer += delta
	if ringer.bell_timer < LaneBattle.BELL_INTERVAL:
		return
	ringer.bell_timer -= LaneBattle.BELL_INTERVAL
	var resting: Array[LaneBattle.GraveSoil] = []
	for soil: LaneBattle.GraveSoil in battle.soils:
		if soil.lane == ringer.lane:
			battle.raise_servant(soil)
		else:
			resting.append(soil)
	battle.soils = resting


static func absorb_soil(battle: LaneBattle, lady: LaneBattle.Enemy) -> void:
	var remaining: Array[LaneBattle.GraveSoil] = []
	for soil: LaneBattle.GraveSoil in battle.soils:
		if soil.lane == lady.lane and absf(soil.tile - lady.position) <= LaneBattle.LADY_SOIL_REACH:
			lady.shield += LaneBattle.LADY_SHIELD_PER_SOIL
		else:
			remaining.append(soil)
	battle.soils = remaining


## Jumps to the neighbouring lane with fewer defenders in its way.
static func change_lane(battle: LaneBattle, wisp: LaneBattle.Enemy, delta: float) -> void:
	wisp.ability_timer += delta
	if wisp.ability_timer < LaneBattle.WISP_INTERVAL or wisp.held_by != null:
		return
	wisp.ability_timer = 0.0
	if wisp.lane == 0:
		wisp.lane = 1
	elif wisp.lane == LaneBattle.LANE_COUNT - 1:
		wisp.lane = LaneBattle.LANE_COUNT - 2
	else:
		var above: int = _count_defenders_ahead(battle, wisp.lane - 1, wisp.position)
		var below: int = _count_defenders_ahead(battle, wisp.lane + 1, wisp.position)
		wisp.lane += -1 if above < below else 1


static func _count_defenders_ahead(battle: LaneBattle, lane: int, position: float) -> int:
	var count: int = 0
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.lane == lane and defender.position <= position:
			count += 1
	return count


static func collect_soil(battle: LaneBattle, beetle: LaneBattle.Enemy) -> void:
	for soil: LaneBattle.GraveSoil in battle.soils:
		if beetle.carried_soil >= LaneBattle.BEETLE_MAX_SOIL:
			return
		if soil.lane == beetle.lane and absf(soil.tile - beetle.position) <= LaneBattle.BEETLE_SOIL_REACH:
			beetle.carried_soil += 1
			battle.soils.erase(soil)
			return


## Waits for listeners, then frightens all defenders in reach.
static func wail(battle: LaneBattle, widow: LaneBattle.Enemy, delta: float) -> void:
	widow.ability_timer = minf(widow.ability_timer + delta, LaneBattle.WAIL_INTERVAL)
	if widow.ability_timer < LaneBattle.WAIL_INTERVAL:
		return
	for defender: LaneBattle.Defender in battle.defenders:
		var hears: bool = (
			absi(defender.lane - widow.lane) <= LaneBattle.WAIL_LANE_REACH
			and absf(defender.position - widow.position) <= LaneBattle.WAIL_RANGE
		)
		if hears and not defender.is_charging:
			defender.stun_time = LaneBattle.WAIL_STUN
			widow.ability_timer = 0.0


## The king strews grave soil across all lanes in front of him.
static func strew_soil(battle: LaneBattle, king: LaneBattle.Enemy, delta: float) -> void:
	king.ability_timer += delta
	if king.ability_timer < LaneBattle.KING_INTERVAL:
		return
	king.ability_timer = 0.0
	for lane: int in range(LaneBattle.LANE_COUNT):
		battle.add_soil(lane, roundi(king.position) - LaneBattle.KING_SOIL_DISTANCE)


## Withers the nearest free tile on the way to the heart tree.
static func dry_out(battle: LaneBattle, gardener: LaneBattle.Enemy, delta: float) -> void:
	gardener.ability_timer += delta
	if gardener.ability_timer < LaneBattle.GARDENER_INTERVAL:
		return
	gardener.ability_timer = 0.0
	var nearest: int = floori(gardener.position)
	for tile: int in range(nearest, nearest - LaneBattle.GARDENER_REACH, -1):
		if battle.wither(gardener.lane, tile):
			return


## A lonely twin calls the other one back from the dead.
static func call_twin(battle: LaneBattle, shade: LaneBattle.Enemy, delta: float) -> void:
	if shade.twin == null or shade.twin.health > 0.0:
		return
	shade.twin_timer += delta
	if shade.twin_timer < LaneBattle.TWIN_RETURN_TIME:
		return
	shade.twin_timer = 0.0
	var returned: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.TWIN_SHADE, shade.twin.lane, shade.position)
	returned.twin = shade
	shade.twin = returned


## Mends the comrade that has lost the most health.
static func stitch(battle: LaneBattle, stitcher: LaneBattle.Enemy, delta: float) -> void:
	var patient: LaneBattle.Enemy = null
	for enemy: LaneBattle.Enemy in battle.comrades_near(stitcher, LaneBattle.STITCH_LANE_REACH, LaneBattle.STITCH_RANGE):
		var wound: float = enemy.max_health - enemy.health
		if wound > 0.0 and (patient == null or wound > patient.max_health - patient.health):
			patient = enemy
	if patient != null:
		patient.health = minf(patient.health + LaneBattle.STITCH_HEALING * delta, patient.max_health)


## Withered ground feeds the queen until it is revived.
static func spread_drought(battle: LaneBattle, queen: LaneBattle.Enemy, delta: float) -> void:
	queen.health = minf(queen.health + battle.withered.size() * LaneBattle.QUEEN_HEALING_PER_TILE * delta, queen.max_health)
	queen.ability_timer += delta
	if queen.ability_timer < LaneBattle.QUEEN_INTERVAL:
		return
	queen.ability_timer = 0.0
	var free_tiles: Array[Vector2i] = []
	for lane: int in range(LaneBattle.LANE_COUNT):
		for tile: int in range(clampi(floori(queen.position), 0, LaneBattle.TILE_COUNT)):
			if battle.defender_at(lane, tile) == null and battle.withered_at(lane, tile) == null:
				free_tiles.append(Vector2i(tile, lane))
	for _index: int in range(mini(LaneBattle.QUEEN_TILES, free_tiles.size())):
		var place: Vector2i = free_tiles.pop_at(battle.random_index(free_tiles.size()))
		battle.wither(place.y, place.x)
