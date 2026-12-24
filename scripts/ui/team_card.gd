class_name TeamCard
extends Button

## Shows one defender with figure, name and cost.

const CARD_SIZE: Vector2 = Vector2(192.0, 146.0)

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
	var status: String = "%d Saft" % int(LaneBattle.COSTS[card_kind])
	if not is_unlocked:
		status = "Belohnung für Level %d" % Progress.unlocking_level(card_kind)
	card.add_child(_create_label(DefenderCatalog.NAMES[card_kind], 98.0, 18))
	card.add_child(_create_label(status, 119.0, 14))
	return card


static func _create_label(content: String, top: float, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = content
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(4.0, top)
	label.size = Vector2(CARD_SIZE.x - 8.0, 22.0)
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _process(delta: float) -> void:
	if is_member or is_hovered():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if is_member:
		draw_rect(Rect2(Vector2.ZERO, size).grow(-2.0), Palette.AMBER, false, 4.0)
	var alpha: float = 1.0 if is_member else 0.55
	if disabled:
		alpha = 0.15
	DefenderFigure.draw(self, kind, Vector2(CARD_SIZE.x / 2.0, 94.0), Vector2.ONE * 0.84, _time, 0.0, alpha)
