class_name EndlessWaves
extends RefCounted

## Composes ever stronger waves for the endless night.

const WARNING_TIME: float = 4.0
const MIN_PAUSE: float = 7.0
const MAX_PAUSE: float = 24.0
const EARLY_START_ENEMIES: int = 2
const BOSS_EVERY: int = 10
## Halfway between two bosses comes a wave that is half as big again.
const SURGE_FACTOR: float = 1.5
## How many kinds besides servants appear in one wave.
const GUEST_KINDS: int = 3

## Price of each guest and the wave from which on it may appear.
const GUESTS: Dictionary = {
	LaneBattle.EnemyKind.BELL_RINGER: Vector2i(3, 2),
	LaneBattle.EnemyKind.WISP: Vector2i(2, 3),
	LaneBattle.EnemyKind.GRAVE_BEETLE: Vector2i(2, 4),
	LaneBattle.EnemyKind.GRAVE_LADY: Vector2i(5, 5),
	LaneBattle.EnemyKind.CANDLE_MONK: Vector2i(4, 6),
	LaneBattle.EnemyKind.TWIN_SHADE: Vector2i(5, 7),
	LaneBattle.EnemyKind.FERRYMAN: Vector2i(4, 8),
	LaneBattle.EnemyKind.WAILING_WIDOW: Vector2i(5, 9),
	LaneBattle.EnemyKind.MIRROR_KNIGHT: Vector2i(4, 10),
	LaneBattle.EnemyKind.DROUGHT_GARDENER: Vector2i(4, 11),
	LaneBattle.EnemyKind.BONE_PIPER: Vector2i(4, 12),
	LaneBattle.EnemyKind.FOG_BEARER: Vector2i(4, 13),
	LaneBattle.EnemyKind.BONE_STITCHER: Vector2i(5, 14),
	LaneBattle.EnemyKind.PEAT_COLOSSUS: Vector2i(10, 15),
	LaneBattle.EnemyKind.SHELL_SERVANT: Vector2i(3, 16),
	LaneBattle.EnemyKind.BEACHCOMBER: Vector2i(3, 17),
	LaneBattle.EnemyKind.NET_FISHER: Vector2i(4, 18),
	LaneBattle.EnemyKind.JELLY_BRIDE: Vector2i(4, 19),
	LaneBattle.EnemyKind.LIGHTHOUSE_KEEPER: Vector2i(5, 21),
	LaneBattle.EnemyKind.ANCHOR_HAULER: Vector2i(7, 22),
	LaneBattle.EnemyKind.ICE_SKATER: Vector2i(3, 20),
	LaneBattle.EnemyKind.FROST_ARCHER: Vector2i(5, 23),
	LaneBattle.EnemyKind.SNOWMAN: Vector2i(5, 24),
}


## Wave numbers start at 1. A higher hardness skips the slow beginning.
static func create(number: int, start: float, random: RandomNumberGenerator, hardness: float = 1.0) -> Dictionary:
	var level: int = roundi(number * hardness)
	var budget: int = budget_for(level)
	var enemies: Dictionary = {}
	if number % BOSS_EVERY == 0:
		enemies[LaneBattle.BOSS_KINDS[(number / BOSS_EVERY - 1) % LaneBattle.BOSS_KINDS.size()]] = 1
		budget = budget / 2
	elif is_surge(number):
		budget = int(budget * SURGE_FACTOR)
	var guests: Array = GUESTS.keys().filter(func(kind: LaneBattle.EnemyKind) -> bool: return GUESTS[kind].y <= level)
	for _index: int in range(mini(GUEST_KINDS, guests.size())):
		var kind: LaneBattle.EnemyKind = guests.pop_at(random.randi_range(0, guests.size() - 1))
		var price: int = GUESTS[kind].x
		# At least half of the budget is kept for servants and other guests.
		var count: int = random.randi_range(0, maxi(budget / 2 / price, 1))
		count = mini(count, budget / price)
		if count > 0:
			enemies[kind] = count
			budget -= count * price
	enemies[LaneBattle.EnemyKind.BONE_SERVANT] = maxi(budget, 1)
	return {"start": start, "interval": maxf(3.0 - level * 0.08, 0.9), "enemies": enemies}


static func is_surge(number: int) -> bool:
	return number % BOSS_EVERY == BOSS_EVERY / 2


static func budget_for(number: int) -> int:
	return 3 + number * 2 + number * number / 6
