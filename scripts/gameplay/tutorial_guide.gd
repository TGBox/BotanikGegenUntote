class_name TutorialGuide
extends RefCounted

## Picks the next hint for the very first level from the state of the battle.

const WOLVES_WANTED: int = 3

var _has_composted: bool = false
var _known_soils: Array[LaneBattle.GraveSoil] = []


## Returns an empty text once everything is explained.
func hint_for(battle: LaneBattle) -> String:
	_watch_soils(battle)
	if _has_composted or battle.outcome != LaneBattle.Outcome.RUNNING:
		return ""
	var wolves: int = _count(battle, LaneBattle.DefenderKind.THORN_WOLF)
	if wolves == 0:
		return "Der Dornenwolf ist schon gewählt. Klicke in der Mitte einer Reihe auf ein Feld."
	if _count(battle, LaneBattle.DefenderKind.SPORE_CIRCLE) > 0:
		return "Der Sporenkreis zersetzt Totenerde bis 2 Felder weit. Du bekommst dafür Lebenssaft."
	if not battle.soils.is_empty():
		return "Totenerde! Drücke 2 und setze einen Sporenkreis daneben, sonst steht daraus ein Toter auf."
	if wolves < WOLVES_WANTED:
		return "Gut. Die Toten kommen von rechts, in allen vier Reihen. Setze weitere Wölfe, sobald Saft da ist. Verklickt? Z macht den Kauf rückgängig."
	return "Der Herzbaum gibt dir laufend Lebenssaft. Lass keinen Gegner bis zu ihm durch."


func _watch_soils(battle: LaneBattle) -> void:
	for soil: LaneBattle.GraveSoil in _known_soils:
		if soil.compost_progress >= 1.0:
			_has_composted = true
	_known_soils = battle.soils.duplicate()


func _count(battle: LaneBattle, kind: LaneBattle.DefenderKind) -> int:
	var count: int = 0
	for defender: LaneBattle.Defender in battle.defenders:
		if defender.kind == kind:
			count += 1
	return count
