class_name Tide
extends RefCounted

## Water that rises from the right and falls again. Positions are measured in
## tiles, like everything else in a LaneBattle.

const FLOW_SPEED: float = 1.6
## The edge of the water rests here at low tide, outside of the field.
const LOW_EDGE: float = 11.0
## The water already trembles this long before it rises.
const WARNING_TIME: float = 4.0

## Number of tiles that high tide covers, 0 for levels without a tide.
var reach: int = 0
var first_rise: float = 0.0
var period: float = 0.0
var high_time: float = 0.0
## Everything to the right of the edge is under water.
var edge: float = LOW_EDGE

var _elapsed: float = 0.0
var _storm_reach: int = 0
var _storm_end: float = 0.0


## Reads the entry "tide" of a level.
static func from_data(data: Dictionary) -> Tide:
	var tide: Tide = Tide.new()
	tide.reach = int(data.get("reach", 0))
	tide.first_rise = float(data.get("first", 0.0))
	tide.period = float(data.get("period", 0.0))
	tide.high_time = float(data.get("high", 0.0))
	return tide


func step(delta: float) -> void:
	_elapsed += delta
	var covered: int = reach if is_high() else 0
	if _elapsed < _storm_end:
		covered = maxi(covered, _storm_reach)
	var goal: float = LOW_EDGE if covered == 0 else LaneBattle.TILE_COUNT - covered - 0.5
	edge = move_toward(edge, goal, FLOW_SPEED * delta)


## A storm tide comes at once and ignores the usual rhythm.
func call_storm(storm_reach: int, duration: float) -> void:
	_storm_reach = storm_reach
	_storm_end = _elapsed + duration


func is_high() -> bool:
	return reach > 0 and _elapsed >= first_rise and fposmod(_elapsed - first_rise, period) < high_time


## Grows from 0 to 1 while the next high tide announces itself.
func warning() -> float:
	if reach <= 0 or is_high():
		return 0.0
	var until: float = first_rise - _elapsed if _elapsed < first_rise else period - fposmod(_elapsed - first_rise, period)
	return clampf(1.0 - until / WARNING_TIME, 0.0, 1.0)


func covers(position: float) -> bool:
	return position >= edge
