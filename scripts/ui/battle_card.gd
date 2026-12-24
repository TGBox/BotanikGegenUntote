class_name BattleCard
extends Button

## A defender or roller in the bar above the field.

var number: int = 1
## Defender kind, or roller kind if shows_roller is set. -1 is an empty slot.
var kind: int = 0
var shows_roller: bool = false
var is_affordable: bool = true
var is_selected: bool = false
## Share of the waiting time that has passed for an empty slot.
var refill: float = 0.0

var _time: float = 0.0


static func for_defender(defender: LaneBattle.DefenderKind, card_number: int) -> BattleCard:
	var card: BattleCard = BattleCard.new()
	card.kind = defender
	card.number = card_number
	return card


static func for_slot(card_number: int) -> BattleCard:
	var card: BattleCard = BattleCard.new()
	card.shows_roller = true
	card.number = card_number
	return card


func _init() -> void:
	theme_type_variation = &"ToolButton"
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _process(delta: float) -> void:
	if is_selected:
		_time += delta
	queue_redraw()


func _draw() -> void:
	# The bar has not given the card its size yet.
	if size.x < 20.0:
		return
	var middle: float = size.x / 2.0
	if is_selected:
		var outline: PackedVector2Array = PaperStyle.cut(Rect2(Vector2.ZERO, size).grow(-3.0), 9.0, 2.0)
		draw_colored_polygon(outline, Color(Palette.AMBER, 0.2))
		outline.append(outline[0])
		draw_polyline(outline, Palette.AMBER, 3.0, true)
	if kind < 0:
		draw_arc(Vector2(middle, 40.0), 20.0, 0.0, TAU, 32, Color(Palette.PARCHMENT, 0.15), 4.0, true)
		draw_arc(Vector2(middle, 40.0), 20.0, -PI / 2.0, -PI / 2.0 + TAU * refill, 32, Palette.AMBER, 4.0, true)
		_draw_name("kommt gleich", 0.6)
		return
	var alpha: float = 1.0 if is_affordable else 0.4
	if shows_roller:
		RollerFigure.draw(self, kind as HedgehogAlley.RollerKind, Vector2(middle, 40.0), 0.95, sin(_time * 2.0) * 0.3, _time)
		_draw_name(HedgehogAlley.NAMES[kind], 1.0)
	else:
		DefenderFigure.draw(self, kind, Vector2(middle + 8.0, 67.0), Vector2.ONE * 0.58, _time, 0.0, alpha)
		_draw_name(DefenderCatalog.NAMES[kind], alpha)
		Glyph.draw(self, Glyph.Kind.DROP, Vector2(14.0, 17.0), 7.0, Color(Palette.WATER.lightened(0.2), alpha))
		draw_string(Lettering.BOLD, Vector2(23.0, 23.0), str(LaneBattle.COSTS[kind]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(Palette.PARCHMENT if is_affordable else Palette.BERRY.lightened(0.35), 1.0 if not is_affordable else alpha))
	draw_string(Lettering.TEXT, Vector2(size.x - 17.0, 19.0), str(number), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(Palette.PARCHMENT, 0.55))


func _draw_name(text: String, alpha: float) -> void:
	var font_size: int = Lettering.fitting_size(Lettering.BOLD, text, size.x - 12.0, 16)
	Lettering.centered(self, Lettering.BOLD, text, Vector2(size.x / 2.0, size.y - 9.0), font_size, Color(Palette.AMBER if is_selected else Palette.PARCHMENT, alpha))
