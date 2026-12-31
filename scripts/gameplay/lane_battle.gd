class_name LaneBattle
extends RefCounted

## Pure rules of a battle across several lanes, decoupled from nodes and rendering.
## Positions are measured in tiles: tile 0 is next to the heart tree on the left.

enum DefenderKind {
	THORN_WOLF, SPORE_CIRCLE, OLD_YEW, OWL_WILLOW, SPRING_NYMPH, GRIM_BADGER,
	WEAVER_SPIDER, BELL_TOAD, MOON_MOTH, MOSS_BEAR, GHOST_STAG, SEED_BIRCH,
	PIT_MOLE, DEW_SNAIL, HORSE_CHESTNUT, FIREFLY_SWARM, ECHO_BAT, RESIN_PINE,
	DAM_BEAVER, MANDRAKE, GREY_HERON, FIRE_SALAMANDER, SUNDEW, STAG_BEETLE,
	DORMOUSE, HOLLY, LYNX,
}
enum EnemyKind {
	BONE_SERVANT, BELL_RINGER, GRAVE_LADY,
	WISP, GRAVE_BEETLE, CANDLE_MONK, WAILING_WIDOW, FERRYMAN, PEAT_COLOSSUS, HOLLOW_KING,
	MIRROR_KNIGHT, DROUGHT_GARDENER, TWIN_SHADE, FOG_BEARER, BONE_STITCHER,
	BONE_PIPER, DROUGHT_QUEEN,
	SHELL_SERVANT, NET_FISHER, BEACHCOMBER, LIGHTHOUSE_KEEPER, JELLY_BRIDE,
	ANCHOR_HAULER, DEEP_ADMIRAL,
	ICE_SKATER, SNOWMAN, FROST_ARCHER, FROST_GIANT,
}
enum ProjectileKind { OWL, CLOD, CHESTNUT, VENOM }
enum Outcome { RUNNING, WON, LOST }

const LANE_COUNT: int = 4
const TILE_COUNT: int = 10
const MAX_LIFE_RINGS: int = 3
const DEFAULT_START_SAP: int = 200
const HEART_SAP: int = 10
const DEFAULT_HEART_INTERVAL: float = 2.0

const COSTS: Dictionary = {
	DefenderKind.THORN_WOLF: 50,
	DefenderKind.SPORE_CIRCLE: 40,
	DefenderKind.OLD_YEW: 60,
	DefenderKind.OWL_WILLOW: 80,
	DefenderKind.SPRING_NYMPH: 60,
	DefenderKind.GRIM_BADGER: 70,
	DefenderKind.WEAVER_SPIDER: 50,
	DefenderKind.BELL_TOAD: 80,
	DefenderKind.MOON_MOTH: 60,
	DefenderKind.MOSS_BEAR: 90,
	DefenderKind.GHOST_STAG: 110,
	DefenderKind.SEED_BIRCH: 70,
	DefenderKind.PIT_MOLE: 70,
	DefenderKind.DEW_SNAIL: 50,
	DefenderKind.HORSE_CHESTNUT: 100,
	DefenderKind.FIREFLY_SWARM: 90,
	DefenderKind.ECHO_BAT: 60,
	DefenderKind.RESIN_PINE: 70,
	DefenderKind.DAM_BEAVER: 80,
	DefenderKind.MANDRAKE: 50,
	DefenderKind.GREY_HERON: 100,
	DefenderKind.FIRE_SALAMANDER: 80,
	DefenderKind.SUNDEW: 80,
	DefenderKind.STAG_BEETLE: 90,
	DefenderKind.DORMOUSE: 40,
	DefenderKind.HOLLY: 60,
	DefenderKind.LYNX: 110,
}
const DEFENDER_HEALTH: Dictionary = {
	DefenderKind.THORN_WOLF: 90.0,
	DefenderKind.SPORE_CIRCLE: 40.0,
	DefenderKind.OLD_YEW: 180.0,
	DefenderKind.OWL_WILLOW: 50.0,
	DefenderKind.SPRING_NYMPH: 50.0,
	DefenderKind.GRIM_BADGER: 70.0,
	DefenderKind.WEAVER_SPIDER: 45.0,
	DefenderKind.BELL_TOAD: 60.0,
	DefenderKind.MOON_MOTH: 40.0,
	DefenderKind.MOSS_BEAR: 200.0,
	DefenderKind.GHOST_STAG: 80.0,
	DefenderKind.SEED_BIRCH: 60.0,
	DefenderKind.PIT_MOLE: 60.0,
	DefenderKind.DEW_SNAIL: 70.0,
	DefenderKind.HORSE_CHESTNUT: 60.0,
	DefenderKind.FIREFLY_SWARM: 40.0,
	DefenderKind.ECHO_BAT: 35.0,
	DefenderKind.RESIN_PINE: 90.0,
	DefenderKind.DAM_BEAVER: 110.0,
	DefenderKind.MANDRAKE: 30.0,
	DefenderKind.GREY_HERON: 70.0,
	DefenderKind.FIRE_SALAMANDER: 60.0,
	DefenderKind.SUNDEW: 80.0,
	DefenderKind.STAG_BEETLE: 120.0,
	DefenderKind.DORMOUSE: 50.0,
	DefenderKind.HOLLY: 150.0,
	DefenderKind.LYNX: 90.0,
}

const WOLF_REACH: float = 1.0
const WOLF_SPEED: float = 2.5
const WOLF_DAMAGE: float = 32.0

const SPORE_TILE_REACH: int = 2
const SPORE_LANE_REACH: int = 1
const COMPOST_TIME: float = 3.0
const COMPOST_SAP: int = 20

const YEW_REACH: float = 1.5
const YEW_MAX_HELD: int = 2
## Holding is exhausting: the yew loses health per second and held enemy.
const YEW_HOLD_STRAIN: float = 5.0

const WILLOW_LANE_REACH: int = 1
const WILLOW_RANGE: float = 5.0
const WILLOW_INTERVAL: float = 1.8
const OWL_SPEED: float = 7.0
const OWL_DAMAGE: float = 18.0

const NYMPH_REACH: int = 1
const NYMPH_HEALING: float = 5.0

const BADGER_SOIL_REACH: int = 3
const BADGER_RANGE: float = 6.0
const BADGER_INTERVAL: float = 1.5
const CLOD_SPEED: float = 8.0
const CLOD_DAMAGE: float = 45.0

## Webs hang across the own and the neighbouring lanes.
const WEB_LANE_REACH: int = 1
const WEB_RANGE: float = 1.0
const WEB_SPEED_FACTOR: float = 0.5

const TOAD_RANGE: float = 4.0
const TOAD_INTERVAL: float = 8.0
const TOAD_PUSH: float = 1.0
## Several toads must not hold an enemy in place forever.
const PUSH_IMMUNITY: float = 8.0

const MOTH_LANE_REACH: int = 1
const MOTH_RANGE: float = 2.5
const MOTH_DAMAGE_FACTOR: float = 1.5

const BEAR_SOIL_REACH: int = 1
const BEAR_GROWTH: float = 70.0
const BEAR_MAX_GROWTHS: int = 3
const BEAR_DAMAGE: float = 14.0

const STAG_RANGE: float = 5.0
const STAG_INTERVAL: float = 8.0
const STAG_CHARGE_SPEED: float = 9.0
const STAG_RETURN_SPEED: float = 5.0
const STAG_DAMAGE: float = 45.0

const BIRCH_REACH: int = 1
const BIRCH_MAX_SEEDS: int = 3
const BIRCH_SEED_TIME: float = 20.0
const REGROWN_HEALTH_SHARE: float = 0.5

const PIT_INTERVAL: float = 10.0
const PIT_RANGE: float = 0.35
const PIT_TIME: float = 4.0
const PIT_DAMAGE: float = 20.0

const SNAIL_LANE_REACH: int = 1
const SNAIL_TILE_REACH: int = 2
const SNAIL_HASTE: float = 1.25
const REVIVE_TIME: float = 4.0
const REVIVE_SAP: int = 15

const CHESTNUT_RANGE: float = 6.0
const CHESTNUT_INTERVAL: float = 2.2
const CHESTNUT_SPEED: float = 8.0
const CHESTNUT_DAMAGE: float = 24.0
const CHESTNUT_BOUNCES: int = 2
const BOUNCE_RANGE: float = 3.0
const BOUNCE_DAMAGE_FACTOR: float = 0.7

const SWARM_RANGE: float = 5.0
const SWARM_SPEED: float = 5.0
const SWARM_DAMAGE: float = 10.0
const SWARM_CONTACT: float = 0.3

const ECHO_REACH: int = 1
const ECHO_DAMAGE_FACTOR: float = 0.5

const RESIN_REACH: int = 1
const RESIN_INTERVAL: float = 9.0
const RESIN_STRENGTH: float = 30.0

## The beaver mends its dam, which also keeps water out of everything behind it.
const DAM_INTERVAL: float = 10.0
const DAM_STRENGTH: float = 50.0

## The mandrake screams once, when it is pulled out of the ground.
const SCREAM_LANE_REACH: int = 1
const SCREAM_RANGE: float = 1.6
const SCREAM_DAMAGE: float = 70.0
const SCREAM_DAZE: float = 4.0

const HERON_RANGE: float = 4.0
const HERON_INTERVAL: float = 4.0
const HERON_DAMAGE: float = 75.0
const HERON_SPEED: float = 9.0
const HERON_RETURN_SPEED: float = 5.0
## The heron stops this far in front of its prey.
const HERON_DISTANCE: float = 0.7

const SALAMANDER_RANGE: float = 5.0
const SALAMANDER_INTERVAL: float = 3.0
const VENOM_SPEED: float = 7.0
const VENOM_HIT_DAMAGE: float = 10.0
const VENOM_SPLASH: float = 1.0
const VENOM_DAMAGE: float = 8.0
const VENOM_TIME: float = 5.0

const SUNDEW_REACH: float = 1.4
const SUNDEW_DAMAGE: float = 16.0
## Digesting a meal takes a while.
const SUNDEW_REST: float = 3.5

const BEETLE_REACH: float = 0.9
const BEETLE_INTERVAL: float = 8.0
const BEETLE_THROW: float = 4.0
const BEETLE_DAMAGE: float = 40.0
## Whoever is too heavy to be thrown is pinched instead.
const BEETLE_PINCH: float = 80.0
const FLIGHT_SPEED: float = 7.0

## The dormouse digs up some of its hoard in its sleep.
const DORMOUSE_INTERVAL: float = 7.0
const DORMOUSE_SAP: int = 10

## Damage per second for everyone who bites into the holly.
const HOLLY_STING: float = 20.0

const LYNX_LANE_REACH: int = 1
const LYNX_RANGE: float = 3.0
const LYNX_INTERVAL: float = 4.5
const LYNX_DAMAGE: float = 60.0
const LYNX_SPEED: float = 9.0
const LYNX_RETURN_SPEED: float = 6.0

## A cold snap freezes defenders without a neighbour and leaves some ice behind.
const FREEZE_TIME: float = 4.5
const SNAP_ICE: int = 4
const ICE_TIME: float = 30.0
const ICE_SPEED_FACTOR: float = 1.6
## Ice melts this much faster next to a salamander.
const THAW_FACTOR: float = 12.0

## High tide carries the dead and slows down defenders that stand in it.
const TIDE_SPEED_FACTOR: float = 1.3
const TIDE_HASTE_FACTOR: float = 0.6

## Defenders on a spring recover on their own.
const SPRING_HEALING: float = 4.0
## Withered ground recovers by itself after this time.
const WITHER_TIME: float = 45.0

const ENEMY_HEALTH: Dictionary = {
	EnemyKind.BONE_SERVANT: 60.0,
	EnemyKind.BELL_RINGER: 90.0,
	EnemyKind.GRAVE_LADY: 160.0,
	EnemyKind.WISP: 35.0,
	EnemyKind.GRAVE_BEETLE: 70.0,
	EnemyKind.CANDLE_MONK: 100.0,
	EnemyKind.WAILING_WIDOW: 110.0,
	EnemyKind.FERRYMAN: 130.0,
	EnemyKind.PEAT_COLOSSUS: 420.0,
	EnemyKind.HOLLOW_KING: 1400.0,
	EnemyKind.MIRROR_KNIGHT: 130.0,
	EnemyKind.DROUGHT_GARDENER: 110.0,
	EnemyKind.TWIN_SHADE: 75.0,
	EnemyKind.FOG_BEARER: 95.0,
	EnemyKind.BONE_STITCHER: 100.0,
	EnemyKind.BONE_PIPER: 85.0,
	EnemyKind.DROUGHT_QUEEN: 1500.0,
	EnemyKind.SHELL_SERVANT: 85.0,
	EnemyKind.NET_FISHER: 100.0,
	EnemyKind.BEACHCOMBER: 85.0,
	EnemyKind.LIGHTHOUSE_KEEPER: 120.0,
	EnemyKind.JELLY_BRIDE: 120.0,
	EnemyKind.ANCHOR_HAULER: 260.0,
	EnemyKind.DEEP_ADMIRAL: 1080.0,
	EnemyKind.ICE_SKATER: 80.0,
	EnemyKind.SNOWMAN: 140.0,
	EnemyKind.FROST_ARCHER: 95.0,
	EnemyKind.FROST_GIANT: 780.0,
}
const ENEMY_SPEED: Dictionary = {
	EnemyKind.BONE_SERVANT: 0.45,
	EnemyKind.BELL_RINGER: 0.35,
	EnemyKind.GRAVE_LADY: 0.3,
	EnemyKind.WISP: 0.6,
	EnemyKind.GRAVE_BEETLE: 0.55,
	EnemyKind.CANDLE_MONK: 0.35,
	EnemyKind.WAILING_WIDOW: 0.32,
	EnemyKind.FERRYMAN: 0.35,
	EnemyKind.PEAT_COLOSSUS: 0.2,
	EnemyKind.HOLLOW_KING: 0.12,
	EnemyKind.MIRROR_KNIGHT: 0.35,
	EnemyKind.DROUGHT_GARDENER: 0.32,
	EnemyKind.TWIN_SHADE: 0.5,
	EnemyKind.FOG_BEARER: 0.35,
	EnemyKind.BONE_STITCHER: 0.32,
	EnemyKind.BONE_PIPER: 0.4,
	EnemyKind.DROUGHT_QUEEN: 0.12,
	EnemyKind.SHELL_SERVANT: 0.42,
	EnemyKind.NET_FISHER: 0.34,
	EnemyKind.BEACHCOMBER: 0.5,
	EnemyKind.LIGHTHOUSE_KEEPER: 0.3,
	EnemyKind.JELLY_BRIDE: 0.35,
	EnemyKind.ANCHOR_HAULER: 0.28,
	EnemyKind.DEEP_ADMIRAL: 0.12,
	EnemyKind.ICE_SKATER: 0.55,
	EnemyKind.SNOWMAN: 0.3,
	EnemyKind.FROST_ARCHER: 0.32,
	EnemyKind.FROST_GIANT: 0.12,
}
const ENEMY_DAMAGE: Dictionary = {
	EnemyKind.BONE_SERVANT: 9.0,
	EnemyKind.BELL_RINGER: 6.0,
	EnemyKind.GRAVE_LADY: 16.0,
	EnemyKind.WISP: 6.0,
	EnemyKind.GRAVE_BEETLE: 7.0,
	EnemyKind.CANDLE_MONK: 5.0,
	EnemyKind.WAILING_WIDOW: 6.0,
	EnemyKind.FERRYMAN: 8.0,
	EnemyKind.PEAT_COLOSSUS: 24.0,
	EnemyKind.HOLLOW_KING: 40.0,
	EnemyKind.MIRROR_KNIGHT: 12.0,
	EnemyKind.DROUGHT_GARDENER: 7.0,
	EnemyKind.TWIN_SHADE: 8.0,
	EnemyKind.FOG_BEARER: 5.0,
	EnemyKind.BONE_STITCHER: 5.0,
	EnemyKind.BONE_PIPER: 5.0,
	EnemyKind.DROUGHT_QUEEN: 40.0,
	EnemyKind.SHELL_SERVANT: 10.0,
	EnemyKind.NET_FISHER: 6.0,
	EnemyKind.BEACHCOMBER: 7.0,
	EnemyKind.LIGHTHOUSE_KEEPER: 6.0,
	EnemyKind.JELLY_BRIDE: 9.0,
	EnemyKind.ANCHOR_HAULER: 14.0,
	EnemyKind.DEEP_ADMIRAL: 40.0,
	EnemyKind.ICE_SKATER: 9.0,
	EnemyKind.SNOWMAN: 12.0,
	EnemyKind.FROST_ARCHER: 6.0,
	EnemyKind.FROST_GIANT: 40.0,
}
const RISEN_HEALTH: float = 40.0
const BELL_INTERVAL: float = 7.0
const LADY_SOIL_REACH: float = 1.0
const LADY_SHIELD_PER_SOIL: float = 40.0

const WISP_INTERVAL: float = 3.5

const BEETLE_SOIL_REACH: float = 0.6
const BEETLE_MAX_SOIL: int = 3
## Soil from a beetle's ball is already restless.
const BEETLE_SOIL_AGE: float = 9.0

const CANDLE_LANE_REACH: int = 1
const CANDLE_RANGE: float = 1.6
const CANDLE_DAMAGE_FACTOR: float = 0.5

const WAIL_INTERVAL: float = 9.0
const WAIL_LANE_REACH: int = 1
const WAIL_RANGE: float = 3.0
const WAIL_STUN: float = 2.5

const KING_INTERVAL: float = 10.0
const KING_SOIL_DISTANCE: int = 2
const KING_DAMAGE_FACTOR: float = 0.5

const MIRROR_STRENGTH: int = 3
const MIRROR_DAMAGE_FACTOR: float = 0.5

const GARDENER_INTERVAL: float = 7.0
const GARDENER_REACH: int = 3

## A fallen twin returns after this time while the other one still stands.
const TWIN_RETURN_TIME: float = 5.0

const FOG_LANE_REACH: int = 1
const FOG_RANGE: float = 1.6
## Shooters still recognise hidden enemies this close.
const FOG_SIGHT: float = 2.0

const STITCH_LANE_REACH: int = 1
const STITCH_RANGE: float = 2.5
const STITCH_HEALING: float = 14.0

const PIPER_LANE_REACH: int = 1
const PIPER_RANGE: float = 2.0
const PIPER_SPEED_FACTOR: float = 1.4

const QUEEN_INTERVAL: float = 9.0
const QUEEN_TILES: int = 3
const QUEEN_HEALING_PER_TILE: float = 0.8

const SHELL_STRENGTH: float = 40.0
## The shells close again after this time without a hit.
const SHELL_REST: float = 4.0

const NET_INTERVAL: float = 9.0
const NET_RANGE: float = 3.5
const NET_TIME: float = 3.5

const LOOT_INTERVAL: float = 5.0
const LOOT: int = 10
const MAX_LOOT: int = 60

const BEAM_INTERVAL: float = 4.0
const BEAM_RANGE: float = 6.0
const BEAM_HASTE_FACTOR: float = 0.5

## Damage per second for everyone who fights the bride at close range.
const JELLY_STING: float = 12.0

const ANCHOR_WINDUP: float = 1.2
const ANCHOR_DAMAGE: float = 110.0
const UNBURDENED_SPEED_FACTOR: float = 1.6

const ADMIRAL_INTERVAL: float = 11.0
const STORM_REACH: int = 6
const STORM_TIME: float = 8.0
## Shares of his health at which the admiral calls for a boarding party.
const BOARDING_SHARES: Array[float] = [0.66, 0.33]
const SURGE_WARNING: float = 1.6
const SURGE_SPEED: float = 5.0
const SURGE_DAMAGE: float = 30.0

const GLIDE_WAY: float = 1.6
const GLIDE_SPEED: float = 3.0

## The head of a snowman rolls on after his body has fallen apart.
const HEAD_HEALTH: float = 45.0
const HEAD_SPEED_FACTOR: float = 2.6

const ICICLE_INTERVAL: float = 4.5
const ICICLE_RANGE: float = 5.0
const ICICLE_SPEED: float = 6.0
const ICICLE_DAMAGE: float = 24.0

const GIANT_INTERVAL: float = 9.0
const GIANT_ARMOUR: float = 260.0
const GIANT_ANGER: float = 1.4
const HAIL_COUNT: int = 3
const HAIL_WARNING: float = 1.7
const HAIL_DAMAGE: float = 45.0

## Too heavy to be held by roots.
const HEAVY_KINDS: Array[EnemyKind] = [EnemyKind.PEAT_COLOSSUS, EnemyKind.HOLLOW_KING, EnemyKind.DROUGHT_QUEEN, EnemyKind.DEEP_ADMIRAL, EnemyKind.FROST_GIANT]
const BOSS_KINDS: Array[EnemyKind] = [EnemyKind.HOLLOW_KING, EnemyKind.DROUGHT_QUEEN, EnemyKind.DEEP_ADMIRAL, EnemyKind.FROST_GIANT]
## Life rings lost in a breakthrough, 1 for all others.
const RINGS_LOST: Dictionary = {
	EnemyKind.PEAT_COLOSSUS: 2,
	EnemyKind.HOLLOW_KING: MAX_LIFE_RINGS,
	EnemyKind.DROUGHT_QUEEN: MAX_LIFE_RINGS,
	EnemyKind.DEEP_ADMIRAL: MAX_LIFE_RINGS,
	EnemyKind.FROST_GIANT: MAX_LIFE_RINGS,
}

const LANE_CHANGE_SPEED: float = 3.0
const CONTACT_RANGE: float = 0.55
## A purchase can be taken back for its full price this long.
const REGRET_TIME: float = 8.0
const SPAWN_POSITION: float = 10.0
const HEART_POSITION: float = -0.8

## A root of the heart tree sleeps in every lane and strikes once in a battle.
const ROOT_SPEED: float = 16.0
## Way of a strike in tiles.
const LANE_LENGTH: float = SPAWN_POSITION - HEART_POSITION
const ROOT_BOSS_DAMAGE: float = 150.0
const ROOT_BOSS_THROW: float = 2.0

## Grave soil left alone for this long rises again as a weakened servant.
const SOIL_RISE_TIME: float = 18.0


class Defender extends RefCounted:
	var kind: DefenderKind
	var lane: int
	var tile: int
	var position: float
	var health: float
	var max_health: float
	var shot_timer: float = 0.0
	## Seconds until a frightened defender acts again.
	var stun_time: float = 0.0
	## A net and not fear keeps this defender from acting.
	var is_netted: bool = false
	## Stiff with cold instead of frightened.
	var is_frozen: bool = false
	## Soil eaten by a moss bear.
	var growths: int = 0
	var seeds: int = 0
	## What a heron or a sundew is after, or null.
	var prey: Enemy = null
	## A charging stag or heron cannot be bitten.
	var is_charging: bool = false
	var trampled: Array[Enemy] = []
	## Follows a leap across the lanes.
	var visible_lane: float
	## Absorbs damage before health is lost.
	var resin: float = 0.0
	## Place of a firefly swarm as tile and lane.
	var swarm_place: Vector2
	var planted_at: float = 0.0
	## A defender that has already helped only returns part of its price.
	var has_acted: bool = false

	func take_damage(amount: float) -> void:
		var absorbed: float = minf(resin, amount)
		resin -= absorbed
		health -= amount - absorbed


class Enemy extends RefCounted:
	var kind: EnemyKind
	var lane: int
	## Follows the lane smoothly when an enemy changes it.
	var visible_lane: float
	var position: float
	var health: float
	var max_health: float
	var shield: float = 0.0
	var bell_timer: float = 0.0
	## Counts up to the next special ability.
	var ability_timer: float = 0.0
	var carried_soil: int = 0
	var damage_factor: float = 1.0
	var speed_factor: float = 1.0
	var is_lit: bool = false
	var is_guarded: bool = false
	var is_hidden: bool = false
	## Seconds until an enemy recovers from a scream.
	var daze_time: float = 0.0
	## Venom keeps burning and keeps wounds open.
	var venom_time: float = 0.0
	## Tiles that a thrown enemy still flies.
	var flight_left: float = 0.0
	## Torn away by a root of the heart tree. Nothing is left on the ground.
	var is_swept: bool = false
	## Seconds since the last hit.
	var unhurt_time: float = 0.0
	## Sap taken by a beachcomber. It comes back when she falls.
	var loot: int = 0
	## Lane in the light of a lighthouse keeper.
	var beam_lane: int = 0
	var has_anchor: bool = false
	## Commands that an admiral has given to the sea.
	var sea_calls: int = 0
	## How often an admiral has called for a boarding party.
	var boardings: int = 0
	## How often a skater can still glide past a defender.
	var dodges: int = 0
	var glide_left: float = 0.0
	## Only the head of a snowman is left.
	var is_head: bool = false
	## The frost giant still wears his ice.
	var has_armour: bool = false
	## Seconds until a trapped enemy climbs out of a pit.
	var trapped_time: float = 0.0
	## Shots the mirror still throws back.
	var mirror: int = 0
	## The other twin shade, or null.
	var twin: Enemy = null
	var twin_timer: float = 0.0
	## Remaining seconds in which no toad can push this enemy.
	var push_immunity: float = 0.0
	## The yew currently holding this enemy, or null.
	var held_by: Defender = null
	## Risen servants crumble completely, so the cycle always ends.
	var leaves_soil: bool = true
	var is_risen: bool = false

	func take_damage(base_amount: float) -> void:
		var amount: float = base_amount * damage_factor
		var absorbed: float = minf(shield, amount)
		shield -= absorbed
		health -= amount - absorbed
		unhurt_time = 0.0

	## Goes past shells and shields.
	func pierce(base_amount: float) -> void:
		health -= base_amount * damage_factor
		unhurt_time = 0.0


class GraveSoil extends RefCounted:
	var lane: int
	var tile: int
	var age: float = 0.0
	var compost_progress: float = 0.0


class WitheredTile extends RefCounted:
	var lane: int
	var tile: int
	var age: float = 0.0
	var revival: float = 0.0


class Projectile extends RefCounted:
	var lane: float
	var position: float
	var source: Defender
	var target: Enemy
	var speed: float
	var damage: float
	var kind: ProjectileKind
	var bounces: int = 0
	var struck: Array[Enemy] = []


## A single wave that rolls through one lane.
class Surge extends RefCounted:
	var lane: int
	var position: float = SPAWN_POSITION
	## Seconds until the wave starts to roll.
	var delay: float = SURGE_WARNING
	var struck: Array[Defender] = []


class IceTile extends RefCounted:
	var lane: int
	var tile: int
	var age: float = 0.0


## Thrown by a frost archer. It hits the first defender on its way.
class Icicle extends RefCounted:
	var lane: int
	var position: float


## Falls from the sky onto a marked tile.
class Hail extends RefCounted:
	var lane: int
	var tile: int
	var delay: float = HAIL_WARNING


## Wakes up when an enemy reaches the heart tree and tears through its lane.
class SleepingRoot extends RefCounted:
	var lane: int
	var is_awake: bool = false
	## Seconds since it woke up.
	var age: float = 0.0
	var struck: Array[Enemy] = []

	## How far the strike has come along the lane.
	func front() -> float:
		return HEART_POSITION + 0.3 + age * ROOT_SPEED if is_awake else -INF

	func is_striking() -> bool:
		return is_awake and front() < SPAWN_POSITION


class PendingSpawn extends RefCounted:
	var time: float
	var kind: EnemyKind
	var lane: int


var sap: int = DEFAULT_START_SAP
var life_rings: int = MAX_LIFE_RINGS
var outcome: Outcome = Outcome.RUNNING
var elapsed: float = 0.0
var defenders: Array[Defender] = []
var enemies: Array[Enemy] = []
var soils: Array[GraveSoil] = []
var projectiles: Array[Projectile] = []
var withered: Array[WitheredTile] = []
var surges: Array[Surge] = []
## One for every lane.
var roots: Array[SleepingRoot] = []
var tide: Tide = Tide.new()
var frost: Frost = Frost.new()
var ice: Array[IceTile] = []
var icicles: Array[Icicle] = []
var hails: Array[Hail] = []
## Springs are stored as Vector2i(tile, lane).
var springs: Array[Vector2i] = []

## An endless battle creates its own waves.
var is_endless: bool = false
## Number of the last endless wave, or 0 if there is none.
var final_wave: int = 0
## Compared with the endless night, see EndlessWaves.create().
var hardness: float = 1.0
## Waits for call_next_wave() after every endless wave that has been beaten.
var is_gated: bool = false
var awaits_call: bool = false
## Speeds up or slows down all enemies.
var walking_pace: float = 1.0

## Changed by blessings.
var health_factor: float = 1.0
var haste_factor: float = 1.0
var compost_sap: int = COMPOST_SAP
var spares_first_breakthrough: bool = false

var _waves: Array[Dictionary] = []
var _heart_interval: float = DEFAULT_HEART_INTERVAL
var _heart_timer: float = 0.0
var _spawn_total: int = 0
var _last_spawn_time: float = 0.0
var _pending: Array[PendingSpawn] = []
var _random: RandomNumberGenerator = RandomNumberGenerator.new()


## The same seed always produces the same order of enemies and lanes.
func _init(waves: Array[Dictionary], random_seed: int = 1) -> void:
	_waves = waves
	_random.seed = random_seed
	for lane: int in range(LANE_COUNT):
		var root: SleepingRoot = SleepingRoot.new()
		root.lane = lane
		roots.append(root)
	for wave: Dictionary in waves:
		_schedule_wave(wave)
	_pending.sort_custom(func(a: PendingSpawn, b: PendingSpawn) -> bool: return a.time < b.time)


## Twins point at each other and would otherwise never be freed.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for enemy: Enemy in enemies:
			enemy.twin = null
		for defender: Defender in defenders:
			defender.prey = null


## Creates a battle from an entry of LevelCatalog.LEVELS.
static func from_level(level: Dictionary, random_seed: int) -> LaneBattle:
	var waves: Array[Dictionary] = []
	waves.assign(level["waves"])
	var battle: LaneBattle = LaneBattle.new(waves, random_seed)
	battle.sap = int(level["start_sap"])
	battle._heart_interval = float(level["heart_interval"])
	for grave: Vector2i in level["old_graves"]:
		battle.add_soil(grave.y, grave.x)
	battle.is_endless = level.get("endless", false)
	battle.springs.assign(level.get("springs", []))
	battle.tide = Tide.from_data(level.get("tide", {}))
	battle.frost = Frost.from_data(level.get("frost", {}))
	for ice_tile: Vector2i in level.get("ice", []):
		battle.freeze_tile(ice_tile.y, ice_tile.x)
	for dry_tile: Vector2i in level.get("withered", []):
		battle.wither(dry_tile.y, dry_tile.x)
	return battle


func can_place(kind: DefenderKind, lane: int, tile: int) -> bool:
	return (
		outcome == Outcome.RUNNING
		and lane >= 0
		and lane < LANE_COUNT
		and tile >= 0
		and tile < TILE_COUNT
		and sap >= int(COSTS[kind])
		and defender_at(lane, tile) == null
		and withered_at(lane, tile) == null
	)


func place(kind: DefenderKind, lane: int, tile: int) -> bool:
	if not can_place(kind, lane, tile):
		return false
	var defender: Defender = Defender.new()
	defender.kind = kind
	defender.lane = lane
	defender.tile = tile
	defender.position = float(tile)
	defender.visible_lane = float(lane)
	defender.health = float(DEFENDER_HEALTH[kind]) * health_factor
	defender.max_health = defender.health
	defender.swarm_place = Vector2(tile, lane)
	defender.planted_at = elapsed
	defender.seeds = BIRCH_MAX_SEEDS if kind == DefenderKind.SEED_BIRCH else 0
	defenders.append(defender)
	ice = ice.filter(func(ice_tile: IceTile) -> bool: return ice_tile.lane != lane or ice_tile.tile != tile)
	sap -= int(COSTS[kind])
	return true


func defender_at(lane: int, tile: int) -> Defender:
	for defender: Defender in defenders:
		if defender.lane == lane and defender.tile == tile:
			return defender
	return null


func withered_at(lane: int, tile: int) -> WitheredTile:
	for dry_tile: WitheredTile in withered:
		if dry_tile.lane == lane and dry_tile.tile == tile:
			return dry_tile
	return null


## Dries out a free tile. Returns false if something grows there.
func wither(lane: int, tile: int) -> bool:
	var is_free: bool = defender_at(lane, tile) == null and withered_at(lane, tile) == null
	if tile < 0 or tile >= TILE_COUNT or not is_free:
		return false
	var dry_tile: WitheredTile = WitheredTile.new()
	dry_tile.lane = lane
	dry_tile.tile = tile
	withered.append(dry_tile)
	return true


func ice_at(lane: int, tile: int) -> IceTile:
	for ice_tile: IceTile in ice:
		if ice_tile.lane == lane and ice_tile.tile == tile:
			return ice_tile
	return null


## Covers a free tile with ice. Planting on it breaks the ice.
func freeze_tile(lane: int, tile: int) -> void:
	if defender_at(lane, tile) != null or withered_at(lane, tile) != null or ice_at(lane, tile) != null:
		return
	var ice_tile: IceTile = IceTile.new()
	ice_tile.lane = lane
	ice_tile.tile = tile
	ice.append(ice_tile)


## Digs up a defender and returns its refund.
func dig_up(lane: int, tile: int) -> bool:
	var defender: Defender = defender_at(lane, tile)
	if outcome != Outcome.RUNNING or defender == null:
		return false
	sap += refund(defender)
	defenders.erase(defender)
	return true


## Full price for a mistake, otherwise half of it, less if it is wounded.
func refund(defender: Defender) -> int:
	if can_regret(defender):
		return int(COSTS[defender.kind])
	var share: float = clampf(defender.health / defender.max_health, 0.0, 1.0)
	return roundi(int(COSTS[defender.kind]) * 0.5 * share)


func can_regret(defender: Defender) -> bool:
	return regret_time_left(defender) > 0.0 and not defender.has_acted and defender.health >= defender.max_health


func regret_time_left(defender: Defender) -> float:
	return maxf(defender.planted_at + REGRET_TIME - elapsed, 0.0)


## The latest purchase that can still be taken back completely, or null.
func last_purchase() -> Defender:
	for index: int in range(defenders.size() - 1, -1, -1):
		if can_regret(defenders[index]):
			return defenders[index]
	return null


func undo_purchase() -> bool:
	var defender: Defender = last_purchase()
	return defender != null and dig_up(defender.lane, defender.tile)


## Number of the wave that started last, or 0 before the first one.
func current_wave() -> int:
	var number: int = 0
	for wave: Dictionary in _waves:
		if elapsed >= float(wave["start"]):
			number += 1
	return number


## Share of the enemies of all waves that have already appeared.
func wave_progress() -> float:
	return 1.0 if _spawn_total == 0 else 1.0 - _pending.size() / float(_spawn_total)


## The boss on the field, or null.
func current_boss() -> Enemy:
	for enemy: Enemy in enemies:
		if BOSS_KINDS.has(enemy.kind):
			return enemy
	return null


func wave_count() -> int:
	return final_wave if final_wave > 0 else _waves.size()


## Number of enemies in the wave that started last.
func wave_size() -> int:
	var number: int = current_wave()
	if number == 0:
		return 0
	var size: int = 0
	for count: int in _waves[number - 1]["enemies"].values():
		size += count
	return size


func step(delta: float) -> void:
	if outcome != Outcome.RUNNING or delta <= 0.0:
		return
	elapsed += delta
	_grow_heart_sap(delta)
	if is_endless:
		_continue_endless()
	_spawn_due_enemies()
	tide.step(delta)
	if frost.step(delta):
		_strike_with_cold()
	_update_auras()
	_update_defenders(delta)
	_update_projectiles(delta)
	_update_enemies(delta)
	_update_surges(delta)
	_update_icicles(delta)
	_update_hails(delta)
	_update_ice(delta)
	_update_roots(delta)
	_remove_fallen()
	_update_soils(delta)
	_update_ground(delta)
	_update_outcome()


func spawn_enemy(kind: EnemyKind, lane: int, position: float) -> Enemy:
	var enemy: Enemy = Enemy.new()
	enemy.kind = kind
	enemy.lane = lane
	enemy.visible_lane = float(lane)
	enemy.position = position
	enemy.leaves_soil = kind != EnemyKind.WISP and kind != EnemyKind.FERRYMAN
	enemy.health = float(ENEMY_HEALTH[kind])
	enemy.max_health = enemy.health
	enemy.mirror = MIRROR_STRENGTH if kind == EnemyKind.MIRROR_KNIGHT else 0
	enemy.shield = SHELL_STRENGTH if kind == EnemyKind.SHELL_SERVANT else 0.0
	enemy.has_anchor = kind == EnemyKind.ANCHOR_HAULER
	enemy.dodges = 1 if kind == EnemyKind.ICE_SKATER else 0
	if kind == EnemyKind.FROST_GIANT:
		enemy.has_armour = true
		enemy.shield = GIANT_ARMOUR
	enemy.beam_lane = lane
	enemies.append(enemy)
	return enemy


func add_soil(lane: int, tile: int) -> GraveSoil:
	var soil: GraveSoil = GraveSoil.new()
	soil.lane = lane
	soil.tile = clampi(tile, 0, TILE_COUNT - 1)
	soils.append(soil)
	return soil


func _schedule_wave(wave: Dictionary) -> void:
	var kinds: Array[EnemyKind] = []
	var counts: Dictionary = wave["enemies"]
	for kind: EnemyKind in counts:
		for _index: int in range(int(counts[kind])):
			kinds.append(kind)
	var previous_lane: int = -1
	for index: int in range(kinds.size()):
		var swap_index: int = _random.randi_range(index, kinds.size() - 1)
		var kind: EnemyKind = kinds[swap_index]
		kinds[swap_index] = kinds[index]
		var spawn: PendingSpawn = PendingSpawn.new()
		spawn.time = float(wave["start"]) + index * float(wave["interval"])
		spawn.kind = kind
		spawn.lane = _pick_lane(previous_lane)
		previous_lane = spawn.lane
		_pending.append(spawn)
		_spawn_total += 1


## The next wave starts early if the field is almost empty.
func _continue_endless() -> void:
	if not _pending.is_empty() or (final_wave > 0 and _waves.size() >= final_wave):
		return
	if is_gated:
		var is_beaten: bool = enemies.is_empty() and soils.is_empty()
		awaits_call = is_beaten and not _waves.is_empty()
		if is_beaten and _waves.is_empty():
			call_next_wave()
		return
	var rests: bool = elapsed < _last_spawn_time + EndlessWaves.MAX_PAUSE
	if rests and (enemies.size() > EndlessWaves.EARLY_START_ENEMIES or elapsed < _last_spawn_time + EndlessWaves.MIN_PAUSE):
		return
	call_next_wave()


func call_next_wave() -> void:
	awaits_call = false
	var wave: Dictionary = EndlessWaves.create(_waves.size() + 1, elapsed + EndlessWaves.WARNING_TIME, _random, hardness)
	_waves.append(wave)
	_schedule_wave(wave)


## Never picks the same lane twice in a row.
func _pick_lane(previous_lane: int) -> int:
	if previous_lane < 0:
		return _random.randi_range(0, LANE_COUNT - 1)
	return (previous_lane + _random.randi_range(1, LANE_COUNT - 1)) % LANE_COUNT


func _grow_heart_sap(delta: float) -> void:
	_heart_timer += delta
	while _heart_timer >= _heart_interval:
		_heart_timer -= _heart_interval
		sap += HEART_SAP


func _spawn_due_enemies() -> void:
	while not _pending.is_empty() and _pending[0].time <= elapsed:
		var spawn: PendingSpawn = _pending.pop_front()
		_last_spawn_time = elapsed
		if spawn.kind == EnemyKind.TWIN_SHADE:
			spawn_twins(spawn.lane, SPAWN_POSITION)
		else:
			spawn_enemy(spawn.kind, spawn.lane, SPAWN_POSITION)


## The second twin walks in a neighbouring lane.
func spawn_twins(lane: int, position: float) -> void:
	var first: Enemy = spawn_enemy(EnemyKind.TWIN_SHADE, lane, position)
	var second: Enemy = spawn_enemy(EnemyKind.TWIN_SHADE, lane + 1 if lane < LANE_COUNT - 1 else lane - 1, position)
	first.twin = second
	second.twin = first


## Light, candles and webs only work while their source is standing and awake.
func _update_auras() -> void:
	for enemy: Enemy in enemies:
		var swims: bool = is_flooded(enemy.lane, enemy.position) and not BOSS_KINDS.has(enemy.kind)
		enemy.speed_factor = TIDE_SPEED_FACTOR if swims else 1.0
		if ice_at(enemy.lane, roundi(enemy.position)) != null and not BOSS_KINDS.has(enemy.kind):
			enemy.speed_factor = ICE_SPEED_FACTOR
		enemy.is_lit = false
		enemy.is_guarded = false
		enemy.is_hidden = false
	for defender: Defender in defenders:
		if defender.stun_time > 0.0:
			continue
		if defender.kind == DefenderKind.WEAVER_SPIDER:
			for enemy: Enemy in enemies_near(defender, WEB_LANE_REACH, WEB_RANGE):
				enemy.speed_factor = WEB_SPEED_FACTOR
		elif defender.kind == DefenderKind.MOON_MOTH:
			for enemy: Enemy in enemies_near(defender, MOTH_LANE_REACH, MOTH_RANGE):
				enemy.is_lit = true
		elif defender.kind == DefenderKind.FIREFLY_SWARM:
			for enemy: Enemy in enemies:
				if defender.swarm_place.distance_to(Vector2(enemy.position, enemy.lane)) <= SWARM_CONTACT:
					enemy.is_lit = true
	for bearer: Enemy in enemies:
		match bearer.kind:
			EnemyKind.CANDLE_MONK:
				for enemy: Enemy in comrades_near(bearer, CANDLE_LANE_REACH, CANDLE_RANGE):
					enemy.is_guarded = enemy.kind != EnemyKind.CANDLE_MONK
			EnemyKind.FOG_BEARER:
				bearer.is_hidden = true
				for enemy: Enemy in comrades_near(bearer, FOG_LANE_REACH, FOG_RANGE):
					enemy.is_hidden = true
			EnemyKind.BONE_PIPER:
				for enemy: Enemy in comrades_near(bearer, PIPER_LANE_REACH, PIPER_RANGE):
					if enemy.kind != EnemyKind.BONE_PIPER and not BOSS_KINDS.has(enemy.kind):
						enemy.speed_factor = maxf(enemy.speed_factor, WEB_SPEED_FACTOR) * PIPER_SPEED_FACTOR
	for enemy: Enemy in enemies:
		enemy.damage_factor = _damage_factor(enemy)


## Moonlight outshines the candles. The king draws his strength from grave soil.
func _damage_factor(enemy: Enemy) -> float:
	var factor: float = 1.0
	if enemy.is_lit:
		factor = MOTH_DAMAGE_FACTOR
	elif enemy.is_guarded:
		factor = CANDLE_DAMAGE_FACTOR
	if is_king_protected(enemy):
		factor *= KING_DAMAGE_FACTOR
	return factor


func is_king_protected(enemy: Enemy) -> bool:
	return enemy.kind == EnemyKind.HOLLOW_KING and not soils.is_empty()


func enemies_near(defender: Defender, lane_reach: int, tile_range: float) -> Array[Enemy]:
	var near: Array[Enemy] = []
	for enemy: Enemy in enemies:
		var in_reach: bool = (
			absi(enemy.lane - defender.lane) <= lane_reach
			and absf(enemy.position - defender.position) <= tile_range
		)
		if in_reach and enemy.health > 0.0:
			near.append(enemy)
	return near


## Other enemies around a bearer, including neighbouring lanes.
func comrades_near(bearer: Enemy, lane_reach: int, tile_range: float) -> Array[Enemy]:
	var near: Array[Enemy] = []
	for enemy: Enemy in enemies:
		var in_reach: bool = absi(enemy.lane - bearer.lane) <= lane_reach and absf(enemy.position - bearer.position) <= tile_range
		if in_reach and enemy != bearer and enemy.health > 0.0:
			near.append(enemy)
	return near


func _update_defenders(delta: float) -> void:
	for enemy: Enemy in enemies:
		enemy.held_by = null
	for defender: Defender in defenders:
		if defender.stun_time > 0.0:
			defender.stun_time = maxf(defender.stun_time - delta, 0.0)
			defender.is_netted = defender.is_netted and defender.stun_time > 0.0
			defender.is_frozen = defender.is_frozen and defender.stun_time > 0.0
			continue
		if springs.has(Vector2i(defender.tile, defender.lane)):
			defender.health = minf(defender.health + SPRING_HEALING * delta, defender.max_health)
		_act(defender, delta * _haste(defender))


## Haste would only tire a yew, so it is left out.
func _haste(defender: Defender) -> float:
	if defender.kind == DefenderKind.OLD_YEW:
		return 1.0
	var pace: float = haste_factor
	if is_flooded(defender.lane, float(defender.tile)):
		pace *= TIDE_HASTE_FACTOR
	if is_glared(defender):
		pace *= BEAM_HASTE_FACTOR
	for snail: Defender in defenders:
		var is_near: bool = absi(snail.lane - defender.lane) <= 1 and absi(snail.tile - defender.tile) <= 1
		if snail.kind == DefenderKind.DEW_SNAIL and snail != defender and is_near and snail.stun_time <= 0.0:
			return SNAIL_HASTE * pace
	return pace


## A dam keeps the water away from its own tile and everything behind it.
func is_flooded(lane: int, position: float) -> bool:
	if not tide.covers(position):
		return false
	for beaver: Defender in defenders:
		if beaver.kind == DefenderKind.DAM_BEAVER and beaver.lane == lane and beaver.position >= position:
			return false
	return true


## The light of a lighthouse keeper falls on one lane after the other.
func is_glared(defender: Defender) -> bool:
	for keeper: Enemy in enemies:
		if keeper.kind != EnemyKind.LIGHTHOUSE_KEEPER or keeper.beam_lane != defender.lane or keeper.daze_time > 0.0:
			continue
		var distance: float = keeper.position - defender.position
		if distance >= 0.0 and distance <= BEAM_RANGE:
			return true
	return false


## Heavy enemies cannot be held, thrown or pushed very far.
static func is_heavy(enemy: Enemy) -> bool:
	return enemy.has_anchor or HEAVY_KINDS.has(enemy.kind)


func _act(defender: Defender, delta: float) -> void:
	match defender.kind:
		DefenderKind.THORN_WOLF:
			DefenderAbilities.hunt(self, defender, delta)
		DefenderKind.SPORE_CIRCLE:
			DefenderAbilities.compost(self, defender, delta)
		DefenderKind.OLD_YEW:
			DefenderAbilities.hold_enemies(self, defender, delta)
		DefenderKind.OWL_WILLOW:
			DefenderAbilities.send_owls(self, defender, delta)
		DefenderKind.SPRING_NYMPH:
			DefenderAbilities.heal_neighbours(self, defender, delta)
		DefenderKind.GRIM_BADGER:
			DefenderAbilities.throw_soil(self, defender, delta)
		DefenderKind.BELL_TOAD:
			DefenderAbilities.call_out(self, defender, delta)
		DefenderKind.MOSS_BEAR:
			DefenderAbilities.feed_and_swipe(self, defender, delta)
		DefenderKind.GHOST_STAG:
			DefenderAbilities.charge(self, defender, delta)
		DefenderKind.SEED_BIRCH:
			DefenderAbilities.grow_seeds(self, defender, delta)
		DefenderKind.PIT_MOLE:
			DefenderAbilities.dig_pit(self, defender, delta)
		DefenderKind.DEW_SNAIL:
			DefenderAbilities.revive_ground(self, defender, delta)
		DefenderKind.HORSE_CHESTNUT:
			DefenderAbilities.throw_chestnut(self, defender, delta)
		DefenderKind.FIREFLY_SWARM:
			DefenderAbilities.swarm(self, defender, delta)
		DefenderKind.ECHO_BAT:
			defender.shot_timer = maxf(defender.shot_timer - delta, 0.0)
		DefenderKind.RESIN_PINE:
			DefenderAbilities.drip_resin(self, defender, delta)
		DefenderKind.DAM_BEAVER:
			DefenderAbilities.mend_dam(defender, delta)
		DefenderKind.GREY_HERON:
			DefenderAbilities.spear(self, defender, delta)
		DefenderKind.FIRE_SALAMANDER:
			DefenderAbilities.spit_venom(self, defender, delta)
		DefenderKind.SUNDEW:
			DefenderAbilities.digest(self, defender, delta)
		DefenderKind.STAG_BEETLE:
			DefenderAbilities.throw_back(self, defender, delta)
		DefenderKind.DORMOUSE:
			DefenderAbilities.dig_up_hoard(self, defender, delta)
		DefenderKind.LYNX:
			DefenderAbilities.pounce(self, defender, delta)


func find_target(shooter: Defender, lane_reach: int, tile_range: float) -> Enemy:
	var target: Enemy = null
	for enemy: Enemy in enemies:
		var in_reach: bool = (
			absi(enemy.lane - shooter.lane) <= lane_reach
			and absf(enemy.position - shooter.position) <= tile_range
		)
		var is_visible: bool = not enemy.is_hidden or enemy.is_lit or absf(enemy.position - shooter.position) <= FOG_SIGHT
		if in_reach and is_visible and enemy.health > 0.0 and (target == null or enemy.position < target.position):
			target = enemy
	return target


## Echo bats next to the shooter repeat every shot with less damage.
func launch(shooter: Defender, target: Enemy, speed: float, damage: float, kind: ProjectileKind) -> void:
	shooter.has_acted = true
	_add_projectile(shooter, target, speed, damage, kind)
	for bat: Defender in defenders:
		var hears: bool = absi(bat.lane - shooter.lane) <= ECHO_REACH and absi(bat.tile - shooter.tile) <= ECHO_REACH
		if bat.kind == DefenderKind.ECHO_BAT and hears and bat.stun_time <= 0.0:
			_add_projectile(bat, target, speed, damage * ECHO_DAMAGE_FACTOR, kind)
			bat.shot_timer = 1.0


func _add_projectile(source: Defender, target: Enemy, speed: float, damage: float, kind: ProjectileKind) -> void:
	var projectile: Projectile = Projectile.new()
	projectile.lane = float(source.lane)
	projectile.position = source.position
	projectile.source = source
	projectile.target = target
	projectile.speed = speed
	projectile.damage = damage
	projectile.kind = kind
	projectile.bounces = CHESTNUT_BOUNCES if kind == ProjectileKind.CHESTNUT else 0
	projectiles.append(projectile)


## A birch next to a fallen defender spends a seed to let it grow back.
func _regrow(fallen: Defender) -> bool:
	if fallen.kind == DefenderKind.SEED_BIRCH:
		return false
	for birch: Defender in defenders:
		var can_help: bool = (
			birch.kind == DefenderKind.SEED_BIRCH and birch.seeds > 0
			and birch.health > 0.0 and birch.stun_time <= 0.0
			and absi(birch.lane - fallen.lane) <= BIRCH_REACH
			and absi(birch.tile - fallen.tile) <= BIRCH_REACH
		)
		if can_help:
			birch.seeds -= 1
			fallen.health = fallen.max_health * REGROWN_HEALTH_SHARE
			fallen.position = float(fallen.tile)
			return true
	return false


func _update_projectiles(delta: float) -> void:
	var flying: Array[Projectile] = []
	for projectile: Projectile in projectiles:
		if projectile.target.health <= 0.0 or not enemies.has(projectile.target):
			continue
		var destination: Vector2 = Vector2(projectile.target.position, projectile.target.lane)
		var next: Vector2 = Vector2(projectile.position, projectile.lane).move_toward(destination, projectile.speed * delta)
		projectile.position = next.x
		projectile.lane = next.y
		if next.is_equal_approx(destination):
			if _strike(projectile):
				flying.append(projectile)
		else:
			flying.append(projectile)
	projectiles = flying


## Returns true if the projectile bounces on to another enemy.
func _strike(projectile: Projectile) -> bool:
	var struck: Enemy = projectile.target
	if struck.mirror > 0:
		struck.mirror -= 1
		projectile.source.take_damage(projectile.damage * MIRROR_DAMAGE_FACTOR)
		return false
	struck.take_damage(projectile.damage)
	if projectile.kind == ProjectileKind.VENOM:
		struck.venom_time = VENOM_TIME
		for enemy: Enemy in comrades_near(struck, 0, VENOM_SPLASH):
			enemy.venom_time = VENOM_TIME
	projectile.struck.append(struck)
	if projectile.bounces <= 0:
		return false
	var next: Enemy = null
	for enemy: Enemy in comrades_near(struck, 1, BOUNCE_RANGE):
		var is_closer: bool = next == null or absf(enemy.position - struck.position) < absf(next.position - struck.position)
		if is_closer and not projectile.struck.has(enemy):
			next = enemy
	projectile.target = next
	projectile.bounces -= 1
	projectile.damage *= BOUNCE_DAMAGE_FACTOR
	return next != null


func _update_enemies(delta: float) -> void:
	# Bells may add risen servants, which start acting in the next step.
	for enemy: Enemy in enemies.duplicate():
		if enemy.health <= 0.0:
			continue
		enemy.push_immunity = maxf(enemy.push_immunity - delta, 0.0)
		enemy.visible_lane = move_toward(enemy.visible_lane, float(enemy.lane), LANE_CHANGE_SPEED * delta)
		enemy.unhurt_time += delta
		if enemy.venom_time > 0.0:
			enemy.venom_time = maxf(enemy.venom_time - delta, 0.0)
			enemy.take_damage(VENOM_DAMAGE * delta)
		if enemy.flight_left > 0.0:
			var way: float = minf(FLIGHT_SPEED * delta, enemy.flight_left)
			enemy.flight_left -= way
			enemy.position = minf(enemy.position + way, SPAWN_POSITION)
			continue
		if enemy.trapped_time > 0.0 or enemy.daze_time > 0.0:
			enemy.trapped_time = maxf(enemy.trapped_time - delta, 0.0)
			enemy.daze_time = maxf(enemy.daze_time - delta, 0.0)
			continue
		match enemy.kind:
			EnemyKind.BELL_RINGER:
				EnemyAbilities.ring_bell(self, enemy, delta)
			EnemyKind.GRAVE_LADY:
				EnemyAbilities.absorb_soil(self, enemy)
			EnemyKind.WISP:
				EnemyAbilities.change_lane(self, enemy, delta)
			EnemyKind.GRAVE_BEETLE:
				EnemyAbilities.collect_soil(self, enemy)
			EnemyKind.WAILING_WIDOW:
				EnemyAbilities.wail(self, enemy, delta)
			EnemyKind.HOLLOW_KING:
				EnemyAbilities.strew_soil(self, enemy, delta)
			EnemyKind.DROUGHT_GARDENER:
				EnemyAbilities.dry_out(self, enemy, delta)
			EnemyKind.TWIN_SHADE:
				EnemyAbilities.call_twin(self, enemy, delta)
			EnemyKind.BONE_STITCHER:
				EnemyAbilities.stitch(self, enemy, delta)
			EnemyKind.DROUGHT_QUEEN:
				EnemyAbilities.spread_drought(self, enemy, delta)
			EnemyKind.SHELL_SERVANT:
				EnemyAbilities.close_shells(enemy)
			EnemyKind.NET_FISHER:
				EnemyAbilities.throw_net(self, enemy, delta)
			EnemyKind.BEACHCOMBER:
				EnemyAbilities.steal_sap(self, enemy, delta)
			EnemyKind.LIGHTHOUSE_KEEPER:
				EnemyAbilities.turn_light(enemy, delta)
			EnemyKind.DEEP_ADMIRAL:
				EnemyAbilities.command_sea(self, enemy, delta)
			EnemyKind.FROST_ARCHER:
				EnemyAbilities.throw_icicle(self, enemy, delta)
			EnemyKind.FROST_GIANT:
				EnemyAbilities.rule_winter(self, enemy, delta)
		if enemy.glide_left > 0.0:
			enemy.glide_left -= GLIDE_SPEED * delta
			enemy.position -= GLIDE_SPEED * delta
			continue
		var target: Defender = _find_blocking_defender(enemy)
		if target != null and target.kind == DefenderKind.HOLLY:
			enemy.take_damage(HOLLY_STING * delta)
		if target != null and enemy.dodges > 0 and enemy.held_by == null:
			enemy.dodges -= 1
			enemy.glide_left = GLIDE_WAY
		elif target != null and enemy.has_anchor:
			EnemyAbilities.swing_anchor(enemy, target, delta)
		elif target != null:
			target.take_damage(float(ENEMY_DAMAGE[enemy.kind]) * delta)
		elif enemy.held_by == null:
			enemy.position -= _speed_of(enemy) * enemy.speed_factor * walking_pace * delta


## Some get on much faster once they have lost their burden.
static func _speed_of(enemy: Enemy) -> float:
	var speed: float = float(ENEMY_SPEED[enemy.kind])
	if enemy.kind == EnemyKind.ANCHOR_HAULER and not enemy.has_anchor:
		speed *= UNBURDENED_SPEED_FACTOR
	elif enemy.is_head:
		speed *= HEAD_SPEED_FACTOR
	elif enemy.kind == EnemyKind.FROST_GIANT and not enemy.has_armour:
		speed *= GIANT_ANGER
	return speed


## Whoever has a neighbour keeps warm. Evergreens and salamanders never freeze.
func is_sheltered(defender: Defender) -> bool:
	if defender.kind == DefenderKind.HOLLY or defender.kind == DefenderKind.FIRE_SALAMANDER:
		return true
	return defenders.any(func(other: Defender) -> bool: return other != defender and absi(other.lane - defender.lane) <= 1 and absi(other.tile - defender.tile) <= 1)


func _strike_with_cold() -> void:
	for defender: Defender in defenders:
		if not defender.is_charging and not is_sheltered(defender):
			defender.stun_time = FREEZE_TIME
			defender.is_frozen = true
			defender.is_netted = false
	for _index: int in range(SNAP_ICE):
		freeze_tile(random_index(LANE_COUNT), random_index(TILE_COUNT))


func _update_ice(delta: float) -> void:
	for ice_tile: IceTile in ice:
		var is_warm: bool = defenders.any(func(defender: Defender) -> bool: return (
			defender.kind == DefenderKind.FIRE_SALAMANDER and defender.stun_time <= 0.0
			and absi(defender.lane - ice_tile.lane) <= 1 and absi(defender.tile - ice_tile.tile) <= 1
		))
		ice_tile.age += delta * (THAW_FACTOR if is_warm else 1.0)
	ice = ice.filter(func(ice_tile: IceTile) -> bool: return ice_tile.age < ICE_TIME)


func _update_icicles(delta: float) -> void:
	var flying: Array[Icicle] = []
	for icicle: Icicle in icicles:
		icicle.position -= ICICLE_SPEED * delta
		var struck: Defender = null
		for defender: Defender in defenders:
			if defender.lane == icicle.lane and not defender.is_charging and absf(defender.position - icicle.position) <= 0.3:
				struck = defender
		if struck != null:
			struck.take_damage(ICICLE_DAMAGE)
		elif icicle.position > HEART_POSITION:
			flying.append(icicle)
	icicles = flying


func _update_hails(delta: float) -> void:
	for hail: Hail in hails:
		hail.delay -= delta
		var victim: Defender = defender_at(hail.lane, hail.tile)
		if hail.delay <= 0.0 and victim != null and not victim.is_charging:
			victim.take_damage(HAIL_DAMAGE)
	hails = hails.filter(func(hail: Hail) -> bool: return hail.delay > 0.0)


## Waves strike every defender on their way until a dam breaks them.
func _update_surges(delta: float) -> void:
	var rolling: Array[Surge] = []
	for surge: Surge in surges:
		surge.delay = maxf(surge.delay - delta, 0.0)
		if surge.delay > 0.0:
			rolling.append(surge)
			continue
		surge.position -= SURGE_SPEED * delta
		if not _is_broken(surge) and surge.position > HEART_POSITION:
			rolling.append(surge)
	surges = rolling


func _is_broken(surge: Surge) -> bool:
	for defender: Defender in defenders:
		if defender.lane != surge.lane or defender.position < surge.position or defender.is_charging or surge.struck.has(defender):
			continue
		surge.struck.append(defender)
		defender.take_damage(SURGE_DAMAGE)
		if defender.kind == DefenderKind.DAM_BEAVER:
			return true
	return false


## A striking root sweeps away everyone in its lane. Only bosses withstand it.
func _update_roots(delta: float) -> void:
	for enemy: Enemy in enemies:
		var root: SleepingRoot = roots[enemy.lane]
		if enemy.health > 0.0 and enemy.position <= HEART_POSITION and not root.is_awake:
			root.is_awake = true
	for root: SleepingRoot in roots:
		if not root.is_striking():
			continue
		for enemy: Enemy in enemies:
			if enemy.lane == root.lane and enemy.position <= root.front() and enemy.health > 0.0 and not root.struck.has(enemy):
				root.struck.append(enemy)
				_sweep_away(enemy)
		root.age += delta


func _sweep_away(enemy: Enemy) -> void:
	if BOSS_KINDS.has(enemy.kind):
		enemy.health -= ROOT_BOSS_DAMAGE
		enemy.flight_left = ROOT_BOSS_THROW
		enemy.position = maxf(enemy.position, HEART_POSITION + 0.1)
		return
	enemy.is_swept = true
	enemy.health = 0.0


func send_surge(lane: int) -> void:
	var surge: Surge = Surge.new()
	surge.lane = lane
	surges.append(surge)


func raise_servant(soil: GraveSoil) -> void:
	_spawn_risen_servant(soil.lane, float(soil.tile))


func _spawn_risen_servant(lane: int, position: float) -> void:
	var servant: Enemy = spawn_enemy(EnemyKind.BONE_SERVANT, lane, position)
	servant.is_risen = true
	servant.health = RISEN_HEALTH
	servant.max_health = RISEN_HEALTH
	servant.leaves_soil = false


func _find_blocking_defender(enemy: Enemy) -> Defender:
	for defender: Defender in defenders:
		if defender.lane != enemy.lane or defender.health <= 0.0 or defender.is_charging:
			continue
		if absf(defender.position - enemy.position) <= CONTACT_RANGE:
			return defender
	return null


func _remove_fallen() -> void:
	var standing_defenders: Array[Defender] = []
	for defender: Defender in defenders:
		if defender.health > 0.0 or _regrow(defender):
			standing_defenders.append(defender)
		elif defender.kind == DefenderKind.MANDRAKE:
			DefenderAbilities.scream(self, defender)
	defenders = standing_defenders

	# Fallen ferrymen add their passengers, so the list is rebuilt first.
	var fallen: Array[Enemy] = []
	var standing_enemies: Array[Enemy] = []
	for enemy: Enemy in enemies:
		if enemy.health <= 0.0 and _loses_only_his_body(enemy):
			standing_enemies.append(enemy)
		elif enemy.health <= 0.0:
			fallen.append(enemy)
		elif enemy.position <= HEART_POSITION:
			if enemy.twin != null:
				enemy.twin.twin = null
			if spares_first_breakthrough and not BOSS_KINDS.has(enemy.kind):
				spares_first_breakthrough = false
			else:
				life_rings = maxi(life_rings - int(RINGS_LOST.get(enemy.kind, 1)), 0)
		else:
			standing_enemies.append(enemy)
	enemies = standing_enemies
	for enemy: Enemy in fallen:
		_leave_remains(enemy)


## Fire melts a snowman completely, otherwise his head rolls on.
func _loses_only_his_body(enemy: Enemy) -> bool:
	if enemy.kind != EnemyKind.SNOWMAN or enemy.is_head or enemy.is_swept or enemy.venom_time > 0.0:
		return false
	enemy.is_head = true
	enemy.health = HEAD_HEALTH
	enemy.max_health = HEAD_HEALTH
	return true


func _leave_remains(enemy: Enemy) -> void:
	var tile: int = roundi(enemy.position)
	if enemy.twin != null and enemy.twin.health > 0.0:
		return
	enemy.twin = null
	sap += enemy.loot
	if enemy.is_swept:
		return
	# A sundew leaves nothing over.
	if enemy.held_by != null and enemy.held_by.kind == DefenderKind.SUNDEW:
		return
	if enemy.leaves_soil:
		add_soil(enemy.lane, tile)
	for _index: int in range(enemy.carried_soil):
		add_soil(enemy.lane, tile).age = BEETLE_SOIL_AGE
	for lane: int in [enemy.lane - 1, enemy.lane + 1]:
		if lane < 0 or lane >= LANE_COUNT:
			continue
		if enemy.kind == EnemyKind.PEAT_COLOSSUS:
			add_soil(lane, tile)
		elif enemy.kind == EnemyKind.FERRYMAN:
			_spawn_risen_servant(lane, enemy.position)


func _update_soils(delta: float) -> void:
	var remaining: Array[GraveSoil] = []
	for soil: GraveSoil in soils:
		if not is_flooded(soil.lane, float(soil.tile)):
			soil.age += delta
		if soil.compost_progress >= 1.0:
			sap += compost_sap
			_revive_next_to(soil)
		elif soil.age >= SOIL_RISE_TIME:
			raise_servant(soil)
		else:
			remaining.append(soil)
	soils = remaining


## Fresh compost also revives the withered ground around it.
func _revive_next_to(soil: GraveSoil) -> void:
	for dry_tile: WitheredTile in withered:
		if absi(dry_tile.lane - soil.lane) <= 1 and absi(dry_tile.tile - soil.tile) <= 1:
			dry_tile.revival = 1.0


func _update_ground(delta: float) -> void:
	var remaining: Array[WitheredTile] = []
	for dry_tile: WitheredTile in withered:
		dry_tile.age += delta
		if is_flooded(dry_tile.lane, float(dry_tile.tile)):
			dry_tile.revival = 1.0
		if dry_tile.revival < 1.0 and dry_tile.age < WITHER_TIME:
			remaining.append(dry_tile)
	withered = remaining


func random_index(count: int) -> int:
	return _random.randi_range(0, count - 1)


func _update_outcome() -> void:
	if life_rings <= 0:
		outcome = Outcome.LOST
	elif (not is_endless or (final_wave > 0 and _waves.size() >= final_wave)) and _pending.is_empty() and enemies.is_empty() and soils.is_empty():
		outcome = Outcome.WON
