extends RefCounted

## Unit tests for the night walk and the hedgehog alley.

const STEP: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _quiet_alley() -> HedgehogAlley:
	var alley: HedgehogAlley = HedgehogAlley.new(1)
	alley.battle.walking_pace = 0.0
	return alley


func _roll(alley: HedgehogAlley, seconds: float) -> void:
	for _index: int in range(int(seconds / STEP)):
		alley.step(STEP)


func test_walk_offers_different_gifts_and_grows_the_team() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(GameMode.BATTLES[GameMode.Kind.WANDER], 1)
	for random_seed: int in range(1, 20):
		var run: WanderRun = WanderRun.new(random_seed)
		for _night: int in range(WanderRun.NIGHTS):
			var offer: Array[WanderRun.Gift] = run.create_offer(battle)
			var titles: Dictionary = {}
			for gift: WanderRun.Gift in offer:
				titles[gift.title()] = true
			if offer.size() != WanderRun.OFFER_SIZE or titles.size() != offer.size():
				return _assert_true(false, "Every offer needs three different gifts")
			run.accept(offer[0], battle)
		if run.team.size() != WanderRun.MAX_TEAM:
			return _assert_true(false, "Defender gifts must join until the team is full")
	return true


func test_life_ring_is_only_offered_when_one_is_missing() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(GameMode.BATTLES[GameMode.Kind.WANDER], 1)
	for random_seed: int in range(1, 30):
		for gift: WanderRun.Gift in WanderRun.new(random_seed).create_offer(battle):
			if gift.kind == WanderRun.GiftKind.LIFE_RING:
				return _assert_true(false, "A healthy tree needs no ring")
	battle.life_rings = 1
	var ring: WanderRun.Gift = WanderRun.Gift.new()
	ring.kind = WanderRun.GiftKind.LIFE_RING
	WanderRun.new(1).accept(ring, battle)
	return _assert_true(battle.life_rings == 2, "A ring must heal the tree")


func test_hedgehog_hits_and_bounces_off_the_edge() -> bool:
	var alley: HedgehogAlley = _quiet_alley()
	var servant: LaneBattle.Enemy = alley.battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, 5.0)
	alley.launch(0, Vector2(5.0, 1.0))
	alley.launch(1, Vector2(1.0, -1.0))
	_roll(alley, 0.7)
	var has_bounced: bool = alley.rollers.any(func(roller: HedgehogAlley.Roller) -> bool: return roller.hits == 0 and roller.velocity.y > 0.0)
	_roll(alley, 0.3)
	return (
		_assert_true(has_bounced, "The edge must send a hedgehog back")
		and _assert_true(servant.health <= 0.0 and alley.points >= HedgehogAlley.POINTS_PER_HIT, "A hit must count")
	)


func test_mirror_sends_the_hedgehog_home() -> bool:
	var alley: HedgehogAlley = _quiet_alley()
	alley.battle.spawn_enemy(LaneBattle.EnemyKind.MIRROR_KNIGHT, 1, 2.0).visible_lane = 1.5
	alley.launch(0, Vector2(2.0, 1.5))
	_roll(alley, 1.0)
	return _assert_true(alley.rollers.is_empty() and not alley.slots.has(-1), "A returning hedgehog must be ready at once")


func test_boulder_rolls_through_and_cone_burns_a_group() -> bool:
	var alley: HedgehogAlley = _quiet_alley()
	alley.slots = [HedgehogAlley.RollerKind.BOULDER, HedgehogAlley.RollerKind.EMBER_CONE, -1]
	for place: float in [2.0, 3.0, 4.0]:
		alley.battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, place).visible_lane = 1.5
	alley.launch(0, Vector2(5.0, 1.5))
	_roll(alley, 2.0)
	var boulder_points: int = alley.points
	for lane: int in range(1, 3):
		alley.battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, lane, 6.0)
	alley.launch(1, Vector2(6.0, 1.3))
	_roll(alley, 1.5)
	return (
		_assert_true(boulder_points >= 140, "Three hits in a row must be worth 140 points")
		and _assert_true(alley.battle.enemies.is_empty() and alley.points > boulder_points, "The cone must burn both")
	)


func test_empty_slots_fill_up_again() -> bool:
	var alley: HedgehogAlley = _quiet_alley()
	for slot: int in range(HedgehogAlley.SLOT_COUNT):
		alley.launch(slot, Vector2(9.0, 1.5))
	var is_empty: bool = not alley.can_launch(0) and not alley.launch(0, Vector2(9.0, 1.5))
	_roll(alley, HedgehogAlley.REFILL_TIME * HedgehogAlley.SLOT_COUNT + 0.2)
	return _assert_true(is_empty and not alley.slots.has(-1), "Slots must fill up one after the other")
