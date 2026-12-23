class_name Progress
extends RefCounted

## Remembers how many levels are won and derives what is unlocked.

const SAVE_PATH: String = "user://progress.cfg"
const SECTION: String = "progress"

## Shared by all scenes and loaded once at the first access.
static var current: Progress = Progress.load_from(SAVE_PATH)

var levels_won: int = 0
## Index of the level that is played next.
var selected_level: int = 0


## A missing or damaged file simply starts a new game.
static func load_from(path: String) -> Progress:
	var progress: Progress = Progress.new()
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) == OK:
		var stored: Variant = file.get_value(SECTION, "levels_won", 0)
		if stored is int:
			progress.levels_won = clampi(stored, 0, LevelCatalog.LEVELS.size())
	progress.selected_level = mini(progress.levels_won, LevelCatalog.LEVELS.size() - 1)
	return progress


func save_to(path: String) -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION, "levels_won", levels_won)
	return file.save(path)


func is_level_unlocked(index: int) -> bool:
	return index >= 0 and index <= levels_won and index < LevelCatalog.LEVELS.size()


## Returns true if this was the first victory in the level.
func win_level(index: int) -> bool:
	if index != levels_won or not is_level_unlocked(index):
		return false
	levels_won += 1
	return true


func unlocked_defenders() -> Array[LaneBattle.DefenderKind]:
	var unlocked: Array[LaneBattle.DefenderKind] = LevelCatalog.STARTERS.duplicate()
	for index: int in range(levels_won):
		var reward: int = int(LevelCatalog.LEVELS[index]["reward"])
		if reward != LevelCatalog.NO_REWARD:
			unlocked.append(reward as LaneBattle.DefenderKind)
	return unlocked


## Number of the level that unlocks a defender, or 0 for starters.
static func unlocking_level(kind: LaneBattle.DefenderKind) -> int:
	for index: int in range(LevelCatalog.LEVELS.size()):
		if int(LevelCatalog.LEVELS[index]["reward"]) == kind:
			return index + 1
	return 0
