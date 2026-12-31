extends RefCounted

## Plays every level with a simple bot to keep the difficulty in check.

const STEP: float = 1.0 / 30.0
const SEEDS: int = 3
const WOLF: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
const SPORES: LaneBattle.DefenderKind = LaneBattle.DefenderKind.SPORE_CIRCLE
const YEW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OLD_YEW
const WILLOW: LaneBattle.DefenderKind = LaneBattle.DefenderKind.OWL_WILLOW
const MOTH: LaneBattle.DefenderKind = LaneBattle.DefenderKind.MOON_MOTH
const BEAR: LaneBattle.DefenderKind = LaneBattle.DefenderKind.MOSS_BEAR
const SWARM: LaneBattle.DefenderKind = LaneBattle.DefenderKind.FIREFLY_SWARM
const HERON: LaneBattle.DefenderKind = LaneBattle.DefenderKind.GREY_HERON


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## Places the plan in order and replaces fallen defenders.
func _play(level: Dictionary, plan: Array[Array], random_seed: int) -> LaneBattle:
	var battle: LaneBattle = LaneBattle.from_level(level, random_seed)
	while battle.outcome == LaneBattle.Outcome.RUNNING and battle.elapsed < 400.0:
		for entry: Array in plan:
			var is_free: bool = battle.defender_at(entry[1], entry[2]) == null and battle.withered_at(entry[1], entry[2]) == null
			if is_free:
				battle.place(entry[0], entry[1], entry[2])
				break
		battle.step(STEP)
	return battle


## Uses only defenders that are unlocked when the level is reached.
func _create_plan(level_index: int) -> Array[Array]:
	var progress: Progress = Progress.new()
	progress.levels_won = level_index
	var unlocked: Array[LaneBattle.DefenderKind] = progress.unlocked_defenders()
	# Bears replace the yews, so the team never exceeds its limit.
	var guard: LaneBattle.DefenderKind = BEAR if unlocked.has(BEAR) else YEW
	var wishes: Array[Array] = []
	for lane: int in range(LaneBattle.LANE_COUNT):
		wishes.append([WOLF, lane, 5])
	wishes.append_array([
		[SPORES, 1, 4], [SPORES, 2, 4], [WILLOW, 1, 2], [WILLOW, 2, 2],
		[guard, 0, 6], [guard, 1, 6], [guard, 2, 6], [guard, 3, 6], [MOTH, 1, 3], [MOTH, 2, 3],
		[WOLF, 0, 4], [WOLF, 3, 4], [WILLOW, 0, 2], [WILLOW, 3, 2],
		[WOLF, 1, 3], [WOLF, 2, 3], [WILLOW, 0, 1], [WILLOW, 3, 1], [WILLOW, 1, 1], [WILLOW, 2, 1],
		[WOLF, 0, 3], [WOLF, 3, 3], [WOLF, 1, 0], [WOLF, 2, 0],
	])
	# A swarm covers all lanes, so it takes the place of the willows later on.
	if unlocked.has(SWARM):
		wishes = wishes.filter(func(entry: Array) -> bool: return entry[0] != WILLOW)
		wishes.insert(10, [SWARM, 1, 2])
		wishes.insert(11, [SWARM, 2, 2])
	# Herons bring down the heavy enemies by the sea and take over from the moths.
	if unlocked.has(HERON):
		wishes = wishes.filter(func(entry: Array) -> bool: return entry[0] != MOTH and entry != [WOLF, 1, 3] and entry != [WOLF, 2, 3])
		for place: Vector2i in [Vector2i(3, 1), Vector2i(3, 2), Vector2i(2, 0), Vector2i(2, 3)]:
			wishes.insert(12, [HERON, place.y, place.x])
	return wishes.filter(func(entry: Array) -> bool: return unlocked.has(entry[0]))


## LEVELS=1-5 limits the slow balance check, so that parts can run side by side.
func _chosen_levels() -> Array:
	var part: PackedStringArray = OS.get_environment("LEVELS").split("-", false)
	if part.size() == 2:
		return range(part[0].to_int() - 1, part[1].to_int())
	return range(LevelCatalog.LEVELS.size())


func test_every_level_can_be_won_with_unlocked_defenders() -> bool:
	var all_won: bool = true
	for index: int in _chosen_levels():
		var summary: String = ""
		for random_seed: int in range(1, SEEDS + 1):
			var battle: LaneBattle = _play(LevelCatalog.LEVELS[index], _create_plan(index), random_seed)
			all_won = all_won and battle.outcome == LaneBattle.Outcome.WON
			var spent: int = battle.roots.filter(func(root: LaneBattle.SleepingRoot) -> bool: return root.is_awake).size()
			summary += " %d Ringe/%d Wurzeln/%.0f s" % [battle.life_rings, spent, battle.elapsed]
		print("Balance Level %d:%s" % [index + 1, summary])
	return _assert_true(all_won, "Every level must be winnable")


func test_every_level_is_lost_without_defenders() -> bool:
	var all_lost: bool = true
	var empty_plan: Array[Array] = []
	for level: Dictionary in LevelCatalog.LEVELS:
		all_lost = all_lost and _play(level, empty_plan, 1).outcome == LaneBattle.Outcome.LOST
	return _assert_true(all_lost, "Idle play must lose")


func test_wolves_alone_lose_the_last_level() -> bool:
	var plan: Array[Array] = []
	for tile: int in [5, 4, 6, 3, 2, 1]:
		for lane: int in range(LaneBattle.LANE_COUNT):
			plan.append([WOLF, lane, tile])
	var wins: int = 0
	for random_seed: int in range(1, SEEDS + 1):
		var battle: LaneBattle = _play(LevelCatalog.LEVELS.back(), plan, random_seed)
		wins += 1 if battle.outcome == LaneBattle.Outcome.WON else 0
	return _assert_true(wins == 0, "The last level must require variety")
