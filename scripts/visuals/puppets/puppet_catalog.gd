class_name PuppetCatalog
extends RefCounted

## Finds the puppet of every defender and enemy. One puppet is shared by all
## figures of its kind, because the state lives in their FigureMotion.

const DEFENDERS: Dictionary = {
	LaneBattle.DefenderKind.THORN_WOLF: preload("thorn_wolf.gd"),
	LaneBattle.DefenderKind.SPORE_CIRCLE: preload("spore_circle.gd"),
	LaneBattle.DefenderKind.OLD_YEW: preload("old_yew.gd"),
	LaneBattle.DefenderKind.OWL_WILLOW: preload("owl_willow.gd"),
	LaneBattle.DefenderKind.SPRING_NYMPH: preload("spring_nymph.gd"),
	LaneBattle.DefenderKind.GRIM_BADGER: preload("grim_badger.gd"),
	LaneBattle.DefenderKind.WEAVER_SPIDER: preload("weaver_spider.gd"),
	LaneBattle.DefenderKind.BELL_TOAD: preload("bell_toad.gd"),
	LaneBattle.DefenderKind.MOON_MOTH: preload("moon_moth.gd"),
	LaneBattle.DefenderKind.MOSS_BEAR: preload("moss_bear.gd"),
	LaneBattle.DefenderKind.GHOST_STAG: preload("ghost_stag.gd"),
	LaneBattle.DefenderKind.SEED_BIRCH: preload("seed_birch.gd"),
	LaneBattle.DefenderKind.PIT_MOLE: preload("pit_mole.gd"),
	LaneBattle.DefenderKind.DEW_SNAIL: preload("dew_snail.gd"),
	LaneBattle.DefenderKind.HORSE_CHESTNUT: preload("horse_chestnut.gd"),
	LaneBattle.DefenderKind.FIREFLY_SWARM: preload("firefly_swarm.gd"),
	LaneBattle.DefenderKind.ECHO_BAT: preload("echo_bat.gd"),
	LaneBattle.DefenderKind.RESIN_PINE: preload("resin_pine.gd"),
	LaneBattle.DefenderKind.DAM_BEAVER: preload("dam_beaver.gd"),
	LaneBattle.DefenderKind.MANDRAKE: preload("mandrake.gd"),
	LaneBattle.DefenderKind.GREY_HERON: preload("grey_heron.gd"),
	LaneBattle.DefenderKind.FIRE_SALAMANDER: preload("fire_salamander.gd"),
	LaneBattle.DefenderKind.SUNDEW: preload("sundew.gd"),
	LaneBattle.DefenderKind.STAG_BEETLE: preload("stag_beetle.gd"),
	LaneBattle.DefenderKind.DORMOUSE: preload("dormouse.gd"),
	LaneBattle.DefenderKind.HOLLY: preload("holly.gd"),
	LaneBattle.DefenderKind.LYNX: preload("lynx.gd"),
}
const ENEMIES: Dictionary = {
	LaneBattle.EnemyKind.BONE_SERVANT: preload("bone_servant.gd"),
	LaneBattle.EnemyKind.BELL_RINGER: preload("bell_ringer.gd"),
	LaneBattle.EnemyKind.GRAVE_LADY: preload("grave_lady.gd"),
	LaneBattle.EnemyKind.WISP: preload("wisp.gd"),
	LaneBattle.EnemyKind.GRAVE_BEETLE: preload("grave_beetle.gd"),
	LaneBattle.EnemyKind.CANDLE_MONK: preload("candle_monk.gd"),
	LaneBattle.EnemyKind.WAILING_WIDOW: preload("wailing_widow.gd"),
	LaneBattle.EnemyKind.FERRYMAN: preload("ferryman.gd"),
	LaneBattle.EnemyKind.PEAT_COLOSSUS: preload("peat_colossus.gd"),
	LaneBattle.EnemyKind.HOLLOW_KING: preload("hollow_king.gd"),
	LaneBattle.EnemyKind.MIRROR_KNIGHT: preload("mirror_knight.gd"),
	LaneBattle.EnemyKind.DROUGHT_GARDENER: preload("drought_gardener.gd"),
	LaneBattle.EnemyKind.TWIN_SHADE: preload("twin_shade.gd"),
	LaneBattle.EnemyKind.FOG_BEARER: preload("fog_bearer.gd"),
	LaneBattle.EnemyKind.BONE_STITCHER: preload("bone_stitcher.gd"),
	LaneBattle.EnemyKind.BONE_PIPER: preload("bone_piper.gd"),
	LaneBattle.EnemyKind.DROUGHT_QUEEN: preload("drought_queen.gd"),
	LaneBattle.EnemyKind.SHELL_SERVANT: preload("shell_servant.gd"),
	LaneBattle.EnemyKind.NET_FISHER: preload("net_fisher.gd"),
	LaneBattle.EnemyKind.BEACHCOMBER: preload("beachcomber.gd"),
	LaneBattle.EnemyKind.LIGHTHOUSE_KEEPER: preload("lighthouse_keeper.gd"),
	LaneBattle.EnemyKind.JELLY_BRIDE: preload("jelly_bride.gd"),
	LaneBattle.EnemyKind.ANCHOR_HAULER: preload("anchor_hauler.gd"),
	LaneBattle.EnemyKind.DEEP_ADMIRAL: preload("deep_admiral.gd"),
	LaneBattle.EnemyKind.ICE_SKATER: preload("ice_skater.gd"),
	LaneBattle.EnemyKind.SNOWMAN: preload("snowman.gd"),
	LaneBattle.EnemyKind.FROST_ARCHER: preload("frost_archer.gd"),
	LaneBattle.EnemyKind.FROST_GIANT: preload("frost_giant.gd"),
}

static var _defenders: Dictionary = {}
static var _enemies: Dictionary = {}


static func defender(kind: LaneBattle.DefenderKind) -> Puppet:
	if not _defenders.has(kind):
		_defenders[kind] = DEFENDERS[kind].new()
	return _defenders[kind]


static func enemy(kind: LaneBattle.EnemyKind) -> Puppet:
	if not _enemies.has(kind):
		_enemies[kind] = ENEMIES[kind].new()
	return _enemies[kind]
