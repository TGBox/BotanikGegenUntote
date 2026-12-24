class_name WaveTracker
extends Control

## Shows how far the night has come. The moon travels along the way.

var title: String = ""
var progress: float = 0.0
## Hidden in the endless night, which has no end to travel to.
var has_way: bool = true


func display(new_title: String, new_progress: float, new_has_way: bool) -> void:
	if new_title == title and is_equal_approx(new_progress, progress) and new_has_way == has_way:
		return
	title = new_title
	progress = new_progress
	has_way = new_has_way
	queue_redraw()


func _draw() -> void:
	var base: float = 42.0 if has_way else 54.0
	Lettering.centered(self, Lettering.TITLE, title, Vector2(size.x / 2.0, base), Lettering.fitting_size(Lettering.TITLE, title, size.x, 30), Palette.AMBER)
	if not has_way:
		return
	var from: Vector2 = Vector2(14.0, 66.0)
	var to: Vector2 = Vector2(size.x - 14.0, 66.0)
	var place: Vector2 = from.lerp(to, progress)
	draw_line(from, to, Color(Palette.PARCHMENT, 0.18), 5.0, true)
	draw_line(from, place, Palette.AMBER.darkened(0.15), 5.0, true)
	draw_circle(place, 13.0, Color(Palette.AMBER, 0.2), true, -1.0, true)
	draw_circle(place, 8.5, Palette.AMBER.lightened(0.3), true, -1.0, true)
