class_name Glyph
extends RefCounted

## Small signs drawn by code. All of them fit into a circle of the given radius.

enum Kind { DROP, UNDO, SHOVEL, SPEED, PAUSE, RING, MOON, LOCK, LEAF, SHIELD }


static func draw(canvas: CanvasItem, kind: Kind, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_set_transform(center, 0.0, Vector2.ONE * radius / 10.0)
	match kind:
		Kind.DROP:
			canvas.draw_colored_polygon(PaperBrush.smooth([
				Vector2(0.0, -11.0), Vector2(5.0, -2.0), Vector2(7.0, 4.0), Vector2(0.0, 10.0), Vector2(-7.0, 4.0), Vector2(-5.0, -2.0),
			]), color)
			canvas.draw_arc(Vector2(0.0, 3.0), 4.0, 0.2, 1.4, 8, color.lightened(0.6), 1.6, true)
		Kind.UNDO:
			canvas.draw_arc(Vector2(1.0, 1.0), 6.5, -PI * 0.9, PI * 0.55, 24, color, 2.6, true)
			canvas.draw_colored_polygon([Vector2(-10.5, 0.5), Vector2(-7.0, -8.0), Vector2(-1.0, -1.0)], color)
		Kind.SHOVEL:
			canvas.draw_line(Vector2(7.0, -8.0), Vector2(-1.0, 1.0), color, 2.4, true)
			canvas.draw_line(Vector2(4.0, -10.0), Vector2(9.5, -5.0), color, 2.6, true)
			canvas.draw_colored_polygon(PaperBrush.smooth([
				Vector2(-4.0, -3.0), Vector2(3.0, 4.0), Vector2(0.0, 8.0), Vector2(-9.0, 9.5), Vector2(-8.0, 0.0),
			]), color)
		Kind.SPEED:
			for shift: float in [-7.0, 1.0]:
				canvas.draw_colored_polygon([Vector2(shift, -7.0), Vector2(shift + 8.0, 0.0), Vector2(shift, 7.0)], color)
		Kind.PAUSE:
			for shift: float in [-6.5, 2.0]:
				canvas.draw_rect(Rect2(shift, -7.5, 4.5, 15.0), color)
		Kind.RING:
			canvas.draw_arc(Vector2.ZERO, 7.5, 0.0, TAU, 28, color, 2.6, true)
			canvas.draw_arc(Vector2.ZERO, 3.2, 0.0, TAU, 20, color, 2.0, true)
		Kind.MOON:
			var crescent: PackedVector2Array = PackedVector2Array()
			# Both arcs meet in the two tips of the crescent.
			for step: int in range(15):
				crescent.append(Vector2.from_angle(lerpf(0.9, TAU - 0.9, step / 14.0)) * 9.0)
			for step: int in range(1, 12):
				crescent.append(Vector2(4.5, 0.0) + Vector2.from_angle(lerpf(TAU - 1.416, 1.416, step / 12.0)) * 7.13)
			canvas.draw_colored_polygon(crescent, color)
		Kind.LOCK:
			canvas.draw_arc(Vector2(0.0, -2.0), 4.6, PI, TAU, 16, color, 2.4, true)
			canvas.draw_rect(Rect2(-7.0, -2.0, 14.0, 10.0), color)
		Kind.LEAF:
			canvas.draw_colored_polygon(PaperBrush.smooth([
				Vector2(-9.0, 8.0), Vector2(-7.0, -3.0), Vector2(8.0, -9.0), Vector2(6.0, 3.0),
			]), color)
			canvas.draw_line(Vector2(-9.0, 8.5), Vector2(4.0, -5.0), color.darkened(0.45), 1.4, true)
		Kind.SHIELD:
			canvas.draw_colored_polygon(PaperBrush.smooth([
				Vector2(-8.0, -7.0), Vector2(0.0, -9.0), Vector2(8.0, -7.0), Vector2(7.0, 2.0), Vector2(0.0, 10.0), Vector2(-7.0, 2.0),
			]), color)
			for groove: float in [-3.0, 0.0, 3.0]:
				canvas.draw_line(Vector2(groove, -5.0), Vector2(groove * 0.8, 3.0), color.darkened(0.45), 1.2, true)
	canvas.draw_set_transform(Vector2.ZERO)
