extends RefCounted

## Unit tests for the single-lane battle rules.

const STEP: float = 1.0 / 60.0
const NO_WAVES: Array[Dictionary] = []


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## A far away wave keeps the battle running while a rule is tested.
func _quiet_battle() -> LaneBattle:
	var waves: Array[Dictionary] = [{"start": 9999.0, "count": 1, "interval": 1.0}]
	return LaneBattle.new(waves)


func _run(battle: LaneBattle, seconds: float) -> void:
	for _index: int in range(roundi(seconds / STEP)):
		battle.step(STEP)


## Plays the full level by placing defenders in order as soon as sap allows.
func _play(plan: Array[Array]) -> LaneBattle:
	var battle: LaneBattle = LaneBattle.new()
	while battle.outcome == LaneBattle.Outcome.RUNNING and battle.elapsed < 300.0:
		for entry: Array in plan:
			if battle.defender_at(entry[1]) == null:
				battle.place(entry[0], entry[1])
				break
		battle.step(STEP)
	return battle


func test_place_pays_and_blocks_tile() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var placed: bool = battle.place(LaneBattle.DefenderKind.THORN_WOLF, 3)
	return (
		_assert_true(placed and battle.sap == 50, "Placing must cost sap")
		and _assert_true(not battle.place(LaneBattle.DefenderKind.SPORE_CIRCLE, 3), "Occupied tile must be refused")
		and _assert_true(not battle.place(LaneBattle.DefenderKind.SPORE_CIRCLE, 10), "Tile outside the lane must be refused")
	)


func test_place_refused_without_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.sap = 49
	return _assert_true(not battle.place(LaneBattle.DefenderKind.THORN_WOLF, 0) and battle.sap == 49, "Too little sap must refuse placement")


func test_heart_tree_gives_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	_run(battle, 9.0)
	return _assert_true(battle.sap == LaneBattle.START_SAP + 2 * LaneBattle.HEART_SAP, "Heart tree must give sap every interval")


func test_wolf_defeats_servant_which_leaves_soil() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.THORN_WOLF, 4)
	battle.spawn_servant(5.0)
	_run(battle, 5.0)
	return (
		_assert_true(battle.servants.is_empty(), "Wolf must defeat a single servant")
		and _assert_true(battle.soils.size() == 1, "Defeated servant must leave soil")
		and _assert_true(battle.defenders.size() == 1, "Wolf must survive a single servant")
	)


func test_spores_turn_soil_into_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.SPORE_CIRCLE, 4)
	battle.add_soil(6)
	battle.add_soil(7)
	var sap_before: int = battle.sap
	_run(battle, 3.5)
	return (
		_assert_true(battle.sap == sap_before + LaneBattle.COMPOST_SAP, "Soil in reach must become sap")
		and _assert_true(battle.soils.size() == 1 and battle.soils[0].tile == 7, "Soil out of reach must stay")
	)


func test_neglected_soil_rises_only_once() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.add_soil(5)
	_run(battle, LaneBattle.SOIL_RISE_TIME + 0.1)
	var risen: bool = _assert_true(battle.servants.size() == 1 and battle.soils.is_empty(), "Neglected soil must rise")
	battle.servants[0].health = 0.0
	_run(battle, 0.1)
	return risen and _assert_true(battle.soils.is_empty(), "Risen servant must not leave soil")


func test_breakthrough_costs_life_ring() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_servant(0.0)
	_run(battle, 3.0)
	return _assert_true(battle.life_rings == LaneBattle.MAX_LIFE_RINGS - 1 and battle.servants.is_empty(), "Breakthrough must cost one ring")


func test_battle_is_won_when_nothing_is_left() -> bool:
	var battle: LaneBattle = LaneBattle.new(NO_WAVES)
	battle.add_soil(5)
	battle.step(STEP)
	var still_running: bool = battle.outcome == LaneBattle.Outcome.RUNNING
	battle.soils.clear()
	battle.step(STEP)
	return _assert_true(still_running and battle.outcome == LaneBattle.Outcome.WON, "Battle must be won only once soil is gone")


func test_level_is_lost_without_defenders() -> bool:
	var plan: Array[Array] = []
	return _assert_true(_play(plan).outcome == LaneBattle.Outcome.LOST, "Idle play must lose")


func test_mixed_defence_beats_wolves_alone() -> bool:
	var wolf: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
	var spores: LaneBattle.DefenderKind = LaneBattle.DefenderKind.SPORE_CIRCLE
	var mixed_plan: Array[Array] = [[wolf, 5], [spores, 4], [wolf, 3], [wolf, 6], [spores, 2], [wolf, 1]]
	var wolf_plan: Array[Array] = [[wolf, 5], [wolf, 4], [wolf, 3], [wolf, 6], [wolf, 2], [wolf, 1]]
	var mixed: LaneBattle = _play(mixed_plan)
	var wolves: LaneBattle = _play(wolf_plan)
	print("Balance: gemischt %d Ringe nach %.0f s, nur Wölfe %d Ringe nach %.0f s" % [mixed.life_rings, mixed.elapsed, wolves.life_rings, wolves.elapsed])
	return (
		_assert_true(mixed.outcome == LaneBattle.Outcome.WON, "Mixed defence must win")
		and _assert_true(wolves.life_rings < mixed.life_rings, "Composting must pay off")
	)
