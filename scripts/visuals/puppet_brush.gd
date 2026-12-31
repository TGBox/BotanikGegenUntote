class_name PuppetBrush
extends RefCounted

## Draws a puppet from the parts of one SVG sheet. Each part is an array with
## its region on the sheet, its joint inside that region and the place of the
## joint in the resting figure.

## The sheets are imported at this scale to stay sharp on large screens.
const SHEET_SCALE: float = 4.0
const GRAVITY: float = 620.0

var alpha: float = 1.0
var tint: Color = Color.WHITE
## Loose parts fly off and drop to the ground once the figure has fallen.
var is_loose: bool = false
var fall: float = -1.0

var _canvas: CanvasItem
var _sheet: Texture2D
var _parts: Dictionary
var _root: Transform2D
var _drawn: int = 0


func _init(canvas: CanvasItem, sheet: Texture2D, parts: Dictionary, base: Vector2, figure_scale: Vector2) -> void:
	_canvas = canvas
	_sheet = sheet
	_parts = parts
	_root = Transform2D(0.0, figure_scale, 0.0, base)


## A soft patch on the ground gives the figure weight.
func shadow(center_x: float, radius: float, ground: float = 2.0) -> void:
	for layer: int in range(3):
		_canvas.draw_set_transform_matrix(_root * Transform2D(0.0, Vector2(1.0, 0.2), 0.0, Vector2(center_x, ground)))
		_canvas.draw_circle(Vector2.ZERO, radius * (1.0 - layer * 0.18), Color(0.0, 0.0, 0.0, 0.17 * alpha))


## Changes everything that is drawn from now on.
func bend_root(change: Transform2D) -> void:
	_root = _root * change


## Turns, moves and stretches a part around its joint. All poses are changes to
## the resting figure, so a part without changes simply passes on its parent.
func turned(name: StringName, parent: Transform2D, angle: float = 0.0, offset: Vector2 = Vector2.ZERO, stretch: Vector2 = Vector2.ONE) -> Transform2D:
	var joint: Vector2 = _parts[name][2]
	return parent * Transform2D(angle, stretch, 0.0, joint + offset) * Transform2D(0.0, -joint)


## Draws a part in its pose and returns the pose for the parts that hang on it.
func pose(
	name: StringName, parent: Transform2D, angle: float = 0.0, offset: Vector2 = Vector2.ZERO, stretch: Vector2 = Vector2.ONE,
	shade: float = 0.0, opacity: float = 1.0
) -> Transform2D:
	var change: Transform2D = turned(name, parent, angle, offset, stretch)
	show(name, change, shade, opacity)
	return change


## Draws a part in a pose that turned() has returned before.
func show(name: StringName, change: Transform2D, shade: float = 0.0, opacity: float = 1.0) -> void:
	part(name, change * Transform2D(0.0, _parts[name][2]), shade, opacity)


## A limb of two parts from a joint of the body to a place in the figure.
func reach(upper: StringName, lower: StringName, body: Transform2D, to: Vector2, bend: float, shade: float = 0.0) -> Transform2D:
	var shoulder: Vector2 = _parts[upper][2]
	var elbow: Vector2 = _parts[lower][2]
	var wrist: Vector2 = _parts[lower][3]
	var from: Vector2 = body * shoulder
	var lengths: Vector2 = Vector2(shoulder.distance_to(elbow), elbow.distance_to(wrist))
	to = from + (to - from).limit_length(lengths.x + lengths.y - 0.2)
	var middle: Vector2 = joint_between(from, to, lengths, bend)
	var upper_turn: float = (middle - from).angle() - (elbow - shoulder).angle()
	var lower_turn: float = (to - middle).angle() - (wrist - elbow).angle()
	part(upper, Transform2D(upper_turn, from), shade)
	part(lower, Transform2D(lower_turn, middle), shade)
	return Transform2D(lower_turn, middle) * Transform2D(0.0, -elbow)


## shade darkens parts on the far side.
func part(name: StringName, place: Transform2D, shade: float = 0.0, opacity: float = 1.0) -> void:
	var region: Rect2 = _parts[name][0]
	var joint: Vector2 = _parts[name][1]
	_drawn += 1
	if is_loose and fall >= 0.0:
		place = _dropped(place, region.size * 0.5 - joint, region.size)
	var color: Color = tint.darkened(shade)
	color.a = alpha * opacity
	_canvas.draw_set_transform_matrix(_root * place)
	_canvas.draw_texture_rect_region(_sheet, Rect2(-joint, region.size), Rect2(region.position * SHEET_SCALE, region.size * SHEET_SCALE), color)


## Draws a limb of two parts and returns its end. That is the target, or the
## closest point the limb can reach.
func limb(upper: StringName, lower: StringName, from: Vector2, to: Vector2, lengths: Vector2, bend: float, shade: float = 0.0) -> Vector2:
	to = from + (to - from).limit_length(lengths.x + lengths.y - 0.2)
	var middle: Vector2 = joint_between(from, to, lengths, bend)
	part(lower, bone_place(middle, to), shade)
	part(upper, bone_place(from, middle), shade)
	return to


func has(name: StringName) -> bool:
	return _parts.has(name)


## A thread through some places in the figure.
func string(points: PackedVector2Array, width: float, color: Color) -> void:
	if is_loose:
		return
	_canvas.draw_set_transform_matrix(_root)
	_canvas.draw_polyline(points, Color(color * tint, alpha), width, true)


func ring(center: Vector2, radius: float, width: float, color: Color) -> void:
	_canvas.draw_set_transform_matrix(_root)
	_canvas.draw_arc(center, radius, 0.0, TAU, 40, color, width, true)


func finish() -> void:
	_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Parts of a limb hang down from their joint.
static func bone_place(from: Vector2, to: Vector2) -> Transform2D:
	return Transform2D((to - from).angle() - PI / 2.0, from)


## Knee or elbow between two points. The sign of bend picks the side.
static func joint_between(from: Vector2, to: Vector2, lengths: Vector2, bend: float) -> Vector2:
	var reach: float = clampf(from.distance_to(to), absf(lengths.x - lengths.y) + 0.1, lengths.x + lengths.y - 0.1)
	var cosine: float = (lengths.x * lengths.x + reach * reach - lengths.y * lengths.y) / (2.0 * lengths.x * reach)
	return from + from.direction_to(to).rotated(acos(clampf(cosine, -1.0, 1.0)) * bend) * lengths.x


## Every part gets its own fixed throw, lands and stays on the ground.
## It turns around its middle, and long parts come to rest on their long side.
func _dropped(place: Transform2D, middle: Vector2, size: Vector2) -> Transform2D:
	var radius: float = minf(size.x, size.y) * 0.4
	var center: Vector2 = place * middle
	var throw: Vector2 = Vector2(sin(_drawn * 12.9) * 75.0, -70.0 - 80.0 * absf(sin(_drawn * 7.3)))
	var height: float = maxf(-radius - center.y, 0.0)
	var landing: float = (-throw.y + sqrt(throw.y * throw.y + 2.0 * GRAVITY * height)) / GRAVITY
	var flight: float = minf(fall, landing)
	var hop: float = clampf((fall - landing) / 0.22, 0.0, 1.0)
	center += throw * flight + Vector2(throw.x * 0.12 * hop, 0.5 * GRAVITY * flight * flight - sin(hop * PI) * 7.0)
	var angle: float = place.get_rotation() + sin(_drawn * 5.1) * 7.0 * (flight + 0.12 * hop)
	if maxf(size.x, size.y) > 2.0 * minf(size.x, size.y):
		var flat: float = 0.0 if size.x > size.y else PI / 2.0
		angle = lerpf(angle, flat + roundf((angle - flat) / PI) * PI, smoothstep(0.3, 1.0, flight / landing))
	var dropped: Transform2D = Transform2D(angle, place.get_scale(), 0.0, Vector2.ZERO)
	dropped.origin = center - dropped * middle
	return dropped
