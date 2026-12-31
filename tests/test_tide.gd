extends RefCounted

## Unit tests for the fourth chapter: tide, waves and everyone who came with them.

const STEP: float = 1.0 / 60.0
const SERVANT: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
const WOLF: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
const YEW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OLD_YEW
const BEAVER: LaneBattle.DefenderKind = LaneBattle.DefenderKind.DAM_BEAVER
const HAULER: LaneBattle.EnemyKind = LaneBattle.EnemyKind.ANCHOR_HAULER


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


func _flood(battle: LaneBattle) -> void:
	battle.tide.call_storm(5, 100.0)
	battle.tide.edge = LaneBattle.TILE_COUNT - 5.5


func test_tide_rises_and_falls() -> bool:
	var tide: Tide = Tide.from_data({"reach": 3, "first": 5.0, "period": 20.0, "high": 8.0})
	tide.step(4.0)
	var warns: bool = tide.warning() > 0.0 and not tide.covers(9.0)
	for _index: int in range(80):
		tide.step(0.1)
	var is_high: bool = tide.covers(7.0) and not tide.covers(6.0)
	for _index: int in range(80):
		tide.step(0.1)
	return _assert_true(warns and is_high and not tide.covers(9.0), "Tide must announce itself, rise and fall")


func test_dam_keeps_its_lane_dry() -> bool:
	var battle: LaneBattle = _quiet_battle()
	_flood(battle)
	battle.place(BEAVER, 1, 8)
	return _assert_true(
		not battle.is_flooded(1, 7.0) and not battle.is_flooded(1, 8.0) and battle.is_flooded(1, 9.0) and battle.is_flooded(2, 7.0) and not battle.is_flooded(2, 3.0),
		"Only the ground behind the dam must stay dry"
	)


func test_water_carries_the_dead_and_keeps_soil_asleep() -> bool:
	var battle: LaneBattle = _quiet_battle()
	_flood(battle)
	battle.wither(3, 8)
	var swimmer: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 9.0)
	var soil: LaneBattle.GraveSoil = battle.add_soil(2, 8)
	_run(battle, 1.0)
	return (
		_assert_true(swimmer.position < 9.0 - 1.2 * LaneBattle.ENEMY_SPEED[SERVANT], "The dead must be faster in water")
		and _assert_true(is_zero_approx(soil.age) and battle.withered.is_empty(), "Water must delay soil and revive the ground")
	)


func test_surge_strikes_until_a_dam_breaks_it() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 7)
	battle.place(BEAVER, 0, 5)
	battle.place(YEW, 0, 3)
	battle.send_surge(0)
	_run(battle, 5.0)
	var is_struck: bool = battle.defender_at(0, 7).health < battle.defender_at(0, 7).max_health
	var is_safe: bool = battle.defender_at(0, 3).health == battle.defender_at(0, 3).max_health
	return _assert_true(is_struck and is_safe and battle.surges.is_empty(), "A dam must break the wave")


func test_mandrake_screams_when_it_falls() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.MANDRAKE, 1, 4)
	var near: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.NET_FISHER, 2, 5.0)
	var far: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 1, 8.0)
	battle.defender_at(1, 4).health = 0.0
	battle.step(STEP)
	return _assert_true(near.health <= 30.0 and near.daze_time > 3.0 and far.health == far.max_health, "Only the dead around it must suffer")


func test_heron_pierces_shells_and_returns() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.GREY_HERON, 0, 2)
	battle.spawn_enemy(SERVANT, 0, 4.0)
	var strong: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.SHELL_SERVANT, 0, 5.5)
	_run(battle, 0.6)
	var is_pierced: bool = strong.health == strong.max_health - LaneBattle.HERON_DAMAGE and strong.shield == LaneBattle.SHELL_STRENGTH
	_run(battle, 1.0)
	return _assert_true(is_pierced and is_equal_approx(battle.defender_at(0, 2).position, 2.0), "Heron must stab the strongest enemy and come home")


func test_venom_spreads_and_keeps_burning() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.FIRE_SALAMANDER, 0, 2)
	var first: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.GRAVE_LADY, 0, 5.0)
	var second: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.GRAVE_LADY, 0, 5.8)
	_run(battle, 2.0)
	return _assert_true(first.health < second.health and second.health < second.max_health - 5.0, "Venom must burn the target and its neighbour")


func test_sundew_leaves_no_soil() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(LaneBattle.DefenderKind.SUNDEW, 0, 4)
	var meal: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 5.0)
	_run(battle, 1.0)
	var is_stuck: bool = is_equal_approx(meal.position, 5.0)
	_run(battle, 4.0)
	return _assert_true(is_stuck and battle.enemies.is_empty() and battle.soils.is_empty(), "A digested enemy must vanish completely")


func test_beetle_throws_light_and_pinches_heavy_enemies() -> bool:
	var battle: LaneBattle = _quiet_battle()
	for lane: int in range(2):
		battle.place(LaneBattle.DefenderKind.STAG_BEETLE, lane, 3)
	var light: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 0, 3.7)
	var heavy: LaneBattle.Enemy = battle.spawn_enemy(HAULER, 1, 3.7)
	_run(battle, 0.7)
	return (
		_assert_true(light.position > 7.0 and light.health == 60.0 - LaneBattle.BEETLE_DAMAGE, "Light enemies must fly")
		and _assert_true(heavy.position < 4.0 and heavy.health < heavy.max_health, "Heavy enemies must only be pinched")
	)


func test_shells_close_again() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var servant: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.SHELL_SERVANT, 0, 9.0)
	servant.take_damage(LaneBattle.SHELL_STRENGTH + 5.0)
	_run(battle, 1.0)
	var is_open: bool = is_zero_approx(servant.shield)
	_run(battle, LaneBattle.SHELL_REST)
	return _assert_true(is_open and servant.shield == LaneBattle.SHELL_STRENGTH, "Shells must close after a rest")


func test_net_catches_the_nearest_defender() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 3)
	battle.place(WOLF, 0, 5)
	battle.spawn_enemy(LaneBattle.EnemyKind.NET_FISHER, 0, 8.0).ability_timer = LaneBattle.NET_INTERVAL
	battle.step(STEP)
	var caught: LaneBattle.Defender = battle.defender_at(0, 5)
	var is_caught: bool = caught.is_netted and battle.defender_at(0, 3).stun_time <= 0.0
	caught.health = 1000.0
	_run(battle, LaneBattle.NET_TIME + 0.1)
	return _assert_true(is_caught and not caught.is_netted, "The net must catch one defender for a while")


func test_loot_comes_back() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var comber: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.BEACHCOMBER, 0, 9.0)
	comber.ability_timer = LaneBattle.LOOT_INTERVAL
	battle.step(STEP)
	var is_stolen: bool = battle.sap == 1000 - LaneBattle.LOOT
	comber.health = 0.0
	battle.step(STEP)
	return _assert_true(is_stolen and battle.sap == 1000, "Stolen sap must come back")


func test_light_slows_one_lane_after_the_other() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 5)
	battle.place(WOLF, 1, 5)
	battle.spawn_enemy(LaneBattle.EnemyKind.LIGHTHOUSE_KEEPER, 0, 9.0)
	var starts_here: bool = battle.is_glared(battle.defender_at(0, 5)) and not battle.is_glared(battle.defender_at(1, 5))
	_run(battle, LaneBattle.BEAM_INTERVAL + 0.1)
	return _assert_true(starts_here and battle.is_glared(battle.defender_at(1, 5)), "The light must wander")


func test_bride_burns_those_who_bite() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(WOLF, 0, 5)
	battle.place(WOLF, 1, 5)
	battle.spawn_enemy(LaneBattle.EnemyKind.JELLY_BRIDE, 0, 5.0)
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, 5.0)
	_run(battle, 1.0)
	return _assert_true(battle.defender_at(0, 5).health < battle.defender_at(1, 5).health - 5.0, "The veil must burn")


func test_hauler_strikes_once_and_gets_faster() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 0, 5)
	var hauler: LaneBattle.Enemy = battle.spawn_enemy(HAULER, 0, 5.4)
	battle.step(STEP)
	var is_free: bool = hauler.held_by == null
	_run(battle, LaneBattle.ANCHOR_WINDUP + 0.1)
	var yew: LaneBattle.Defender = battle.defender_at(0, 5)
	return _assert_true(is_free and not hauler.has_anchor and yew.health < 180.0 - 100.0 and hauler.held_by == yew, "One blow, then roots can hold it")


func test_admiral_commands_the_sea_and_calls_his_crew() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.place(YEW, 2, 1)
	var admiral: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.DEEP_ADMIRAL, 0, 9.0)
	admiral.ability_timer = LaneBattle.ADMIRAL_INTERVAL
	battle.step(STEP)
	var sends_wave: bool = battle.surges.size() == 1 and battle.surges[0].lane == 2
	admiral.ability_timer = LaneBattle.ADMIRAL_INTERVAL
	admiral.health = admiral.max_health * 0.5
	_run(battle, 3.0)
	return (
		_assert_true(sends_wave and battle.is_flooded(1, 8.0), "Waves and storm tides must take turns")
		and _assert_true(battle.enemies.size() == LaneBattle.LANE_COUNT, "His crew must board the other lanes")
	)
