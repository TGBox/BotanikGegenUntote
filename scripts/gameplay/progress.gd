class_name Progress
extends RefCounted

## Remembers won levels and records and derives what is unlocked.

const SAVE_PATH: String = "user://progress.cfg"
const SECTION: String = "progress"
const RECORD_KEYS: Dictionary = {
	GameMode.Kind.ENDLESS: "endless_best",
	GameMode.Kind.WANDER: "wander_best",
	GameMode.Kind.ALLEY: "alley_best",
}

## Shared by all scenes and loaded once at the first access.
static var current: Progress = Progress.load_from(SAVE_PATH)

var levels_won: int = 0
## Index of the level that is played next.
var selected_level: int = 0
var selected_mode: GameMode.Kind = GameMode.Kind.JOURNEY
## Most life rings that were left after each level.
var best_rings: Array[int] = []
## Best result of every mode outside the journey.
var records: Dictionary = {GameMode.Kind.ENDLESS: 0, GameMode.Kind.WANDER: 0, GameMode.Kind.ALLEY: 0}


func _init() -> void:
	best_rings.resize(LevelCatalog.LEVELS.size())
	best_rings.fill(0)


## A missing or damaged file simply starts a new game.
static func load_from(path: String) -> Progress:
	var progress: Progress = Progress.new()
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) == OK:
		progress.levels_won = clampi(_read_number(file, "levels_won"), 0, LevelCatalog.LEVELS.size())
		for mode: GameMode.Kind in RECORD_KEYS:
			progress.records[mode] = maxi(_read_number(file, RECORD_KEYS[mode]), 0)
		var rings: Variant = file.get_value(SECTION, "best_rings", [])
		if rings is Array:
			for index: int in range(mini(rings.size(), progress.best_rings.size())):
				if rings[index] is int:
					progress.best_rings[index] = clampi(rings[index], 0, LaneBattle.MAX_LIFE_RINGS)
	progress.selected_level = mini(progress.levels_won, LevelCatalog.LEVELS.size() - 1)
	return progress


static func _read_number(file: ConfigFile, key: String) -> int:
	var stored: Variant = file.get_value(SECTION, key, 0)
	return stored if stored is int else 0


func save_to(path: String) -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION, "levels_won", levels_won)
	file.set_value(SECTION, "best_rings", best_rings)
	for mode: GameMode.Kind in RECORD_KEYS:
		file.set_value(SECTION, RECORD_KEYS[mode], records[mode])
	return file.save(path)


func is_level_unlocked(index: int) -> bool:
	return index >= 0 and index <= levels_won and index < LevelCatalog.LEVELS.size()


func total_rings() -> int:
	return best_rings.reduce(func(sum: int, rings: int) -> int: return sum + rings, 0)


## Returns true if this was the first victory in the level.
func win_level(index: int) -> bool:
	if index != levels_won or not is_level_unlocked(index):
		return false
	levels_won += 1
	return true


## Returns true if the result is better than the one before.
func record_rings(index: int, rings: int) -> bool:
	if rings <= best_rings[index]:
		return false
	best_rings[index] = rings
	return true


## Returns true if this is a new record.
func record_result(mode: GameMode.Kind, result: int) -> bool:
	if result <= int(records[mode]):
		return false
	records[mode] = result
	return true


func unlocked_defenders() -> Array[LaneBattle.DefenderKind]:
	var unlocked: Array[LaneBattle.DefenderKind] = LevelCatalog.STARTERS.duplicate()
	for index: int in range(levels_won):
		var reward: int = int(LevelCatalog.LEVELS[index]["reward"])
		if reward != LevelCatalog.NO_REWARD:
			unlocked.append(reward as LaneBattle.DefenderKind)
	return unlocked


## Enemies of all levels that have been open so far.
func known_enemies() -> Array[LaneBattle.EnemyKind]:
	var known: Array[LaneBattle.EnemyKind] = []
	for index: int in range(mini(levels_won + 1, LevelCatalog.LEVELS.size())):
		known.append_array(LevelCatalog.new_enemies(index))
	return known


## Number of the level that unlocks a defender, or 0 for starters.
static func unlocking_level(kind: LaneBattle.DefenderKind) -> int:
	for index: int in range(LevelCatalog.LEVELS.size()):
		if int(LevelCatalog.LEVELS[index]["reward"]) == kind:
			return index + 1
	return 0
