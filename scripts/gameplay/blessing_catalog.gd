class_name BlessingCatalog
extends RefCounted

## One blessing may support a battle. Life rings saved in the levels unlock them.

enum Kind { NONE, MORNING_DEW, DEEP_ROOTS, RICH_COMPOST, SILVER_MOON, OLD_BARK }

const NAMES: Dictionary = {
	Kind.NONE: "Kein Segen",
	Kind.MORNING_DEW: "Morgentau",
	Kind.DEEP_ROOTS: "Tiefe Wurzeln",
	Kind.RICH_COMPOST: "Fetter Kompost",
	Kind.SILVER_MOON: "Silbermond",
	Kind.OLD_BARK: "Alte Rinde",
}
const HINTS: Dictionary = {
	Kind.NONE: "Rette Lebensringe in den Leveln, um Segen freizuschalten.",
	Kind.MORNING_DEW: "Du beginnst mit 60 Lebenssaft mehr.",
	Kind.DEEP_ROOTS: "Alle Verteidiger halten ein Fünftel mehr aus.",
	Kind.RICH_COMPOST: "Zersetzte Totenerde gibt 5 Lebenssaft mehr.",
	Kind.SILVER_MOON: "Alle Verteidiger handeln ein Zehntel schneller.",
	Kind.OLD_BARK: "Nach den Wurzeln kostet noch ein Durchbruch keinen Lebensring.",
}
## Life rings that have to be saved in all levels together.
const RINGS_NEEDED: Dictionary = {
	Kind.NONE: 0,
	Kind.MORNING_DEW: 6,
	Kind.DEEP_ROOTS: 15,
	Kind.RICH_COMPOST: 25,
	Kind.SILVER_MOON: 36,
	Kind.OLD_BARK: 48,
}


static func unlocked(total_rings: int) -> Array[Kind]:
	var kinds: Array[Kind] = []
	for kind: Kind in RINGS_NEEDED:
		if total_rings >= int(RINGS_NEEDED[kind]):
			kinds.append(kind)
	return kinds


## Has to be called before the first defender is placed.
static func apply(kind: Kind, battle: LaneBattle) -> void:
	match kind:
		Kind.MORNING_DEW:
			battle.sap += 60
		Kind.DEEP_ROOTS:
			battle.health_factor = 1.2
		Kind.RICH_COMPOST:
			battle.compost_sap += 5
		Kind.SILVER_MOON:
			battle.haste_factor = 1.1
		Kind.OLD_BARK:
			battle.spares_first_breakthrough = true
