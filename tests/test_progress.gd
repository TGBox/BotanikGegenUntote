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


func test_records_only_improve_and_are_saved() -> bool:
	var progress: Progress = Progress.new()
	var first: bool = progress.record_rings(0, 2)
	var worse: bool = progress.record_rings(0, 1)
	progress.record_result(GameMode.Kind.ENDLESS, 9)
	progress.record_result(GameMode.Kind.ALLEY, 340)
	var saved: bool = progress.save_to(TEST_PATH) == OK
	var loaded: Progress = Progress.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	return (
		_assert_true(first and not worse and saved, "Only better results must be recorded")
		and _assert_true(loaded.best_rings[0] == 2 and loaded.records[GameMode.Kind.ENDLESS] == 9 and loaded.records[GameMode.Kind.ALLEY] == 340, "Records must be restored")
	)


func test_save_file_of_older_versions_still_works() -> bool:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(Progress.SECTION, "levels_won", 6)
	file.save(TEST_PATH)
	var loaded: Progress = Progress.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	return _assert_true(loaded.levels_won == 6 and loaded.best_rings.size() == LevelCatalog.LEVELS.size(), "Old progress must be kept")


func test_chapters_cover_all_levels() -> bool:
	var next: int = 0
	for chapter: Dictionary in LevelCatalog.CHAPTERS:
		if int(chapter["first"]) != next:
			return _assert_true(false, "Chapters must follow each other")
		next += int(chapter["count"])
	return _assert_true(next == LevelCatalog.LEVELS.size(), "Chapters must cover every level")


func test_missing_file_starts_new_game() -> bool:
	return _assert_true(Progress.load_from("user://does_not_exist.cfg").levels_won == 0, "Missing file must start a new game")
