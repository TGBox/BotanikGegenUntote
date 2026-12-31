extends RefCounted

## Unit tests for the lane battle rules.

const STEP: float = 1.0 / 60.0
const WOLF: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
const SPORES: LaneBattle.DefenderKind = LaneBattle.DefenderKind.SPORE_CIRCLE
const YEW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OLD_YEW
const WILLOW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OWL_WILLOW
const NYMPH: LaneBattle.DefenderKind = LaneBattle.DefenderKind.SPRING_NYMPH
const BADGER: LaneBattle.DefenderKind = LaneBattle.DefenderKind.GRIM_BADGER
const SERVANT: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
const RINGER: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BELL_RINGER
const LADY: LaneBattle.EnemyKind = LaneBattle.EnemyKind.GRAVE_LADY


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## A far away wave keeps the battle running while a rule is tested.
func _quiet_battle() -> LaneBattle:
	var waves: Array[Dictionary] = [{"start": 9999.0, "interval": 1.0, "enemies": {SERVANT: 1}}]
	return LaneBattle.new(waves)


## The root of this lane has already struck.
func _spend_root(battle: LaneBattle, lane: int) -> void:
	battle.roots[lane].is_awake = true
	battle.roots[lane].age = 9.0


func _run(battle: LaneBattle, seconds: float) -> void:
	for _index: int in range(roundi(seconds / STEP)):
		battle.step(STEP)


func test_place_pays_and_blocks_tile() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var placed: bool = battle.place(WOLF, 1, 3)
	return (
		_assert_true(placed and battle.sap == LaneBattle.DEFAULT_START_SAP - 50, "Placing must cost sap")
		and _assert_true(not battle.can_place(SPORES, 1, 3), "Occupied tile must be refused")
		and _assert_true(battle.can_place(SPORES, 2, 3), "Same tile in another lane must be free")
		and _assert_true(not battle.can_place(SPORES, 0, LaneBattle.TILE_COUNT), "Tile outside must be refused")
		and _assert_true(not battle.can_place(SPORES, LaneBattle.LANE_COUNT, 0), "Lane outside must be refused")
	)


func test_place_refused_without_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 49
	return _assert_true(not battle.place(WOLF, 0, 0) and battle.sap == 49, "Too little sap must refuse placement")


func test_heart_tree_gives_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	_run(battle, 2.5 * LaneBattle.DEFAULT_HEART_INTERVAL)
	return _assert_true(battle.sap == LaneBattle.DEFAULT_START_SAP + 2 * LaneBattle.HEART_SAP, "Heart tree must give sap every interval")


func test_wolf_defeats_servant_which_leaves_soil() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 2, 4)
	battle.spawn_enemy(SERVANT, 2, 5.0)
	_run(battle, 4.0)
	return (
		_assert_true(battle.enemies.is_empty(), "Wolf must defeat a single servant")
		and _assert_true(battle.soils.size() == 1 and battle.soils[0].lane == 2, "Defeated servant must leave soil in its lane")
		and _assert_true(battle.defenders.size() == 1, "Wolf must survive a single servant")
	)


func test_wolf_ignores_other_lanes() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 4)
	var servant: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 1, 4.5)
	_run(battle, 2.0)
	return _assert_true(servant.health == servant.max_health and servant.position < 4.0, "Other lanes must not be affected")


func test_spores_turn_soil_into_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(SPORES, 1, 4)
	battle.add_soil(2, 6)
	battle.add_soil(1, 7)
	battle.add_soil(3, 4)
	_run(battle, LaneBattle.COMPOST_TIME + 0.5)
	return _assert_true(battle.soils.size() == 2, "Only soil in reach must be composted")


func test_neglected_soil_rises_only_once() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.add_soil(0, 9)
	_run(battle, LaneBattle.SOIL_RISE_TIME + 0.1)
	var risen: bool = _assert_true(battle.enemies.size() == 1 and battle.soils.is_empty(), "Neglected soil must rise")
	battle.enemies[0].health = 0.0
	_run(battle, 0.1)
	return risen and _assert_true(battle.soils.is_empty(), "Risen servant must not leave soil")


func test_yew_holds_two_enemies_and_tires() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 4)
	for _index: int in range(3):
		battle.spawn_enemy(SERVANT, 0, 5.4)
	_run(battle, 1.0)
	var held: int = 0
	for enemy: LaneBattle.Enemy in battle.enemies:
		held += 1 if enemy.held_by != null and is_equal_approx(enemy.position, 5.4) else 0
	return (
		_assert_true(held == LaneBattle.YEW_MAX_HELD, "Yew must hold exactly two enemies in place")
		and _assert_true(battle.defenders[0].health < 180.0, "Holding must strain the yew")
	)


func test_willow_hits_neighbouring_lane_only() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WILLOW, 0, 2)
	var near: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 1, 6.0)
	var far: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 2, 5.0)
	_run(battle, 1.5)
	return _assert_true(near.health < near.max_health and far.health == far.max_health, "Owls must reach only neighbouring lanes")


func test_nymph_heals_neighbours_only() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 500
	battle.place(NYMPH, 1, 4)
	battle.place(WOLF, 2, 5)
	battle.place(WOLF, 1, 6)
	for defender: LaneBattle.Defender in battle.defenders:
		defender.health = 20.0
	_run(battle, 2.0)
	return (
		_assert_true(is_equal_approx(battle.defender_at(2, 5).health, 20.0 + 2.0 * LaneBattle.NYMPH_HEALING), "Neighbour must be healed")
		and _assert_true(battle.defender_at(1, 6).health == 20.0, "Distant defender must not be healed")
		and _assert_true(battle.defender_at(1, 4).health == 20.0, "Nymph must not heal itself")
	)


func test_badger_throws_soil_from_own_lane() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(BADGER, 0, 3)
	var servant: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 7.0)
	battle.add_soil(1, 4)
	_run(battle, 1.0)
	var waited: bool = servant.health == servant.max_health
	battle.add_soil(0, 5)
	_run(battle, 1.0)
	return (
		_assert_true(waited, "Badger must not throw without soil in its lane")
		and _assert_true(servant.health == servant.max_health - LaneBattle.CLOD_DAMAGE, "Thrown soil must hurt")
		and _assert_true(battle.soils.size() == 1, "Thrown soil must be used up")
	)


func test_bell_raises_soil_in_own_lane() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_enemy(RINGER, 1, 9.0)
	_run(battle, LaneBattle.BELL_INTERVAL - 0.5)
	battle.add_soil(1, 5)
	battle.add_soil(2, 5)
	_run(battle, 1.0)
	return _assert_true(battle.enemies.size() == 2 and battle.soils.size() == 1 and battle.soils[0].lane == 2, "Bell must raise soil in its own lane")


func test_lady_turns_soil_into_shield() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var lady: LaneBattle.Enemy = battle.spawn_enemy(LADY, 3, 6.0)
	battle.add_soil(3, 6)
	battle.step(STEP)
	var shielded: bool = lady.shield == LaneBattle.LADY_SHIELD_PER_SOIL and battle.soils.is_empty()
	lady.take_damage(50.0)
	return (
		_assert_true(shielded, "Lady must absorb soil as shield")
		and _assert_true(lady.shield == 0.0 and lady.health == lady.max_health - 10.0, "Shield must absorb damage first")
	)


func test_breakthrough_costs_life_ring() -> bool:
	var battle: LaneBattle = _quiet_battle()
	_spend_root(battle, 0)
	battle.spawn_enemy(SERVANT, 0, 0.0)
	_run(battle, 3.0)
	return _assert_true(battle.life_rings == LaneBattle.MAX_LIFE_RINGS - 1 and battle.enemies.is_empty(), "Breakthrough must cost one ring")


func test_battle_is_won_when_nothing_is_left() -> bool:
	var no_waves: Array[Dictionary] = []
	var battle: LaneBattle = LaneBattle.new(no_waves)
	battle.add_soil(0, 5)
	battle.step(STEP)
	var still_running: bool = battle.outcome == LaneBattle.Outcome.RUNNING
	battle.soils.clear()
	battle.step(STEP)
	return _assert_true(still_running and battle.outcome == LaneBattle.Outcome.WON, "Battle must be won only once soil is gone")


func test_web_slows_neighbouring_lanes() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.WEAVER_SPIDER, 1, 5)
	var caught: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 2, 5.5)
	var free: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 3, 5.5)
	_run(battle, 1.0)
	return _assert_true(is_equal_approx((5.5 - free.position) * LaneBattle.WEB_SPEED_FACTOR, 5.5 - caught.position), "Webs must slow the neighbouring lane")


func test_toad_pushes_and_resets_bell_once() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 500
	battle.place(LaneBattle.DefenderKind.BELL_TOAD, 0, 2)
	battle.place(LaneBattle.DefenderKind.BELL_TOAD, 0, 3)
	var ringer: LaneBattle.Enemy = battle.spawn_enemy(RINGER, 0, 6.0)
	ringer.bell_timer = 5.0
	battle.step(STEP)
	return (
		_assert_true(ringer.position > 6.5 and ringer.position < 7.1, "Only one toad may push the same enemy")
		and _assert_true(ringer.bell_timer < 0.1, "The call must break the rhythm of the bell")
	)


func test_moonlight_outshines_candles() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.MOON_MOTH, 0, 4)
	battle.spawn_enemy(LaneBattle.EnemyKind.CANDLE_MONK, 2, 6.0)
	var lit: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 1, 6.0)
	var guarded: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 3, 6.0)
	battle.step(STEP)
	return (
		_assert_true(lit.damage_factor == LaneBattle.MOTH_DAMAGE_FACTOR, "Light must win against candles")
		and _assert_true(guarded.damage_factor == LaneBattle.CANDLE_DAMAGE_FACTOR, "Candles must protect the dead around")
	)


func test_bear_grows_three_times() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.MOSS_BEAR, 0, 4)
	for _index: int in range(4):
		battle.add_soil(0, 5)
	_run(battle, 0.5)
	var bear: LaneBattle.Defender = battle.defender_at(0, 4)
	return _assert_true(battle.soils.size() == 1 and bear.max_health == 200.0 + 3 * LaneBattle.BEAR_GROWTH, "Bear must be full after three portions")


func test_stag_tramples_every_enemy_once_and_returns() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.GHOST_STAG, 0, 1)
	var first: LaneBattle.Enemy = battle.spawn_enemy(LADY, 0, 4.0)
	var second: LaneBattle.Enemy = battle.spawn_enemy(LADY, 0, 5.0)
	_run(battle, 2.5)
	return (
		_assert_true(first.health == 160.0 - LaneBattle.STAG_DAMAGE and second.health == first.health, "Each enemy must be hit once")
		and _assert_true(battle.defender_at(0, 1).position == 1.0, "Stag must return to its tile")
	)


func test_birch_regrows_neighbour_for_a_seed() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 500
	battle.place(LaneBattle.DefenderKind.SEED_BIRCH, 1, 3)
	battle.place(WOLF, 0, 4)
	battle.place(WOLF, 0, 6)
	battle.defender_at(0, 4).health = 0.0
	battle.defender_at(0, 6).health = 0.0
	battle.step(STEP)
	return (
		_assert_true(battle.defender_at(0, 4) != null and battle.defender_at(0, 4).health == 45.0, "Neighbour must grow back")
		and _assert_true(battle.defender_at(0, 6) == null, "Defenders far away must fall")
		and _assert_true(battle.defender_at(1, 3).seeds == LaneBattle.BIRCH_MAX_SEEDS - 1, "Regrowing must cost a seed")
	)


func test_wisp_changes_to_the_emptier_lane() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(SPORES, 0, 0)
	var wisp: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.WISP, 1, 9.0)
	_run(battle, LaneBattle.WISP_INTERVAL + 0.1)
	return _assert_true(wisp.lane == 2, "Wisp must avoid the guarded lane")


func test_beetle_carries_soil_and_drops_it() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.add_soil(0, 6)
	var beetle: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.GRAVE_BEETLE, 0, 6.0)
	battle.step(STEP)
	var picked: bool = battle.soils.is_empty() and beetle.carried_soil == 1
	beetle.health = 0.0
	battle.step(STEP)
	return _assert_true(picked and battle.soils.size() == 2, "Beetle must drop its ball and its own remains")


func test_wail_stuns_neighbouring_lanes_for_a_while() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(SPORES, 0, 4)
	battle.place(SPORES, 3, 4)
	battle.spawn_enemy(LaneBattle.EnemyKind.WAILING_WIDOW, 1, 6.0).ability_timer = LaneBattle.WAIL_INTERVAL
	battle.step(STEP)
	var near: LaneBattle.Defender = battle.defender_at(0, 4)
	var is_right: bool = near.stun_time > 0.0 and battle.defender_at(3, 4).stun_time == 0.0
	_run(battle, LaneBattle.WAIL_STUN + 0.1)
	return _assert_true(is_right and near.stun_time == 0.0, "Wail must reach neighbours and wear off")


func test_ferryman_leaves_passengers_and_colossus_leaves_soil() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_enemy(LaneBattle.EnemyKind.FERRYMAN, 1, 7.0).health = 0.0
	battle.step(STEP)
	var passengers: int = battle.enemies.size()
	battle.spawn_enemy(LaneBattle.EnemyKind.PEAT_COLOSSUS, 0, 5.0).health = 0.0
	battle.step(STEP)
	return (
		_assert_true(passengers == 2 and battle.enemies[0].lane == 0 and battle.enemies[1].lane == 2, "Two servants must step out")
		and _assert_true(battle.soils.size() == 2, "Colossus must cover its own and the existing neighbouring lane")
	)


func test_roots_cannot_hold_the_colossus() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 4)
	var colossus: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.PEAT_COLOSSUS, 0, 5.4)
	battle.step(STEP)
	return _assert_true(colossus.held_by == null, "Colossus must be too heavy")


func test_king_is_protected_by_soil() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var king: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.HOLLOW_KING, 1, 9.0)
	battle.step(STEP)
	var bare: float = king.damage_factor
	king.ability_timer = LaneBattle.KING_INTERVAL
	battle.step(STEP)
	battle.step(STEP)
	return (
		_assert_true(battle.soils.size() == LaneBattle.LANE_COUNT, "King must strew soil in every lane")
		and _assert_true(bare == 1.0 and king.damage_factor == LaneBattle.KING_DAMAGE_FACTOR, "Soil must protect the king")
	)


func test_mirror_reflects_three_shots() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WILLOW, 0, 4)
	var knight: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.MIRROR_KNIGHT, 0, 8.9)
	var willow: LaneBattle.Defender = battle.defender_at(0, 4)
	_run(battle, 2.0)
	var lost: float = willow.max_health - willow.health
	var untouched: bool = knight.health == knight.max_health and knight.mirror < LaneBattle.MIRROR_STRENGTH
	_run(battle, 6.0)
	return _assert_true(lost > 0.0 and untouched and knight.mirror == 0 and knight.health < knight.max_health, "Mirror must reflect and then break")


func test_withered_tile_blocks_until_snail_revives_it() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.wither(1, 4)
	var blocked: bool = not battle.can_place(WOLF, 1, 4)
	battle.place(LaneBattle.DefenderKind.DEW_SNAIL, 0, 3)
	_run(battle, LaneBattle.REVIVE_TIME + 0.1)
	return _assert_true(blocked and battle.can_place(WOLF, 1, 4), "Snail must revive withered ground")


func test_compost_revives_withered_ground() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.wither(0, 5)
	battle.add_soil(1, 5).compost_progress = 1.0
	battle.step(STEP)
	return _assert_true(battle.withered.is_empty(), "Fresh compost must revive the ground around it")


func test_twin_returns_unless_both_fall() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_twins(0, 9.0)
	battle.enemies[0].health = 0.0
	battle.step(STEP)
	var alone: bool = battle.enemies.size() == 1 and battle.soils.is_empty()
	_run(battle, LaneBattle.TWIN_RETURN_TIME + 0.1)
	var returned: bool = battle.enemies.size() == 2
	for enemy: LaneBattle.Enemy in battle.enemies:
		enemy.health = 0.0
	battle.step(STEP)
	return (
		_assert_true(alone and returned, "The standing twin must call the other one back")
		and _assert_true(battle.enemies.is_empty() and not battle.soils.is_empty(), "Both twins together must stay dead")
	)


func test_fog_hides_from_distant_shooters_until_lit() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 500
	battle.place(WILLOW, 0, 3)
	battle.spawn_enemy(LaneBattle.EnemyKind.FOG_BEARER, 0, 7.8)
	_run(battle, 0.5)
	var hidden: bool = battle.projectiles.is_empty()
	battle.place(LaneBattle.DefenderKind.MOON_MOTH, 1, 6)
	_run(battle, 0.1)
	return _assert_true(hidden and not battle.projectiles.is_empty(), "Light must reveal hidden enemies")


func test_stitcher_heals_and_piper_hurries() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_STITCHER, 0, 8.0)
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_PIPER, 0, 8.0)
	var patient: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 1, 8.0)
	patient.health = 20.0
	_run(battle, 1.0)
	return (
		_assert_true(patient.health > 30.0, "Stitcher must heal comrades")
		and _assert_true(patient.speed_factor == LaneBattle.PIPER_SPEED_FACTOR, "Piper must hurry comrades")
	)


func test_pit_traps_enemy() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.PIT_MOLE, 0, 3)
	var servant: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 4.4)
	_run(battle, 1.0)
	return _assert_true(servant.trapped_time > 0.0 and servant.health == 40.0 and servant.position > 4.2, "Enemy must be stuck in the pit")


func test_chestnut_bounces_to_other_enemies() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.HORSE_CHESTNUT, 1, 2)
	for lane: int in [1, 0, 0]:
		battle.spawn_enemy(LADY, lane, 6.0)
	_run(battle, 1.5)
	var hurt: int = 0
	for enemy: LaneBattle.Enemy in battle.enemies:
		hurt += 1 if enemy.health < enemy.max_health else 0
	return _assert_true(hurt == 3, "One chestnut must hit three enemies")


func test_echo_repeats_shots_and_resin_absorbs() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 500
	battle.place(WILLOW, 0, 3)
	battle.place(LaneBattle.DefenderKind.ECHO_BAT, 1, 3)
	battle.place(LaneBattle.DefenderKind.RESIN_PINE, 0, 2)
	battle.spawn_enemy(SERVANT, 0, 7.5)
	battle.step(STEP)
	var willow: LaneBattle.Defender = battle.defender_at(0, 3)
	willow.take_damage(LaneBattle.RESIN_STRENGTH + 5.0)
	return (
		_assert_true(battle.projectiles.size() == 2, "Bat must repeat the shot")
		and _assert_true(willow.health == willow.max_health - 5.0, "Resin must absorb damage first")
	)


func test_swarm_reaches_other_lanes() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.FIREFLY_SWARM, 0, 4)
	var servant: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 3, 7.0)
	_run(battle, 2.0)
	return _assert_true(servant.health < servant.max_health and servant.is_lit, "Swarm must sting and light up enemies")


func test_digging_up_returns_half_of_the_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 3)
	battle.defender_at(0, 3).has_acted = true
	var before: int = battle.sap
	var dug: bool = battle.dig_up(0, 3)
	return _assert_true(dug and battle.sap == before + 25 and battle.defender_at(0, 3) == null and not battle.dig_up(0, 3), "Digging up must free the tile and refund half")


func test_mistaken_purchase_returns_the_full_price() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var before: int = battle.sap
	battle.place(WOLF, 0, 3)
	battle.place(LaneBattle.DefenderKind.OLD_YEW, 1, 3)
	_run(battle, 1.0)
	var undone: bool = battle.undo_purchase() and battle.defender_at(1, 3) == null and battle.undo_purchase()
	var is_free: bool = battle.defenders.is_empty() and not battle.undo_purchase()
	return _assert_true(undone and is_free and battle.sap >= before, "Undoing must return the full price")


func test_undo_ends_after_a_while_and_after_acting() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 3)
	battle.spawn_enemy(SERVANT, 0, 3.0)
	battle.step(STEP)
	var fighter: LaneBattle.Defender = battle.defender_at(0, 3)
	var has_fought: bool = battle.last_purchase() == null and battle.refund(fighter) < 50
	battle.place(WOLF, 2, 3)
	var is_fresh: bool = battle.last_purchase() == battle.defender_at(2, 3)
	battle.elapsed += LaneBattle.REGRET_TIME
	return _assert_true(has_fought and is_fresh and battle.last_purchase() == null, "Only fresh and idle defenders can be undone")


func test_springs_heal_defenders() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.springs = [Vector2i(3, 0)]
	battle.place(WOLF, 0, 3)
	battle.defender_at(0, 3).health = 50.0
	_run(battle, 1.0)
	return _assert_true(battle.defender_at(0, 3).health > 53.0, "Springs must heal")


func test_queen_feeds_on_withered_ground() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var queen: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.DROUGHT_QUEEN, 0, 9.0)
	queen.ability_timer = LaneBattle.QUEEN_INTERVAL
	queen.health = 1000.0
	battle.step(STEP)
	var spread: bool = battle.withered.size() == LaneBattle.QUEEN_TILES
	_run(battle, 1.0)
	return _assert_true(spread and queen.health > 1002.0, "Queen must spread drought and heal")


func test_endless_battle_grows_and_never_ends_by_itself() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(GameMode.BATTLES[GameMode.Kind.ENDLESS], 1)
	while battle.elapsed < 200.0:
		battle.step(1.0 / 30.0)
		for enemy: LaneBattle.Enemy in battle.enemies:
			enemy.health = 0.0
		battle.soils.clear()
	return (
		_assert_true(battle.outcome == LaneBattle.Outcome.RUNNING and battle.current_wave() >= 5, "Endless battle must keep sending waves")
		and _assert_true(EndlessWaves.budget_for(20) > 2 * EndlessWaves.budget_for(8), "Waves must grow")
	)


func test_bosses_ignore_toads_and_old_bark() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.BELL_TOAD, 0, 5)
	var queen: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.DROUGHT_QUEEN, 0, 8.0)
	queen.ability_timer = 5.0
	battle.step(STEP)
	var is_steady: bool = queen.position < 8.0 and queen.ability_timer > 5.0
	battle.spares_first_breakthrough = true
	_spend_root(battle, 0)
	queen.position = LaneBattle.HEART_POSITION
	battle.step(STEP)
	return _assert_true(is_steady and battle.outcome == LaneBattle.Outcome.LOST, "Bosses must not be pushed or spared")


func test_gated_nights_wait_for_the_player_and_end() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(GameMode.BATTLES[GameMode.Kind.WANDER], 1)
	battle.is_gated = true
	battle.final_wave = 2
	var calls: int = 0
	while battle.elapsed < 200.0 and battle.outcome == LaneBattle.Outcome.RUNNING:
		battle.step(1.0 / 30.0)
		for enemy: LaneBattle.Enemy in battle.enemies:
			enemy.health = 0.0
		battle.soils.clear()
		if battle.awaits_call:
			calls += 1
			battle.call_next_wave()
	return _assert_true(calls == 1 and battle.outcome == LaneBattle.Outcome.WON, "Two nights need one break and then end")
