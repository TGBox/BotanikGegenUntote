extends RefCounted

## Unit tests for the roots that sleep beside the lanes.

const STEP: float = 1.0 / 60.0
const SERVANT: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
const COLOSSUS: LaneBattle.EnemyKind = LaneBattle.EnemyKind.PEAT_COLOSSUS
const KING: LaneBattle.EnemyKind = LaneBattle.EnemyKind.HOLLOW_KING


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _quiet_battle() -> LaneBattle:
	var waves: Array[Dictionary] = [{"start": 9999.0, "interval": 1.0, "enemies": {SERVANT: 1}}]
	return LaneBattle.new(waves)


func _run(battle: LaneBattle, seconds: float) -> void:
	for _index: int in range(roundi(seconds / STEP)):
		battle.step(STEP)


func test_root_sweeps_its_lane_once() -> bool:
	var battle: LaneBattle = _quiet_battle()
	battle.spawn_enemy(COLOSSUS, 1, LaneBattle.HEART_POSITION)
	battle.spawn_enemy(SERVANT, 1, 8.0)
	var neighbour: LaneBattle.Enemy = battle.spawn_enemy(SERVANT, 2, 8.0)
	_run(battle, 0.1)
	var spares_far_ones: bool = battle.enemies.size() == 2
	_run(battle, 1.0)
	var is_swept: bool = battle.enemies == [neighbour] and battle.soils.is_empty() and battle.life_rings == LaneBattle.MAX_LIFE_RINGS
	battle.spawn_enemy(SERVANT, 1, LaneBattle.HEART_POSITION)
	_run(battle, 0.1)
	return (
		_assert_true(spares_far_ones and is_swept, "A root must sweep its whole lane, one after the other")
		and _assert_true(battle.life_rings == LaneBattle.MAX_LIFE_RINGS - 1, "A root must strike only once")
		and _assert_true(not battle.roots[2].is_awake, "Other roots must keep sleeping")
	)


func test_boss_withstands_a_root() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var king: LaneBattle.Enemy = battle.spawn_enemy(KING, 0, LaneBattle.HEART_POSITION)
	_run(battle, 1.0)
	var is_hurt: bool = is_equal_approx(king.health, king.max_health - LaneBattle.ROOT_BOSS_DAMAGE)
	return _assert_true(is_hurt and king.position > 0.5 and battle.outcome == LaneBattle.Outcome.RUNNING, "A root must hurt and throw back a boss")


func test_root_returns_stolen_sap() -> bool:
	var battle: LaneBattle = _quiet_battle()
	var thief: LaneBattle.Enemy = battle.spawn_enemy(LaneBattle.EnemyKind.BEACHCOMBER, 3, LaneBattle.HEART_POSITION)
	thief.loot = 30
	var sap: int = battle.sap
	_run(battle, 0.1)
	return _assert_true(battle.sap == sap + 30, "Stolen sap must come back")
