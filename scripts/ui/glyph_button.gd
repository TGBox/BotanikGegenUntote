class_name GlyphButton
extends Button

## A square tool with a sign, a caption and the key that triggers it.

@export var glyph: Glyph.Kind = Glyph.Kind.UNDO
@export var caption: String = ""
@export var key_name: String = ""

## Shown instead of the caption, for example a refund.
var note: String = "":
	set(value):
		if value != note:
			note = value
			queue_redraw()
## Remaining share of a countdown around the sign, or 0.
var countdown: float = 0.0:
	set(value):
		if not is_equal_approx(value, countdown):
			countdown = value
			queue_redraw()
var is_active: bool = false:
	set(value):
		if value != is_active:
			is_active = value
			queue_redraw()


func _init() -> void:
	theme_type_variation = &"ToolButton"
	focus_mode = Control.FOCUS_NONE


func _draw() -> void:
	var tint: Color = Palette.PARCHMENT
	if disabled:
		tint = Color(Palette.PARCHMENT, 0.28)
	elif is_active or countdown > 0.0:
		tint = Palette.AMBER
	var middle: Vector2 = Vector2(size.x / 2.0, 34.0)
	Glyph.draw(self, glyph, middle, 15.0, tint)
	if countdown > 0.0:
		draw_arc(middle, 24.0, -PI / 2.0, -PI / 2.0 + TAU * countdown, 32, Palette.AMBER, 3.0, true)
	if is_active:
		draw_rect(Rect2(Vector2.ZERO, size).grow(-4.0), Palette.AMBER, false, 2.0)
	var text: String = caption if note.is_empty() else note
	Lettering.centered(self, Lettering.BOLD, text, Vector2(size.x / 2.0, size.y - 21.0), Lettering.fitting_size(Lettering.BOLD, text, size.x - 10.0, 16), tint)
	Lettering.centered(self, Lettering.TEXT, key_name, Vector2(size.x / 2.0, size.y - 7.0), 12, Color(tint, tint.a * 0.65))
