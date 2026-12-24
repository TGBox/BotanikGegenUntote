class_name WanderRun
extends RefCounted

## A walk through ten nights. The team starts small and grows by gifts.

enum GiftKind { DEFENDER, SAP, LIFE_RING, TOUGH_BARK, SWIFT_NIGHT, RICH_COMPOST }

const NIGHTS: int = 10
const HARDNESS: float = 2.5
const OFFER_SIZE: int = 3
const MAX_TEAM: int = 8
const GIFT_SAP: int = 120
const NAMES: Dictionary = {
	GiftKind.SAP: "Volle Wurzeln",
	GiftKind.LIFE_RING: "Neuer Ring",
	GiftKind.TOUGH_BARK: "Zähe Rinde",
	GiftKind.SWIFT_NIGHT: "Wache Sinne",
	GiftKind.RICH_COMPOST: "Fetter Kompost",
}
const HINTS: Dictionary = {
	GiftKind.SAP: "Du bekommst sofort %d Lebenssaft." % GIFT_SAP,
	GiftKind.LIFE_RING: "Der Herzbaum heilt einen verlorenen Lebensring.",
	GiftKind.TOUGH_BARK: "Neu gesetzte Verteidiger halten ein Fünftel mehr aus.",
	GiftKind.SWIFT_NIGHT: "Alle Verteidiger handeln ein Zehntel schneller.",
	GiftKind.RICH_COMPOST: "Zersetzte Totenerde gibt 8 Lebenssaft mehr.",
}


class Gift extends RefCounted:
	var kind: GiftKind
	## Only used by defender gifts.
	var defender: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF

	func title() -> String:
		return DefenderCatalog.NAMES[defender] if kind == GiftKind.DEFENDER else NAMES[kind]

	func hint() -> String:
		return DefenderCatalog.HINTS[defender] if kind == GiftKind.DEFENDER else HINTS[kind]


var team: Array[LaneBattle.DefenderKind] = [
	LaneBattle.DefenderKind.THORN_WOLF,
	LaneBattle.DefenderKind.SPORE_CIRCLE,
]

var _random: RandomNumberGenerator = RandomNumberGenerator.new()


static func create_battle(random_seed: int) -> LaneBattle:
	var battle: LaneBattle = LaneBattle.from_level(GameMode.BATTLES[GameMode.Kind.WANDER], random_seed)
	battle.is_gated = true
	battle.final_wave = NIGHTS
	battle.hardness = HARDNESS
	return battle


## A third companion joins by chance, so every walk starts differently.
func _init(random_seed: int) -> void:
	_random.seed = random_seed
	team.append(_draw_from(_strangers()))


## Three different gifts. New defenders are offered while there is room.
func create_offer(battle: LaneBattle) -> Array[Gift]:
	var offer: Array[Gift] = []
	var strangers: Array[LaneBattle.DefenderKind] = _strangers()
	if team.size() < MAX_TEAM:
		for _index: int in range(OFFER_SIZE - 1):
			var gift: Gift = Gift.new()
			gift.kind = GiftKind.DEFENDER
			gift.defender = _draw_from(strangers)
			strangers.erase(gift.defender)
			offer.append(gift)
	var others: Array = NAMES.keys()
	if battle.life_rings >= LaneBattle.MAX_LIFE_RINGS:
		others.erase(GiftKind.LIFE_RING)
	while offer.size() < OFFER_SIZE:
		var gift: Gift = Gift.new()
		gift.kind = others.pop_at(_random.randi_range(0, others.size() - 1))
		offer.append(gift)
	return offer


func accept(gift: Gift, battle: LaneBattle) -> void:
	match gift.kind:
		GiftKind.DEFENDER:
			team.append(gift.defender)
		GiftKind.SAP:
			battle.sap += GIFT_SAP
		GiftKind.LIFE_RING:
			battle.life_rings = mini(battle.life_rings + 1, LaneBattle.MAX_LIFE_RINGS)
		GiftKind.TOUGH_BARK:
			battle.health_factor += 0.2
		GiftKind.SWIFT_NIGHT:
			battle.haste_factor += 0.1
		GiftKind.RICH_COMPOST:
			battle.compost_sap += 8


func _strangers() -> Array[LaneBattle.DefenderKind]:
	var strangers: Array[LaneBattle.DefenderKind] = []
	for kind: LaneBattle.DefenderKind in DefenderCatalog.NAMES:
		if not team.has(kind):
			strangers.append(kind)
	return strangers


func _draw_from(kinds: Array[LaneBattle.DefenderKind]) -> LaneBattle.DefenderKind:
	return kinds[_random.randi_range(0, kinds.size() - 1)]
