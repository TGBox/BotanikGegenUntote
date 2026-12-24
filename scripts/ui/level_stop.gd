class_name LevelStop
extends Button

## One level on the map: a slice of wood with number, state and saved rings.

const STOP_SIZE: Vector2 = Vector2(96.0, 96.0)
const RADIUS: float = 33.0

var number: int = 1
var is_won: bool = false
var is_boss: bool = false
var rings: int = 0
var is_selected: bool = false:
	set(value):
		is_selected = value
		queue_redraw()

var _time: float = 0.0


func _init() -> void:
	theme_type_variation = &"StopButton"
	size = STOP_SIZE


func _process(delta: float) -> void:
	if is_selected:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var center: Vector2 = STOP_SIZE / 2.0
	var radius: float = RADIUS + (4.0 if is_boss else 0.0) + (2.0 if is_hovered() and not disabled else 0.0)
	if is_selected:
		for halo: int in range(3):
			draw_circle(center, radius + 7.0 + halo * 4.0 + 2.0 * sin(_time * 3.0), Color(Palette.AMBER, 0.16))
	var wood: Color = Palette.ROOT if not is_boss else Palette.VIOLET.darkened(0.1)
	if disabled:
		wood = Palette.FUR.darkened(0.6)
	draw_circle(center + Vector2(3.0, 5.0), radius, Color(0.0, 0.0, 0.0, 0.35), true, -1.0, true)
	draw_circle(center, radius, wood.darkened(0.35), true, -1.0, true)
	draw_circle(center, radius - 4.0, wood.lightened(0.22 if is_won or is_selected else 0.0), true, -1.0, true)
	for ring: int in range(2):
		draw_arc(center, radius - 9.0 - ring * 6.0, 0.4 + ring, 5.6 + ring, 32, wood.darkened(0.12), 1.4, true)
	if disabled:
		Glyph.draw(self, Glyph.Kind.LOCK, center, 11.0, Color(Palette.PARCHMENT, 0.35))
	else:
		Lettering.centered(self, Lettering.TITLE, str(number), center + Vector2(0.0, 11.0), 34, Palette.PARCHMENT, 8)
	if is_won:
		for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
			var place: Vector2 = center + Vector2((ring - 1) * 19.0, radius + 4.0)
			draw_circle(place, 9.0, Palette.GROUND, true, -1.0, true)
			draw_arc(place, 5.5, 0.0, TAU, 20, Palette.AMBER if ring < rings else Palette.FUR.darkened(0.35), 3.0, true)
