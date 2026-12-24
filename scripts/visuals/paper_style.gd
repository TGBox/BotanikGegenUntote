@tool
class_name PaperStyle
extends StyleBox

## A sheet of cut paper with uneven edges, a soft shadow and a light rim.

const STEP: float = 46.0

@export var fill: Color = Color("2b3d31")
@export var rim: Color = Color("5f7a5c")
@export var rim_width: float = 1.6
@export var unevenness: float = 2.6
@export var corner: float = 9.0
@export var shadow: float = 5.0
## Light falls from above, so the lower part is this much darker.
@export var shading: float = 0.18


func _draw(canvas_item: RID, rect: Rect2) -> void:
	var outline: PackedVector2Array = cut(rect, corner, unevenness)
	if shadow > 0.0:
		for layer: int in range(3):
			var moved: Transform2D = Transform2D(0.0, Vector2(shadow * 0.5, shadow * (0.5 + layer * 0.35)))
			_fill(canvas_item, moved * outline, Color(0.0, 0.0, 0.0, 0.16 * fill.a))
	var colors: PackedColorArray = PackedColorArray()
	for point: Vector2 in outline:
		var depth: float = clampf((point.y - rect.position.y) / maxf(rect.size.y, 1.0), 0.0, 1.0)
		colors.append(fill.lightened(0.06).lerp(fill.darkened(shading), depth))
	RenderingServer.canvas_item_add_polygon(canvas_item, outline, colors)
	if rim_width > 0.0:
		outline.append(outline[0])
		var rims: PackedColorArray = PackedColorArray([rim])
		RenderingServer.canvas_item_add_polyline(canvas_item, outline, rims, rim_width, true)


static func _fill(canvas_item: RID, outline: PackedVector2Array, color: Color) -> void:
	RenderingServer.canvas_item_add_polygon(canvas_item, outline, PackedColorArray([color]))


## The same size always gives the same cut, so nothing flickers.
static func cut(rect: Rect2, cut_corner: float, strength: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = int(rect.size.x) * 7919 + int(rect.size.y)
	var bevel: float = minf(cut_corner, minf(rect.size.x, rect.size.y) * 0.3)
	for side: int in range(4):
		var from: Vector2 = corners[side]
		var to: Vector2 = corners[(side + 1) % 4]
		var length: float = from.distance_to(to)
		var direction: Vector2 = from.direction_to(to)
		var inwards: Vector2 = direction.orthogonal() * -1.0
		var count: int = maxi(int((length - bevel * 2.0) / STEP), 1)
		for index: int in range(count + 1):
			var place: float = lerpf(bevel, length - bevel, float(index) / count)
			if index > 0 and index < count:
				place += random.randf_range(-0.2, 0.2) * STEP
			points.append(from + direction * place + inwards * random.randf_range(0.0, strength))
	return points
