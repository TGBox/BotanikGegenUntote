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


func _run(battle: LaneBattle, seconds: float) -> void:
	for _index: int in range(roundi(seconds / STEP)):
		battle.step(STEP)


## Plays the full level: fills the plan in order and replaces fallen defenders.
func _play(plan: Array[Array], random_seed: int = 1) -> LaneBattle:
	var battle: LaneBattle = LaneBattle.new(LaneBattle.WAVES, random_seed)
	while battle.outcome == LaneBattle.Outcome.RUNNING and battle.elapsed < 400.0:
		for entry: Array in plan:
			if battle.defender_at(entry[1], entry[2]) == null:
				battle.place(entry[0], entry[1], entry[2])
				break
		battle.step(STEP)
	return battle


func test_place_pays_and_blocks_tile() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var placed: bool = battle.place(WOLF, 1, 3)
	return (
		_assert_true(placed and battle.sap == LaneBattle.START_SAP - 50, "Placing must cost sap")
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
	_run(battle, 2.5 * LaneBattle.HEART_INTERVAL)
	return _assert_true(battle.sap == LaneBattle.START_SAP + 2 * LaneBattle.HEART_SAP, "Heart tree must give sap every interval")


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


func test_level_is_lost_without_defenders() -> bool:
	var plan: Array[Array] = []
	return _assert_true(_play(plan).outcome == LaneBattle.Outcome.LOST, "Idle play must lose")


func test_mixed_defence_beats_wolves_alone() -> bool:
	var mixed_plan: Array[Array] = []
	var wolf_plan: Array[Array] = []
	for lane: int in range(LaneBattle.LANE_COUNT):
		mixed_plan.append([WOLF, lane, 5])
		wolf_plan.append([WOLF, lane, 5])
	mixed_plan.append_array([
		[SPORES, 1, 4], [SPORES, 2, 4], [WILLOW, 1, 2], [WILLOW, 2, 2],
		[YEW, 0, 6], [YEW, 1, 6], [YEW, 2, 6], [YEW, 3, 6],
		[WOLF, 0, 4], [WOLF, 3, 4], [WILLOW, 0, 2], [WILLOW, 3, 2],
		[WOLF, 1, 3], [WOLF, 2, 3], [WILLOW, 0, 1], [WILLOW, 3, 1], [WILLOW, 1, 1], [WILLOW, 2, 1],
	])
	for tile: int in [4, 6, 3, 2, 1]:
		for lane: int in range(LaneBattle.LANE_COUNT):
			wolf_plan.append([WOLF, lane, tile])
	var mixed_wins: int = 0
	var wolf_wins: int = 0
	var summary: String = ""
	for random_seed: int in range(1, 6):
		var mixed: LaneBattle = _play(mixed_plan, random_seed)
		var wolves: LaneBattle = _play(wolf_plan, random_seed)
		mixed_wins += 1 if mixed.outcome == LaneBattle.Outcome.WON else 0
		wolf_wins += 1 if wolves.outcome == LaneBattle.Outcome.WON else 0
		summary += " %d/%d@%.0fs" % [mixed.life_rings, wolves.life_rings, mixed.elapsed]
	print("Balance: gemischt %d/5, nur Wölfe %d/5 Siege | Ringe%s" % [mixed_wins, wolf_wins, summary])
	return (
		_assert_true(mixed_wins >= 4, "Mixed defence must usually win")
		and _assert_true(wolf_wins < mixed_wins, "Variety must pay off")
	)
