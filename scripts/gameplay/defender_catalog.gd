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
	LaneBattle.DefenderKind.WEAVER_SPIDER: "Weberspinne",
	LaneBattle.DefenderKind.BELL_TOAD: "Glockenunke",
	LaneBattle.DefenderKind.MOON_MOTH: "Mondfalter",
	LaneBattle.DefenderKind.MOSS_BEAR: "Moosbär",
	LaneBattle.DefenderKind.GHOST_STAG: "Geisterhirsch",
	LaneBattle.DefenderKind.SEED_BIRCH: "Samenbirke",
}
const HINTS: Dictionary = {
	LaneBattle.DefenderKind.THORN_WOLF: "Beißt Gegner auf seinem Feld und den Feldern daneben.",
	LaneBattle.DefenderKind.SPORE_CIRCLE: "Macht Totenerde in der Nähe zu Lebenssaft, bevor daraus Tote aufstehen.",
	LaneBattle.DefenderKind.OLD_YEW: "Hält bis zu 2 Gegner mit ihren Wurzeln fest. Das kostet sie Kraft.",
	LaneBattle.DefenderKind.OWL_WILLOW: "Schickt Geistereulen in die eigene und die benachbarten Reihen.",
	LaneBattle.DefenderKind.SPRING_NYMPH: "Heilt alle Verteidiger auf den Feldern ringsum.",
	LaneBattle.DefenderKind.GRIM_BADGER: "Gräbt Totenerde in seiner Reihe aus und bewirft damit Gegner.",
	LaneBattle.DefenderKind.WEAVER_SPIDER: "Spannt Netze bis in die Nachbarreihen. Darin gehen Gegner nur halb so schnell.",
	LaneBattle.DefenderKind.BELL_TOAD: "Ihr Ruf schiebt Gegner der Reihe zurück und bringt Glocken und Klagen aus dem Takt.",
	LaneBattle.DefenderKind.MOON_MOTH: "Gegner in seinem Licht nehmen mehr Schaden, auch in den Nachbarreihen.",
	LaneBattle.DefenderKind.MOSS_BEAR: "Hält viel aus und frisst Totenerde neben sich. Dreimal wächst er daran.",
	LaneBattle.DefenderKind.GHOST_STAG: "Stürmt durch seine Reihe, trifft dabei jeden Gegner und kehrt zurück.",
	LaneBattle.DefenderKind.SEED_BIRCH: "Lässt gefallene Nachbarn nachwachsen. Trägt bis zu 3 Samen.",
}
