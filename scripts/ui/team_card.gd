class_name TeamCard
extends Button

## Shows one defender with figure, cost and description.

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
	card.custom_minimum_size = Vector2(340.0, 190.0)
	card.add_child(_create_label(DefenderCatalog.NAMES[card_kind], Rect2(130.0, 18.0, 196.0, 30.0), 22))
	var status: String = "%d Saft" % int(LaneBattle.COSTS[card_kind])
	if not is_unlocked:
		status = "Belohnung für Level %d" % Progress.unlocking_level(card_kind)
	card.add_child(_create_label(status, Rect2(130.0, 48.0, 196.0, 26.0), 17))
	card.add_child(_create_label(DefenderCatalog.HINTS[card_kind], Rect2(130.0, 80.0, 196.0, 100.0), 15))
	return card


static func _create_label(content: String, area: Rect2, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = area.position
	label.size = area.size
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _process(delta: float) -> void:
	if is_member or is_hovered():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if is_member:
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2.0), Palette.AMBER, false, 4.0)
	var alpha: float = 1.0 if is_member else 0.5
	if disabled:
		alpha = 0.15
	DefenderFigure.draw(self, kind, Vector2(64.0, 130.0), Vector2.ONE * 0.9, _time, 0.0, alpha)
