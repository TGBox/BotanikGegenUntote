extends RefCounted

## Unit tests for the team selection rules.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_full_team_refuses_fifth_member() -> bool:
	var team: TeamSelection = TeamSelection.new()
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
		complete = complete and DefenderCatalog.NAMES.has(kind) and DefenderCatalog.HINTS.has(kind)
		complete = complete and LaneBattle.COSTS.has(kind) and LaneBattle.DEFENDER_HEALTH.has(kind)
	return _assert_true(complete, "Every defender needs name, hint, cost and health")


func test_prepare_drops_locked_and_adds_unlocked() -> bool:
	var team: TeamSelection = TeamSelection.new()
	var unlocked: Array[LaneBattle.DefenderKind] = [LaneBattle.DefenderKind.THORN_WOLF, LaneBattle.DefenderKind.GRIM_BADGER]
	team.prepare(unlocked)
	return _assert_true(team.members == unlocked, "Team must hold exactly the unlocked defenders")
