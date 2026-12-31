extends RefCounted

## Unit tests for the team selection rules.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_full_team_refuses_sixth_member() -> bool:
	var team: TeamSelection = TeamSelection.new()
	team.toggle(LaneBattle.DefenderKind.SPRING_NYMPH)
	var added: bool = team.toggle(LaneBattle.DefenderKind.GRIM_BADGER)
	return _assert_true(not added and team.members.size() == TeamSelection.MAX_SIZE, "Full team must refuse new members")


func test_member_can_be_replaced() -> bool:
	var team: TeamSelection = TeamSelection.new()
	team.toggle(LaneBattle.DefenderKind.THORN_WOLF)
	var added: bool = team.toggle(LaneBattle.DefenderKind.GRIM_BADGER)
	return _assert_true(added and not team.members.has(LaneBattle.DefenderKind.THORN_WOLF), "Freed slot must be usable")


func test_empty_team_is_not_ready() -> bool:
	var team: TeamSelection = TeamSelection.new()
	for kind: LaneBattle.DefenderKind in team.members.duplicate():
		team.toggle(kind)
	return _assert_true(not team.is_ready(), "Empty team must not start a battle")


func test_every_defender_has_texts_and_values() -> bool:
	var complete: bool = true
	for kind: LaneBattle.DefenderKind in LaneBattle.DefenderKind.values():
		complete = complete and DefenderCatalog.NAMES.has(kind) and DefenderCatalog.HINTS.has(kind) and DefenderCatalog.LORE.has(kind)
		complete = complete and LaneBattle.COSTS.has(kind) and LaneBattle.DEFENDER_HEALTH.has(kind)
	return _assert_true(complete, "Every defender needs name, hint, cost and health")


func test_team_survives_saving_and_loading() -> bool:
	var path: String = "user://test_team.cfg"
	var team: TeamSelection = TeamSelection.new()
	team.toggle(LaneBattle.DefenderKind.THORN_WOLF)
	team.toggle(LaneBattle.DefenderKind.MOSS_BEAR)
	var saved: bool = team.save_to(path) == OK
	var loaded: TeamSelection = TeamSelection.load_from(path)
	DirAccess.remove_absolute(path)
	return _assert_true(saved and loaded.members == team.members, "Team must be restored")


func test_guide_explains_wolf_soil_and_spores() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(LevelCatalog.LEVELS[0], 1)
	var guide: TutorialGuide = TutorialGuide.new()
	var starts_with_wolf: bool = guide.hint_for(battle).contains("Dornenwolf")
	battle.place(LaneBattle.DefenderKind.THORN_WOLF, 0, 5)
	battle.add_soil(0, 6)
	var warns: bool = guide.hint_for(battle).begins_with("Totenerde")
	battle.place(LaneBattle.DefenderKind.SPORE_CIRCLE, 0, 4)
	for _index: int in range(200):
		battle.step(1.0 / 60.0)
		guide.hint_for(battle)
	return _assert_true(starts_with_wolf and warns and guide.hint_for(battle).is_empty(), "Guide must react and end")


func test_blessings_change_the_battle() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(LevelCatalog.LEVELS[0], 1)
	var sap: int = battle.sap
	BlessingCatalog.apply(BlessingCatalog.Kind.MORNING_DEW, battle)
	BlessingCatalog.apply(BlessingCatalog.Kind.DEEP_ROOTS, battle)
	BlessingCatalog.apply(BlessingCatalog.Kind.OLD_BARK, battle)
	battle.roots[1].is_awake = true
	battle.roots[1].age = 9.0
	battle.place(LaneBattle.DefenderKind.THORN_WOLF, 0, 9)
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, LaneBattle.HEART_POSITION)
	battle.step(0.01)
	var is_spared: bool = battle.life_rings == LaneBattle.MAX_LIFE_RINGS
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, LaneBattle.HEART_POSITION)
	battle.step(0.01)
	return (
		_assert_true(battle.sap == sap + 60 - 50 and battle.defenders[0].max_health == 108.0, "Dew and roots must work")
		and _assert_true(is_spared and battle.life_rings == LaneBattle.MAX_LIFE_RINGS - 1, "Bark must spare only one breakthrough")
	)


func test_blessings_unlock_with_rings() -> bool:
	var team: TeamSelection = TeamSelection.new()
	var few: Array[BlessingCatalog.Kind] = BlessingCatalog.unlocked(10)
	team.cycle_blessing(few)
	var first: BlessingCatalog.Kind = team.blessing
	team.cycle_blessing(few)
	return (
		_assert_true(few.size() == 2 and first == BlessingCatalog.Kind.MORNING_DEW and team.blessing == BlessingCatalog.Kind.NONE, "Blessings must cycle")
		and _assert_true(BlessingCatalog.unlocked(3 * LevelCatalog.LEVELS.size()).size() == BlessingCatalog.NAMES.size(), "All blessings must be reachable")
	)


func test_prepare_drops_locked_and_adds_unlocked() -> bool:
	var team: TeamSelection = TeamSelection.new()
	var unlocked: Array[LaneBattle.DefenderKind] = [LaneBattle.DefenderKind.THORN_WOLF, LaneBattle.DefenderKind.GRIM_BADGER]
	team.prepare(unlocked)
	return _assert_true(team.members == unlocked, "Team must hold exactly the unlocked defenders")


func test_every_enemy_has_texts_and_values_and_a_level() -> bool:
	var introduced: Array[LaneBattle.EnemyKind] = []
	for index: int in range(LevelCatalog.LEVELS.size()):
		introduced.append_array(LevelCatalog.new_enemies(index))
	var complete: bool = introduced.size() == LaneBattle.EnemyKind.size()
	for kind: LaneBattle.EnemyKind in LaneBattle.EnemyKind.values():
		complete = complete and EnemyCatalog.NAMES.has(kind) and EnemyCatalog.HINTS.has(kind) and EnemyCatalog.LORE.has(kind) and introduced.has(kind)
		complete = complete and LaneBattle.ENEMY_HEALTH.has(kind) and LaneBattle.ENEMY_SPEED.has(kind) and LaneBattle.ENEMY_DAMAGE.has(kind)
	return _assert_true(complete, "Every enemy needs texts, values and a first level")
