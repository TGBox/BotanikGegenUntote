class_name LevelCatalog
extends RefCounted

## All levels in playing order. Winning a level unlocks its reward.

## Defenders that are available from the start.
const STARTERS: Array[LaneBattle.DefenderKind] = [
	LaneBattle.DefenderKind.THORN_WOLF,
	LaneBattle.DefenderKind.SPORE_CIRCLE,
]
const NO_REWARD: int = -1

const CHAPTERS: Array[Dictionary] = [
	{"name": "Der Weg zum Totenreich", "first": 0, "count": 6},
	{"name": "Hinter dem Tor", "first": 6, "count": 6},
	{"name": "Das verdorrte Land", "first": 12, "count": 8},
]

## The endless night opens after the first chapter.
const ENDLESS_UNLOCK: int = 6
const ENDLESS: Dictionary = {
	"name": "Endlose Nacht",
	"story": "Diese Nacht hat kein Ende. Wie lange steht der Hain?",
	"light": Color("8a7fd0"),
	"has_moon": true,
	"start_sap": 260,
	"heart_interval": 2.0,
	"old_graves": [],
	"springs": [Vector2i(2, 1), Vector2i(2, 2)],
	"reward": NO_REWARD,
	"endless": true,
	"waves": [],
}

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
		"reward": LaneBattle.DefenderKind.WEAVER_SPIDER,
		"waves": [
			{"start": 12.0, "interval": 4.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 42.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.WISP: 3}},
			{"start": 76.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.WISP: 3}},
			{"start": 112.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 11, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_LADY: 1, LaneBattle.EnemyKind.WISP: 5}},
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
		"reward": LaneBattle.DefenderKind.BELL_TOAD,
		"waves": [
			{"start": 10.0, "interval": 5.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 4}},
			{"start": 40.0, "interval": 3.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 75.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 115.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.GRAVE_LADY: 1, LaneBattle.EnemyKind.WISP: 5}},
			{"start": 155.0, "interval": 1.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.BELL_RINGER: 3, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
		],
	},
	{
		"name": "Hinter dem Tor",
		"story": "Der Wald schlägt zurück und wurzelt sich ins Totenreich. Dort brennt noch Licht.",
		"light": Color("e8c27a"),
		"has_moon": false,
		"start_sap": 240,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": LaneBattle.DefenderKind.MOON_MOTH,
		"waves": [
			{"start": 12.0, "interval": 4.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 5}},
			{"start": 40.0, "interval": 2.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.CANDLE_MONK: 1}},
			{"start": 74.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.CANDLE_MONK: 1, LaneBattle.EnemyKind.WISP: 4}},
			{"start": 110.0, "interval": 2.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
		],
	},
	{
		"name": "Tal der Klagen",
		"story": "Irgendwo weint jemand so laut, dass selbst Eulen vergessen, wohin sie wollten.",
		"light": Color("8fa3d9"),
		"has_moon": true,
		"start_sap": 240,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(6, 0), Vector2i(6, 3)],
		"reward": LaneBattle.DefenderKind.MOSS_BEAR,
		"waves": [
			{"start": 12.0, "interval": 4.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 6}},
			{"start": 42.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.WAILING_WIDOW: 1, LaneBattle.EnemyKind.GRAVE_BEETLE: 2}},
			{"start": 76.0, "interval": 2.3, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.WAILING_WIDOW: 2, LaneBattle.EnemyKind.BELL_RINGER: 2}},
			{"start": 114.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.WAILING_WIDOW: 2, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.WISP: 5}},
		],
	},
	{
		"name": "Der schwarze Fluss",
		"story": "Der Fährmann nimmt keine Münzen mehr. Er nimmt nur noch Kurs auf den Herzbaum.",
		"light": Color("4f8f94"),
		"has_moon": true,
		"start_sap": 250,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": LaneBattle.DefenderKind.GHOST_STAG,
		"waves": [
			{"start": 12.0, "interval": 4.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 6}},
			{"start": 40.0, "interval": 2.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7, LaneBattle.EnemyKind.FERRYMAN: 2}},
			{"start": 76.0, "interval": 2.3, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.FERRYMAN: 3, LaneBattle.EnemyKind.WISP: 4}},
			{"start": 114.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 11, LaneBattle.EnemyKind.FERRYMAN: 3, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
	{
		"name": "Die Torfgruben",
		"story": "Unter dem Torf hat etwas Großes geschlafen. Jetzt ist es wach.",
		"light": Color("b07a4a"),
		"has_moon": true,
		"start_sap": 260,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(5, 1), Vector2i(7, 2)],
		"reward": LaneBattle.DefenderKind.SEED_BIRCH,
		"waves": [
			{"start": 12.0, "interval": 4.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 6}},
			{"start": 42.0, "interval": 2.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 78.0, "interval": 2.3, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.PEAT_COLOSSUS: 1, LaneBattle.EnemyKind.WAILING_WIDOW: 1, LaneBattle.EnemyKind.FERRYMAN: 1}},
			{"start": 120.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.PEAT_COLOSSUS: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 4, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.WISP: 4}},
		],
	},
	{
		"name": "Die Kerzenstraße",
		"story": "Zum Thron führt eine lange Straße. An beiden Seiten stehen die, die ihn bewachen.",
		"light": Color("d98a5a"),
		"has_moon": false,
		"start_sap": 280,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(8, 0), Vector2i(7, 1), Vector2i(7, 2), Vector2i(8, 3)],
		"reward": NO_REWARD,
		"waves": [
			{"start": 12.0, "interval": 3.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7}},
			{"start": 40.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.WISP: 3}},
			{"start": 74.0, "interval": 2.3, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.FERRYMAN: 2}},
			{"start": 112.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.WAILING_WIDOW: 2, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 4, LaneBattle.EnemyKind.CANDLE_MONK: 1}},
			{"start": 152.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.PEAT_COLOSSUS: 2, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.WISP: 5}},
		],
	},
	{
		"name": "Der hohle Thron",
		"victory": "Der hohle König ist gefallen. Doch wer erbt den Thron?",
		"story": "Der König hat kein Herz, darum will er eures. Lasst ihm kein Körnchen Erde!",
		"light": Color("a06ad0"),
		"has_moon": true,
		"start_sap": 300,
		"heart_interval": 2.0,
		"old_graves": [],
		"reward": NO_REWARD,
		"waves": [
			{"start": 10.0, "interval": 3.6, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 7}},
			{"start": 38.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.WISP: 4, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 72.0, "interval": 2.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.FERRYMAN: 2, LaneBattle.EnemyKind.WAILING_WIDOW: 2}},
			{"start": 108.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 11, LaneBattle.EnemyKind.PEAT_COLOSSUS: 1, LaneBattle.EnemyKind.CANDLE_MONK: 2, LaneBattle.EnemyKind.BELL_RINGER: 2}},
			{"start": 150.0, "interval": 2.4, "enemies": {LaneBattle.EnemyKind.HOLLOW_KING: 1, LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.WISP: 4, LaneBattle.EnemyKind.GRAVE_BEETLE: 3, LaneBattle.EnemyKind.WAILING_WIDOW: 1}},
		],
	},
	{
		"name": "Der Spiegelsee",
		"story": "Der Thron stand keine Nacht leer. Am See poliert jemand seine Rüstung und wartet auf eure Schüsse.",
		"light": Color("9cc7dd"),
		"has_moon": true,
		"start_sap": 280,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(2, 0), Vector2i(4, 1), Vector2i(4, 2), Vector2i(2, 3)],
		"reward": LaneBattle.DefenderKind.PIT_MOLE,
		"waves": [
			{"start": 12.0, "interval": 3.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8}},
			{"start": 40.0, "interval": 2.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2}},
			{"start": 76.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2, LaneBattle.EnemyKind.BELL_RINGER: 2, LaneBattle.EnemyKind.WISP: 3}},
			{"start": 112.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.MIRROR_KNIGHT: 4, LaneBattle.EnemyKind.GRAVE_LADY: 1, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
		],
	},
	{
		"name": "Die dürren Gärten",
		"story": "Hier gießt jemand mit Staub. Wo er war, wächst nichts mehr.",
		"light": Color("d6b36a"),
		"has_moon": true,
		"start_sap": 280,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(3, 1)],
		"withered": [Vector2i(5, 0), Vector2i(6, 2), Vector2i(4, 3)],
		"reward": LaneBattle.DefenderKind.DEW_SNAIL,
		"waves": [
			{"start": 12.0, "interval": 3.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8}},
			{"start": 40.0, "interval": 2.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.DROUGHT_GARDENER: 1}},
			{"start": 76.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 13, LaneBattle.EnemyKind.DROUGHT_GARDENER: 2, LaneBattle.EnemyKind.WAILING_WIDOW: 1}},
			{"start": 114.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.DROUGHT_GARDENER: 2, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2, LaneBattle.EnemyKind.FERRYMAN: 2}},
		],
	},
	{
		"name": "Zwillingstal",
		"story": "Zwei Schatten, ein Schwur. Keiner bleibt lange allein liegen.",
		"light": Color("b58ad6"),
		"has_moon": true,
		"start_sap": 290,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(1, 0), Vector2i(1, 3)],
		"reward": LaneBattle.DefenderKind.HORSE_CHESTNUT,
		"waves": [
			{"start": 12.0, "interval": 3.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 8}},
			{"start": 40.0, "interval": 2.2, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.TWIN_SHADE: 2}},
			{"start": 76.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9, LaneBattle.EnemyKind.TWIN_SHADE: 3, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 116.0, "interval": 1.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 11, LaneBattle.EnemyKind.TWIN_SHADE: 3, LaneBattle.EnemyKind.CANDLE_MONK: 1, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
	{
		"name": "Die Nebelwand",
		"story": "Die Eulen sehen die eigene Kralle nicht. Dahinter schlurft es.",
		"light": Color("a8b8b4"),
		"has_moon": false,
		"start_sap": 290,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(7, 1), Vector2i(7, 2)],
		"springs": [Vector2i(3, 0), Vector2i(3, 3)],
		"reward": LaneBattle.DefenderKind.FIREFLY_SWARM,
		"waves": [
			{"start": 12.0, "interval": 3.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9}},
			{"start": 40.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10, LaneBattle.EnemyKind.FOG_BEARER: 1}},
			{"start": 76.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 13, LaneBattle.EnemyKind.FOG_BEARER: 2, LaneBattle.EnemyKind.WISP: 4}},
			{"start": 114.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.FOG_BEARER: 2, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.WAILING_WIDOW: 1}},
		],
	},
	{
		"name": "Das Flickenfeld",
		"story": "Nadel, Faden, Knochen. Aus dreien wird wieder einer.",
		"light": Color("d58f8f"),
		"has_moon": true,
		"start_sap": 300,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(2, 1), Vector2i(2, 2)],
		"withered": [Vector2i(5, 1), Vector2i(5, 2)],
		"reward": LaneBattle.DefenderKind.ECHO_BAT,
		"waves": [
			{"start": 12.0, "interval": 3.1, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 9}},
			{"start": 40.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.BONE_STITCHER: 1}},
			{"start": 76.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.BONE_STITCHER: 2, LaneBattle.EnemyKind.TWIN_SHADE: 2}},
			{"start": 116.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.BONE_STITCHER: 2, LaneBattle.EnemyKind.PEAT_COLOSSUS: 1, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2}},
		],
	},
	{
		"name": "Totentanz",
		"story": "Die Pfeife klingt fröhlich. Genau das ist das Problem.",
		"light": Color("e0a34f"),
		"has_moon": true,
		"start_sap": 300,
		"heart_interval": 2.0,
		"old_graves": [Vector2i(8, 0), Vector2i(8, 3)],
		"springs": [Vector2i(3, 1), Vector2i(3, 2)],
		"reward": LaneBattle.DefenderKind.RESIN_PINE,
		"waves": [
			{"start": 12.0, "interval": 2.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10}},
			{"start": 40.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.BONE_PIPER: 1}},
			{"start": 76.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 13, LaneBattle.EnemyKind.BONE_PIPER: 2, LaneBattle.EnemyKind.GRAVE_BEETLE: 4}},
			{"start": 116.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 16, LaneBattle.EnemyKind.BONE_PIPER: 2, LaneBattle.EnemyKind.FERRYMAN: 2, LaneBattle.EnemyKind.CANDLE_MONK: 1, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
	{
		"name": "Sturm auf den Hain",
		"victory": "Der Hain hat gehalten. Jetzt kommt sie selbst.",
		"story": "Die Königin hat genug gesehen. Heute Nacht schickt sie alle auf einmal.",
		"light": Color("cc5a4a"),
		"has_moon": true,
		"start_sap": 320,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(2, 0), Vector2i(2, 3), Vector2i(4, 1)],
		"withered": [Vector2i(6, 1), Vector2i(6, 2)],
		"reward": NO_REWARD,
		"waves": [
			{"start": 12.0, "interval": 2.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10}},
			{"start": 38.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2, LaneBattle.EnemyKind.WISP: 4}},
			{"start": 72.0, "interval": 1.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.TWIN_SHADE: 2, LaneBattle.EnemyKind.FOG_BEARER: 1, LaneBattle.EnemyKind.DROUGHT_GARDENER: 1}},
			{"start": 110.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.BONE_STITCHER: 1, LaneBattle.EnemyKind.BONE_PIPER: 1, LaneBattle.EnemyKind.GRAVE_LADY: 2, LaneBattle.EnemyKind.FERRYMAN: 2}},
			{"start": 154.0, "interval": 1.5, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 17, LaneBattle.EnemyKind.PEAT_COLOSSUS: 2, LaneBattle.EnemyKind.CANDLE_MONK: 1, LaneBattle.EnemyKind.FOG_BEARER: 1, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2}},
		],
	},
	{
		"name": "Die Dürrekönigin",
		"victory": "Es regnet. Der ganze Wald ist gerettet!",
		"story": "Sie will keinen Thron. Sie will, dass nie wieder etwas wächst.",
		"light": Color("f0c060"),
		"has_moon": true,
		"start_sap": 340,
		"heart_interval": 2.0,
		"old_graves": [],
		"springs": [Vector2i(1, 1), Vector2i(1, 2), Vector2i(3, 0), Vector2i(3, 3)],
		"reward": NO_REWARD,
		"waves": [
			{"start": 10.0, "interval": 2.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 10}},
			{"start": 38.0, "interval": 1.9, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.DROUGHT_GARDENER: 1, LaneBattle.EnemyKind.GRAVE_BEETLE: 3}},
			{"start": 72.0, "interval": 1.8, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 13, LaneBattle.EnemyKind.TWIN_SHADE: 2, LaneBattle.EnemyKind.MIRROR_KNIGHT: 2}},
			{"start": 110.0, "interval": 1.7, "enemies": {LaneBattle.EnemyKind.BONE_SERVANT: 12, LaneBattle.EnemyKind.BONE_PIPER: 1, LaneBattle.EnemyKind.BONE_STITCHER: 1, LaneBattle.EnemyKind.WAILING_WIDOW: 1}},
			{"start": 152.0, "interval": 2.0, "enemies": {LaneBattle.EnemyKind.DROUGHT_QUEEN: 1, LaneBattle.EnemyKind.BONE_SERVANT: 14, LaneBattle.EnemyKind.WISP: 4, LaneBattle.EnemyKind.FOG_BEARER: 1, LaneBattle.EnemyKind.BELL_RINGER: 2}},
		],
	},
]


## Enemies that appear in a level for the first time.
static func new_enemies(index: int) -> Array[LaneBattle.EnemyKind]:
	var known: Dictionary = {}
	for earlier: int in range(index):
		for wave: Dictionary in LEVELS[earlier]["waves"]:
			known.merge(wave["enemies"])
	var fresh: Array[LaneBattle.EnemyKind] = []
	for wave: Dictionary in LEVELS[index]["waves"]:
		for kind: LaneBattle.EnemyKind in wave["enemies"]:
			if not known.has(kind) and not fresh.has(kind):
				fresh.append(kind)
	return fresh


static func chapter_of(index: int) -> int:
	for number: int in range(CHAPTERS.size()):
		if index < int(CHAPTERS[number]["first"]) + int(CHAPTERS[number]["count"]):
			return number
	return CHAPTERS.size() - 1


static func has_boss(level: Dictionary) -> bool:
	for wave: Dictionary in level["waves"]:
		for kind: LaneBattle.EnemyKind in wave["enemies"]:
			if LaneBattle.BOSS_KINDS.has(kind):
				return true
	return false
