extends RefCounted

## Unit tests for the fifth chapter: cold snaps, ice and everyone who came with them.

const STEP: float = 1.0 / 60.0
const SERVANT: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
const SNOWMAN: LaneBattle.EnemyKind = LaneBattle.EnemyKind.SNOWMAN
const WOLF: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
const YEW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OLD_YEW
const HOLLY: LaneBattle.DefenderKind = LaneBattle.DefenderKind.HOLLY


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## A far away wave keeps the battle running while a rule is tested.
func _quiet_battle() -> LaneBattle:
	var waves: Array[Dictionary] = [{"start": 9999.0, "interval": 1.0, "enemies": {SERVANT: 1}}]
	var battle: LaneBattle = LaneBattle.new(waves)
	battle.sap = 1000
	return battle


func _run(battle: LaneBattle, seconds: float) -> void:
	for _index: int in range(roundi(seconds / STEP)):
		battle.step(STEP)


func test_cold_freezes_only_those_who_stand_alone() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.frost = Frost.from_data({"first": 5.0, "period": 60.0})
	battle.place(WOLF, 0, 1)
	battle.place(YEW, 3, 1)
	battle.place(WOLF, 3, 2)
	battle.place(HOLLY, 1, 8)
	battle.place(LaneBattle.DefenderKind.FIRE_SALAMANDER, 3, 8)
	_run(battle, 2.0)
	var warns: bool = battle.frost.warning() > 0.0 and battle.defenders[0].stun_time <= 0.0
	_run(battle, 3.1)
	var frozen: Array = battle.defenders.map(func(defender: LaneBattle.Defender) -> bool: return defender.is_frozen)
	_run(battle, LaneBattle.FREEZE_TIME)
	return (
		_assert_true(warns, "The cold must announce itself")
		and _assert_true(frozen == [true, false, false, false, false], "Neighbours, holly and salamander must stay warm")
		and _assert_true(not battle.defenders[0].is_frozen and not battle.ice.is_empty(), "The cold must pass and leave ice behind")
	)


func test_ice_carries_the_dead_until_it_melts_or_breaks() -> bool:
	var battle: LaneBattle = _quiet_battle()
	for lane: int in [0, 1, 2]:
		battle.freeze_tile(lane, 7)
	var glider: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 7.4)
	var walker: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 3, 7.4)
	battle.place(WOLF, 1, 7)
	battle.place(LaneBattle.DefenderKind.FIRE_SALAMANDER, 2, 6)
	_run(battle, 1.0)
	var is_faster: bool = glider.position < walker.position - 0.1
	var is_broken: bool = battle.ice_at(1, 7) == null
	_run(battle, 2.0)
	return (
		_assert_true(is_faster, "Ice must carry the dead faster")
		and _assert_true(is_broken and battle.ice_at(2, 7) == null and battle.ice_at(0, 7) != null, "Planting breaks ice and salamanders melt it")
	)


func test_skater_glides_past_one_defender() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 5)
	battle.place(HOLLY, 0, 2)
	battle.defenders[0].stun_time = 99.0
	var skater: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.ICE_SKATER, 0, 6.0)
	_run(battle, 2.0)
	var is_past: bool = skater.position < 4.5 and battle.defenders[0].health == battle.defenders[0].max_health
	_run(battle, 5.0)
	return _assert_true(is_past and skater.position > 2.0 and skater.health < skater.max_health, "The second defender must stop her, and holly must sting")


func test_snowman_loses_his_head_unless_he_melts() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var snowman: LaneBattle.Enemy = battle.spawn_enemy(SNOWMAN, 0, 8.0)
	var melting: LaneBattle.Enemy = battle.spawn_enemy(SNOWMAN, 1, 8.0)
	snowman.health = 0.0
	melting.health = 0.0
	melting.venom_time = 1.0
	battle.step(STEP)
	var rolls_on: bool = battle.enemies == [snowman] and snowman.is_head and battle.soils.size() == 1
	_run(battle, 1.0)
	var is_fast: bool = snowman.position < 7.4
	snowman.health = 0.0
	battle.step(STEP)
	return _assert_true(rolls_on and is_fast and battle.enemies.is_empty() and battle.soils.size() == 2, "Only the head must roll on, and only once")


func test_archer_hits_the_first_defender() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 1)
	battle.place(HOLLY, 0, 4)
	battle.spawn_enemy(LaneBattle.EnemyKind.FROST_ARCHER, 0, 9.0)
	_run(battle, 6.5)
	return _assert_true(
		battle.defenders[1].health == battle.defenders[1].max_health - LaneBattle.ICICLE_DAMAGE
		and battle.defenders[0].health == battle.defenders[0].max_health, "An icicle must hit the first one in its way"
	)


func test_giant_calls_hail_and_cold_and_bursts() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var giant: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.FROST_GIANT, 1, 9.0)
	battle.place(HOLLY, 3, 1)
	_run(battle, LaneBattle.GIANT_INTERVAL + 0.1)
	var is_marked: bool = battle.hails.size() == 1
	_run(battle, 2.0)
	var is_hit: bool = battle.defenders[0].health == battle.defenders[0].max_health - LaneBattle.HAIL_DAMAGE
	_run(battle, LaneBattle.GIANT_INTERVAL - 2.0)
	var is_cold: bool = battle.frost.warning() > 0.0
	giant.take_damage(LaneBattle.GIANT_ARMOUR + 1.0)
	_run(battle, 0.1)
	var snowmen: int = battle.enemies.filter(func(enemy: LaneBattle.Enemy) -> bool: return enemy.kind == SNOWMAN).size()
	return _assert_true(is_marked and is_hit and is_cold and snowmen == 2 and not giant.has_armour, "The giant must rule the winter")


func test_dormouse_digs_up_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var idle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.DORMOUSE, 0, 0)
	_run(battle, LaneBattle.DORMOUSE_INTERVAL + 0.1)
	_run(idle, LaneBattle.DORMOUSE_INTERVAL + 0.1)
	var price: int = LaneBattle.COSTS[LaneBattle.DefenderKind.DORMOUSE]
	return _assert_true(battle.sap == idle.sap - price + LaneBattle.DORMOUSE_SAP, "The hoard must yield sap")


func test_lynx_leaps_across_lanes_and_returns() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.LYNX, 1, 3)
	var prey: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.PEAT_COLOSSUS, 2, 5.5)
	battle.spawn_enemy(SERVANT, 3, 4.0)
	_run(battle, 1.5)
	var lynx: LaneBattle.Defender = battle.defenders[0]
	var is_home: bool = is_equal_approx(lynx.position, 3.0) and is_equal_approx(lynx.visible_lane, 1.0) and not lynx.is_charging
	return _assert_true(is_home and prey.health == prey.max_health - LaneBattle.LYNX_DAMAGE, "The lynx must strike once next door and come home")
