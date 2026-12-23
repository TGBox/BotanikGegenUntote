class_name LevelCatalog
extends RefCounted

## All levels in playing order. Winning a level unlocks its reward.

## Defenders that are available from the start.
const STARTERS: Array[LaneBattle.DefenderKind] = [
	LaneBattle.DefenderKind.THORN_WOLF,
	LaneBattle.DefenderKind.SPORE_CIRCLE,
]
const NO_REWARD: int = -1

## Old graves are given as Vector2i(tile, lane) and already hold grave soil.
const LEVELS: Array[Dictionary] = [
	{
		"name": "Der erste Riss",
		"story": "Im Waldboden klafft ein Spalt. Die ersten Toten klettern heraus und wirken selbst überrascht.",
		"light": Color("f2b04a"),
		"has_moon": true,
		"start_sap": 200,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": LaneBattle.DefenderKind.OLD_YEW,
		"waves": [
			{"start": 12.0, "interval": 6.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 3}},
			{"start": 40.0, "interval": 4.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 70.0, "interval": 3.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8}},
		],
	},
	{
		"name": "Nebelmoor",
		"story": "Aus dem Moor klingt eine Glocke. Wer ihr zuhört, bleibt nicht lange liegen.",
		"light": Color("7fc4b4"),
		"has_moon": true,
		"start_sap": 200,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": LaneBattle.DefenderKind.OWL_WILLOW,
		"waves": [
			{"start": 12.0, "interval": 5.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 4}},
			{"start": 40.0, "interval": 3.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 6, LaneBattle.EnemyKind.BELL_RINGER: 1}},
			{"start": 72.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
	{
		"name": "Der vergessene Friedhof",
		"story": "Hier liegt schon Totenerde. Räumt auf, bevor sie aufwacht.",
		"light": Color("b9b5c4"),
		"has_moon": true,
		"start_sap": 220,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(7, 0), Vector2i(6, 1), Vector2i(7, 2), Vector2i(6, 3)],
		"reward": LaneBattle.DefenderKind.SPRING_NYMPH,
		"waves": [
			{"start": 14.0, "interval": 4.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 44.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.BELL_RINGER: 1}},
			{"start": 78.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
	{
		"name": "Witwengrund",
		"story": "Die Grabfürstin hält Hof. Sie nimmt jede Handvoll Erde als Geschenk.",
		"light": Color("c77bb0"),
		"has_moon": true,
		"start_sap": 220,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": LaneBattle.DefenderKind.GRIM_BADGER,
		"waves": [
			{"start": 12.0, "interval": 4.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 42.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7, LaneBattle.EnemyKind.BELL_RINGER: 1}},
			{"start": 74.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.BELL_RINGER: 1, LaneBattle.EnemyKind.GRAVE_LADY: 1}},
			{"start": 110.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_LADY: 2}},
		],
	},
	{
		"name": "Nacht ohne Mond",
		"story": "Ohne Mondlicht fließt der Lebenssaft langsam. Jetzt zählt jedes Häufchen Erde.",
		"light": Color("4a5f8a"),
		"has_moon": false,
		"start_sap": 260,
		"heart_interval": 3.0,
		"old_graves": [Vector2i(5, 1), Vector2i(5, 2)],
		"reward": NO_REWARD,
		"waves": [
			{"start": 12.0, "interval": 4.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 42.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.BELL_RINGER: 1}},
			{"start": 76.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2}},
			{"start": 112.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 11, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_LADY: 1}},
		],
	},
	{
		"name": "Das offene Tor",
		"story": "Das Totenreich schickt alles, was noch laufen kann. Haltet den Herzbaum!",
		"light": Color("d9604a"),
		"has_moon": true,
		"start_sap": 220,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(8, 0), Vector2i(8, 3)],
		"reward": NO_REWARD,
		"waves": [
			{"start": 10.0, "interval": 5.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 4}},
			{"start": 40.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7, LaneBattle.EnemyKind.BELL_RINGER: 1}},
			{"start": 75.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2}},
			{"start": 115.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_LADY: 1}},
			{"start": 155.0, "interval": 1.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 16, LaneBattle.EnemyKind.BELL_RINGER: 3, LaneBattle.EnemyKind.GRAVE_LADY: 3}},
		],
	},
]
