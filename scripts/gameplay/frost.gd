class_name Frost
extends RefCounted

## Cold snaps of the long winter. Each one announces itself for a few seconds,
## then it freezes whoever stands alone.

const WARNING_TIME: float = 4.0

## Seconds between two snaps, or 0 if the cold only comes when it is called.
var period: float = 0.0
var time_left: float = INF
## Seconds since the last snap.
var age: float = 99.0


## Expects "first" and "period" in seconds. An empty dictionary means no frost.
static func from_data(data: Dictionary) -> Frost:
	var frost: Frost = Frost.new()
	if not data.is_empty():
		frost.period = float(data["period"])
		frost.time_left = float(data["first"])
	return frost


## Returns true in the moment in which the cold strikes.
func step(delta: float) -> bool:
	age += delta
	time_left -= delta
	if time_left > 0.0:
		return false
	time_left = period if period > 0.0 else INF
	age = 0.0
	return true


## Grows from 0 to 1 before a snap.
func warning() -> float:
	return clampf(1.0 - time_left / WARNING_TIME, 0.0, 1.0)


func call_early() -> void:
	time_left = minf(time_left, WARNING_TIME)
