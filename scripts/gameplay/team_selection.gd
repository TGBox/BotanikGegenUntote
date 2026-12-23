class_name TeamSelection
extends RefCounted

## The defenders the player takes into battle.

const MAX_SIZE: int = 5
const SAVE_PATH: String = "user://team.cfg"
const SECTION: String = "team"

## Survives scene changes and restarts, so the last team is still selected.
static var current: TeamSelection = TeamSelection.load_from(SAVE_PATH)

var blessing: BlessingCatalog.Kind = BlessingCatalog.Kind.NONE
var members: Array[LaneBattle.DefenderKind] = [
	LaneBattle.DefenderKind.THORN_WOLF,
	LaneBattle.DefenderKind.SPORE_CIRCLE,
	LaneBattle.DefenderKind.OLD_YEW,
	LaneBattle.DefenderKind.OWL_WILLOW,
]


static func load_from(path: String) -> TeamSelection:
	var team: TeamSelection = TeamSelection.new()
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return team
	var stored_blessing: Variant = file.get_value(SECTION, "blessing", 0)
	if stored_blessing is int and BlessingCatalog.NAMES.has(stored_blessing):
		team.blessing = stored_blessing
	var stored: Variant = file.get_value(SECTION, "members", [])
	if stored is Array and not stored.is_empty():
		team.members.clear()
		for kind: Variant in stored:
			if kind is int and LaneBattle.DefenderKind.values().has(kind) and not team.members.has(kind):
				team.toggle(kind)
	return team


func save_to(path: String) -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION, "members", members)
	file.set_value(SECTION, "blessing", blessing)
	return file.save(path)


## Adds or removes a defender. Returns false if the team is already full.
func toggle(kind: LaneBattle.DefenderKind) -> bool:
	if members.has(kind):
		members.erase(kind)
		return true
	if members.size() >= MAX_SIZE:
		return false
	members.append(kind)
	members.sort()
	return true


## Drops locked defenders and fills free slots with unlocked ones.
func prepare(unlocked: Array[LaneBattle.DefenderKind]) -> void:
	for kind: LaneBattle.DefenderKind in members.duplicate():
		if not unlocked.has(kind):
			members.erase(kind)
	for kind: LaneBattle.DefenderKind in unlocked:
		if not members.has(kind):
			toggle(kind)


## Steps to the next unlocked blessing and back to none after the last one.
func cycle_blessing(unlocked: Array[BlessingCatalog.Kind]) -> void:
	blessing = unlocked[(unlocked.find(blessing) + 1) % unlocked.size()]


func is_ready() -> bool:
	return not members.is_empty()
