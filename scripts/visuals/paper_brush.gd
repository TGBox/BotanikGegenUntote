class_name PaperBrush
extends RefCounted

## Draws movable paper-cut parts. A figure is drawn twice: first as a soft
## shadow, then in colour with a light cutting edge.

const SHADOW_OFFSET: Vector2 = Vector2(6.0, 5.0)
const CURVE_STEPS: int = 5

var alpha: float = 1.0
## 1.0 paints the figure almost white, used when it is hit.
var flash: float = 0.0
var is_shadow: bool = false

var _canvas: CanvasItem
var _root: Transform2D


func _init(canvas: CanvasItem) -> void:
	_canvas = canvas


## Calls painter(brush) for the shadow and for the coloured figure.
func draw_figure(base: Vector2, figure_scale: Vector2, painter: Callable) -> void:
	for shadow: bool in [true, false]:
		is_shadow = shadow
		var offset: Vector2 = SHADOW_OFFSET if shadow else Vector2.ZERO
		_root = Transform2D(0.0, figure_scale, 0.0, base + offset)
		part()
		painter.call(self)
	_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Following shapes are drawn relative to this pivot.
func part(pivot: Vector2 = Vector2.ZERO, angle: float = 0.0, part_scale: Vector2 = Vector2.ONE) -> void:
	_canvas.draw_set_transform_matrix(_root * Transform2D(angle, part_scale, 0.0, pivot))


func paper(points: PackedVector2Array, color: Color) -> void:
	_canvas.draw_colored_polygon(points, _tint(color))
	if not is_shadow:
		var edge: PackedVector2Array = points.duplicate()
		edge.append(points[0])
		_canvas.draw_polyline(edge, _tint(color.lightened(0.28)), 1.5, true)


func dot(center: Vector2, radius: float, color: Color) -> void:
	_canvas.draw_circle(center, radius, _tint(color))


func stroke(points: PackedVector2Array, width: float, color: Color) -> void:
	_canvas.draw_polyline(points, _tint(color), width, true)


## Small details have no shadow of their own.
func detail_dot(center: Vector2, radius: float, color: Color) -> void:
	if not is_shadow:
		dot(center, radius, color)


func detail_stroke(points: PackedVector2Array, width: float, color: Color) -> void:
	if not is_shadow:
		stroke(points, width, color)


## An eye that blinks now and then.
func eye(center: Vector2, radius: float, color: Color, time: float) -> void:
	if fposmod(time, 3.7) < 0.14:
		detail_stroke([center - Vector2(radius, 0.0), center + Vector2(radius, 0.0)], 2.0, color)
	else:
		detail_dot(center, radius, color)


func _tint(color: Color) -> Color:
	if is_shadow:
		return Color(0.0, 0.0, 0.0, 0.32 * alpha)
	var tinted: Color = color.lerp(Color.WHITE, flash * 0.75)
	tinted.a = color.a * alpha
	return tinted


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
