class_name EnemyCatalog
extends RefCounted

## German names and descriptions of all enemies.

const NAMES: Dictionary = {
	LaneBattle.EnemyKind.BONE_SERVANT: "Knochenknecht",
	LaneBattle.EnemyKind.BELL_RINGER: "Glöckner",
	LaneBattle.EnemyKind.GRAVE_LADY: "Grabfürstin",
	LaneBattle.EnemyKind.WISP: "Irrwisch",
	LaneBattle.EnemyKind.GRAVE_BEETLE: "Grabkäfer",
	LaneBattle.EnemyKind.CANDLE_MONK: "Kerzenmönch",
	LaneBattle.EnemyKind.WAILING_WIDOW: "Klagewitwe",
	LaneBattle.EnemyKind.FERRYMAN: "Fährmann",
	LaneBattle.EnemyKind.PEAT_COLOSSUS: "Torfkoloss",
	LaneBattle.EnemyKind.HOLLOW_KING: "Der hohle König",
}
const HINTS: Dictionary = {
	LaneBattle.EnemyKind.BONE_SERVANT: "Schwach, kommt aber in Massen.",
	LaneBattle.EnemyKind.BELL_RINGER: "Seine Glocke weckt alle Totenerde in der Reihe.",
	LaneBattle.EnemyKind.GRAVE_LADY: "Macht aus Totenerde einen Schild.",
	LaneBattle.EnemyKind.WISP: "Springt zwischen den Reihen hin und her und sucht die Lücke.",
	LaneBattle.EnemyKind.GRAVE_BEETLE: "Rollt Totenerde vor sich her. Stirbt er, fällt alles auf einen Haufen.",
	LaneBattle.EnemyKind.CANDLE_MONK: "Sein Kerzenschein halbiert den Schaden an allen Toten ringsum.",
	LaneBattle.EnemyKind.WAILING_WIDOW: "Ihre Klage lähmt Verteidiger in drei Reihen.",
	LaneBattle.EnemyKind.FERRYMAN: "Sinkt sein Kahn, steigen in den Nachbarreihen zwei Knechte aus.",
	LaneBattle.EnemyKind.PEAT_COLOSSUS: "Keine Wurzel hält ihn. Er zerfällt zu Totenerde in drei Reihen.",
	LaneBattle.EnemyKind.HOLLOW_KING: "Streut Totenerde in alle Reihen. Solange welche liegt, trifft ihn alles nur halb.",
}
