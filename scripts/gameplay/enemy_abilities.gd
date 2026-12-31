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
		if wound > 0.0 and enemy.venom_time <= 0.0 and (patient == null or wound > patient.max_health - patient.health):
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


static func close_shells(servant: LaneBattle.Enemy) -> void:
	if servant.unhurt_time >= LaneBattle.SHELL_REST:
		servant.shield = LaneBattle.SHELL_STRENGTH


## Holds the net ready until a defender is in reach.
static func throw_net(battle: LaneBattle, fisher: LaneBattle.Enemy, delta: float) -> void:
	fisher.ability_timer = minf(fisher.ability_timer + delta, LaneBattle.NET_INTERVAL)
	if fisher.ability_timer < LaneBattle.NET_INTERVAL:
		return
	var catch: LaneBattle.Defender = null
	for defender: LaneBattle.Defender in battle.defenders:
		var distance: float = fisher.position - defender.position
		var in_reach: bool = defender.lane == fisher.lane and distance >= 0.0 and distance <= LaneBattle.NET_RANGE
		if in_reach and defender.stun_time <= 0.0 and not defender.is_charging and (catch == null or defender.position > catch.position):
			catch = defender
	if catch != null:
		catch.stun_time = LaneBattle.NET_TIME
		catch.is_netted = true
		fisher.ability_timer = 0.0


static func steal_sap(battle: LaneBattle, comber: LaneBattle.Enemy, delta: float) -> void:
	comber.ability_timer = minf(comber.ability_timer + delta, LaneBattle.LOOT_INTERVAL)
	var is_full: bool = comber.loot >= LaneBattle.MAX_LOOT
	if comber.ability_timer < LaneBattle.LOOT_INTERVAL or is_full or battle.sap < LaneBattle.LOOT:
		return
	comber.ability_timer = 0.0
	comber.loot += LaneBattle.LOOT
	battle.sap -= LaneBattle.LOOT


static func turn_light(keeper: LaneBattle.Enemy, delta: float) -> void:
	keeper.ability_timer += delta
	if keeper.ability_timer >= LaneBattle.BEAM_INTERVAL:
		keeper.ability_timer = 0.0
		keeper.beam_lane = (keeper.beam_lane + 1) % LaneBattle.LANE_COUNT


## One terrible blow, then the anchor stays behind.
static func swing_anchor(hauler: LaneBattle.Enemy, target: LaneBattle.Defender, delta: float) -> void:
	hauler.ability_timer += delta
	if hauler.ability_timer < LaneBattle.ANCHOR_WINDUP:
		return
	hauler.ability_timer = 0.0
	hauler.has_anchor = false
	target.take_damage(LaneBattle.ANCHOR_DAMAGE)


## Storm tides and waves take turns. His crew boards when he gets weaker.
static func command_sea(battle: LaneBattle, admiral: LaneBattle.Enemy, delta: float) -> void:
	if admiral.boardings < LaneBattle.BOARDING_SHARES.size() and admiral.health < admiral.max_health * LaneBattle.BOARDING_SHARES[admiral.boardings]:
		admiral.boardings += 1
		for lane: int in range(LaneBattle.LANE_COUNT):
			if lane != admiral.lane:
				battle.spawn_enemy(LaneBattle.EnemyKind.SHELL_SERVANT, lane, LaneBattle.SPAWN_POSITION)
	admiral.ability_timer += delta
	if admiral.ability_timer < LaneBattle.ADMIRAL_INTERVAL:
		return
	admiral.ability_timer = 0.0
	admiral.sea_calls += 1
	if admiral.sea_calls % 2 == 1:
		battle.send_surge(_fullest_lane(battle))
	else:
		battle.tide.call_storm(LaneBattle.STORM_REACH, LaneBattle.STORM_TIME)


## Holds the icicle ready until somebody stands in its way.
static func throw_icicle(battle: LaneBattle, archer: LaneBattle.Enemy, delta: float) -> void:
	archer.ability_timer = minf(archer.ability_timer + delta, LaneBattle.ICICLE_INTERVAL)
	if archer.ability_timer < LaneBattle.ICICLE_INTERVAL:
		return
	for defender: LaneBattle.Defender in battle.defenders:
		var distance: float = archer.position - defender.position
		if defender.lane == archer.lane and distance > 0.0 and distance <= LaneBattle.ICICLE_RANGE and not defender.is_charging:
			var icicle: LaneBattle.Icicle = LaneBattle.Icicle.new()
			icicle.lane = archer.lane
			icicle.position = archer.position - 0.4
			battle.icicles.append(icicle)
			archer.ability_timer = 0.0
			return


## Hail and cold snaps take turns. His ice bursts into two snowmen.
static func rule_winter(battle: LaneBattle, giant: LaneBattle.Enemy, delta: float) -> void:
	if giant.has_armour and (giant.shield <= 0.0 or giant.health < giant.max_health * 0.5):
		giant.has_armour = false
		giant.shield = 0.0
		for lane: int in [giant.lane - 1, giant.lane + 1]:
			if lane >= 0 and lane < LaneBattle.LANE_COUNT:
				battle.spawn_enemy(LaneBattle.EnemyKind.SNOWMAN, lane, minf(giant.position + 0.5, LaneBattle.SPAWN_POSITION))
	giant.ability_timer += delta
	if giant.ability_timer < LaneBattle.GIANT_INTERVAL:
		return
	giant.ability_timer = 0.0
	giant.sea_calls += 1
	if giant.sea_calls % 2 == 0:
		battle.frost.call_early()
		return
	var victims: Array[LaneBattle.Defender] = battle.defenders.duplicate()
	for _index: int in range(mini(LaneBattle.HAIL_COUNT, victims.size())):
		var victim: LaneBattle.Defender = victims.pop_at(battle.random_index(victims.size()))
		var hail: LaneBattle.Hail = LaneBattle.Hail.new()
		hail.lane = victim.lane
		hail.tile = victim.tile
		battle.hails.append(hail)


static func _fullest_lane(battle: LaneBattle) -> int:
	var counts: Array[int] = []
	counts.resize(LaneBattle.LANE_COUNT)
	for defender: LaneBattle.Defender in battle.defenders:
		counts[defender.lane] += 1
	return counts.find(counts.max())
