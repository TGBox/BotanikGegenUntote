class_name BattleEffects
extends Node2D

## Watches a battle and shows short effects. It never changes the rules.

const LIFETIME: float = 0.9
const HIT_TIME: float = 0.16
const APPEAR_TIME: float = 0.35
## Steady bites make a figure flinch lightly at this rhythm.
const FLINCH_TIME: float = 0.95
const FLINCH_STRENGTH: float = 0.4


class Burst extends RefCounted:
	var origin: Vector2
	var color: Color
	var age: float = 0.0
	## Rising bursts carry sap to the counter, others fall to the ground.
	var is_rising: bool = false
	var label: String = ""


class Seen extends RefCounted:
	var age: float = 0.0
	var health: float = 0.0
	var hit_age: float = 99.0
	var flinch_timer: float = FLINCH_TIME * 0.5
	var place: Vector2
	var color: Color
	var motion: FigureMotion = FigureMotion.new()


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
var _bursts: Array[Burst] = []
var _life_rings: int = 0


func watch(battle: LaneBattle) -> void:
	_battle = battle
	_seen.clear()
	_bursts.clear()
	fallen.clear()
	_life_rings = battle.life_rings
	heart_hit_age = 99.0


func _process(delta: float) -> void:
	if _battle == null:
		return
	heart_hit_age += delta
	if _battle.life_rings < _life_rings:
		heart_hit_age = 0.0
	_life_rings = _battle.life_rings
	var present: Dictionary = {}
	for defender: LaneBattle.Defender in _battle.defenders:
		_track(present, defender, defender.health, BattleField.ground_point(defender.lane, defender.position), Palette.THORN, delta)
	for enemy: LaneBattle.Enemy in _battle.enemies:
		_track(present, enemy, enemy.health + enemy.shield, BattleField.ground_point(enemy.visible_lane, enemy.position), Palette.BONE, delta)
	for soil: LaneBattle.GraveSoil in _battle.soils:
		_track(present, soil, 1.0 - soil.compost_progress, BattleField.ground_point(soil.lane, soil.tile), Palette.VIOLET, delta)
	for thing: RefCounted in _seen:
		if not present.has(thing):
			_burst_for(thing, _seen[thing])
			_let_fall(thing, _seen[thing])
	_seen = present
	for figure: Fallen in fallen:
		figure.motion.time += delta
		figure.motion.fall += delta
	fallen = fallen.filter(func(figure: Fallen) -> bool: return figure.motion.fall < FigureMotion.FALL_TIME)
	for burst: Burst in _bursts:
		burst.age += delta
	_bursts = _bursts.filter(func(burst: Burst) -> bool: return burst.age < LIFETIME)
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


## Returns null for something that has only just appeared.
func motion_of(thing: RefCounted) -> FigureMotion:
	var seen: Seen = _seen.get(thing)
	return null if seen == null else seen.motion


func _track(present: Dictionary, thing: RefCounted, health: float, place: Vector2, color: Color, delta: float) -> void:
	var seen: Seen = _seen.get(thing)
	if seen == null:
		seen = Seen.new()
		seen.health = health
		# Neighbours of the same kind do not move in step.
		seen.motion.time = fposmod(place.x * 0.031 + place.y * 0.047, 20.0)
	# Only sudden damage flashes, steady bites show in the health bar.
	if seen.health - health > 8.0:
		seen.hit_age = 0.0
		seen.motion.hurt(1.0)
		seen.flinch_timer = FLINCH_TIME
	elif health < seen.health:
		seen.flinch_timer -= delta
		if seen.flinch_timer <= 0.0:
			seen.flinch_timer = FLINCH_TIME
			seen.motion.hurt(FLINCH_STRENGTH)
	elif health - seen.health > 8.0:
		_burst_upwards(place, color)
	seen.age += delta
	seen.hit_age += delta
	seen.health = health
	seen.place = place
	seen.color = color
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


## Shows sudden growth, such as a fed bear or a regrown neighbour.
func _burst_upwards(place: Vector2, color: Color) -> void:
	var burst: Burst = Burst.new()
	burst.origin = place
	burst.color = color
	burst.is_rising = true
	_bursts.append(burst)


func _burst_for(thing: RefCounted, seen: Seen) -> void:
	var burst: Burst = Burst.new()
	burst.origin = seen.place
	burst.color = seen.color
	var soil: LaneBattle.GraveSoil = thing as LaneBattle.GraveSoil
	if soil != null and soil.compost_progress >= 1.0:
		burst.is_rising = true
		burst.color = Palette.AMBER
		burst.label = "+%d" % _battle.compost_sap
	_bursts.append(burst)


func _draw() -> void:
	for burst: Burst in _bursts:
		var progress: float = burst.age / LIFETIME
		for index: int in range(10):
			var angle: float = index * TAU / 10.0 + index * 0.7
			var speed: float = 34.0 + float((index * 13) % 30)
			var offset: Vector2 = Vector2.from_angle(angle) * speed * progress
			offset.y += -70.0 * progress if burst.is_rising else 90.0 * progress * progress - 34.0
			draw_circle(burst.origin + offset, 5.0 * (1.0 - progress) + 0.5, Color(burst.color, 1.0 - progress))
		if not burst.label.is_empty():
			var place: Vector2 = burst.origin + Vector2(-16.0, -34.0 - 40.0 * progress)
			draw_string(Lettering.BOLD, place, burst.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(Palette.AMBER, 1.0 - progress))
