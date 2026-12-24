class_name HudFrame
extends Control

## Two torn strips of dark paper that carry the battle controls.

const TOP: Rect2 = Rect2(-12.0, -14.0, 1304.0, 118.0)
const BOTTOM: Rect2 = Rect2(-12.0, 610.0, 1304.0, 126.0)


func _draw() -> void:
	for strip: Rect2 in [TOP, BOTTOM]:
		var outline: PackedVector2Array = PaperStyle.cut(strip, 12.0, 6.0)
		draw_colored_polygon(Transform2D(0.0, Vector2(0.0, 5.0 if strip == TOP else -4.0)) * outline, Color(0.0, 0.0, 0.0, 0.35))
		draw_colored_polygon(outline, Color("16221d"))
		outline.append(outline[0])
		draw_polyline(outline, Color("4e6a52"), 1.8, true)
