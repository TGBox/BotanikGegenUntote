class_name PaperBrush
extends RefCounted

## Outlines for the ground and for symbols that look cut out of paper.

const CURVE_STEPS: int = 5


## Rounds a closed outline with Catmull-Rom curves.
static func smooth(outline: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	var count: int = outline.size()
	for index: int in range(count):
		var before: Vector2 = outline[(index - 1 + count) % count]
		var from: Vector2 = outline[index]
		var to: Vector2 = outline[(index + 1) % count]
		var after: Vector2 = outline[(index + 2) % count]
		for step: int in range(CURVE_STEPS):
			result.append(from.cubic_interpolate(to, before, after, float(step) / CURVE_STEPS))
	return result
