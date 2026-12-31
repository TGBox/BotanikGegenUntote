class_name FigureMotion
extends RefCounted

## What one puppet is doing right now. The figures turn this into a pose.

const FALL_TIME: float = 1.3
const WALK_BLEND_SPEED: float = 8.0
const FIGHT_BLEND_SPEED: float = 4.0
const TURN_SPEED: float = 11.0
## The rules move units in fixed steps, so some frames show no movement.
const STILL_TIME: float = 0.08
## Charge of a figure that is ready but has nothing to aim at.
const READY_CHARGE: float = 0.7

var time: float = 0.0
## Position in tiles. It drives the steps, so planted feet never slide.
var stride: float = 0.0
## Blends from standing (0) to walking (1).
var walk: float = 0.0
## 1 looks ahead, -1 looks back. Values in between are a turn.
var facing: float = 1.0
## Runs from 0 to 1 during one attack. 0 also means that no attack is running.
var attack_phase: float = 0.0
## Blends to 1 while fighting. Figures step back a little to stay readable.
var fight: float = 0.0
## Seconds since the figure fell, negative while it is alive.
var fall: float = -1.0

## How busy a working figure is, blended between 0 and 1.
var busy: float = 0.0
## Grows from 0 to 1 until the next shot or ability is ready.
var charge: float = 0.0

var _release_age: float = 99.0
var _heading: float = 1.0
var _still_time: float = 99.0
var _hurt_age: float = 99.0
var _hurt_strength: float = 0.0


static func resting(at_time: float) -> FigureMotion:
	var motion: FigureMotion = FigureMotion.new()
	motion.time = at_time
	return motion


## A started attack is always finished, so figures never snap back.
## prey_side tells whether the prey stands ahead (1) or behind (-1).
func advance(delta: float, is_attacking: bool, attack_time: float, position: float, prey_side: float = 1.0) -> void:
	time += delta
	_hurt_age += delta
	_still_time += delta
	if not is_equal_approx(position, stride):
		_still_time = 0.0
		_heading = signf(position - stride)
	var is_walking: bool = _still_time < STILL_TIME
	if not is_walking:
		_heading = prey_side if is_attacking else 1.0
	walk = move_toward(walk, 1.0 if is_walking else 0.0, WALK_BLEND_SPEED * delta)
	fight = move_toward(fight, 1.0 if is_attacking else 0.0, FIGHT_BLEND_SPEED * delta)
	facing = move_toward(facing, _heading, TURN_SPEED * delta)
	stride = position
	if is_attacking or attack_phase > 0.0:
		attack_phase += delta / attack_time * (1.0 if is_attacking else 2.0)
		if attack_phase >= 1.0:
			attack_phase = fmod(attack_phase, 1.0) if is_attacking else 0.0


## A full charge that drops has just been released. One that drops earlier was
## only interrupted.
func work(delta: float, activity: float, new_charge: float) -> void:
	busy = move_toward(busy, activity, delta * 4.0)
	_release_age += delta
	if new_charge < 0.3 and charge > READY_CHARGE - 0.05:
		_release_age = 0.0
		charge = new_charge
	else:
		charge = move_toward(charge, new_charge, delta * 5.0)


## Tension shortly before a release, from 0 to 1.
func load_up(share: float = 0.25) -> float:
	return smoothstep(1.0 - share, 1.0, charge)


## Jerks to 1 on release and swings out.
func release(lag: float = 0.0) -> float:
	var age: float = _release_age - lag
	return 0.0 if age < 0.0 else exp(-age * 4.5) * cos(age * 11.0)


## Seconds since the last release.
func release_age() -> float:
	return _release_age


func hurt(strength: float) -> void:
	_hurt_age = 0.0
	_hurt_strength = strength


## Swings out after a hit. A lag lets loose parts follow later.
func recoil(lag: float = 0.0) -> float:
	var age: float = _hurt_age - lag
	return 0.0 if age < 0.0 else _hurt_strength * exp(-age * 7.0) * cos(age * 15.0)


## Value of an attack curve given as (phase, value) keys, starting at phase 0.
func attack(keys: PackedVector2Array, lag: float = 0.0) -> float:
	return sample(keys, maxf(attack_phase - lag, 0.0))


static func sample(keys: PackedVector2Array, at: float) -> float:
	for index: int in range(1, keys.size()):
		if at <= keys[index].x:
			return lerpf(keys[index - 1].y, keys[index].y, smoothstep(keys[index - 1].x, keys[index].x, at))
	return keys[keys.size() - 1].y
