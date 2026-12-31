class_name BattleEffects
extends Node2D

## Watches a battle and shows short effects. It never changes the rules.

const LIFETIME: float = 0.9
const HIT_TIME: float = 0.16
const APPEAR_TIME: float = 0.35
## Steady bites make a figure flinch lightly at this rhythm.
const FLINCH_TIME: float = 0.95
const FLINCH_STRENGTH: float = 0.4
const SAP_COUNTER: Vector2 = Vector2(42.0, 50.0)


## One flying piece of a burst, or a light or ring that spreads and fades.
class Piece extends RefCounted:
	var part: StringName
	var place: Vector2
	var speed: Vector2 = Vector2.ZERO
	var gravity: float = 0.0
	var angle: float = 0.0
	var spin: float = 0.0
	var size: Vector2 = Vector2.ONE
	## How much larger the piece is at the end of its life.
	var growth: float = 0.0
	var tint: Color = Color.WHITE
	var age: float = 0.0
	var lifetime: float = LIFETIME
	## Pieces come to rest here instead of falling through the ground.
	var ground: float = INF
	var has_target: bool = false
	var target: Vector2


class Note extends RefCounted:
	var place: Vector2
	var text: String
	var age: float = 0.0


class Seen extends RefCounted:
	var age: float = 0.0
	var health: float = 0.0
	var hit_age: float = 99.0
	var flinch_timer: float = FLINCH_TIME * 0.5
	var place: Vector2
	var motion: FigureMotion = FigureMotion.new()
	## Hoard timer of a dormouse in the previous frame.
	var hoard: float = 0.0
	var is_head: bool = false


## A figure that is still falling over after it left the battle.
class Fallen extends RefCounted:
	var unit: RefCounted
	var lane: int
	var place: Vector2
	var motion: FigureMotion


var fallen: Array[Fallen] = []
## How long ago the heart tree was struck.
var heart_hit_age: float = 99.0

var _battle: LaneBattle = null
var _seen: Dictionary = {}
var _pieces: Array[Piece] = []
var _notes: Array[Note] = []
var _flares: Array[float] = []
var _life_rings: int = 0


func watch(battle: LaneBattle) -> void:
	_battle = battle
	_seen.clear()
	_pieces.clear()
	_notes.clear()
	_flares.clear()
	_flares.resize(LaneBattle.LANE_COUNT)
	_flares.fill(0.0)
	fallen.clear()
	_life_rings = battle.life_rings
	heart_hit_age = 99.0


func _process(delta: float) -> void:
	if _battle == null:
		return
	heart_hit_age += delta
	if _battle.life_rings < _life_rings:
		heart_hit_age = 0.0
		_shake_heart()
	_life_rings = _battle.life_rings
	_follow_roots()
	var present: Dictionary = {}
	for defender: LaneBattle.Defender in _battle.defenders:
		_track(present, defender, defender.health, BattleField.ground_point(defender.lane, defender.position), delta)
	for enemy: LaneBattle.Enemy in _battle.enemies:
		_track(present, enemy, enemy.health + enemy.shield, BattleField.ground_point(enemy.visible_lane, enemy.position), delta)
	_follow_winter()
	for soil: LaneBattle.GraveSoil in _battle.soils:
		_track(present, soil, 1.0 - soil.compost_progress, BattleField.ground_point(soil.lane, soil.tile), delta)
	for thing: RefCounted in _seen:
		if not present.has(thing):
			_show_end(thing, _seen[thing])
			_let_fall(thing, _seen[thing])
	_seen = present
	for figure: Fallen in fallen:
		figure.motion.time += delta
		figure.motion.fall += delta
	fallen = fallen.filter(func(figure: Fallen) -> bool: return figure.motion.fall < FigureMotion.FALL_TIME)
	for lane: int in range(_flares.size()):
		_flares[lane] = maxf(_flares[lane] - delta * 1.6, 0.0)
	_advance_pieces(delta)
	queue_redraw()


## Grows from 0 to 1 with a small bounce after something appeared.
func appearance(thing: RefCounted) -> float:
	var seen: Seen = _seen.get(thing)
	if seen == null:
		return 0.05
	var progress: float = clampf(seen.age / APPEAR_TIME, 0.05, 1.0)
	return progress + sin(progress * PI) * 0.25


func hit_flash(thing: RefCounted) -> float:
	var seen: Seen = _seen.get(thing)
	return 0.0 if seen == null else maxf(1.0 - seen.hit_age / HIT_TIME, 0.0)


## Goes from 1 to 0 after an enemy has stepped out of the gate of a lane.
func gate_flare(lane: int) -> float:
	return 0.0 if _flares.is_empty() else _flares[lane]


## Returns null for something that has only just appeared.
func motion_of(thing: RefCounted) -> FigureMotion:
	var seen: Seen = _seen.get(thing)
	return null if seen == null else seen.motion


func _track(present: Dictionary, thing: RefCounted, health: float, place: Vector2, delta: float) -> void:
	var seen: Seen = _seen.get(thing)
	if seen == null:
		seen = Seen.new()
		seen.health = health
		# Neighbours of the same kind do not move in step.
		seen.motion.time = fposmod(place.x * 0.031 + place.y * 0.047, 20.0)
		_show_arrival(thing, place)
	# Only sudden damage flashes, steady bites show in the health bar.
	if seen.health - health > 8.0:
		seen.hit_age = 0.0
		seen.motion.hurt(1.0)
		_show_hit(thing, place, true)
		seen.flinch_timer = FLINCH_TIME
	elif health < seen.health:
		seen.flinch_timer -= delta
		if seen.flinch_timer <= 0.0:
			seen.flinch_timer = FLINCH_TIME
			seen.motion.hurt(FLINCH_STRENGTH)
			_show_hit(thing, place, false)
	elif health - seen.health > 8.0:
		_show_growth(place)
	seen.age += delta
	seen.hit_age += delta
	seen.health = health
	seen.place = place
	present[thing] = seen


## Only the defeated fall. Whoever was dug up or broke through just leaves.
func _let_fall(thing: RefCounted, seen: Seen) -> void:
	var defender: LaneBattle.Defender = thing as LaneBattle.Defender
	var enemy: LaneBattle.Enemy = thing as LaneBattle.Enemy
	var is_defeated: bool = (defender != null and defender.health <= 0.0) or (enemy != null and enemy.health <= 0.0)
	if not is_defeated:
		return
	var figure: Fallen = Fallen.new()
	figure.unit = thing
	figure.lane = defender.lane if defender != null else enemy.lane
	figure.place = seen.place
	figure.motion = seen.motion
	figure.motion.fall = 0.0
	fallen.append(figure)


func _advance_pieces(delta: float) -> void:
	for piece: Piece in _pieces:
		piece.age += delta
		if piece.has_target:
			# Slow at first, then ever faster towards the target.
			var share: float = clampf(piece.age / piece.lifetime, 0.0, 1.0)
			piece.speed = piece.speed.lerp((piece.target - piece.place) / maxf(piece.lifetime - piece.age, delta), share * share)
		piece.speed.y += piece.gravity * delta
		piece.place += piece.speed * delta
		piece.angle += piece.spin * delta
		if piece.place.y > piece.ground:
			piece.place.y = piece.ground
			piece.speed = Vector2(piece.speed.x * 0.3, -piece.speed.y * 0.25)
			piece.spin *= 0.3
	_pieces = _pieces.filter(func(piece: Piece) -> bool: return piece.age < piece.lifetime)
	for note: Note in _notes:
		note.age += delta
	_notes = _notes.filter(func(note: Note) -> bool: return note.age < LIFETIME)


func _add(part: StringName, place: Vector2, size: float, tint: Color = Color.WHITE) -> Piece:
	var piece: Piece = Piece.new()
	piece.part = part
	piece.place = place
	piece.size = Vector2.ONE * size
	piece.tint = tint
	_pieces.append(piece)
	return piece


## Pieces that fly up in all directions and drop to the ground.
func _scatter(part: StringName, center: Vector2, ground: float, amount: int, force: float, size: float = 1.0) -> void:
	for _index: int in range(amount):
		var piece: Piece = _add(part, center + Vector2(randf_range(-14.0, 14.0), randf_range(-10.0, 10.0)), size * randf_range(0.6, 1.1))
		piece.speed = Vector2(randf_range(-1.0, 1.0), randf_range(-1.5, -0.4)) * force
		piece.gravity = 260.0 if part == &"leaf" or part == &"dry_leaf" else 620.0
		piece.ground = ground + randf_range(-3.0, 7.0)
		piece.angle = randf() * TAU
		piece.spin = randf_range(-9.0, 9.0)
		piece.lifetime = randf_range(0.6, 1.1)


## Dust rolls away over the ground to both sides.
func _raise_dust(place: Vector2, amount: int, tint: Color, size: float = 1.0) -> void:
	for index: int in range(amount):
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var piece: Piece = _add(&"puff", place + Vector2(side * randf_range(4.0, 20.0), randf_range(-4.0, 6.0)), size * randf_range(0.4, 0.7), tint)
		piece.speed = Vector2(side * randf_range(18.0, 60.0), randf_range(-26.0, -6.0))
		piece.growth = 0.7
		piece.spin = side * 0.8
		piece.lifetime = randf_range(0.45, 0.8)


func _spread_wave(center: Vector2, radius: Vector2, tint: Color, lifetime: float) -> void:
	var piece: Piece = _add(&"wave", center, 1.0, tint)
	piece.size = radius / 28.0 * 0.25
	piece.growth = 3.0
	piece.lifetime = lifetime


## Defenders sprout, the dead step out of the gate or dig themselves out.
func _show_arrival(thing: RefCounted, place: Vector2) -> void:
	var enemy: LaneBattle.Enemy = thing as LaneBattle.Enemy
	if thing is LaneBattle.Defender:
		_spread_wave(place, Vector2(62.0, 22.0), Color(Palette.THORN.lightened(0.4), 0.7), 0.45)
		_raise_dust(place, 6, Color(Palette.ROOT.lightened(0.3), 0.6))
		_scatter(&"crumb", place, place.y, 6, 110.0, 0.8)
		_scatter(&"leaf", place + Vector2(0.0, -14.0), place.y, 5, 95.0, 0.8)
	elif enemy != null and enemy.position > LaneBattle.TILE_COUNT - 1.2:
		_flares[enemy.lane] = 1.0
		_raise_dust(place, 4, Color(Palette.VIOLET.lightened(0.2), 0.45))
	else:
		_raise_dust(place, 6, Color(Palette.SOIL.lightened(0.35), 0.65))
		_scatter(&"crumb", place, place.y, 9 if enemy != null else 5, 140.0)


## Blows burst, steady bites only shake off a few bits.
func _show_hit(thing: RefCounted, place: Vector2, is_blow: bool) -> void:
	if thing is LaneBattle.GraveSoil:
		return
	var body: Vector2 = place + Vector2(randf_range(-10.0, 10.0), randf_range(-48.0, -30.0))
	var is_enemy: bool = thing is LaneBattle.Enemy
	_scatter(&"splinter" if is_enemy else &"leaf", body, place.y, 5 if is_blow else 2, 120.0, 0.8)
	var mark: Piece = _add(&"star" if is_blow else &"scratch", body, 1.05 if is_blow else 0.55, Color(1.0, 0.96, 0.84, 0.95 if is_blow else 0.7))
	mark.angle = randf_range(-0.5, 0.5)
	mark.growth = 0.5
	mark.lifetime = 0.2


## Shows sudden growth, such as a fed bear or a regrown neighbour.
func _show_growth(place: Vector2) -> void:
	_spread_wave(place, Vector2(58.0, 20.0), Color(Palette.THORN.lightened(0.5), 0.8), 0.6)
	for index: int in range(9):
		var piece: Piece = _add(&"leaf" if index % 3 == 0 else &"spark", place + Vector2(randf_range(-26.0, 26.0), randf_range(-14.0, 0.0)), 0.8, Color.WHITE if index % 3 == 0 else Palette.THORN.lightened(0.5))
		piece.speed = Vector2(randf_range(-10.0, 10.0), randf_range(-105.0, -55.0))
		piece.spin = randf_range(-3.0, 3.0)


func _show_end(thing: RefCounted, seen: Seen) -> void:
	var middle: Vector2 = seen.place + Vector2(0.0, -30.0)
	var soil: LaneBattle.GraveSoil = thing as LaneBattle.GraveSoil
	if soil != null:
		if soil.compost_progress >= 1.0:
			_gather_sap(seen.place, _battle.compost_sap)
		return
	if thing is LaneBattle.Defender:
		_scatter(&"leaf", middle, seen.place.y, 11, 150.0)
		_raise_dust(seen.place, 5, Color(Palette.ROOT.lightened(0.3), 0.6))
		return
	_scatter(&"splinter", middle, seen.place.y, 6, 150.0, 0.9)
	_raise_dust(seen.place, 6, Color(Palette.BONE.darkened(0.1), 0.6))
	# The soul leaves the bones and rises.
	var soul: Piece = _add(&"glow", middle, 0.5, Color(Palette.VIOLET.lightened(0.45), 0.8))
	soul.speed = Vector2(0.0, -75.0)
	soul.size = Vector2(0.4, 0.75)
	soul.lifetime = 0.9


## Drops of sap fly to the counter in the upper left corner.
func _gather_sap(place: Vector2, amount: int) -> void:
	_spread_wave(place, Vector2(60.0, 22.0), Color(Palette.AMBER, 0.8), 0.5)
	for index: int in range(7):
		var drop: Piece = _add(&"drop", place + Vector2(randf_range(-16.0, 16.0), -10.0), randf_range(0.7, 1.0))
		drop.speed = Vector2(randf_range(-90.0, 90.0), randf_range(-190.0, -90.0))
		drop.has_target = true
		drop.target = SAP_COUNTER
		drop.lifetime = 0.75 + index * 0.06
	var note: Note = Note.new()
	note.place = place + Vector2(-16.0, -34.0)
	note.text = "+%d" % amount
	_notes.append(note)


## Earth and leaves fly wherever a root of the heart tree breaks through.
func _follow_roots() -> void:
	for root: LaneBattle.SleepingRoot in _battle.roots:
		if not root.is_striking():
			continue
		var place: Vector2 = BattleField.ground_point(root.lane, root.front())
		_scatter(&"crumb", place, place.y, 3, 190.0, 1.2)
		_scatter(&"leaf", place + Vector2(0.0, -20.0), place.y, 1, 150.0)
		_raise_dust(place, 2, Color(Palette.ROOT.lightened(0.3), 0.6), 1.3)


## Sap from a hoard, a snowman that falls apart, and bursting ice.
func _follow_winter() -> void:
	for defender: LaneBattle.Defender in _battle.defenders:
		var seen: Seen = _seen.get(defender)
		if seen != null and defender.kind == LaneBattle.DefenderKind.DORMOUSE:
			if defender.shot_timer < seen.hoard:
				_gather_sap(seen.place, LaneBattle.DORMOUSE_SAP)
			seen.hoard = defender.shot_timer
	for enemy: LaneBattle.Enemy in _battle.enemies:
		var seen: Seen = _seen.get(enemy)
		var has_lost_part: bool = enemy.is_head or (enemy.kind == LaneBattle.EnemyKind.FROST_GIANT and not enemy.has_armour)
		if seen != null and has_lost_part and not seen.is_head:
			seen.is_head = true
			_scatter(&"shard", seen.place + Vector2(0.0, -50.0), seen.place.y, 5 if enemy.is_head else 16, 260.0, 1.4)
			_raise_dust(seen.place, 9, Color(0.9, 0.96, 1.0, 0.8), 1.5)
	for hail: LaneBattle.Hail in _battle.hails:
		if hail.delay < 0.04:
			var place: Vector2 = BattleField.ground_point(hail.lane, hail.tile)
			_scatter(&"shard", place + Vector2(0.0, -14.0), place.y, 5, 170.0)
	if _battle.frost.age < 0.05:
		for lane: int in range(LaneBattle.LANE_COUNT):
			for tile: int in range(0, LaneBattle.TILE_COUNT, 2):
				_raise_dust(BattleField.ground_point(lane, tile + 0.5 * (lane % 2)), 1, Color(0.88, 0.95, 1.0, 0.6), 1.3)


## A lost life ring shakes leaves out of the crown.
func _shake_heart() -> void:
	var trunk: Vector2 = BattleField.HEART_PLACE + Vector2(0.0, -196.0)
	_spread_wave(trunk, Vector2(150.0, 150.0), Color(Palette.BERRY.lightened(0.2), 0.9), 0.6)
	var glow: Piece = _add(&"glow", trunk, 6.0, Color(Palette.BERRY, 0.75))
	glow.lifetime = 0.7
	for _index: int in range(18):
		var leaf: Piece = _add(&"leaf", trunk + Vector2(randf_range(-95.0, 95.0), randf_range(-190.0, -90.0)), randf_range(0.8, 1.2))
		leaf.speed = Vector2(randf_range(-40.0, 40.0), randf_range(-60.0, 20.0))
		leaf.gravity = 170.0
		leaf.spin = randf_range(-5.0, 5.0)
		leaf.ground = BattleField.HEART_PLACE.y - randf_range(0.0, 30.0)
		leaf.lifetime = randf_range(1.2, 2.2)


func _draw() -> void:
	for piece: Piece in _pieces:
		var share: float = piece.age / piece.lifetime
		var alpha: float = piece.tint.a * (1.0 if piece.has_target else minf((1.0 - share) * 2.0, 1.0))
		if piece.growth > 0.0:
			alpha = piece.tint.a * (1.0 - share)
		SceneryArt.effect(self, piece.part, piece.place, piece.angle, piece.size * (1.0 + piece.growth * sqrt(share)), Color(piece.tint, alpha))
	for note: Note in _notes:
		var progress: float = note.age / LIFETIME
		draw_string_outline(Lettering.BOLD, note.place + Vector2(0.0, -40.0 * progress), note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 7, Color(Palette.GROUND, 1.0 - progress))
		draw_string(Lettering.BOLD, note.place + Vector2(0.0, -40.0 * progress), note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(Palette.AMBER, 1.0 - progress))
