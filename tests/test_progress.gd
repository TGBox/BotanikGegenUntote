extends RefCounted

## Unit tests for progress, unlocking and saving.

const TEST_PATH: String = "user://test_progress.cfg"


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_new_game_offers_first_level_and_starters() -> bool:
	var progress: Progress = Progress.new()
	return (
		_assert_true(progress.is_level_unlocked(0) and not progress.is_level_unlocked(1), "Only the first level must be open")
		and _assert_true(progress.unlocked_defenders() == LevelCatalog.STARTERS, "Only starters must be available")
	)


func test_victory_unlocks_level_and_reward_once() -> bool:
	var progress: Progress = Progress.new()
	var first: bool = progress.win_level(0)
	var again: bool = progress.win_level(0)
	return (
		_assert_true(first and not again and progress.levels_won == 1, "Only the first victory must count")
		and _assert_true(progress.unlocked_defenders().has(LaneBattle.DefenderKind.OLD_YEW), "Reward must be available")
	)


func test_locked_level_cannot_be_won() -> bool:
	var progress: Progress = Progress.new()
	return _assert_true(not progress.win_level(2) and progress.levels_won == 0, "Locked level must not count")


func test_all_defenders_are_unlocked_in_the_end() -> bool:
	var progress: Progress = Progress.new()
	for index: int in range(LevelCatalog.LEVELS.size()):
		progress.win_level(index)
	return (
		_assert_true(progress.unlocked_defenders().size() == DefenderCatalog.NAMES.size(), "Every defender must be reachable")
		and _assert_true(not progress.is_level_unlocked(LevelCatalog.LEVELS.size()), "There is no level after the last one")
	)


func test_progress_survives_saving_and_loading() -> bool:
	var progress: Progress = Progress.new()
	progress.win_level(0)
	progress.win_level(1)
	var saved: bool = progress.save_to(TEST_PATH) == OK
	var loaded: Progress = Progress.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	return _assert_true(saved and loaded.levels_won == 2 and loaded.selected_level == 2, "Progress must be restored")


func test_missing_file_starts_new_game() -> bool:
	return _assert_true(Progress.load_from("user://does_not_exist.cfg").levels_won == 0, "Missing file must start a new game")
