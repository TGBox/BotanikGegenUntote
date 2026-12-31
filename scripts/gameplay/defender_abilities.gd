class_name DefenderAbilities
extends RefCounted

## What each defender does during one step of a battle.


static func hunt(battle: LaneBattle, wolf: LaneBattle.Defender, delta: float) -> void:
	var prey: LaneBattle.Enemy = _find_prey(battle, wolf)
	if prey == null:
		wolf.position = move_toward(wolf.position, float(wolf.tile), LaneBattle.WOLF_SPEED * delta)
	elif absf(prey.position - wolf.position) <= LaneBattle.CONTACT_RANGE:
		wolf.has_acted = true
		prey.take_damage(LaneBattle.WOLF_DAMAGE * delta)
		_get_stung(wolf, prey, delta)
	else:
		wolf.position = move_toward(wolf.position, prey.position, LaneBattle.WOLF_SPEED * delta)


## Prefers the enemy that is closest to the heart tree. Enemies in biting
## contact count as prey even slightly outside the patrol area.
static func _find_prey(battle: LaneBattle, wolf: LaneBattle.Defender) -> LaneBattle.Enemy:
	var prey: LaneBattle.Enemy = null
	for enemy: LaneBattle.Enemy in battle.enemies:
		if enemy.lane != wolf.lane or enemy.health <= 0.0:
			continue
		var in_patrol_area: bool = absf(enemy.position - wolf.tile) <= LaneBattle.WOLF_REACH
		var in_contact: bool = absf(enemy.position - wolf.position) <= LaneBattle.CONTACT_RANGE
		if (in_patrol_area or in_contact) and (prey == null or enemy.position < prey.position):
			prey = enemy
	return prey


static func compost(battle: LaneBattle, spores: LaneBattle.Defender, delta: float) -> void:
	for soil: LaneBattle.GraveSoil in battle.soils:
		var in_reach: bool = (
			absi(soil.lane - spores.lane) <= LaneBattle.SPORE_LANE_REACH
			and absi(soil.tile - spores.tile) <= LaneBattle.SPORE_TILE_REACH
		)
		if in_reach and soil.compost_progress < 1.0:
			spores.has_acted = true
			soil.compost_progress += delta / LaneBattle.COMPOST_TIME
			return


static func hold_enemies(battle: LaneBattle, yew: LaneBattle.Defender, delta: float) -> void:
	var held: int = 0
	for enemy: LaneBattle.Enemy in battle.enemies:
		if held >= LaneBattle.YEW_MAX_HELD:
			return
		if enemy.lane != yew.lane or enemy.health <= 0.0 or enemy.held_by != null:
			continue
		if LaneBattle.is_heavy(enemy):
			continue
		if absf(enemy.position - yew.position) <= LaneBattle.YEW_REACH:
			yew.has_acted = true
			enemy.held_by = yew
			yew.health -= LaneBattle.YEW_HOLD_STRAIN * delta
			held += 1


static func send_owls(battle: LaneBattle, willow: LaneBattle.Defender, delta: float) -> void:
	willow.shot_timer = maxf(willow.shot_timer - delta, 0.0)
	if willow.shot_timer > 0.0:
		return
	var target: LaneBattle.Enemy = battle.find_target(willow, LaneBattle.WILLOW_LANE_REACH, LaneBattle.WILLOW_RANGE)
	if target == null:
		return
	battle.launch(willow, target, LaneBattle.OWL_SPEED, LaneBattle.OWL_DAMAGE, LaneBattle.ProjectileKind.OWL)
	willow.shot_timer = LaneBattle.WILLOW_INTERVAL


static func heal_neighbours(battle: LaneBattle, nymph: LaneBattle.Defender, delta: float) -> void:
	for defender: LaneBattle.Defender in battle.defenders:
		var is_neighbour: bool = (
			defender != nymph
			and absi(defender.lane - nymph.lane) <= LaneBattle.NYMPH_REACH
			and absi(defender.tile - nymph.tile) <= LaneBattle.NYMPH_REACH
		)
		if is_neighbour and defender.health > 0.0:
			defender.health = minf(defender.health + LaneBattle.NYMPH_HEALING * delta, defender.max_health)


## The badger throws grave soil from its lane, so it competes with the spores.
static func throw_soil(battle: LaneBattle, badger: LaneBattle.Defender, delta: float) -> void:
	badger.shot_timer = maxf(badger.shot_timer - delta, 0.0)
	if badger.shot_timer > 0.0:
		return
	var target: LaneBattle.Enemy = battle.find_target(badger, 0, LaneBattle.BADGER_RANGE)
	if target == null:
		return
	for soil: LaneBattle.GraveSoil in battle.soils:
		if soil.lane == badger.lane and absi(soil.tile - badger.tile) <= LaneBattle.BADGER_SOIL_REACH:
			battle.soils.erase(soil)
			battle.launch(badger, target, LaneBattle.CLOD_SPEED, LaneBattle.CLOD_DAMAGE, LaneBattle.ProjectileKind.CLOD)
			badger.shot_timer = LaneBattle.BADGER_INTERVAL
			return


## The call pushes the dead of the lane back and breaks the rhythm of bells and wails.
static func call_out(battle: LaneBattle, toad: LaneBattle.Defender, delta: float) -> void:
	toad.shot_timer = maxf(toad.shot_timer - delta, 0.0)
	if toad.shot_timer > 0.0:
		return
	for enemy: LaneBattle.Enemy in battle.enemies_near(toad, 0, LaneBattle.TOAD_RANGE):
		if enemy.push_immunity > 0.0 or enemy.held_by != null or LaneBattle.BOSS_KINDS.has(enemy.kind):
			continue
		var push: float = LaneBattle.TOAD_PUSH * (0.5 if LaneBattle.is_heavy(enemy) else 1.0)
		enemy.position = minf(enemy.position + push, LaneBattle.SPAWN_POSITION)
		enemy.push_immunity = LaneBattle.PUSH_IMMUNITY
		enemy.bell_timer = 0.0
		enemy.ability_timer = 0.0
		toad.has_acted = true
		toad.shot_timer = LaneBattle.TOAD_INTERVAL


## Every portion of grave soil makes the bear tougher until it is full.
static func feed_and_swipe(battle: LaneBattle, bear: LaneBattle.Defender, delta: float) -> void:
	for soil: LaneBattle.GraveSoil in battle.soils:
		if bear.growths < LaneBattle.BEAR_MAX_GROWTHS and soil.lane == bear.lane and absi(soil.tile - bear.tile) <= LaneBattle.BEAR_SOIL_REACH:
			battle.soils.erase(soil)
			bear.has_acted = true
			bear.growths += 1
			bear.max_health += LaneBattle.BEAR_GROWTH
			bear.health += LaneBattle.BEAR_GROWTH
			break
	var target: LaneBattle.Enemy = battle.find_target(bear, 0, LaneBattle.CONTACT_RANGE)
	if target != null:
		bear.has_acted = true
		target.take_damage(LaneBattle.BEAR_DAMAGE * delta)
		_get_stung(bear, target, delta)


## Tramples everything on the way out and trots back to its tile.
static func charge(battle: LaneBattle, stag: LaneBattle.Defender, delta: float) -> void:
	if stag.is_charging:
		stag.position += LaneBattle.STAG_CHARGE_SPEED * delta
		for enemy: LaneBattle.Enemy in battle.enemies_near(stag, 0, LaneBattle.CONTACT_RANGE):
			if not stag.trampled.has(enemy):
				stag.trampled.append(enemy)
				enemy.take_damage(LaneBattle.STAG_DAMAGE)
		stag.is_charging = stag.position < minf(stag.tile + LaneBattle.STAG_RANGE, LaneBattle.SPAWN_POSITION)
		return
	stag.position = move_toward(stag.position, float(stag.tile), LaneBattle.STAG_RETURN_SPEED * delta)
	stag.shot_timer = maxf(stag.shot_timer - delta, 0.0)
	if stag.shot_timer <= 0.0 and battle.find_target(stag, 0, LaneBattle.STAG_RANGE) != null:
		stag.trampled.clear()
		stag.has_acted = true
		stag.is_charging = true
		stag.shot_timer = LaneBattle.STAG_INTERVAL


static func grow_seeds(battle: LaneBattle, birch: LaneBattle.Defender, delta: float) -> void:
	if birch.seeds >= LaneBattle.BIRCH_MAX_SEEDS:
		return
	birch.shot_timer += delta
	if birch.shot_timer >= LaneBattle.BIRCH_SEED_TIME:
		birch.shot_timer = 0.0
		birch.seeds += 1


## The pit lies in front of the mole. Whoever falls in is stuck for a while.
static func dig_pit(battle: LaneBattle, mole: LaneBattle.Defender, delta: float) -> void:
	mole.shot_timer = maxf(mole.shot_timer - delta, 0.0)
	if mole.shot_timer > 0.0:
		return
	for enemy: LaneBattle.Enemy in battle.enemies:
		var falls: bool = enemy.lane == mole.lane and absf(enemy.position - mole.tile - 1.0) <= LaneBattle.PIT_RANGE
		if falls and enemy.kind != LaneBattle.EnemyKind.WISP and enemy.health > 0.0:
			enemy.trapped_time = LaneBattle.PIT_TIME * (0.5 if LaneBattle.is_heavy(enemy) else 1.0)
			enemy.take_damage(LaneBattle.PIT_DAMAGE)
			mole.has_acted = true
			mole.shot_timer = LaneBattle.PIT_INTERVAL
			return


## Dew brings withered ground back to life and yields some sap.
static func revive_ground(battle: LaneBattle, snail: LaneBattle.Defender, delta: float) -> void:
	for dry_tile: LaneBattle.WitheredTile in battle.withered:
		var in_reach: bool = (
			absi(dry_tile.lane - snail.lane) <= LaneBattle.SNAIL_LANE_REACH
			and absi(dry_tile.tile - snail.tile) <= LaneBattle.SNAIL_TILE_REACH
		)
		if in_reach and dry_tile.revival < 1.0:
			snail.has_acted = true
			dry_tile.revival += delta / LaneBattle.REVIVE_TIME
			if dry_tile.revival >= 1.0:
				battle.sap += LaneBattle.REVIVE_SAP
			return


static func throw_chestnut(battle: LaneBattle, tree: LaneBattle.Defender, delta: float) -> void:
	tree.shot_timer = maxf(tree.shot_timer - delta, 0.0)
	if tree.shot_timer > 0.0:
		return
	var target: LaneBattle.Enemy = battle.find_target(tree, 0, LaneBattle.CHESTNUT_RANGE)
	if target != null:
		battle.launch(tree, target, LaneBattle.CHESTNUT_SPEED, LaneBattle.CHESTNUT_DAMAGE, LaneBattle.ProjectileKind.CHESTNUT)
		tree.shot_timer = LaneBattle.CHESTNUT_INTERVAL


## The swarm leaves its lantern, picks the weakest enemy and lights it up.
static func swarm(battle: LaneBattle, lantern: LaneBattle.Defender, delta: float) -> void:
	var prey: LaneBattle.Enemy = null
	for enemy: LaneBattle.Enemy in battle.enemies_near(lantern, LaneBattle.LANE_COUNT, LaneBattle.SWARM_RANGE):
		if prey == null or enemy.health < prey.health:
			prey = enemy
	var goal: Vector2 = Vector2(lantern.tile, lantern.lane)
	if prey != null:
		goal = Vector2(prey.position, prey.lane)
	lantern.swarm_place = lantern.swarm_place.move_toward(goal, LaneBattle.SWARM_SPEED * delta)
	if prey != null and lantern.swarm_place.distance_to(goal) <= LaneBattle.SWARM_CONTACT:
		lantern.has_acted = true
		prey.take_damage(LaneBattle.SWARM_DAMAGE * delta)


static func drip_resin(battle: LaneBattle, pine: LaneBattle.Defender, delta: float) -> void:
	pine.shot_timer = maxf(pine.shot_timer - delta, 0.0)
	if pine.shot_timer > 0.0:
		return
	pine.shot_timer = LaneBattle.RESIN_INTERVAL
	for defender: LaneBattle.Defender in battle.defenders:
		if absi(defender.lane - pine.lane) <= LaneBattle.RESIN_REACH and absi(defender.tile - pine.tile) <= LaneBattle.RESIN_REACH:
			defender.resin = LaneBattle.RESIN_STRENGTH


## The veil of a jelly bride burns everyone who bites into it.
static func _get_stung(attacker: LaneBattle.Defender, enemy: LaneBattle.Enemy, delta: float) -> void:
	if enemy.kind == LaneBattle.EnemyKind.JELLY_BRIDE:
		attacker.take_damage(LaneBattle.JELLY_STING * delta)


static func mend_dam(beaver: LaneBattle.Defender, delta: float) -> void:
	beaver.shot_timer = maxf(beaver.shot_timer - delta, 0.0)
	if beaver.shot_timer <= 0.0 and beaver.resin < LaneBattle.DAM_STRENGTH:
		beaver.resin = LaneBattle.DAM_STRENGTH
		beaver.shot_timer = LaneBattle.DAM_INTERVAL


## Whoever hears the scream is hurt and stands dazed. Bosses only feel the pain.
static func scream(battle: LaneBattle, mandrake: LaneBattle.Defender) -> void:
	for enemy: LaneBattle.Enemy in battle.enemies_near(mandrake, LaneBattle.SCREAM_LANE_REACH, LaneBattle.SCREAM_RANGE):
		enemy.take_damage(LaneBattle.SCREAM_DAMAGE)
		if not LaneBattle.BOSS_KINDS.has(enemy.kind):
			enemy.daze_time = LaneBattle.SCREAM_DAZE


## The heron flies at the strongest enemy of its lane, stabs once and returns.
static func spear(battle: LaneBattle, heron: LaneBattle.Defender, delta: float) -> void:
	if heron.is_charging:
		if heron.prey == null or heron.prey.health <= 0.0 or not battle.enemies.has(heron.prey) or heron.prey.lane != heron.lane:
			heron.is_charging = false
			heron.prey = null
			return
		var place: float = maxf(heron.prey.position - LaneBattle.HERON_DISTANCE, float(heron.tile))
		heron.position = move_toward(heron.position, place, LaneBattle.HERON_SPEED * delta)
		if is_equal_approx(heron.position, place):
			heron.prey.pierce(LaneBattle.HERON_DAMAGE)
			heron.is_charging = false
			heron.prey = null
		return
	heron.position = move_toward(heron.position, float(heron.tile), LaneBattle.HERON_RETURN_SPEED * delta)
	heron.shot_timer = maxf(heron.shot_timer - delta, 0.0)
	if heron.shot_timer > 0.0:
		return
	for enemy: LaneBattle.Enemy in battle.enemies_near(heron, 0, LaneBattle.HERON_RANGE):
		if enemy.position >= heron.tile and (heron.prey == null or enemy.health > heron.prey.health):
			heron.prey = enemy
	if heron.prey != null:
		heron.has_acted = true
		heron.is_charging = true
		heron.shot_timer = LaneBattle.HERON_INTERVAL


static func spit_venom(battle: LaneBattle, salamander: LaneBattle.Defender, delta: float) -> void:
	salamander.shot_timer = maxf(salamander.shot_timer - delta, 0.0)
	if salamander.shot_timer > 0.0:
		return
	var target: LaneBattle.Enemy = battle.find_target(salamander, 0, LaneBattle.SALAMANDER_RANGE)
	if target != null:
		battle.launch(salamander, target, LaneBattle.VENOM_SPEED, LaneBattle.VENOM_HIT_DAMAGE, LaneBattle.ProjectileKind.VENOM)
		salamander.shot_timer = LaneBattle.SALAMANDER_INTERVAL


## Sticks to one enemy until nothing is left of it, then rests.
static func digest(battle: LaneBattle, sundew: LaneBattle.Defender, delta: float) -> void:
	sundew.shot_timer = maxf(sundew.shot_timer - delta, 0.0)
	if sundew.shot_timer > 0.0:
		return
	if sundew.prey != null and (not battle.enemies.has(sundew.prey) or not _can_stick(sundew, sundew.prey)):
		sundew.prey = null
	if sundew.prey == null:
		for enemy: LaneBattle.Enemy in battle.enemies:
			if _can_stick(sundew, enemy) and (sundew.prey == null or enemy.position < sundew.prey.position):
				sundew.prey = enemy
	if sundew.prey == null:
		return
	sundew.has_acted = true
	sundew.prey.held_by = sundew
	sundew.prey.take_damage(LaneBattle.SUNDEW_DAMAGE * delta)
	_get_stung(sundew, sundew.prey, delta)
	if sundew.prey.health <= 0.0:
		sundew.prey = null
		sundew.shot_timer = LaneBattle.SUNDEW_REST


static func _can_stick(sundew: LaneBattle.Defender, enemy: LaneBattle.Enemy) -> bool:
	var is_near: bool = enemy.lane == sundew.lane and absf(enemy.position - sundew.position) <= LaneBattle.SUNDEW_REACH
	return is_near and enemy.health > 0.0 and enemy.held_by == null and enemy.flight_left <= 0.0 and not LaneBattle.is_heavy(enemy)


## Grabs the first enemy in reach and hurls it back over its comrades.
static func throw_back(battle: LaneBattle, beetle: LaneBattle.Defender, delta: float) -> void:
	beetle.shot_timer = maxf(beetle.shot_timer - delta, 0.0)
	if beetle.shot_timer > 0.0:
		return
	var target: LaneBattle.Enemy = battle.find_target(beetle, 0, LaneBattle.BEETLE_REACH)
	if target == null:
		return
	beetle.has_acted = true
	beetle.shot_timer = LaneBattle.BEETLE_INTERVAL
	if LaneBattle.is_heavy(target):
		target.take_damage(LaneBattle.BEETLE_PINCH)
		return
	target.take_damage(LaneBattle.BEETLE_DAMAGE)
	target.flight_left = LaneBattle.BEETLE_THROW
	target.trapped_time = 0.0


static func dig_up_hoard(battle: LaneBattle, dormouse: LaneBattle.Defender, delta: float) -> void:
	dormouse.shot_timer += delta
	if dormouse.shot_timer >= LaneBattle.DORMOUSE_INTERVAL:
		dormouse.shot_timer = 0.0
		dormouse.has_acted = true
		battle.sap += LaneBattle.DORMOUSE_SAP


## The lynx leaps at an enemy, even in a neighbouring lane, and trots back.
static func pounce(battle: LaneBattle, lynx: LaneBattle.Defender, delta: float) -> void:
	var place: Vector2 = Vector2(lynx.position, lynx.visible_lane)
	if lynx.is_charging:
		if lynx.prey == null or lynx.prey.health <= 0.0 or not battle.enemies.has(lynx.prey):
			lynx.is_charging = false
			lynx.prey = null
			return
		var goal: Vector2 = Vector2(lynx.prey.position - 0.4, lynx.prey.lane)
		place = place.move_toward(goal, LaneBattle.LYNX_SPEED * delta)
		if place.is_equal_approx(goal):
			lynx.prey.take_damage(LaneBattle.LYNX_DAMAGE)
			_get_stung(lynx, lynx.prey, 1.0)
			lynx.is_charging = false
			lynx.prey = null
	else:
		place = place.move_toward(Vector2(lynx.tile, lynx.lane), LaneBattle.LYNX_RETURN_SPEED * delta)
		lynx.shot_timer = maxf(lynx.shot_timer - delta, 0.0)
		if lynx.shot_timer <= 0.0:
			lynx.prey = battle.find_target(lynx, LaneBattle.LYNX_LANE_REACH, LaneBattle.LYNX_RANGE)
			if lynx.prey != null:
				lynx.has_acted = true
				lynx.is_charging = true
				lynx.shot_timer = LaneBattle.LYNX_INTERVAL
	lynx.position = place.x
	lynx.visible_lane = place.y
