class_name TeamSelection
extends RefCounted

## The defenders the player takes into battle.

const MAX_SIZE: int = 5

## Survives scene changes, so the last team is still selected after a battle.
static var current: TeamSelection = TeamSelection.new()

var members: Array[LaneBattle.DefenderKind] = [
	LaneBattle.DefenderKind.THORN_WOLF,
	LaneBattle.DefenderKind.SPORE_CIRCLE,
	LaneBattle.DefenderKind.OLD_YEW,
	LaneBattle.DefenderKind.OWL_WILLOW,
]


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


func is_ready() -> bool:
	return not members.is_empty()
