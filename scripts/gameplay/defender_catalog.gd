class_name DefenderCatalog
extends RefCounted

## German names and descriptions of all defenders in display order.

const NAMES: Dictionary = {
	LaneBattle.DefenderKind.THORN_WOLF: "Dornenwolf",
	LaneBattle.DefenderKind.SPORE_CIRCLE: "Sporenkreis",
	LaneBattle.DefenderKind.OLD_YEW: "Alte Eibe",
	LaneBattle.DefenderKind.OWL_WILLOW: "Eulenweide",
	LaneBattle.DefenderKind.SPRING_NYMPH: "Quellnymphe",
	LaneBattle.DefenderKind.GRIM_BADGER: "Grimmdachs",
}
const HINTS: Dictionary = {
	LaneBattle.DefenderKind.THORN_WOLF: "Beißt Gegner auf seinem Feld und den Feldern daneben.",
	LaneBattle.DefenderKind.SPORE_CIRCLE: "Macht Totenerde in der Nähe zu Lebenssaft, bevor daraus Tote aufstehen.",
	LaneBattle.DefenderKind.OLD_YEW: "Hält bis zu 2 Gegner mit ihren Wurzeln fest. Das kostet sie Kraft.",
	LaneBattle.DefenderKind.OWL_WILLOW: "Schickt Geistereulen in die eigene und die benachbarten Reihen.",
	LaneBattle.DefenderKind.SPRING_NYMPH: "Heilt alle Verteidiger auf den Feldern ringsum.",
	LaneBattle.DefenderKind.GRIM_BADGER: "Gräbt Totenerde in seiner Reihe aus und bewirft damit Gegner.",
}
