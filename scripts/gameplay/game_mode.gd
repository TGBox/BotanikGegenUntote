class_name GameMode
extends RefCounted

## All ways to play. Everything except the journey is open from the start.

enum Kind { JOURNEY, ENDLESS, WANDER, ALLEY }

const NAMES: Dictionary = {
	Kind.JOURNEY: "Die Reise",
	Kind.ENDLESS: "Endlose Nacht",
	Kind.WANDER: "Nachtwanderung",
	Kind.ALLEY: "Igelkegeln",
}
const HINTS: Dictionary = {
	Kind.JOURNEY: "Achtundzwanzig Level vom ersten Riss bis zum Admiral der Tiefe.",
	Kind.ENDLESS: "Jede Welle ist größer als die davor. Wie lange steht der Hain?",
	Kind.WANDER: "Zehn Nächte. Nach jeder wählst du eine von drei Gaben und baust so dein Team.",
	Kind.ALLEY: "Ziele, lass Igel über die Bahn rollen und räume möglichst viele Tote auf einmal ab.",
}
## How a record is described, with one placeholder for the number.
const RECORD_TEXTS: Dictionary = {
	Kind.ENDLESS: "Bestleistung: Welle %d",
	Kind.WANDER: "Bestleistung: Nacht %d",
	Kind.ALLEY: "Bestleistung: %d Punkte",
}
## Battles outside the journey, in the same form as LevelCatalog.LEVELS.
const BATTLES: Dictionary = {
	Kind.ENDLESS: {
		"light": Color("8a7fd0"),
		"landscape": Landscape.Kind.GRAVEYARD,
		"has_moon": true,
		"start_sap": 260,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(2, 1), Vector2i(2, 2)],
		"endless": true,
		"waves": [],
	},
	Kind.WANDER: {
		"light": Color("7fc4d8"),
		"has_moon": true,
		"start_sap": 240,
		"heart_interval": 2.5,
		"old_graves": [],
		"springs": [Vector2i(1, 0), Vector2i(1, 3)],
		"endless": true,
		"waves": [],
	},
	Kind.ALLEY: {
		"light": Color("e08a4a"),
		"has_moon": true,
		"start_sap": 0,
		"heart_interval": 2.0,
		"old_graves": [],
		"waves": [],
	},
}
