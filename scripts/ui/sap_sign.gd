class_name SapSign
extends Control

## The drop next to the sap counter.


func _draw() -> void:
	draw_circle(size / 2.0, 25.0, Color(Palette.WATER, 0.14), true, -1.0, true)
	Glyph.draw(self, Glyph.Kind.DROP, size / 2.0, 20.0, Palette.WATER.lightened(0.15))
