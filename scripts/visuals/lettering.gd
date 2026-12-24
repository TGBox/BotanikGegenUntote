class_name Lettering
extends RefCounted

## The fonts of the game and a helper for text that is drawn by code.

const TITLE: Font = preload("res://assets/fonts/title_font.tres")
const TEXT: Font = preload("res://assets/fonts/text_font.tres")
const BOLD: Font = preload("res://assets/fonts/bold_font.tres")


## Draws one line around the given point on the base line.
static func centered(canvas: CanvasItem, font: Font, text: String, base: Vector2, font_size: int, color: Color, outline: int = 0) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin: Vector2 = base - Vector2(width / 2.0, 0.0)
	if outline > 0:
		canvas.draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline, Color(Palette.GROUND, color.a))
	canvas.draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Largest size up to the given one that still fits into the width.
static func fitting_size(font: Font, text: String, width: float, font_size: int) -> int:
	var needed: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	return font_size if needed <= width else maxi(int(font_size * width / needed), 8)
