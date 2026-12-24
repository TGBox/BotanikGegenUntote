class_name TeamCard
extends Button

## Shows one defender with figure, name and cost.

const CARD_SIZE: Vector2 = Vector2(192.0, 134.0)

var kind: LaneBattle.DefenderKind = LaneBattle.DefenderKind.THORN_WOLF
var is_member: bool = false:
	set(value):
		is_member = value
		queue_redraw()

var _time: float = 0.0


static func create(card_kind: LaneBattle.DefenderKind, is_unlocked: bool) -> TeamCard:
	var card: TeamCard = TeamCard.new()
	card.kind = card_kind
	card.disabled = not is_unlocked
	card.custom_minimum_size = CARD_SIZE
	return card


func _process(delta: float) -> void:
	if is_member or is_hovered():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if is_member:
		var outline: PackedVector2Array = PaperStyle.cut(Rect2(Vector2.ZERO, size).grow(-3.0), 9.0, 2.0)
		draw_colored_polygon(outline, Color(Palette.AMBER, 0.14))
		outline.append(outline[0])
		draw_polyline(outline, Palette.AMBER, 3.0, true)
	draw_circle(Vector2(CARD_SIZE.x / 2.0, 62.0), 44.0, Color(Palette.GROUND, 0.3), true, -1.0, true)
	DefenderFigure.draw(self, kind, Vector2(CARD_SIZE.x / 2.0, 98.0), Vector2.ONE * 0.84, _time, 0.0, 0.12 if disabled else 1.0)
	var middle: float = CARD_SIZE.x / 2.0
	if disabled:
		Glyph.draw(self, Glyph.Kind.LOCK, Vector2(middle, 56.0), 14.0, Color(Palette.PARCHMENT, 0.5))
		Lettering.centered(self, Lettering.TEXT, "ab Level %d" % (Progress.unlocking_level(kind) + 1), Vector2(middle, 122.0), 16, Color(Palette.PARCHMENT, 0.55))
		return
	Lettering.centered(self, Lettering.BOLD, DefenderCatalog.NAMES[kind], Vector2(middle, 122.0), 19, Palette.AMBER if is_member else Palette.PARCHMENT)
	Glyph.draw(self, Glyph.Kind.DROP, Vector2(18.0, 20.0), 8.0, Palette.WATER.lightened(0.2))
	draw_string(Lettering.BOLD, Vector2(29.0, 26.0), str(LaneBattle.COSTS[kind]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.PARCHMENT)
